<?php
/**
 * Quick Offers data layer: table creation, CRUD, caching, WooCommerce sync,
 * and WP-Cron lifecycle maintenance.
 *
 * @package Lexi_API
 */

defined('ABSPATH') || exit;

class Lexi_Quick_Offers
{
    private const TABLE = 'lexi_quick_offers';
    private const TRANSIENT_ACTIVE = 'lexi_active_quick_offers';
    private const TRANSIENT_VERSION = 'lexi_quick_offers_version';
    private const OPTION_VERSION = 'lexi_quick_offers_version';
    private const OPTION_VERSION_TS = 'lexi_quick_offers_version_ts';

    private const META_PREVIOUS_SNAPSHOT = '_lexi_previous_sale_snapshot';
    private const META_PREVIOUS_SALE = '_lexi_previous_sale_price';
    private const META_PREVIOUS_DATE_FROM = '_lexi_previous_sale_date_from';
    private const META_PREVIOUS_DATE_TO = '_lexi_previous_sale_date_to';
    private const META_FLASH_ACTIVE = '_lexi_flash_deal_active';
    private const META_FLASH_FROM_TS = '_lexi_flash_deal_from_ts';
    private const META_FLASH_TO_TS = '_lexi_flash_deal_to_ts';
    private const META_FLASH_PRICE = '_lexi_flash_deal_price';
    private const META_OFFER_ID = '_lexi_quick_offer_id';
    private const META_DURATION_MINUTES = '_lexi_offer_duration_minutes';
    private const META_OFFER_STATUS = '_lexi_offer_status';

    private const MIN_DURATION_MINUTES = 5;
    private const MAX_DURATION_MINUTES = 43200;
    private const SAVE_GRACE_SECONDS = 30;

    /** @var bool */
    private static $syncing_lifecycle = false;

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
            duration_minutes INT UNSIGNED NOT NULL DEFAULT 0,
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
            KEY idx_product_window (product_id, status, starts_at, ends_at),
            KEY idx_priority (priority DESC, ends_at ASC)
        ) {$charset};";

        dbDelta($sql);
    }

    public static function now_mysql_utc(): string
    {
        return gmdate('Y-m-d H:i:s', self::now_timestamp_utc());
    }

    public static function now_timestamp_utc(): int
    {
        return function_exists('current_datetime')
            ? current_datetime()->getTimestamp()
            : time();
    }

    public static function now(): string
    {
        return self::now_mysql_utc();
    }

    public static function now_ts(): int
    {
        return self::now_timestamp_utc();
    }

    public static function parse_datetime_to_utc_timestamp($value): int
    {
        if ($value instanceof DateTimeInterface) {
            return $value->getTimestamp();
        }

        if (is_int($value) || is_float($value)) {
            $timestamp = (int) $value;
            return $timestamp > 9999999999 ? (int) floor($timestamp / 1000) : max(0, $timestamp);
        }

        $value = trim((string) $value);
        if ('' === $value) {
            return 0;
        }

        if (is_numeric($value)) {
            $timestamp = (int) $value;
            return $timestamp > 9999999999 ? (int) floor($timestamp / 1000) : max(0, $timestamp);
        }

        $utc = new DateTimeZone('UTC');
        try {
            // Quick-offer DATETIME columns are stored in UTC. Numeric clients
            // should send Unix seconds; unqualified strings remain UTC-safe.
            $has_explicit_timezone = (bool) preg_match('/(?:Z|[+\-]\d{2}:?\d{2})$/i', $value);
            $date = new DateTimeImmutable($value, $has_explicit_timezone ? null : $utc);
            return $date->setTimezone($utc)->getTimestamp();
        } catch (Exception $e) {
            return 0;
        }
    }

    public static function mysql_utc_from_timestamp($timestamp): string
    {
        return gmdate('Y-m-d H:i:s', max(0, (int) $timestamp));
    }

    public static function iso8601_utc_from_mysql($mysql): string
    {
        $timestamp = self::parse_datetime_to_utc_timestamp($mysql);
        if ($timestamp <= 0) {
            return '';
        }

        return gmdate('Y-m-d\TH:i:s+00:00', $timestamp);
    }

    public static function server_time_iso8601_utc(): string
    {
        return gmdate('Y-m-d\TH:i:s+00:00', self::now_timestamp_utc());
    }

    /**
     * Normalize prices and make the discount fields reflect the true money gap.
     *
     * The client may choose a display type, but the server always recalculates
     * the numeric discount value from regular_price and sale_price.
     *
     * @return array<string,mixed>
     */
    public static function normalize_prices_and_discount($regular_price, $sale_price, $discount_type, $discount_value = null): array
    {
        $regular_price = self::round_money(self::parse_price_value($regular_price));
        $sale_price = self::round_money(self::parse_price_value($sale_price));
        $discount_type = self::sanitize_discount_type($discount_type);

        if ($regular_price <= 0) {
            return self::normalization_error('invalid_price', 'السعر الأصلي يجب أن يكون أكبر من الصفر.');
        }

        if ($sale_price <= 0) {
            return self::normalization_error('invalid_price', 'سعر العرض يجب أن يكون أكبر من الصفر.');
        }

        if ($sale_price >= $regular_price) {
            return self::normalization_error('invalid_price', 'سعر العرض يجب أن يكون أقل من السعر الأصلي.');
        }

        $discount_amount = self::round_money($regular_price - $sale_price);
        $discount_percent = round(($discount_amount / $regular_price) * 100, 2);

        if ($discount_percent <= 0 || $discount_percent >= 100) {
            return self::normalization_error('invalid_price', 'نسبة الخصم يجب أن تكون أكبر من الصفر وأقل من 100%.');
        }

        return array(
            'valid' => true,
            'regular_price' => $regular_price,
            'sale_price' => $sale_price,
            'discount_type' => $discount_type,
            'discount_value' => 'percentage' === $discount_type ? $discount_percent : $discount_amount,
            'discount_amount' => $discount_amount,
            'discount_percent' => $discount_percent,
        );
    }

    public static function create(array $data): array
    {
        global $wpdb;

        self::sync_lifecycle(true);

        $product_id = absint((int) ($data['product_id'] ?? 0));
        $product = wc_get_product($product_id);
        if (!$product instanceof WC_Product) {
            return self::error('product_not_found', 'المنتج غير موجود.', 404);
        }

        $stock_scope = self::sanitize_stock_scope($data['stock_scope'] ?? 'all');
        $product_error = self::validate_product_for_offer($product, $stock_scope);
        if (null !== $product_error) {
            return $product_error;
        }

        $max_quantity = self::normalize_max_quantity($data['max_quantity_per_user'] ?? null, array_key_exists('max_quantity_per_user', $data));
        if (is_array($max_quantity) && isset($max_quantity['_type'])) {
            return $max_quantity;
        }

        if (!array_key_exists('sale_price', $data)) {
            return self::error('invalid_price', 'سعر العرض مطلوب.', 422);
        }

        $regular_price = self::resolve_product_regular_price($product);
        $discount_type = self::sanitize_discount_type($data['discount_type'] ?? 'fixed');
        $prices = self::normalize_prices_and_discount(
            $regular_price,
            $data['sale_price'],
            $discount_type,
            $data['discount_value'] ?? null
        );
        if (empty($prices['valid'])) {
            return self::error($prices['code'], $prices['message'], 422);
        }

        $dates = self::normalize_create_offer_dates($data);
        if (isset($dates['_type'])) {
            return $dates;
        }

        if ($dates['ends_ts'] <= self::now_timestamp_utc()) {
            return self::error('invalid_dates', 'لا يمكن إنشاء عرض منتهي الصلاحية.', 422);
        }

        if (self::has_overlapping_offer($product_id, (int) $dates['starts_ts'], (int) $dates['ends_ts'])) {
            return self::error('conflict', 'يوجد عرض سريع آخر متداخل مع هذا المنتج في نفس الفترة.', 409);
        }

        $status = self::determine_status((int) $dates['starts_ts'], (int) $dates['ends_ts']);
        $now = self::now_mysql_utc();

        $row = array(
            'product_id' => $product_id,
            'product_name' => self::normalize_text($product->get_name()),
            'product_sku' => (string) $product->get_sku(),
            'image_url' => self::resolve_image_url($product),
            'regular_price' => $prices['regular_price'],
            'sale_price' => $prices['sale_price'],
            'discount_type' => $prices['discount_type'],
            'discount_value' => $prices['discount_value'],
            'duration_minutes' => (int) $dates['duration_minutes'],
            'starts_at' => self::mysql_utc_from_timestamp($dates['starts_ts']),
            'ends_at' => self::mysql_utc_from_timestamp($dates['ends_ts']),
            'is_active' => 'active' === $status ? 1 : 0,
            'status' => $status,
            'priority' => max(0, (int) ($data['priority'] ?? 0)),
            'stock_scope' => $stock_scope,
            'max_quantity_per_user' => $max_quantity,
            'created_by' => get_current_user_id(),
            'created_at' => $now,
            'updated_at' => $now,
            'source' => self::sanitize_source($data['source'] ?? 'admin_app'),
        );

        $ok = $wpdb->insert(
            self::table(),
            $row,
            array('%d', '%s', '%s', '%s', '%f', '%f', '%s', '%f', '%d', '%s', '%s', '%d', '%s', '%d', '%s', '%d', '%d', '%s', '%s', '%s')
        );

        if (false === $ok) {
            error_log('[Lexi QuickOffers] DB insert failed'
                . ' | product_id: ' . $product_id
                . ' | wpdb_last_error: ' . $wpdb->last_error
                . ' | user_id: ' . get_current_user_id());
            return self::error('create_failed', 'تعذر إنشاء العرض السريع.', 500);
        }

        $offer_id = (int) $wpdb->insert_id;

        if ('active' === $status) {
            self::apply_to_product(
                $product_id,
                (float) $prices['sale_price'],
                (int) $dates['starts_ts'],
                (int) $dates['ends_ts'],
                $offer_id
            );
        }

        self::schedule_offer_events($offer_id, (int) $dates['starts_ts'], (int) $dates['ends_ts']);

        $created = self::get_by_id($offer_id);
        self::bump_version();
        self::clear_cache($product_id);

        if (defined('WP_DEBUG') && WP_DEBUG && is_array($created)) {
            $created['debug'] = array(
                'now_ts' => self::now_timestamp_utc(),
                'starts_at_ts' => (int) ($created['starts_at_ts'] ?? 0),
                'ends_at_ts' => (int) ($created['ends_at_ts'] ?? 0),
                'duration_minutes' => (int) ($created['duration_minutes'] ?? 0),
                'timezone_string' => function_exists('wp_timezone_string') ? wp_timezone_string() : 'UTC',
                'received_payload' => $data,
            );
        }

        error_log(sprintf('[Lexi QuickOffers] Created offer #%d for product %d (%s)', $offer_id, $product_id, $status));
        do_action('lexi_quick_offers_updated', 'created', $created ?: $row);

        return self::success($created ?: self::cast_row(array_merge($row, array('id' => $offer_id))), 201);
    }

    public static function update(int $id, array $data): array
    {
        global $wpdb;

        self::sync_lifecycle(true);

        $existing_raw = self::get_raw_by_id($id);
        if (!$existing_raw) {
            return self::error('not_found', 'العرض السريع غير موجود.', 404);
        }

        $old_product_id = (int) ($existing_raw['product_id'] ?? 0);
        $product_id = isset($data['product_id']) ? absint((int) $data['product_id']) : $old_product_id;
        $product = wc_get_product($product_id);
        if (!$product instanceof WC_Product) {
            return self::error('product_not_found', 'المنتج غير موجود.', 404);
        }

        $stock_scope = array_key_exists('stock_scope', $data)
            ? self::sanitize_stock_scope($data['stock_scope'])
            : self::sanitize_stock_scope($existing_raw['stock_scope'] ?? 'all');

        $product_error = self::validate_product_for_offer($product, $stock_scope);
        if (null !== $product_error) {
            return $product_error;
        }

        $max_quantity = array_key_exists('max_quantity_per_user', $data)
            ? self::normalize_max_quantity($data['max_quantity_per_user'], true)
            : self::normalize_max_quantity($existing_raw['max_quantity_per_user'] ?? null, false);
        if (is_array($max_quantity) && isset($max_quantity['_type'])) {
            return $max_quantity;
        }

        $starts_source = array_key_exists('starts_at', $data) ? $data['starts_at'] : ($existing_raw['starts_at'] ?? null);
        $ends_source = array_key_exists('ends_at', $data) ? $data['ends_at'] : ($existing_raw['ends_at'] ?? null);
        $dates = self::normalize_offer_dates($starts_source, $ends_source);
        if (isset($dates['_type'])) {
            return $dates;
        }
        $duration_minutes = max(
            self::MIN_DURATION_MINUTES,
            (int) ceil(((int) $dates['ends_ts'] - (int) $dates['starts_ts']) / MINUTE_IN_SECONDS)
        );

        $sale_price_source = array_key_exists('sale_price', $data) ? $data['sale_price'] : ($existing_raw['sale_price'] ?? 0);
        $discount_type = array_key_exists('discount_type', $data)
            ? self::sanitize_discount_type($data['discount_type'])
            : self::sanitize_discount_type($existing_raw['discount_type'] ?? 'fixed');

        $regular_price = self::resolve_product_regular_price($product);
        $prices = self::normalize_prices_and_discount(
            $regular_price,
            $sale_price_source,
            $discount_type,
            $data['discount_value'] ?? ($existing_raw['discount_value'] ?? null)
        );
        if (empty($prices['valid'])) {
            return self::error($prices['code'], $prices['message'], 422);
        }

        $existing_status = (string) ($existing_raw['status'] ?? 'draft');
        $new_status = self::determine_status((int) $dates['starts_ts'], (int) $dates['ends_ts'], $existing_status);
        $is_active = 'active' === $new_status ? 1 : 0;

        if (in_array($new_status, array('draft', 'active'), true)
            && self::has_overlapping_offer($product_id, (int) $dates['starts_ts'], (int) $dates['ends_ts'], $id)
        ) {
            return self::error('conflict', 'يوجد عرض سريع آخر متداخل مع هذا المنتج في نفس الفترة.', 409);
        }

        $row = array(
            'product_id' => $product_id,
            'product_name' => self::normalize_text($product->get_name()),
            'product_sku' => (string) $product->get_sku(),
            'image_url' => self::resolve_image_url($product),
            'regular_price' => $prices['regular_price'],
            'sale_price' => $prices['sale_price'],
            'discount_type' => $prices['discount_type'],
            'discount_value' => $prices['discount_value'],
            'duration_minutes' => $duration_minutes,
            'starts_at' => self::mysql_utc_from_timestamp($dates['starts_ts']),
            'ends_at' => self::mysql_utc_from_timestamp($dates['ends_ts']),
            'is_active' => $is_active,
            'status' => $new_status,
            'priority' => array_key_exists('priority', $data) ? max(0, (int) $data['priority']) : (int) ($existing_raw['priority'] ?? 0),
            'stock_scope' => $stock_scope,
            'max_quantity_per_user' => $max_quantity,
            'updated_at' => self::now_mysql_utc(),
            'source' => array_key_exists('source', $data) ? self::sanitize_source($data['source']) : self::sanitize_source($existing_raw['source'] ?? 'admin_app'),
        );

        $ok = $wpdb->update(
            self::table(),
            $row,
            array('id' => $id),
            array('%d', '%s', '%s', '%s', '%f', '%f', '%s', '%f', '%d', '%s', '%s', '%d', '%s', '%d', '%s', '%d', '%s', '%s'),
            array('%d')
        );

        if (false === $ok) {
            error_log('[Lexi QuickOffers] DB update failed'
                . ' | id: ' . $id
                . ' | product_id: ' . $product_id
                . ' | wpdb_last_error: ' . $wpdb->last_error
                . ' | user_id: ' . get_current_user_id());
            return self::error('update_failed', 'تعذر تحديث العرض السريع.', 500);
        }

        if ($old_product_id > 0 && $old_product_id !== $product_id) {
            self::restore_product_price($old_product_id, $id);
            self::clear_cache($old_product_id);
        }

        if ('active' === $new_status) {
            self::apply_to_product(
                $product_id,
                (float) $prices['sale_price'],
                (int) $dates['starts_ts'],
                (int) $dates['ends_ts'],
                $id
            );
        } else {
            /*
             * Future offers remain stored as draft and are not scheduled on the
             * WooCommerce product yet. The lifecycle cron promotes them when
             * starts_at is reached, which avoids showing an upcoming sale price
             * in WooCommerce/product caches before the public offer is active.
             */
            self::restore_product_price($product_id, $id);
        }

        self::schedule_offer_events($id, (int) $dates['starts_ts'], (int) $dates['ends_ts']);

        self::bump_version();
        self::clear_cache($product_id);

        $updated = self::get_by_id($id);
        error_log(sprintf('[Lexi QuickOffers] Updated offer #%d for product %d (%s)', $id, $product_id, $new_status));
        do_action('lexi_quick_offers_updated', 'updated', $updated ?: $row);

        return self::success($updated ?: self::cast_row(array_merge($existing_raw, $row)));
    }

    public static function delete(int $id): array
    {
        global $wpdb;

        $existing = self::get_raw_by_id($id);
        if (!$existing) {
            return self::error('not_found', 'العرض السريع غير موجود.', 404);
        }

        self::restore_product_price((int) $existing['product_id'], $id);
        self::unschedule_offer_events($id);

        $deleted = $wpdb->delete(self::table(), array('id' => $id), array('%d'));
        if (false === $deleted) {
            return self::error('delete_failed', 'تعذر حذف العرض السريع.', 500);
        }
        if (0 === (int) $deleted) {
            return self::error('not_deleted', 'لم يتم حذف أي عرض سريع من قاعدة البيانات.', 404);
        }

        self::bump_version();
        self::clear_cache((int) $existing['product_id']);

        $version = self::get_version();
        $server_time = self::server_time_iso8601_utc();
        $event_data = array(
            'id' => $id,
            'product_id' => (int) $existing['product_id'],
            'version' => $version,
            'server_time' => $server_time,
        );
        error_log(sprintf('[Lexi QuickOffers] Deleted offer #%d for product %d', $id, (int) $existing['product_id']));
        do_action('lexi_quick_offers_updated', 'deleted', $event_data);

        return self::success(array(
            'message' => 'تم حذف العرض السريع.',
            'id' => $id,
            'deleted' => true,
            'product_id' => (int) $existing['product_id'],
            'version' => $version,
            'server_time' => $server_time,
        ));
    }

    public static function activate(int $id): array
    {
        global $wpdb;

        self::sync_lifecycle(true);

        $existing = self::get_raw_by_id($id);
        if (!$existing) {
            return self::error('not_found', 'العرض السريع غير موجود.', 404);
        }

        if ('cancelled' === (string) ($existing['status'] ?? '')) {
            return self::error('cancelled', 'لا يمكن تفعيل عرض تم إلغاؤه.', 422);
        }

        $product_id = (int) ($existing['product_id'] ?? 0);
        $product = wc_get_product($product_id);
        if (!$product instanceof WC_Product) {
            return self::error('product_not_found', 'المنتج غير موجود.', 404);
        }

        $stock_scope = self::sanitize_stock_scope($existing['stock_scope'] ?? 'all');
        $product_error = self::validate_product_for_offer($product, $stock_scope);
        if (null !== $product_error) {
            return $product_error;
        }

        $starts_ts = self::parse_datetime_to_utc_timestamp($existing['starts_at'] ?? null);
        $ends_ts = self::parse_datetime_to_utc_timestamp($existing['ends_at'] ?? null);
        if ($starts_ts <= 0 || $ends_ts <= $starts_ts) {
            return self::error('invalid_dates', 'تواريخ العرض غير صالحة.', 422);
        }

        if ($ends_ts <= self::now_timestamp_utc()) {
            return self::error('expired', 'لا يمكن تفعيل عرض منتهي الصلاحية.', 422);
        }

        if (self::has_overlapping_offer($product_id, $starts_ts, $ends_ts, $id)) {
            return self::error('conflict', 'يوجد عرض سريع آخر متداخل مع هذا المنتج في نفس الفترة.', 409);
        }

        $regular_price = self::resolve_product_regular_price($product);
        $prices = self::normalize_prices_and_discount(
            $regular_price,
            $existing['sale_price'] ?? 0,
            $existing['discount_type'] ?? 'fixed',
            $existing['discount_value'] ?? null
        );
        if (empty($prices['valid'])) {
            return self::error($prices['code'], $prices['message'], 422);
        }

        $status = self::determine_status($starts_ts, $ends_ts);
        $is_active = 'active' === $status ? 1 : 0;

        $wpdb->update(
            self::table(),
            array(
                'regular_price' => $prices['regular_price'],
                'sale_price' => $prices['sale_price'],
                'discount_type' => $prices['discount_type'],
                'discount_value' => $prices['discount_value'],
                'is_active' => $is_active,
                'status' => $status,
                'updated_at' => self::now_mysql_utc(),
            ),
            array('id' => $id),
            array('%f', '%f', '%s', '%f', '%d', '%s', '%s'),
            array('%d')
        );

        if ('active' === $status) {
            self::apply_to_product($product_id, (float) $prices['sale_price'], $starts_ts, $ends_ts, $id);
        } else {
            self::restore_product_price($product_id, $id);
        }

        self::schedule_offer_events($id, $starts_ts, $ends_ts);

        self::bump_version();
        self::clear_cache($product_id);

        $offer = self::get_by_id($id);
        error_log(sprintf('[Lexi QuickOffers] Activated offer #%d for product %d (%s)', $id, $product_id, $status));
        do_action('lexi_quick_offers_updated', 'activated', $offer ?: $existing);

        return self::success(array(
            'message' => 'تم تفعيل العرض السريع.',
            'status' => $status,
            'offer' => $offer,
            'version' => self::get_version(),
        ));
    }

    public static function cancel(int $id): array
    {
        global $wpdb;

        $existing = self::get_raw_by_id($id);
        if (!$existing) {
            return self::error('not_found', 'العرض السريع غير موجود.', 404);
        }

        self::restore_product_price((int) $existing['product_id'], $id);
        self::unschedule_offer_events($id);

        $wpdb->update(
            self::table(),
            array(
                'is_active' => 0,
                'status' => 'cancelled',
                'updated_at' => self::now_mysql_utc(),
            ),
            array('id' => $id),
            array('%d', '%s', '%s'),
            array('%d')
        );

        self::bump_version();
        self::clear_cache((int) $existing['product_id']);

        $offer = self::get_by_id($id);
        error_log(sprintf('[Lexi QuickOffers] Cancelled offer #%d for product %d', $id, (int) $existing['product_id']));
        do_action('lexi_quick_offers_updated', 'cancelled', $offer ?: $existing);

        return self::success(array(
            'message' => 'تم إلغاء العرض السريع.',
            'offer' => $offer,
            'version' => self::get_version(),
        ));
    }

    public static function get_active(): array
    {
        self::sync_lifecycle(true);

        $cached = get_transient(self::TRANSIENT_ACTIVE);
        if (is_array($cached)) {
            return self::localize_offers(self::filter_public_offers($cached));
        }

        $now = self::now_mysql_utc();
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

        $offers = array();
        if (is_array($rows)) {
            foreach ($rows as $row) {
                if (!self::row_has_valid_public_product($row)) {
                    continue;
                }
                if (!self::row_has_valid_prices($row)) {
                    continue;
                }
                $offers[] = self::cast_row($row);
            }
        }

        $ttl = self::calculate_quick_offers_cache_ttl($offers);
        set_transient(self::TRANSIENT_ACTIVE, $offers, $ttl);

        return self::localize_offers($offers);
    }

    /** Stored names are Arabic; translate after the shared cache. */
    private static function localize_offers(array $offers): array
    {
        if (Lexi_Localization::DEFAULT_LANGUAGE === Lexi_Localization::current()) {
            return $offers;
        }

        foreach ($offers as $index => $offer) {
            $product = wc_get_product((int) ($offer['product_id'] ?? 0));
            if ($product instanceof WC_Product) {
                $offers[$index]['product_name'] = self::normalize_text(Lexi_Localization::product_name($product));
            }
        }

        return $offers;
    }

    public static function get_all_admin(): array
    {
        self::sync_lifecycle(true);

        global $wpdb;

        $rows = $wpdb->get_results(
            $wpdb->prepare(
                "SELECT * FROM %i ORDER BY updated_at DESC, priority DESC, id DESC",
                self::table()
            ),
            ARRAY_A
        );

        return is_array($rows) ? array_values(array_map(array(__CLASS__, 'cast_row'), $rows)) : array();
    }

    public static function get_by_id(int $id): ?array
    {
        $row = self::get_raw_by_id($id);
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
        self::sync_lifecycle(true);

        $version = self::calculate_version();
        set_transient(self::TRANSIENT_VERSION, $version, 3600);
        update_option(self::OPTION_VERSION, $version, false);
        update_option(self::OPTION_VERSION_TS, (string) self::now_timestamp_utc(), false);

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
        return self::active_count_for_version();
    }

    public static function expire_offers(int $limit = 50): void
    {
        self::sync_lifecycle(true, max(1, min(100, $limit)));
    }

    public static function sync_active_and_expired(): void
    {
        self::sync_lifecycle(true);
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
                'timestamp' => (string) self::now_timestamp_utc(),
                'silent' => '1',
                'display' => '0',
                'data_only' => '1',
            ),
        );

        $response = wp_remote_post(
            'https://fcm.googleapis.com/fcm/send',
            array(
                'headers' => array(
                    'Authorization' => 'key=' . $server_key,
                    'Content-Type' => 'application/json',
                ),
                'body' => wp_json_encode($body, JSON_UNESCAPED_UNICODE),
                'timeout' => 10,
                'blocking' => false,
            )
        );

        if (is_wp_error($response)) {
            error_log('[Lexi QuickOffers] FCM send failed: ' . $response->get_error_message());
        }
    }

    private static function apply_to_product(int $product_id, float $sale_price, int $starts_ts, int $ends_ts, int $offer_id): void
    {
        $product = wc_get_product($product_id);
        if (!$product instanceof WC_Product) {
            return;
        }

        $current_offer_id = (int) $product->get_meta(self::META_OFFER_ID, true);
        if ($current_offer_id > 0 && $current_offer_id !== $offer_id) {
            error_log(sprintf(
                '[Lexi QuickOffers] Refused to apply offer #%d to product %d because offer #%d is already attached',
                $offer_id,
                $product_id,
                $current_offer_id
            ));
            return;
        }

        if ($current_offer_id !== $offer_id && 'yes' !== (string) $product->get_meta(self::META_PREVIOUS_SNAPSHOT, true)) {
            $product->update_meta_data(self::META_PREVIOUS_SNAPSHOT, 'yes');
            $product->update_meta_data(self::META_PREVIOUS_SALE, (string) $product->get_sale_price('edit'));
            $product->update_meta_data(self::META_PREVIOUS_DATE_FROM, (string) self::product_sale_date_timestamp($product, 'from'));
            $product->update_meta_data(self::META_PREVIOUS_DATE_TO, (string) self::product_sale_date_timestamp($product, 'to'));
        }

        $sale_price = self::round_money($sale_price);
        $product->set_sale_price((string) $sale_price);
        $product->set_date_on_sale_from($starts_ts > 0 ? $starts_ts : null);
        $product->set_date_on_sale_to($ends_ts > 0 ? $ends_ts : null);
        $product->update_meta_data(self::META_FLASH_ACTIVE, 'yes');
        $product->update_meta_data(self::META_FLASH_FROM_TS, (string) $starts_ts);
        $product->update_meta_data(self::META_FLASH_TO_TS, (string) $ends_ts);
        $product->update_meta_data(self::META_FLASH_PRICE, (string) $sale_price);
        $product->update_meta_data(self::META_OFFER_ID, (string) $offer_id);
        $product->update_meta_data(
            self::META_DURATION_MINUTES,
            (string) max(0, (int) ceil(($ends_ts - $starts_ts) / MINUTE_IN_SECONDS))
        );
        $product->update_meta_data(self::META_OFFER_STATUS, 'active');
        $product->save();

        self::clear_product_caches($product_id);
    }

    private static function restore_product_price(int $product_id, int $offer_id): void
    {
        $product = wc_get_product($product_id);
        if (!$product instanceof WC_Product) {
            return;
        }

        $current_offer_id = (int) $product->get_meta(self::META_OFFER_ID, true);
        if ($current_offer_id > 0 && $current_offer_id !== $offer_id) {
            return;
        }

        if ($current_offer_id <= 0 && 'yes' !== (string) $product->get_meta(self::META_FLASH_ACTIVE, true)) {
            return;
        }

        $previous_sale = (string) $product->get_meta(self::META_PREVIOUS_SALE, true);
        $previous_from = (int) $product->get_meta(self::META_PREVIOUS_DATE_FROM, true);
        $previous_to = (int) $product->get_meta(self::META_PREVIOUS_DATE_TO, true);

        if ('' !== trim($previous_sale) && self::parse_price_value($previous_sale) > 0) {
            $product->set_sale_price((string) self::round_money(self::parse_price_value($previous_sale)));
        } else {
            $product->set_sale_price('');
        }

        $product->set_date_on_sale_from($previous_from > 0 ? $previous_from : null);
        $product->set_date_on_sale_to($previous_to > 0 ? $previous_to : null);

        $product->delete_meta_data(self::META_PREVIOUS_SNAPSHOT);
        $product->delete_meta_data(self::META_PREVIOUS_SALE);
        $product->delete_meta_data(self::META_PREVIOUS_DATE_FROM);
        $product->delete_meta_data(self::META_PREVIOUS_DATE_TO);
        $product->delete_meta_data(self::META_OFFER_ID);
        $product->delete_meta_data(self::META_FLASH_ACTIVE);
        $product->delete_meta_data(self::META_FLASH_FROM_TS);
        $product->delete_meta_data(self::META_FLASH_TO_TS);
        $product->delete_meta_data(self::META_FLASH_PRICE);
        $product->delete_meta_data(self::META_DURATION_MINUTES);
        $product->delete_meta_data(self::META_OFFER_STATUS);
        $product->save();

        self::clear_product_caches($product_id);
    }

    private static function determine_status(int $starts_ts, int $ends_ts, string $current_status = ''): string
    {
        if ('cancelled' === $current_status) {
            return 'cancelled';
        }

        $now_ts = self::now_timestamp_utc();

        if ($ends_ts > 0 && $ends_ts <= $now_ts) {
            return 'expired';
        }
        if ($starts_ts > $now_ts) {
            return 'draft';
        }
        return 'active';
    }

    private static function sync_lifecycle(bool $bump_version, int $limit = 100): array
    {
        if (self::$syncing_lifecycle) {
            return array('expired' => 0, 'activated' => 0);
        }

        self::$syncing_lifecycle = true;

        try {
            global $wpdb;

            $table = self::table();
            $now_mysql = self::now_mysql_utc();
            $now_ts = self::now_timestamp_utc();

            $expired = $wpdb->get_results(
                $wpdb->prepare(
                    "SELECT * FROM %i
                     WHERE status = 'active'
                       AND is_active = 1
                       AND ends_at <= %s
                     ORDER BY ends_at ASC
                     LIMIT %d",
                    $table,
                    $now_mysql,
                    $limit
                ),
                ARRAY_A
            );

            $expired_count = 0;
            if (is_array($expired)) {
                foreach ($expired as $offer) {
                    $offer_id = (int) ($offer['id'] ?? 0);
                    $product_id = (int) ($offer['product_id'] ?? 0);
                    if ($offer_id <= 0) {
                        continue;
                    }

                    self::restore_product_price($product_id, $offer_id);
                    $wpdb->update(
                        $table,
                        array(
                            'is_active' => 0,
                            'status' => 'expired',
                            'updated_at' => $now_mysql,
                        ),
                        array('id' => $offer_id),
                        array('%d', '%s', '%s'),
                        array('%d')
                    );
                    $expired_count++;
                    error_log(sprintf('[Lexi QuickOffers] Expired offer #%d for product %d', $offer_id, $product_id));
                }
            }

            $due = $wpdb->get_results(
                $wpdb->prepare(
                    "SELECT * FROM %i
                     WHERE status = 'draft'
                       AND is_active = 0
                       AND starts_at <= %s
                       AND ends_at > %s
                     ORDER BY priority DESC, ends_at ASC
                     LIMIT %d",
                    $table,
                    $now_mysql,
                    $now_mysql,
                    $limit
                ),
                ARRAY_A
            );

            $activated_count = 0;
            if (is_array($due)) {
                foreach ($due as $offer) {
                    $offer_id = (int) ($offer['id'] ?? 0);
                    $product_id = (int) ($offer['product_id'] ?? 0);
                    $product = wc_get_product($product_id);
                    if (!$product instanceof WC_Product) {
                        continue;
                    }

                    $starts_ts = self::parse_datetime_to_utc_timestamp($offer['starts_at'] ?? null);
                    $ends_ts = self::parse_datetime_to_utc_timestamp($offer['ends_at'] ?? null);
                    if ($starts_ts <= 0 || $ends_ts <= $now_ts) {
                        continue;
                    }

                    if (self::has_overlapping_offer($product_id, $starts_ts, $ends_ts, $offer_id, true)) {
                        error_log(sprintf('[Lexi QuickOffers] Skipped scheduled activation for offer #%d because of an overlap', $offer_id));
                        continue;
                    }

                    $stock_scope = self::sanitize_stock_scope($offer['stock_scope'] ?? 'all');
                    if (null !== self::validate_product_for_offer($product, $stock_scope)) {
                        continue;
                    }

                    $prices = self::normalize_prices_and_discount(
                        self::resolve_product_regular_price($product),
                        $offer['sale_price'] ?? 0,
                        $offer['discount_type'] ?? 'fixed',
                        $offer['discount_value'] ?? null
                    );
                    if (empty($prices['valid'])) {
                        continue;
                    }

                    $wpdb->update(
                        $table,
                        array(
                            'regular_price' => $prices['regular_price'],
                            'sale_price' => $prices['sale_price'],
                            'discount_type' => $prices['discount_type'],
                            'discount_value' => $prices['discount_value'],
                            'is_active' => 1,
                            'status' => 'active',
                            'updated_at' => $now_mysql,
                        ),
                        array('id' => $offer_id),
                        array('%f', '%f', '%s', '%f', '%d', '%s', '%s'),
                        array('%d')
                    );

                    self::apply_to_product($product_id, (float) $prices['sale_price'], $starts_ts, $ends_ts, $offer_id);
                    $activated_count++;
                    error_log(sprintf('[Lexi QuickOffers] Auto-activated offer #%d for product %d', $offer_id, $product_id));
                }
            }

            if (($expired_count > 0 || $activated_count > 0) && $bump_version) {
                self::bump_version();
                self::clear_cache();
            }

            if ($expired_count > 0) {
                do_action('lexi_quick_offers_updated', 'expired', array('count' => $expired_count));
            }

            if ($activated_count > 0) {
                do_action('lexi_quick_offers_updated', 'activated_scheduled', array('count' => $activated_count));
            }

            return array('expired' => $expired_count, 'activated' => $activated_count);
        } finally {
            self::$syncing_lifecycle = false;
        }
    }

    private static function get_raw_by_id(int $id): ?array
    {
        global $wpdb;

        $row = $wpdb->get_row(
            $wpdb->prepare("SELECT * FROM %i WHERE id = %d", self::table(), $id),
            ARRAY_A
        );

        return is_array($row) ? $row : null;
    }

    private static function has_overlapping_offer(int $product_id, int $starts_ts, int $ends_ts, int $exclude_id = 0, bool $active_only = false): bool
    {
        global $wpdb;

        if ($product_id <= 0 || $starts_ts <= 0 || $ends_ts <= $starts_ts) {
            return false;
        }

        $statuses = $active_only ? array('active') : array('draft', 'active');
        $placeholders = implode(',', array_fill(0, count($statuses), '%s'));
        $query_args = array_merge(
            array(self::table(), $product_id, $exclude_id),
            $statuses,
            array(
                self::mysql_utc_from_timestamp($ends_ts),
                self::mysql_utc_from_timestamp($starts_ts),
            )
        );

        $sql = "SELECT id FROM %i
                WHERE product_id = %d
                  AND id <> %d
                  AND status IN ({$placeholders})
                  AND starts_at < %s
                  AND ends_at > %s
                LIMIT 1";

        return (int) $wpdb->get_var($wpdb->prepare($sql, $query_args)) > 0;
    }

    private static function normalize_create_offer_dates(array $data): array
    {
        $starts_at_val = $data['starts_at'] ?? null;
        $ends_at_val = $data['ends_at'] ?? null;

        if (!empty($starts_at_val) && !empty($ends_at_val)) {
            $starts_ts = self::parse_datetime_to_utc_timestamp($starts_at_val);
            $ends_ts = self::parse_datetime_to_utc_timestamp($ends_at_val);

            if ($starts_ts <= 0 || $ends_ts <= 0) {
                return self::error('invalid_dates', 'تاريخ بداية العرض ونهايته غير صالحين.', 422);
            }

            if ($ends_ts <= $starts_ts) {
                return self::error('invalid_dates', 'تاريخ انتهاء العرض يجب أن يكون بعد تاريخ البداية.', 422);
            }

            $duration_minutes = (int) ceil(($ends_ts - $starts_ts) / MINUTE_IN_SECONDS);
        } else {
            $duration_minutes = absint((int) ($data['duration_minutes'] ?? 0));

            if ($duration_minutes <= 0 && isset($data['duration_hours'])) {
                $duration_minutes = absint((int) $data['duration_hours']) * 60;
            }

            // Backward compatibility for older clients. New clients must send a
            // duration and let the server own both timestamps.
            if ($duration_minutes <= 0) {
                $legacy = self::normalize_offer_dates($data['starts_at'] ?? null, $data['ends_at'] ?? null);
                if (isset($legacy['_type'])) {
                    return self::error('invalid_duration', 'مدة العرض غير صالحة.', 422);
                }

                $duration_minutes = (int) ceil(
                    ((int) $legacy['ends_ts'] - (int) $legacy['starts_ts']) / MINUTE_IN_SECONDS
                );
                $starts_ts = (int) $legacy['starts_ts'];
                $ends_ts = (int) $legacy['ends_ts'];
            } else {
                $starts_ts = self::now_timestamp_utc();
                $ends_ts = $starts_ts + ($duration_minutes * MINUTE_IN_SECONDS);
            }
        }

        if ($duration_minutes < self::MIN_DURATION_MINUTES
            || $duration_minutes > self::MAX_DURATION_MINUTES
        ) {
            return self::error(
                'invalid_duration',
                sprintf(
                    'مدة العرض يجب أن تكون بين %d دقائق و%d يوماً.',
                    self::MIN_DURATION_MINUTES,
                    (int) (self::MAX_DURATION_MINUTES / 1440)
                ),
                422
            );
        }

        if ($ends_ts <= $starts_ts + self::SAVE_GRACE_SECONDS) {
            return self::error('invalid_duration', 'مدة العرض غير صالحة.', 422);
        }

        return array(
            'starts_ts' => $starts_ts,
            'ends_ts' => $ends_ts,
            'duration_minutes' => $duration_minutes,
        );
    }

    private static function normalize_offer_dates($starts_at, $ends_at): array
    {
        $starts_ts = self::parse_datetime_to_utc_timestamp($starts_at);
        $ends_ts = self::parse_datetime_to_utc_timestamp($ends_at);

        if ($starts_ts <= 0 || $ends_ts <= 0) {
            return self::error('invalid_dates', 'تاريخ بداية العرض ونهايته مطلوبان.', 422);
        }

        if ($ends_ts <= $starts_ts) {
            return self::error('invalid_dates', 'تاريخ انتهاء العرض يجب أن يكون بعد تاريخ البداية.', 422);
        }

        return array(
            'starts_ts' => $starts_ts,
            'ends_ts' => $ends_ts,
        );
    }

    private static function validate_product_for_offer(WC_Product $product, string $stock_scope): ?array
    {
        if ('publish' !== (string) $product->get_status()) {
            return self::error('product_not_available', 'المنتج غير منشور ولا يمكن إنشاء عرض عليه.', 422);
        }

        if (!$product->is_type('simple')) {
            return self::error(
                'unsupported_product_type',
                'العروض السريعة متاحة حالياً للمنتجات البسيطة فقط. افتح المنتج لاختيار الخيارات بدلاً من إنشاء عرض سريع على المنتج الأب.',
                422
            );
        }

        if (method_exists($product, 'is_purchasable') && !$product->is_purchasable()) {
            return self::error('product_not_sellable', 'المنتج غير قابل للبيع حالياً.', 422);
        }

        if ('in_stock_only' === $stock_scope && method_exists($product, 'is_in_stock') && !$product->is_in_stock()) {
            return self::error('product_out_of_stock', 'لا يمكن تفعيل العرض لأن المنتج غير متوفر في المخزون.', 422);
        }

        return null;
    }

    private static function row_has_valid_public_product(array $row): bool
    {
        $product_id = (int) ($row['product_id'] ?? 0);
        $product = wc_get_product($product_id);
        if (!$product instanceof WC_Product) {
            error_log(sprintf('[Lexi QuickOffers] Ignored active offer #%d because product %d does not exist', (int) ($row['id'] ?? 0), $product_id));
            return false;
        }

        $stock_scope = self::sanitize_stock_scope($row['stock_scope'] ?? 'all');
        if ('in_stock_only' === $stock_scope && method_exists($product, 'is_in_stock') && !$product->is_in_stock()) {
            return false;
        }

        return null === self::validate_product_for_offer($product, $stock_scope);
    }

    private static function row_has_valid_prices(array $row): bool
    {
        $prices = self::normalize_prices_and_discount(
            $row['regular_price'] ?? 0,
            $row['sale_price'] ?? 0,
            $row['discount_type'] ?? 'fixed',
            $row['discount_value'] ?? null
        );

        if (empty($prices['valid'])) {
            error_log(sprintf('[Lexi QuickOffers] Ignored active offer #%d because prices are invalid', (int) ($row['id'] ?? 0)));
            return false;
        }

        return true;
    }

    private static function filter_public_offers(array $offers): array
    {
        $filtered = array();
        $now_ts = self::now_timestamp_utc();

        foreach ($offers as $offer) {
            if (!is_array($offer)) {
                continue;
            }

            $starts_ts = self::parse_datetime_to_utc_timestamp($offer['starts_at'] ?? null);
            $ends_ts = self::parse_datetime_to_utc_timestamp($offer['ends_at'] ?? null);
            if ($starts_ts > $now_ts || $ends_ts <= $now_ts) {
                continue;
            }

            if ('active' !== (string) ($offer['status'] ?? 'active') || empty($offer['is_active'])) {
                continue;
            }

            if (!self::row_has_valid_public_product($offer) || !self::row_has_valid_prices($offer)) {
                continue;
            }

            $filtered[] = self::cast_row($offer);
        }

        usort($filtered, function (array $a, array $b): int {
            if ((int) $a['priority'] === (int) $b['priority']) {
                return strcmp((string) $a['ends_at'], (string) $b['ends_at']);
            }
            return (int) $b['priority'] <=> (int) $a['priority'];
        });

        return $filtered;
    }

    private static function resolve_image_url(WC_Product $product): string
    {
        $thumb_id = (int) $product->get_image_id();
        if ($thumb_id > 0) {
            $url = wp_get_attachment_image_url($thumb_id, 'woocommerce_thumbnail');
            if ($url) {
                return self::normalize_image_url((string) $url);
            }
        }
        return '';
    }

    private static function cast_row(array $row): array
    {
        $starts_ts = self::parse_datetime_to_utc_timestamp($row['starts_at'] ?? null);
        $ends_ts = self::parse_datetime_to_utc_timestamp($row['ends_at'] ?? null);
        $created_ts = self::parse_datetime_to_utc_timestamp($row['created_at'] ?? null);
        $updated_ts = self::parse_datetime_to_utc_timestamp($row['updated_at'] ?? null);
        $raw_status = (string) ($row['status'] ?? 'draft');
        $status = self::determine_status($starts_ts, $ends_ts, $raw_status);

        $prices = self::normalize_prices_and_discount(
            $row['regular_price'] ?? 0,
            $row['sale_price'] ?? 0,
            $row['discount_type'] ?? 'fixed',
            $row['discount_value'] ?? null
        );

        if (empty($prices['valid'])) {
            $regular_price = self::round_money(self::parse_price_value($row['regular_price'] ?? 0));
            $sale_price = self::round_money(self::parse_price_value($row['sale_price'] ?? 0));
            $discount_amount = max(0.0, self::round_money($regular_price - $sale_price));
            $discount_percent = $regular_price > 0 ? round(($discount_amount / $regular_price) * 100, 2) : 0.0;
            $discount_type = self::sanitize_discount_type($row['discount_type'] ?? 'fixed');
            $discount_value = 'percentage' === $discount_type ? $discount_percent : $discount_amount;
        } else {
            $regular_price = (float) $prices['regular_price'];
            $sale_price = (float) $prices['sale_price'];
            $discount_type = (string) $prices['discount_type'];
            $discount_value = (float) $prices['discount_value'];
            $discount_amount = (float) $prices['discount_amount'];
            $discount_percent = (float) $prices['discount_percent'];
        }

        $now_ts = self::now_timestamp_utc();
        $is_currently_active = 'active' === $status
            && ((int) ($row['is_active'] ?? 0)) === 1
            && $starts_ts <= $now_ts
            && $ends_ts > $now_ts;

        $max_quantity = isset($row['max_quantity_per_user']) && (int) $row['max_quantity_per_user'] > 0
            ? (int) $row['max_quantity_per_user']
            : null;
        $duration_minutes = (int) ($row['duration_minutes'] ?? 0);
        if ($duration_minutes <= 0 && $ends_ts > $starts_ts) {
            $duration_minutes = (int) ceil(($ends_ts - $starts_ts) / MINUTE_IN_SECONDS);
        }

        return array(
            'id' => (int) ($row['id'] ?? 0),
            'product_id' => (int) ($row['product_id'] ?? 0),
            'product_name' => self::normalize_text($row['product_name'] ?? ''),
            'product_sku' => (string) ($row['product_sku'] ?? ''),
            'image_url' => self::normalize_image_url((string) ($row['image_url'] ?? '')),
            'regular_price' => $regular_price,
            'sale_price' => $sale_price,
            'discount_type' => $discount_type,
            'discount_value' => $discount_value,
            'duration_minutes' => $duration_minutes,
            'starts_at_ts' => $starts_ts,
            'ends_at_ts' => $ends_ts,
            'starts_at' => $starts_ts > 0 ? gmdate('Y-m-d\TH:i:s+00:00', $starts_ts) : '',
            'ends_at' => $ends_ts > 0 ? gmdate('Y-m-d\TH:i:s+00:00', $ends_ts) : '',
            'is_active' => $is_currently_active,
            'status' => $status,
            'priority' => (int) ($row['priority'] ?? 0),
            'stock_scope' => self::sanitize_stock_scope($row['stock_scope'] ?? 'all'),
            'max_quantity_per_user' => $max_quantity,
            'created_by' => (int) ($row['created_by'] ?? 0),
            'created_at' => $created_ts > 0 ? gmdate('Y-m-d\TH:i:s+00:00', $created_ts) : '',
            'updated_at' => $updated_ts > 0 ? gmdate('Y-m-d\TH:i:s+00:00', $updated_ts) : '',
            'source' => self::sanitize_source($row['source'] ?? 'admin_app'),
            'discount_percent' => $discount_percent,
            'discount_amount' => $discount_amount,
            'seconds_remaining' => $is_currently_active ? max(0, $ends_ts - $now_ts) : 0,
            'is_currently_active' => $is_currently_active,
        );
    }

    private static function bump_version(): void
    {
        $version = self::calculate_version();
        set_transient(self::TRANSIENT_VERSION, $version, 3600);
        update_option(self::OPTION_VERSION, $version, false);
        update_option(self::OPTION_VERSION_TS, (string) self::now_timestamp_utc(), false);
    }

    private static function calculate_version(): string
    {
        global $wpdb;

        $table = self::table();
        $stats = $wpdb->get_row(
            $wpdb->prepare(
                "SELECT COUNT(*) AS total_count,
                        MAX(updated_at) AS max_updated_at,
                        MAX(id) AS max_id
                 FROM %i",
                $table
            ),
            ARRAY_A
        );

        $active_count = self::active_count_for_version();
        $raw = implode('|', array(
            (string) ($stats['max_updated_at'] ?? '0'),
            (string) ($stats['total_count'] ?? '0'),
            (string) $active_count,
            (string) ($stats['max_id'] ?? '0'),
        ));

        return md5($raw);
    }

    private static function active_count_for_version(): int
    {
        global $wpdb;

        $now = self::now_mysql_utc();
        return (int) $wpdb->get_var($wpdb->prepare(
            "SELECT COUNT(*) FROM %i
             WHERE status = 'active'
               AND is_active = 1
               AND starts_at <= %s
               AND ends_at > %s",
            self::table(),
            $now,
            $now
        ));
    }

    public static function clear_cache(?int $product_id = null): void
    {
        delete_transient(self::TRANSIENT_ACTIVE);
        delete_transient(self::TRANSIENT_VERSION);
        if (class_exists('Lexi_Merch')) {
            Lexi_Merch::invalidate_products_list_cache();
            if (method_exists('Lexi_Merch', 'invalidate_home_cache')) {
                Lexi_Merch::invalidate_home_cache();
            }
            if (method_exists('Lexi_Merch', 'bump_home_version')) {
                Lexi_Merch::bump_home_version();
            }
        }
        if ($product_id && $product_id > 0) {
            self::clear_product_caches($product_id);
        }
    }

    private static function schedule_offer_events(int $offer_id, int $starts_ts, int $ends_ts): void
    {
        self::unschedule_offer_events($offer_id);

        $now = self::now_timestamp_utc();

        if ($starts_ts > $now) {
            wp_schedule_single_event($starts_ts, 'lexi_quick_offer_activate', array($offer_id));
        }

        if ($ends_ts > $now) {
            wp_schedule_single_event($ends_ts, 'lexi_quick_offer_expire_one', array($offer_id));
        }
    }

    private static function unschedule_offer_events(int $offer_id): void
    {
        wp_clear_scheduled_hook('lexi_quick_offer_activate', array($offer_id));
        wp_clear_scheduled_hook('lexi_quick_offer_expire_one', array($offer_id));
    }

    public static function handle_cron_activate(int $offer_id): void
    {
        global $wpdb;
        $offer = self::get_raw_by_id($offer_id);
        if (!$offer) {
            return;
        }

        $status = (string) ($offer['status'] ?? 'draft');
        if ('cancelled' === $status || 'expired' === $status) {
            return;
        }

        $starts_ts = self::parse_datetime_to_utc_timestamp($offer['starts_at']);
        $ends_ts = self::parse_datetime_to_utc_timestamp($offer['ends_at']);
        $now_ts = self::now_timestamp_utc();

        if ($ends_ts <= $now_ts) {
            $wpdb->update(
                self::table(),
                array(
                    'is_active' => 0,
                    'status' => 'expired',
                    'updated_at' => self::now_mysql_utc(),
                ),
                array('id' => $offer_id),
                array('%d', '%s', '%s'),
                array('%d')
            );
            self::restore_product_price((int) $offer['product_id'], $offer_id);
            self::bump_version();
            self::clear_cache((int) $offer['product_id']);
            return;
        }

        $product_id = (int) $offer['product_id'];
        $product = wc_get_product($product_id);
        if (!$product instanceof WC_Product) {
            return;
        }

        $prices = self::normalize_prices_and_discount(
            self::resolve_product_regular_price($product),
            $offer['sale_price'] ?? 0,
            $offer['discount_type'] ?? 'fixed',
            $offer['discount_value'] ?? null
        );

        if (empty($prices['valid'])) {
            return;
        }

        if (self::has_overlapping_offer($product_id, $starts_ts, $ends_ts, $offer_id, true)) {
            error_log(sprintf('[Lexi QuickOffers] Cron activation skipped for offer #%d: overlap detected', $offer_id));
            return;
        }

        $wpdb->update(
            self::table(),
            array(
                'is_active' => 1,
                'status' => 'active',
                'updated_at' => self::now_mysql_utc(),
            ),
            array('id' => $offer_id),
            array('%d', '%s', '%s'),
            array('%d')
        );

        self::apply_to_product($product_id, (float) $prices['sale_price'], $starts_ts, $ends_ts, $offer_id);
        self::bump_version();
        self::clear_cache($product_id);

        error_log(sprintf('[Lexi QuickOffers] Cron activated offer #%d', $offer_id));
        do_action('lexi_quick_offers_updated', 'activated_scheduled', array('id' => $offer_id));
    }

    public static function handle_cron_expire(int $offer_id): void
    {
        global $wpdb;
        $offer = self::get_raw_by_id($offer_id);
        if (!$offer) {
            return;
        }

        $status = (string) ($offer['status'] ?? 'draft');
        if ('expired' === $status || 'cancelled' === $status) {
            return;
        }

        $product_id = (int) $offer['product_id'];
        self::restore_product_price($product_id, $offer_id);

        $wpdb->update(
            self::table(),
            array(
                'is_active' => 0,
                'status' => 'expired',
                'updated_at' => self::now_mysql_utc(),
            ),
            array('id' => $offer_id),
            array('%d', '%s', '%s'),
            array('%d')
        );

        self::bump_version();
        self::clear_cache($product_id);

        error_log(sprintf('[Lexi QuickOffers] Cron expired offer #%d', $offer_id));
        do_action('lexi_quick_offers_updated', 'expired', array('id' => $offer_id));
    }

    public static function calculate_next_refresh_time(): int
    {
        global $wpdb;
        $now_ts = self::now_timestamp_utc();
        $now_mysql = self::now_mysql_utc();

        // 1. Min ends_at of active offers
        $min_ends = $wpdb->get_var(
            $wpdb->prepare(
                "SELECT MIN(ends_at) FROM %i
                 WHERE status = 'active'
                   AND is_active = 1
                   AND ends_at > %s",
                self::table(),
                $now_mysql
            )
        );

        // 2. Min starts_at of scheduled/draft offers
        $min_starts = $wpdb->get_var(
            $wpdb->prepare(
                "SELECT MIN(starts_at) FROM %i
                 WHERE status IN ('draft', 'scheduled')
                   AND is_active = 0
                   AND starts_at > %s",
                self::table(),
                $now_mysql
            )
        );

        $next_ts = 0;
        $ends_ts = $min_ends ? self::parse_datetime_to_utc_timestamp($min_ends) : 0;
        $starts_ts = $min_starts ? self::parse_datetime_to_utc_timestamp($min_starts) : 0;

        if ($ends_ts > $now_ts && $starts_ts > $now_ts) {
            $next_ts = min($ends_ts, $starts_ts);
        } elseif ($ends_ts > $now_ts) {
            $next_ts = $ends_ts;
        } elseif ($starts_ts > $now_ts) {
            $next_ts = $starts_ts;
        }

        return $next_ts;
    }

    public static function calculate_quick_offers_cache_ttl($offers = null): int
    {
        $next_ts = self::calculate_next_refresh_time();
        $now_ts = self::now_timestamp_utc();

        if ($next_ts > $now_ts) {
            $ttl = $next_ts - $now_ts;
            return max(5, min(300, $ttl));
        }

        return 60;
    }

    private static function clear_product_caches(int $product_id): void
    {
        if (function_exists('wc_delete_product_transients')) {
            wc_delete_product_transients($product_id);
        }

        if (function_exists('clean_post_cache')) {
            clean_post_cache($product_id);
        }

        if (class_exists('Lexi_Merch') && is_callable(array('Lexi_Merch', 'invalidate_products_list_cache'))) {
            Lexi_Merch::invalidate_products_list_cache();
        }
    }

    private static function product_sale_date_timestamp(WC_Product $product, string $field): int
    {
        $date = 'from' === $field
            ? $product->get_date_on_sale_from('edit')
            : $product->get_date_on_sale_to('edit');

        return self::parse_datetime_to_utc_timestamp($date);
    }

    private static function resolve_product_regular_price(WC_Product $product): float
    {
        $regular_price = self::parse_price_value($product->get_regular_price('edit'));

        if ($regular_price <= 0 && $product instanceof WC_Product_Variable) {
            $variation_prices = $product->get_variation_prices(true);
            $regular_values = array();
            if (isset($variation_prices['regular_price']) && is_array($variation_prices['regular_price'])) {
                foreach ($variation_prices['regular_price'] as $value) {
                    $parsed = self::parse_price_value($value);
                    if ($parsed > 0) {
                        $regular_values[] = $parsed;
                    }
                }
            }
            if (!empty($regular_values)) {
                $regular_price = min($regular_values);
            }
        }

        if ($regular_price <= 0 && class_exists('Lexi_Merch') && is_callable(array('Lexi_Merch', 'resolve_product_prices'))) {
            $prices = Lexi_Merch::resolve_product_prices($product);
            $regular_price = self::parse_price_value($prices['regular_price'] ?? 0);
        }

        if ($regular_price <= 0) {
            $regular_price = self::parse_price_value($product->get_meta('_regular_price', true));
        }

        if ($regular_price <= 0) {
            $regular_price = self::parse_price_value($product->get_price('edit'));
        }

        return self::round_money($regular_price);
    }

    private static function parse_price_value($value): float
    {
        if (is_int($value) || is_float($value)) {
            return (float) $value;
        }

        $value = trim((string) $value);
        if ('' === $value) {
            return 0.0;
        }

        if (is_numeric($value)) {
            return (float) $value;
        }

        $value = str_replace(array("\xC2\xA0", ' '), '', $value);
        $value = preg_replace('/[^\d,\.\-]/u', '', $value);
        if (!is_string($value) || '' === $value || '-' === $value) {
            return 0.0;
        }

        if (false !== strpos($value, ',') && false === strpos($value, '.')) {
            $value = str_replace(',', '.', $value);
        } else {
            $value = str_replace(',', '', $value);
        }

        return is_numeric($value) ? (float) $value : 0.0;
    }

    private static function round_money($value): float
    {
        return round((float) $value, 2);
    }

    private static function sanitize_discount_type($value): string
    {
        $value = strtolower(trim((string) $value));
        return in_array($value, array('percentage', 'fixed'), true) ? $value : 'fixed';
    }

    private static function sanitize_stock_scope($value): string
    {
        $value = strtolower(trim((string) $value));
        return in_array($value, array('all', 'in_stock_only'), true) ? $value : 'all';
    }

    private static function sanitize_source($value): string
    {
        $value = strtolower(trim((string) $value));
        return in_array($value, array('wordpress', 'admin_app'), true) ? $value : 'admin_app';
    }

    private static function normalize_max_quantity($value, bool $was_provided)
    {
        if (!$was_provided || null === $value || '' === trim((string) $value)) {
            return null;
        }

        $max = absint((int) $value);
        if ($max <= 0) {
            return self::error('invalid_quantity', 'الحد الأقصى للكمية لكل مستخدم يجب أن يكون أكبر من الصفر أو فارغاً.', 422);
        }

        return $max;
    }

    private static function normalization_error(string $code, string $message): array
    {
        return array(
            'valid' => false,
            'code' => $code,
            'message' => $message,
        );
    }

    private static function normalize_text($value): string
    {
        if (class_exists('Lexi_Merch') && is_callable(array('Lexi_Merch', 'normalize_text'))) {
            return Lexi_Merch::normalize_text($value);
        }

        return wp_strip_all_tags((string) $value);
    }

    private static function normalize_image_url(string $url): string
    {
        $url = trim($url);
        if ('' === $url) {
            return '';
        }

        if (class_exists('Lexi_Merch') && is_callable(array('Lexi_Merch', 'normalize_image_url'))) {
            return Lexi_Merch::normalize_image_url($url);
        }

        return esc_url_raw($url);
    }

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
