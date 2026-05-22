<?php
/**
 * Quick Offers data layer: table creation, CRUD, caching, WP-Cron expiration.
 *
 * @package Lexi_API
 */

defined('ABSPATH') || exit;

class Lexi_Quick_Offers
{
    private const TABLE = 'lexi_quick_offers';
    private const TRANSIENT_ACTIVE = 'lexi_active_quick_offers';
    private const TRANSIENT_VERSION = 'lexi_quick_offers_version';
    private const CRON_HOOK = 'lexi_quick_offers_expire';
    private const OPTION_PREVIOUS_SALE = '_lexi_previous_sale_price';
    private const OPTION_OFFER_ID = '_lexi_quick_offer_id';

    public static function table(): string
    {
        global $wpdb;
        return $wpdb->prefix . self::TABLE;
    }

    public static function create_table(): void
    {
        global $wpdb;

        require_once ABSPATH . 'wp-admin/includes/upgrade.php';

        $table = self::table();
        $charset = $wpdb->get_charset_collate();

        $sql = "CREATE TABLE {$table} (
            id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
            product_id BIGINT UNSIGNED NOT NULL,
            product_name VARCHAR(255) NOT NULL DEFAULT '',
            product_sku VARCHAR(100) NOT NULL DEFAULT '',
            image_url VARCHAR(500) NOT NULL DEFAULT '',
            regular_price DECIMAL(12,2) NOT NULL DEFAULT 0.00,
            sale_price DECIMAL(12,2) NOT NULL DEFAULT 0.00,
            discount_type VARCHAR(20) NOT NULL DEFAULT 'fixed',
            discount_value DECIMAL(12,2) NOT NULL DEFAULT 0.00,
            starts_at DATETIME NOT NULL,
            ends_at DATETIME NOT NULL,
            is_active TINYINT(1) NOT NULL DEFAULT 0,
            status VARCHAR(20) NOT NULL DEFAULT 'draft',
            priority INT NOT NULL DEFAULT 0,
            stock_scope VARCHAR(20) NOT NULL DEFAULT 'all',
            max_quantity_per_user INT DEFAULT NULL,
            created_by BIGINT UNSIGNED NOT NULL DEFAULT 0,
            created_at DATETIME NOT NULL,
            updated_at DATETIME NOT NULL,
            source VARCHAR(20) NOT NULL DEFAULT 'admin_app',
            PRIMARY KEY (id),
            KEY idx_status (status),
            KEY idx_product (product_id),
            KEY idx_active_status (is_active, status),
            KEY idx_dates (starts_at, ends_at),
            KEY idx_priority (priority DESC, ends_at ASC)
        ) {$charset};";

        dbDelta($sql);
    }

    public static function now(): string
    {
        return (string) current_time('mysql');
    }

    public static function now_ts(): int
    {
        return time();
    }

    /* ── CRUD ──────────────────────────────────────────────── */

    public static function create(array $data): array
    {
        global $wpdb;

        $product_id = absint((int) ($data['product_id'] ?? 0));
        $product = wc_get_product($product_id);
        if (!$product instanceof WC_Product) {
            return self::error('product_not_found', 'Product not found.');
        }

        $regular_price = (float) ($data['regular_price'] ?? 0);
        $sale_price = (float) ($data['sale_price'] ?? 0);

        if ($regular_price <= 0) {
            $prices = Lexi_Merch::resolve_product_prices($product);
            $regular_price = isset($prices['regular_price']) && $prices['regular_price'] > 0
                ? (float) $prices['regular_price']
                : (float) ($prices['price'] ?? 0);
        }

        if ($sale_price <= 0) {
            return self::error('invalid_price', 'Sale price must be greater than zero.');
        }
        if ($regular_price > 0 && $sale_price >= $regular_price) {
            return self::error('invalid_price', 'Sale price must be lower than regular price.');
        }

        $starts_at = trim((string) ($data['starts_at'] ?? ''));
        $ends_at = trim((string) ($data['ends_at'] ?? ''));
        if ('' === $starts_at || '' === $ends_at) {
            return self::error('invalid_dates', 'Start and end dates are required.');
        }

        $starts_ts = is_numeric($starts_at) ? (int) $starts_at : strtotime($starts_at);
        $ends_ts = is_numeric($ends_at) ? (int) $ends_at : strtotime($ends_at);
        if (!$starts_ts || !$ends_ts || $ends_ts <= $starts_ts) {
            return self::error('invalid_dates', 'End date must be after start date.');
        }

        $discount_type = in_array((string) ($data['discount_type'] ?? 'fixed'), array('percentage', 'fixed'), true)
            ? (string) $data['discount_type']
            : 'fixed';
        $discount_value = (float) ($data['discount_value'] ?? 0);
        if ($discount_value <= 0) {
            $discount_value = $regular_price - $sale_price;
        }

        $now = self::now();
        $status = self::determine_status($starts_ts, $ends_ts);

        $row = array(
            'product_id' => $product_id,
            'product_name' => Lexi_Merch::normalize_text($product->get_name()),
            'product_sku' => $product->get_sku(),
            'image_url' => self::resolve_image_url($product),
            'regular_price' => $regular_price,
            'sale_price' => $sale_price,
            'discount_type' => $discount_type,
            'discount_value' => $discount_value,
            'starts_at' => gmdate('Y-m-d H:i:s', $starts_ts),
            'ends_at' => gmdate('Y-m-d H:i:s', $ends_ts),
            'is_active' => 'active' === $status ? 1 : 0,
            'status' => $status,
            'priority' => max(0, (int) ($data['priority'] ?? 0)),
            'stock_scope' => in_array((string) ($data['stock_scope'] ?? 'all'), array('all', 'in_stock_only'), true)
                ? (string) $data['stock_scope']
                : 'all',
            'max_quantity_per_user' => isset($data['max_quantity_per_user']) ? absint((int) $data['max_quantity_per_user']) : null,
            'created_by' => get_current_user_id(),
            'created_at' => $now,
            'updated_at' => $now,
            'source' => in_array((string) ($data['source'] ?? 'admin_app'), array('wordpress', 'admin_app'), true)
                ? (string) $data['source']
                : 'admin_app',
        );

        $format = array('%d', '%s', '%s', '%s', '%f', '%f', '%s', '%f', '%s', '%s', '%d', '%s', '%d', '%s', '%d', '%d', '%s', '%s', '%s');

        $ok = $wpdb->insert(self::table(), $row, $format);
        if (false === $ok) {
            return self::error('create_failed', 'Unable to create quick offer.', 500);
        }

        $offer_id = (int) $wpdb->insert_id;
        $row['id'] = $offer_id;

        self::apply_to_product($product_id, $sale_price, $starts_ts, $ends_ts, $offer_id);
        self::bump_version();
        self::clear_cache();

        error_log(sprintf('[Lexi QuickOffers] Created offer #%d for product %d (%s)', $offer_id, $product_id, $status));
        do_action('lexi_quick_offers_updated', 'created', $row);

        return self::success($row, 201);
    }

    public static function update(int $id, array $data): array
    {
        global $wpdb;

        $existing = self::get_by_id($id);
        if (!$existing) {
            return self::error('not_found', 'Quick offer not found.', 404);
        }

        $product_id = isset($data['product_id']) ? absint((int) $data['product_id']) : (int) $existing['product_id'];
        $product = wc_get_product($product_id);
        if (!$product instanceof WC_Product) {
            return self::error('product_not_found', 'Product not found.', 404);
        }

        $row = array();
        $format = array();
        $prices_changed = false;

        if (isset($data['sale_price']) || isset($data['regular_price'])) {
            $regular_price = isset($data['regular_price']) ? (float) $data['regular_price'] : (float) $existing['regular_price'];
            $sale_price = isset($data['sale_price']) ? (float) $data['sale_price'] : (float) $existing['sale_price'];

            if ($regular_price <= 0) {
                $prices = Lexi_Merch::resolve_product_prices($product);
                $regular_price = isset($prices['regular_price']) && $prices['regular_price'] > 0
                    ? (float) $prices['regular_price']
                    : (float) ($prices['price'] ?? 0);
            }

            if ($sale_price <= 0) {
                return self::error('invalid_price', 'Sale price must be greater than zero.');
            }
            if ($regular_price > 0 && $sale_price >= $regular_price) {
                return self::error('invalid_price', 'Sale price must be lower than regular price.');
            }

            $row['regular_price'] = $regular_price;
            $row['sale_price'] = $sale_price;
            $format[] = '%f';
            $format[] = '%f';
            $prices_changed = true;

            if (!isset($data['discount_value'])) {
                $row['discount_value'] = $regular_price - $sale_price;
                $format[] = '%f';
            }
        }

        if (isset($data['discount_type'])) {
            $row['discount_type'] = in_array($data['discount_type'], array('percentage', 'fixed'), true)
                ? $data['discount_type']
                : 'fixed';
            $format[] = '%s';
        }

        if (isset($data['discount_value'])) {
            $row['discount_value'] = (float) $data['discount_value'];
            $format[] = '%f';
        }

        if (isset($data['starts_at']) || isset($data['ends_at'])) {
            $starts_at = isset($data['starts_at']) ? $data['starts_at'] : $existing['starts_at'];
            $ends_at = isset($data['ends_at']) ? $data['ends_at'] : $existing['ends_at'];

            $starts_ts = is_numeric($starts_at) ? (int) $starts_at : strtotime((string) $starts_at);
            $ends_ts = is_numeric($ends_at) ? (int) $ends_at : strtotime((string) $ends_at);

            if (!$starts_ts || !$ends_ts || $ends_ts <= $starts_ts) {
                return self::error('invalid_dates', 'End date must be after start date.');
            }

            $row['starts_at'] = gmdate('Y-m-d H:i:s', $starts_ts);
            $row['ends_at'] = gmdate('Y-m-d H:i:s', $ends_ts);
            $format[] = '%s';
            $format[] = '%s';
        } else {
            $starts_ts = strtotime((string) $existing['starts_at']);
            $ends_ts = strtotime((string) $existing['ends_at']);
        }

        // Recalculate status
        $new_status = self::determine_status($starts_ts, $ends_ts);
        $row['is_active'] = 'active' === $new_status ? 1 : 0;
        $row['status'] = $new_status;
        $format[] = '%d';
        $format[] = '%s';

        if (isset($data['priority'])) {
            $row['priority'] = max(0, (int) $data['priority']);
            $format[] = '%d';
        }

        if (isset($data['stock_scope'])) {
            $row['stock_scope'] = in_array($data['stock_scope'], array('all', 'in_stock_only'), true)
                ? $data['stock_scope']
                : 'all';
            $format[] = '%s';
        }

        if (array_key_exists('max_quantity_per_user', $data)) {
            $row['max_quantity_per_user'] = '' === (string) $data['max_quantity_per_user']
                ? null
                : absint((int) $data['max_quantity_per_user']);
            $format[] = '%d';
        }

        $row['updated_at'] = self::now();
        $format[] = '%s';

        if (empty($row) || (1 === count($row) && isset($row['updated_at']))) {
            return self::error('no_changes', 'No fields to update.', 422);
        }

        $ok = $wpdb->update(self::table(), $row, array('id' => $id), $format, array('%d'));
        if (false === $ok) {
            return self::error('update_failed', 'Unable to update quick offer.', 500);
        }

        if ($prices_changed) {
            $sale_price = isset($row['sale_price']) ? (float) $row['sale_price'] : (float) $existing['sale_price'];
            $sale_price = (float) ($row['sale_price'] ?? $existing['sale_price']);
            $regular_price = (float) ($row['regular_price'] ?? $existing['regular_price']);
            self::apply_to_product(
                $product_id,
                $sale_price,
                $starts_ts,
                $ends_ts,
                $id
            );
        }

        self::bump_version();
        self::clear_cache();

        error_log(sprintf('[Lexi QuickOffers] Updated offer #%d for product %d', $id, $product_id));
        do_action('lexi_quick_offers_updated', 'updated', $row);

        $updated = self::get_by_id($id);
        return self::success($updated ?: $row);
    }

    public static function delete(int $id): array
    {
        global $wpdb;

        $existing = self::get_by_id($id);
        if (!$existing) {
            return self::error('not_found', 'Quick offer not found.', 404);
        }

        self::restore_product_price((int) $existing['product_id'], $id);

        $wpdb->delete(self::table(), array('id' => $id), array('%d'));

        self::bump_version();
        self::clear_cache();

        error_log(sprintf('[Lexi QuickOffers] Deleted offer #%d for product %d', $id, (int) $existing['product_id']));
        do_action('lexi_quick_offers_updated', 'deleted', array('id' => $id, 'product_id' => (int) $existing['product_id']));

        return self::success(array('message' => 'Quick offer deleted.'));
    }

    public static function activate(int $id): array
    {
        global $wpdb;

        $existing = self::get_by_id($id);
        if (!$existing) {
            return self::error('not_found', 'Quick offer not found.', 404);
        }

        if ('cancelled' === $existing['status']) {
            return self::error('cancelled', 'Cannot activate a cancelled offer.', 422);
        }

        $now_ts = self::now_ts();
        $starts_ts = strtotime((string) $existing['starts_at']);
        $ends_ts = strtotime((string) $existing['ends_at']);

        if ($ends_ts && $ends_ts < $now_ts) {
            return self::error('expired', 'Cannot activate an expired offer.', 422);
        }

        $status = self::determine_status($starts_ts, $ends_ts);

        $wpdb->update(
            self::table(),
            array(
                'is_active' => 1,
                'status' => $status,
                'updated_at' => self::now(),
            ),
            array('id' => $id),
            array('%d', '%s', '%s'),
            array('%d')
        );

        self::apply_to_product(
            (int) $existing['product_id'],
            (float) $existing['sale_price'],
            $starts_ts,
            $ends_ts,
            $id
        );

        self::bump_version();
        self::clear_cache();

        error_log(sprintf('[Lexi QuickOffers] Activated offer #%d for product %d', $id, (int) $existing['product_id']));
        do_action('lexi_quick_offers_updated', 'activated', $existing);

        return self::success(array('message' => 'Quick offer activated.', 'status' => $status));
    }

    public static function cancel(int $id): array
    {
        global $wpdb;

        $existing = self::get_by_id($id);
        if (!$existing) {
            return self::error('not_found', 'Quick offer not found.', 404);
        }

        self::restore_product_price((int) $existing['product_id'], $id);

        $wpdb->update(
            self::table(),
            array(
                'is_active' => 0,
                'status' => 'cancelled',
                'updated_at' => self::now(),
            ),
            array('id' => $id),
            array('%d', '%s', '%s'),
            array('%d')
        );

        self::bump_version();
        self::clear_cache();

        error_log(sprintf('[Lexi QuickOffers] Cancelled offer #%d for product %d', $id, (int) $existing['product_id']));
        do_action('lexi_quick_offers_updated', 'cancelled', $existing);

        return self::success(array('message' => 'Quick offer cancelled.'));
    }

    /* ── Queries ──────────────────────────────────────────── */

    public static function get_active(): array
    {
        $cached = get_transient(self::TRANSIENT_ACTIVE);
        if (is_array($cached)) {
            return $cached;
        }

        $now = self::now();
        global $wpdb;

        $rows = $wpdb->get_results(
            $wpdb->prepare(
                "SELECT * FROM %i
                 WHERE status = 'active'
                   AND is_active = 1
                   AND starts_at <= %s
                   AND ends_at > %s
                 ORDER BY priority DESC, ends_at ASC",
                self::table(),
                $now,
                $now
            ),
            ARRAY_A
        );

        $offers = is_array($rows) ? array_values(array_map(array(__CLASS__, 'cast_row'), $rows)) : array();

        set_transient(self::TRANSIENT_ACTIVE, $offers, 60);

        return $offers;
    }

    public static function get_all_admin(): array
    {
        global $wpdb;

        $rows = $wpdb->get_results(
            $wpdb->prepare(
                "SELECT * FROM %i ORDER BY updated_at DESC, priority DESC",
                self::table()
            ),
            ARRAY_A
        );

        return is_array($rows) ? array_values(array_map(array(__CLASS__, 'cast_row'), $rows)) : array();
    }

    public static function get_by_id(int $id): ?array
    {
        global $wpdb;

        $row = $wpdb->get_row(
            $wpdb->prepare("SELECT * FROM %i WHERE id = %d", self::table(), $id),
            ARRAY_A
        );

        return is_array($row) ? self::cast_row($row) : null;
    }

    public static function get_by_product(int $product_id): array
    {
        global $wpdb;

        $rows = $wpdb->get_results(
            $wpdb->prepare(
                "SELECT * FROM %i WHERE product_id = %d ORDER BY updated_at DESC LIMIT 1",
                self::table(),
                $product_id
            ),
            ARRAY_A
        );

        return is_array($rows) ? array_values(array_map(array(__CLASS__, 'cast_row'), $rows)) : array();
    }

    public static function get_version(): string
    {
        $version = get_transient(self::TRANSIENT_VERSION);
        if (!is_string($version) || '' === $version) {
            $version = (string) self::now_ts();
            set_transient(self::TRANSIENT_VERSION, $version, 3600);
        }
        return $version;
    }

    public static function count(): int
    {
        global $wpdb;
        return (int) $wpdb->get_var($wpdb->prepare(
            "SELECT COUNT(*) FROM %i",
            self::table()
        ));
    }

    public static function active_count(): int
    {
        global $wpdb;
        return (int) $wpdb->get_var($wpdb->prepare(
            "SELECT COUNT(*) FROM %i WHERE status = 'active' AND is_active = 1",
            self::table()
        ));
    }

    /* ─── Expiration ────────────────────────────────────────── */

    public static function expire_offers(): void
    {
        global $wpdb;

        $now = self::now();
        $table = self::table();

        $expired = $wpdb->get_results(
            $wpdb->prepare(
                "SELECT id, product_id, sale_price FROM %i
                 WHERE status = 'active'
                   AND is_active = 1
                   AND ends_at <= %s",
                $table,
                $now
            ),
            ARRAY_A
        );

        if (!is_array($expired) || empty($expired)) {
            return;
        }

        foreach ($expired as $offer) {
            $offer_id = (int) ($offer['id'] ?? 0);
            $product_id = (int) ($offer['product_id'] ?? 0);

            $wpdb->update(
                $table,
                array(
                    'is_active' => 0,
                    'status' => 'expired',
                    'updated_at' => $now,
                ),
                array('id' => $offer_id),
                array('%d', '%s', '%s'),
                array('%d')
            );

            self::restore_product_price($product_id, $offer_id);

            error_log(sprintf('[Lexi QuickOffers] Expired offer #%d for product %d', $offer_id, $product_id));
        }

        self::bump_version();
        self::clear_cache();
        do_action('lexi_quick_offers_updated', 'expired', array('count' => count($now_expired)));
    }

    /**
     * Send a lightweight FCM topic notification for quick offers updates.
     * Uses LEXI_FCM_SERVER_KEY constant or the push plugin's server key if available.
     */
    public static function send_fcm_notification(string $action, array $data): void
    {
        $server_key = defined('LEXI_FCM_SERVER_KEY') ? LEXI_FCM_SERVER_KEY : '';
        if ('' === $server_key) {
            $server_key = get_option('lexi_fcm_server_key', '');
        }
        if ('' === $server_key) {
            return;
        }

        $topic = '/topics/quick_offers_updated';
        $body = array(
            'to' => $topic,
            'content_available' => true,
            'priority' => 'high',
            'data' => array(
                'type' => 'quick_offers_updated',
                'action' => $action,
                'open_mode' => 'deals',
                'timestamp' => (string) time(),
                'title_ar' => 'تم تحديث العروض السريعة',
                'body_ar' => 'اسرع! هناك عروض جديدة بانتظارك',
            ),
        );

        $response = wp_remote_post(
            'https://fcm.googleapis.com/fcm/send',
            array(
                'headers' => array(
                    'Authorization' => 'key=' . $server_key,
                    'Content-Type' => 'application/json',
                ),
                'body'    => wp_json_encode($body),
                'timeout' => 10,
                'blocking' => false,
            )
        );

        if (is_wp_error($response)) {
            error_log('[Lexi QuickOffers] FCM send failed: ' . $response->get_error_message());
        }
    }

    /* ── Product integration ─────────────────────────────── */

    private static function apply_to_product(int $product_id, float $sale_price, int $starts_ts, int $ends_ts, int $offer_id): void
    {
        $product = wc_get_product($product_id);
        if (!$product instanceof WC_Product) {
            return;
        }

        // Save previous sale price if not already saved
        $previous_sale = $product->get_meta(self::OPTION_PREVIOUS_SALE, true);
        if ('' === (string) $previous_sale) {
            $current_sale = $product->get_sale_price();
            if ('' !== (string) $current_sale && (float) $current_sale > 0) {
                $product->update_meta_data(self::OPTION_PREVIOUS_SALE, (string) $current_sale);
            }
        }

        $product->set_sale_price((string) $sale_price);
        $product->set_date_on_sale_from($starts_ts);
        $product->set_date_on_sale_to($ends_ts);
        $product->update_meta_data('_lexi_flash_deal_active', 'yes');
        $product->update_meta_data('_lexi_flash_deal_from_ts', (string) $starts_ts);
        $product->update_meta_data('_lexi_flash_deal_to_ts', (string) $ends_ts);
        $product->update_meta_data('_lexi_flash_deal_price', (string) $sale_price);
        $product->update_meta_data(self::OPTION_OFFER_ID, (string) $offer_id);
        $product->save();

        if (function_exists('wc_delete_product_transients')) {
            wc_delete_product_transients($product_id);
        }
        clean_post_cache($product_id);

        if (class_exists('Lexi_Merch')) {
            Lexi_Merch::invalidate_products_list_cache();
        }
    }

    private static function restore_product_price(int $product_id, int $offer_id): void
    {
        $product = wc_get_product($product_id);
        if (!$product instanceof WC_Product) {
            return;
        }

        $current_offer_id = (int) $product->get_meta(self::OPTION_OFFER_ID, true);
        if ($current_offer_id !== $offer_id && $current_offer_id > 0) {
            return;
        }

        $previous_sale = $product->get_meta(self::OPTION_PREVIOUS_SALE, true);
        if ('' !== (string) $previous_sale && (float) $previous_sale > 0) {
            $product->set_sale_price((string) $previous_sale);
        } else {
            $product->set_sale_price('');
            $product->set_date_on_sale_from('');
            $product->set_date_on_sale_to('');
        }

        $product->delete_meta_data(self::OPTION_PREVIOUS_SALE);
        $product->delete_meta_data(self::OPTION_OFFER_ID);
        $product->delete_meta_data('_lexi_flash_deal_active');
        $product->delete_meta_data('_lexi_flash_deal_from_ts');
        $product->delete_meta_data('_lexi_flash_deal_to_ts');
        $product->delete_meta_data('_lexi_flash_deal_price');
        $product->save();

        if (function_exists('wc_delete_product_transients')) {
            wc_delete_product_transients($product_id);
        }
        clean_post_cache($product_id);

        if (class_exists('Lexi_Merch')) {
            Lexi_Merch::invalidate_products_list_cache();
        }
    }

    /* ── Helpers ──────────────────────────────────────────── */

    private static function determine_status(int $starts_ts, int $ends_ts): string
    {
        $now_ts = self::now_ts();

        if ($ends_ts > 0 && $ends_ts <= $now_ts) {
            return 'expired';
        }
        if ($starts_ts > 0 && $starts_ts > $now_ts) {
            return 'draft';
        }
        return 'active';
    }

    private static function resolve_image_url(WC_Product $product): string
    {
        $thumb_id = (int) $product->get_image_id();
        if ($thumb_id > 0) {
            $url = wp_get_attachment_image_url($thumb_id, 'woocommerce_thumbnail');
            if ($url) {
                return Lexi_Merch::normalize_image_url((string) $url);
            }
        }
        return '';
    }

    private static function cast_row(array $row): array
    {
        return array(
            'id' => (int) ($row['id'] ?? 0),
            'product_id' => (int) ($row['product_id'] ?? 0),
            'product_name' => Lexi_Merch::normalize_text($row['product_name'] ?? ''),
            'product_sku' => (string) ($row['product_sku'] ?? ''),
            'image_url' => (string) ($row['image_url'] ?? ''),
            'regular_price' => (float) ($row['regular_price'] ?? 0),
            'sale_price' => (float) ($row['sale_price'] ?? 0),
            'discount_type' => (string) ($row['discount_type'] ?? 'fixed'),
            'discount_value' => (float) ($row['discount_value'] ?? 0),
            'starts_at' => (string) ($row['starts_at'] ?? ''),
            'ends_at' => (string) ($row['ends_at'] ?? ''),
            'is_active' => ((int) ($row['is_active'] ?? 0)) === 1,
            'status' => (string) ($row['status'] ?? 'draft'),
            'priority' => (int) ($row['priority'] ?? 0),
            'stock_scope' => (string) ($row['stock_scope'] ?? 'all'),
            'max_quantity_per_user' => isset($row['max_quantity_per_user'])
                ? (int) $row['max_quantity_per_user']
                : null,
            'created_by' => (int) ($row['created_by'] ?? 0),
            'created_at' => (string) ($row['created_at'] ?? ''),
            'updated_at' => (string) ($row['updated_at'] ?? ''),
            'source' => (string) ($row['source'] ?? 'admin_app'),
        );
    }

    private static function bump_version(): void
    {
        global $wpdb;

        $count = (int) $wpdb->get_var($wpdb->prepare(
            "SELECT COUNT(*) FROM %i",
            self::table()
        ));

        $active_count = (int) $wpdb->get_var($wpdb->prepare(
            "SELECT COUNT(*) FROM %i WHERE status = 'active' AND is_active = 1",
            self::table()
        ));

        $max_updated = $wpdb->get_var($wpdb->prepare(
            "SELECT MAX(updated_at) FROM %i",
            self::table()
        ));

        $raw = ($max_updated ?: '0') . '|' . $count . '|' . $active_count;
        $version = md5($raw);

        set_transient(self::TRANSIENT_VERSION, $version, 3600);
        update_option('lexi_quick_offers_version_ts', (string) self::now_ts());
    }

    public static function clear_cache(): void
    {
        delete_transient(self::TRANSIENT_ACTIVE);
    }

    /* ── Response helpers ────────────────────────────────── */

    public static function success($data = null, int $status = 200): array
    {
        return array(
            '_type' => 'success',
            'data' => $data,
            'status' => $status,
        );
    }

    public static function error(string $code, string $message, int $status = 400): array
    {
        return array(
            '_type' => 'error',
            'code' => $code,
            'message' => $message,
            'status' => $status,
        );
    }
}
