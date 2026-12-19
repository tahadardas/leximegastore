<?php
/**
 * Merchandising data layer and storefront helpers.
 *
 * @package Lexi_API
 */

defined('ABSPATH') || exit;

class Lexi_Merch
{
    private const CATEGORY_SORT_META = 'lexi_sort_order';

    private const TABLE_CATEGORY_PRODUCT_ORDER = 'lexi_category_product_order';
    private const TABLE_HOME_SECTIONS = 'lexi_home_sections';
    private const TABLE_HOME_SECTION_ITEMS = 'lexi_home_section_items';
    private const TABLE_SEARCH_HISTORY = 'lexi_search_history';
    private const OPTION_HOME_AD_BANNERS = 'lexi_home_ad_banners';
    private const OPTION_CATEGORIES_STRIP_SETTINGS = 'lexi_categories_strip_settings';
    private const TRANSIENT_CATEGORIES_STRIP = 'lexi_categories_strip_payload_v1';
    private const META_CATEGORY_STRIP_VISIBLE = 'lexi_visible_in_home_strip';
    private const META_CATEGORY_STRIP_LABEL = 'lexi_strip_label_ar';
    private const META_CATEGORY_STRIP_ICON = 'lexi_strip_icon_url';
    private const META_CATEGORY_STRIP_BACKGROUND = 'lexi_strip_background_color';
    private const META_CATEGORY_STRIP_CARD_BACKGROUND = 'lexi_strip_card_background_color';
    private const META_CATEGORY_STRIP_BORDER = 'lexi_strip_border_color';
    private const META_CATEGORY_STRIP_CIRCLE_BACKGROUND = 'lexi_strip_circle_background_color';
    private const META_CATEGORY_STRIP_ACCENT = 'lexi_strip_accent_color';
    private const META_CATEGORY_STRIP_TEXT = 'lexi_strip_text_color';
    private const META_CATEGORY_STRIP_SORT = 'lexi_category_sort_order';

    /**
     * Create/upgrade merchandising tables.
     */
    public static function create_tables(): void
    {
        global $wpdb;

        require_once ABSPATH . 'wp-admin/includes/upgrade.php';

        $charset = $wpdb->get_charset_collate();

        $table_category_product_order = self::category_product_order_table();
        $table_home_sections = self::home_sections_table();
        $table_home_section_items = self::home_section_items_table();
        $table_search_history = self::search_history_table();

        $sql_category_product_order = "CREATE TABLE {$table_category_product_order} (
            id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
            term_id BIGINT UNSIGNED NOT NULL,
            product_id BIGINT UNSIGNED NOT NULL,
            sort_order INT NOT NULL DEFAULT 0,
            pinned TINYINT(1) NOT NULL DEFAULT 0,
            created_at DATETIME NOT NULL,
            updated_at DATETIME NOT NULL,
            PRIMARY KEY (id),
            UNIQUE KEY uniq_term_product (term_id, product_id),
            KEY idx_term_sort (term_id, pinned, sort_order),
            KEY idx_product (product_id)
        ) {$charset};";

        $sql_home_sections = "CREATE TABLE {$table_home_sections} (
            id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
            title_ar VARCHAR(120) NOT NULL,
            subtitle_ar VARCHAR(180) NOT NULL DEFAULT '',
            title_en VARCHAR(120) NOT NULL DEFAULT '',
            subtitle_en VARCHAR(180) NOT NULL DEFAULT '',
            type VARCHAR(30) NOT NULL,
            layout VARCHAR(30) NOT NULL DEFAULT '',
            show_view_all TINYINT(1) NOT NULL DEFAULT 0,
            view_all_url VARCHAR(255) NOT NULL DEFAULT '',
            icon VARCHAR(80) NOT NULL DEFAULT '',
            background_color VARCHAR(12) NOT NULL DEFAULT '',
            accent_color VARCHAR(12) NOT NULL DEFAULT '',
            term_id BIGINT UNSIGNED NULL,
            sort_order INT NOT NULL DEFAULT 0,
            is_active TINYINT(1) NOT NULL DEFAULT 1,
            created_at DATETIME NOT NULL,
            updated_at DATETIME NOT NULL,
            PRIMARY KEY (id),
            KEY idx_sort (sort_order),
            KEY idx_active (is_active),
            KEY idx_type (type)
        ) {$charset};";

        $sql_home_section_items = "CREATE TABLE {$table_home_section_items} (
            id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
            section_id BIGINT UNSIGNED NOT NULL,
            product_id BIGINT UNSIGNED NOT NULL,
            sort_order INT NOT NULL DEFAULT 0,
            pinned TINYINT(1) NOT NULL DEFAULT 0,
            created_at DATETIME NOT NULL,
            updated_at DATETIME NOT NULL,
            PRIMARY KEY (id),
            UNIQUE KEY uniq_section_product (section_id, product_id),
            KEY idx_section_sort (section_id, pinned, sort_order),
            KEY idx_section (section_id)
        ) {$charset};";

        $sql_search_history = "CREATE TABLE {$table_search_history} (
            id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
            query_text VARCHAR(255) NOT NULL,
            hit_count BIGINT UNSIGNED NOT NULL DEFAULT 1,
            last_searched_at DATETIME NOT NULL,
            created_at DATETIME NOT NULL,
            PRIMARY KEY (id),
            UNIQUE KEY uniq_query (query_text),
            KEY idx_hits (hit_count DESC),
            KEY idx_last_searched (last_searched_at)
        ) {$charset};";

        dbDelta($sql_category_product_order);
        dbDelta($sql_home_sections);
        dbDelta($sql_home_section_items);
        dbDelta($sql_search_history);
    }

    /** The plugin is updated by copying files, so add columns on first write. */
    public static function ensure_translation_columns(): void
    {
        if ('yes' !== get_option('lexi_merch_i18n_columns', '')) {
            self::create_tables();
            update_option('lexi_merch_i18n_columns', 'yes');
        }
    }

    public static function category_product_order_table(): string
    {
        global $wpdb;
        return $wpdb->prefix . self::TABLE_CATEGORY_PRODUCT_ORDER;
    }

    public static function home_sections_table(): string
    {
        global $wpdb;
        return $wpdb->prefix . self::TABLE_HOME_SECTIONS;
    }

    public static function home_section_items_table(): string
    {
        global $wpdb;
        return $wpdb->prefix . self::TABLE_HOME_SECTION_ITEMS;
    }

    public static function search_history_table(): string
    {
        global $wpdb;
        return $wpdb->prefix . self::TABLE_SEARCH_HISTORY;
    }

    public static function now(): string
    {
        return (string) current_time('mysql');
    }

    private static function normalize_text($value): string
    {
        if (class_exists('Lexi_Text')) {
            return Lexi_Text::normalize($value);
        }

        return (string) $value;
    }

    /**
     * Safely get wishlist count without throwing if Lexi_AI_Core is unavailable.
     */
    public static function get_wishlist_count_safe(int $product_id): int
    {
        try {
            if (!class_exists('Lexi_AI_Core')) {
                return 0;
            }
            $instance = Lexi_AI_Core::instance();
            if (!is_object($instance) || !method_exists($instance, 'get_product_wishlist_count')) {
                return 0;
            }
            return (int) $instance->get_product_wishlist_count($product_id);
        } catch (Throwable $e) {
            return 0;
        }
    }

    /**
     * Track a search query frequency.
     */
    public static function track_search_query(?string $query): void
    {
        if (null === $query) {
            return;
        }

        $normalized = trim(strtolower($query));
        if (mb_strlen($normalized) < 2) {
            return;
        }

        global $wpdb;
        $table = self::search_history_table();
        $now = self::now();

        $wpdb->query($wpdb->prepare(
            "INSERT INTO {$table} (query_text, hit_count, last_searched_at, created_at)
             VALUES (%s, 1, %s, %s)
             ON DUPLICATE KEY UPDATE
                hit_count = hit_count + 1,
                last_searched_at = VALUES(last_searched_at)",
            $normalized,
            $now,
            $now
        ));
    }

    /**
     * Get trending search queries.
     *
     * @return string[]
     */
    public static function get_trending_searches(int $limit = 10): array
    {
        global $wpdb;
        $table = self::search_history_table();

        $results = $wpdb->get_col($wpdb->prepare(
            "SELECT query_text FROM {$table}
             ORDER BY hit_count DESC, last_searched_at DESC
             LIMIT %d",
            $limit
        ));

        return is_array($results) ? $results : array();
    }

    public static function bool_int($value): int
    {
        if (is_bool($value)) {
            return $value ? 1 : 0;
        }
        if (is_numeric($value)) {
            return ((int) $value) > 0 ? 1 : 0;
        }

        $normalized = strtolower(trim((string) $value));
        return in_array($normalized, array('1', 'true', 'yes', 'on'), true) ? 1 : 0;
    }

    /**
     * Exclude WooCommerce's default "Uncategorized" term and its descendants
     * from customer-facing category lists and search suggestions.
     */
    public static function is_uncategorized_or_descendant(WP_Term $term): bool
    {
        if ('product_cat' !== (string) $term->taxonomy) {
            return false;
        }

        $default_category_id = absint((int) get_option('default_product_cat', 0));
        if ($default_category_id <= 0) {
            return false;
        }

        $term_id = absint((int) $term->term_id);
        if ($term_id === $default_category_id) {
            return true;
        }

        $ancestors = get_ancestors($term_id, 'product_cat', 'taxonomy');
        if (!is_array($ancestors)) {
            return false;
        }

        return in_array($default_category_id, array_map('absint', $ancestors), true);
    }

    public static function get_category_sort_order(int $term_id): int
    {
        $woo_order = get_term_meta($term_id, 'order', true);
        if ('' !== (string) $woo_order) {
            return (int) $woo_order;
        }

        $lexi_order = get_term_meta($term_id, self::CATEGORY_SORT_META, true);
        return '' !== (string) $lexi_order ? (int) $lexi_order : 0;
    }

    public static function set_category_sort_order(int $term_id, int $sort_order, bool $invalidate = true): void
    {
        $normalized = max(0, $sort_order);
        update_term_meta($term_id, self::CATEGORY_SORT_META, $normalized);
        update_term_meta($term_id, 'order', $normalized);
        update_term_meta($term_id, self::META_CATEGORY_STRIP_SORT, $normalized);
        clean_term_cache(array($term_id), 'product_cat');
        if ($invalidate) {
            self::invalidate_category_ordering_cache();
        }
    }

    public static function get_home_version_data(): array
    {
        $version = (int) get_option('lexi_home_content_version', 1);
        $time = (int) get_option('lexi_home_content_version_time', time());

        return array(
            'version' => $version,
            'updated_at' => date('c', $time),
            'time' => date('c', $time),
        );
    }

    public static function default_categories_strip_settings(): array
    {
        return array(
            'enabled' => true,
            'title_ar' => 'تسوق حسب التصنيف',
            'subtitle_ar' => '',
            'layout_style' => 'circle_icons',
            'auto_scroll_enabled' => false,
            'auto_scroll_speed' => 3200,
            'max_visible_items' => 20,
            'show_images' => true,
            'show_names' => true,
            'show_product_count' => false,
            'open_behavior' => 'category_page',
            'background_color' => 'FFFFFFFF',
            'title_color' => 'FF111827',
            'text_color' => 'FF111827',
            'accent_color' => 'FFFFC107',
            'card_background_color' => 'FFFFFFFF',
            'card_border_color' => 'FFE5E7EB',
            'circle_background_color' => 'FFF8FAFC',
        );
    }

    public static function get_categories_strip_settings(): array
    {
        $stored = get_option(self::OPTION_CATEGORIES_STRIP_SETTINGS, array());
        $stored = is_array($stored) ? $stored : array();

        return self::sanitize_categories_strip_settings($stored, false);
    }

    public static function save_categories_strip_settings(array $settings)
    {
        $normalized = self::sanitize_categories_strip_settings($settings, true);
        if (is_wp_error($normalized)) {
            return $normalized;
        }

        update_option(self::OPTION_CATEGORIES_STRIP_SETTINGS, $normalized, false);
        $stored = self::get_categories_strip_settings();
        foreach ($normalized as $key => $value) {
            if ((string) wp_json_encode($stored[$key] ?? null) !== (string) wp_json_encode($value)) {
                return new WP_Error('categories_strip_settings_verification_failed', 'تم تنفيذ الحفظ لكن إعدادات شريط التصنيفات لم تثبت في التخزين.');
            }
        }

        self::invalidate_categories_strip_cache();
        self::invalidate_home_cache();
        self::bump_home_version();
        return $stored;
    }

    public static function get_admin_categories_strip_items(): array
    {
        $rows = self::get_admin_ordered_category_rows(false);
        $items = array();

        foreach ($rows as $index => $row) {
            $term = isset($row['term']) && $row['term'] instanceof WP_Term ? $row['term'] : null;
            if (!$term instanceof WP_Term) {
                continue;
            }
            $items[] = self::format_category_strip_item($term, (int) ($row['depth'] ?? 0), false, $index);
        }

        return $items;
    }

    public static function get_public_categories_strip_payload(bool $nocache = false): array
    {
        $cache_key = self::categories_strip_cache_key();
        if (!$nocache) {
            $cached = get_transient($cache_key);
            if (is_array($cached)) {
                return $cached;
            }
        }

        $settings = self::get_categories_strip_settings();
        $all_items = self::get_admin_categories_strip_items();
        $max = max(1, (int) ($settings['max_visible_items'] ?? 20));
        $visible_parents = array();
        foreach ($all_items as $item) {
            $parent_id = (int) ($item['parent_id'] ?? $item['parent'] ?? 0);
            $image_url = trim((string) ($item['image_url'] ?? $item['image'] ?? ''));
            if ($parent_id <= 0 && !empty($item['visible_in_home_strip']) && '' !== $image_url) {
                $visible_parents[] = $item;
            }
        }
        usort($visible_parents, static function ($a, $b) {
            return ((int) ($a['sort_order'] ?? 0)) <=> ((int) ($b['sort_order'] ?? 0));
        });
        $visible_parents = array_slice($visible_parents, 0, $max);

        $visible_parent_ids = array();
        foreach ($visible_parents as $item) {
            $visible_parent_ids[(int) ($item['id'] ?? 0)] = true;
        }
        $items = array_values(array_filter($all_items, static function ($item) use ($visible_parent_ids) {
            $id = (int) ($item['id'] ?? 0);
            $parent_id = (int) ($item['parent_id'] ?? $item['parent'] ?? 0);
            if ($parent_id <= 0) {
                return isset($visible_parent_ids[$id]);
            }

            return isset($visible_parent_ids[$parent_id]);
        }));

        usort($items, static function ($a, $b) {
            return ((int) ($a['sort_order'] ?? 0)) <=> ((int) ($b['sort_order'] ?? 0));
        });

        $settings['title_ar'] = Lexi_Localization::home_text('strip_title', (string) ($settings['title_ar'] ?? ''));

        $payload = array(
            'settings' => $settings,
            'items' => $items,
            'version' => (string) get_option('lexi_categories_strip_version', 1),
            'server_time' => gmdate('c'),
        );

        set_transient($cache_key, $payload, 15);
        return $payload;
    }

    public static function update_category_strip_item(int $term_id, array $data)
    {
        $term = get_term($term_id, 'product_cat');
        if (!$term || is_wp_error($term)) {
            return new WP_Error('category_not_found', 'Category not found.');
        }

        $color_fields = array(
            'strip_background_color' => self::META_CATEGORY_STRIP_BACKGROUND,
            'strip_card_background_color' => self::META_CATEGORY_STRIP_CARD_BACKGROUND,
            'strip_border_color' => self::META_CATEGORY_STRIP_BORDER,
            'strip_circle_background_color' => self::META_CATEGORY_STRIP_CIRCLE_BACKGROUND,
            'strip_accent_color' => self::META_CATEGORY_STRIP_ACCENT,
            'strip_text_color' => self::META_CATEGORY_STRIP_TEXT,
        );

        if (array_key_exists('visible_in_home_strip', $data)) {
            update_term_meta($term_id, self::META_CATEGORY_STRIP_VISIBLE, self::bool_int($data['visible_in_home_strip']));
        }
        if (array_key_exists('strip_label_ar', $data)) {
            update_term_meta($term_id, self::META_CATEGORY_STRIP_LABEL, sanitize_text_field((string) $data['strip_label_ar']));
        }
        if (array_key_exists('strip_icon_url', $data)) {
            update_term_meta($term_id, self::META_CATEGORY_STRIP_ICON, esc_url_raw((string) $data['strip_icon_url']));
        }
        foreach ($color_fields as $field => $meta_key) {
            if (!array_key_exists($field, $data)) {
                continue;
            }
            $color = self::normalize_optional_argb_color($data[$field]);
            if (is_wp_error($color)) {
                return $color;
            }
            if ('' === $color) {
                delete_term_meta($term_id, $meta_key);
            } else {
                update_term_meta($term_id, $meta_key, $color);
            }
        }
        if (array_key_exists('sort_order', $data)) {
            self::set_category_sort_order($term_id, max(0, (int) $data['sort_order']), false);
        }

        self::clean_category_strip_term_cache($term_id);
        self::invalidate_categories_visual_cache($term_id);

        $updated = get_term($term_id, 'product_cat');
        return $updated instanceof WP_Term ? self::format_category_strip_item($updated, 0, false, 0) : new WP_Error('category_reload_failed', 'تعذر إعادة تحميل التصنيف بعد الحفظ.');
    }

    public static function reorder_categories_strip(array $ids)
    {
        $ids = array_values(array_unique(array_filter(array_map('absint', $ids))));
        if (empty($ids)) {
            return new WP_Error('ids_required', 'Category IDs are required.');
        }

        foreach ($ids as $index => $term_id) {
            $term = get_term($term_id, 'product_cat');
            if (!$term || is_wp_error($term)) {
                return new WP_Error('category_not_found', 'Category not found: ' . $term_id);
            }
            self::set_category_sort_order((int) $term_id, ($index + 1) * 10, false);
        }

        self::invalidate_categories_visual_cache();
        return self::get_admin_categories_strip_items();
    }

    public static function reset_category_strip_colors(int $term_id)
    {
        $term = get_term($term_id, 'product_cat');
        if (!$term || is_wp_error($term)) {
            return new WP_Error('category_not_found', 'Category not found.');
        }

        foreach (array(
            self::META_CATEGORY_STRIP_BACKGROUND,
            self::META_CATEGORY_STRIP_CARD_BACKGROUND,
            self::META_CATEGORY_STRIP_BORDER,
            self::META_CATEGORY_STRIP_CIRCLE_BACKGROUND,
            self::META_CATEGORY_STRIP_ACCENT,
            self::META_CATEGORY_STRIP_TEXT,
        ) as $meta_key) {
            delete_term_meta($term_id, $meta_key);
        }

        self::clean_category_strip_term_cache($term_id);
        self::invalidate_categories_visual_cache($term_id);
        $updated = get_term($term_id, 'product_cat');
        return $updated instanceof WP_Term ? self::format_category_strip_item($updated, 0, false, 0) : new WP_Error('category_reload_failed', 'تعذر إعادة تحميل التصنيف بعد إعادة التعيين.');
    }

    public static function normalize_optional_argb_color($value)
    {
        $raw = trim((string) $value);
        if ('' === $raw) {
            return '';
        }

        $normalized = self::normalize_argb_hex($raw, '');
        if ('' === $normalized) {
            return new WP_Error('invalid_color', 'لون غير صالح. استخدم صيغة مثل #FFC107 أو FFFFC107.');
        }

        return $normalized;
    }

    public static function invalidate_categories_strip_cache(): void
    {
        delete_transient(self::TRANSIENT_CATEGORIES_STRIP);
        delete_transient(self::categories_strip_cache_key());
        self::invalidate_category_ordering_cache();
        self::delete_transients_with_prefixes(array(
            '_transient_lexi_categories_strip_payload',
            '_transient_timeout_lexi_categories_strip_payload',
            '_transient_lexi_categories_list_v2_',
            '_transient_timeout_lexi_categories_list_v2_',
        ));
    }

    private static function clean_category_strip_term_cache(int $term_id): void
    {
        clean_term_cache(array($term_id), 'product_cat');
        wp_cache_delete($term_id, 'term_meta');
        wp_cache_delete($term_id, 'terms');
        if (function_exists('clean_term_cache')) {
            clean_term_cache(array($term_id), 'product_cat');
        }
    }

    private static function categories_strip_cache_key(): string
    {
        return self::TRANSIENT_CATEGORIES_STRIP . '_' . (string) get_option('lexi_categories_strip_version', 1) . Lexi_Localization::cache_suffix();
    }

    public static function invalidate_home_cache(): void
    {
        self::delete_transients_with_prefixes(array(
            '_transient_lexi_home_sections_v2_',
            '_transient_timeout_lexi_home_sections_v2_',
            '_transient_lexi_home',
            '_transient_timeout_lexi_home',
        ));
    }

    private static function sanitize_categories_strip_settings(array $settings, bool $strict)
    {
        $defaults = self::default_categories_strip_settings();
        $merged = array_merge($defaults, $settings);
        $layout_styles = array('circle_icons', 'rounded_cards', 'compact_chips', 'premium_tiles');
        $open_behaviors = array('category_page', 'products_listing', 'deep_link');
        $color_fields = array(
            'background_color',
            'title_color',
            'text_color',
            'accent_color',
            'card_background_color',
            'card_border_color',
            'circle_background_color'
        );

        $layout = sanitize_key((string) ($merged['layout_style'] ?? $defaults['layout_style']));
        if (!in_array($layout, $layout_styles, true)) {
            if ($strict) {
                return new WP_Error('invalid_layout_style', 'شكل شريط التصنيفات غير صالح.');
            }
            $layout = $defaults['layout_style'];
        }

        $open_behavior = sanitize_key((string) ($merged['open_behavior'] ?? $defaults['open_behavior']));
        if (!in_array($open_behavior, $open_behaviors, true)) {
            if ($strict) {
                return new WP_Error('invalid_open_behavior', 'سلوك فتح التصنيف غير صالح.');
            }
            $open_behavior = $defaults['open_behavior'];
        }

        $normalized = array(
            'enabled' => self::bool_int($merged['enabled'] ?? true) === 1,
            'title_ar' => sanitize_text_field((string) ($merged['title_ar'] ?? $defaults['title_ar'])),
            'subtitle_ar' => sanitize_text_field((string) ($merged['subtitle_ar'] ?? '')),
            'layout_style' => $layout,
            'auto_scroll_enabled' => self::bool_int($merged['auto_scroll_enabled'] ?? $defaults['auto_scroll_enabled']) === 1,
            'auto_scroll_speed' => min(15000, max(500, (int) ($merged['auto_scroll_speed'] ?? $defaults['auto_scroll_speed']))),
            'max_visible_items' => min(500, max(1, (int) ($merged['max_visible_items'] ?? $defaults['max_visible_items']))),
            'show_images' => self::bool_int($merged['show_images'] ?? true) === 1,
            'show_names' => self::bool_int($merged['show_names'] ?? true) === 1,
            'show_product_count' => self::bool_int($merged['show_product_count'] ?? false) === 1,
            'open_behavior' => $open_behavior,
        );

        foreach ($color_fields as $field) {
            $raw_val = $merged[$field] ?? '';
            if ('' !== trim((string) $raw_val)) {
                $color = self::normalize_argb_hex($raw_val, '');
                if ('' === $color) {
                    if ($strict) {
                        return new WP_Error(
                            'invalid_color',
                            'لون غير صالح. استخدم صيغة مثل #FFC107 أو FFFFC107.'
                        );
                    }
                    $color = (string) $defaults[$field];
                }
            } else {
                $color = (string) $defaults[$field];
            }
            $normalized[$field] = $color;
        }

        return $normalized;
    }

    private static function format_category_strip_item(WP_Term $term, int $depth = 0, bool $public_only = false, int $fallback_order = 0): array
    {
        $term_id = (int) $term->term_id;
        $thumb_id = (int) get_term_meta($term_id, 'thumbnail_id', true);
        $image_url = '';
        if ($thumb_id > 0) {
            $raw = wp_get_attachment_image_url($thumb_id, 'woocommerce_thumbnail');
            if ($raw) {
                $image_url = self::normalize_image_url((string) $raw);
            }
        }

        $icon_url = (string) get_term_meta($term_id, self::META_CATEGORY_STRIP_ICON, true);
        $label = (string) get_term_meta($term_id, self::META_CATEGORY_STRIP_LABEL, true);
        $sort_order = get_term_meta($term_id, self::META_CATEGORY_STRIP_SORT, true);
        if ('' === (string) $sort_order) {
            $sort_order = self::get_category_sort_order($term_id);
        }
        if ((int) $sort_order <= 0) {
            $sort_order = ($fallback_order + 1) * 10;
        }
        $visible_meta = get_term_meta($term_id, self::META_CATEGORY_STRIP_VISIBLE, true);
        $visible_in_home_strip = '' === (string) $visible_meta ? true : self::bool_int($visible_meta) === 1;

        $item = array(
            'id' => $term_id,
            'name' => Lexi_Localization::term_name($term),
            'display_name' => '' !== $label ? $label : Lexi_Localization::term_name($term),
            'slug' => (string) $term->slug,
            'parent_id' => isset($term->parent) ? (int) $term->parent : 0,
            'parent' => isset($term->parent) ? (int) $term->parent : 0,
            'depth' => max(0, $depth),
            'count' => isset($term->count) ? (int) $term->count : 0,
            'image_url' => $image_url,
            'image' => $image_url,
            'visible_in_home_strip' => $visible_in_home_strip,
            'sort_order' => (int) $sort_order,
            'strip_sort_order' => (int) $sort_order,
            'strip_label_ar' => $label,
            'strip_icon_url' => '' !== $icon_url ? self::normalize_image_url($icon_url) : '',
            'strip_background_color' => self::normalize_argb_hex(get_term_meta($term_id, self::META_CATEGORY_STRIP_BACKGROUND, true), self::normalize_argb_hex(get_term_meta($term_id, 'lexi_background_color', true), 'FFFFFFFF')),
            'strip_card_background_color' => self::normalize_argb_hex(get_term_meta($term_id, self::META_CATEGORY_STRIP_CARD_BACKGROUND, true), ''),
            'strip_border_color' => self::normalize_argb_hex(get_term_meta($term_id, self::META_CATEGORY_STRIP_BORDER, true), ''),
            'strip_circle_background_color' => self::normalize_argb_hex(get_term_meta($term_id, self::META_CATEGORY_STRIP_CIRCLE_BACKGROUND, true), self::normalize_argb_hex(get_term_meta($term_id, 'lexi_circle_background_color', true), 'FFF8FAFC')),
            'strip_accent_color' => self::normalize_argb_hex(get_term_meta($term_id, self::META_CATEGORY_STRIP_ACCENT, true), self::normalize_argb_hex(get_term_meta($term_id, 'lexi_accent_color', true), 'FFFFC107')),
            'strip_text_color' => self::normalize_argb_hex(get_term_meta($term_id, self::META_CATEGORY_STRIP_TEXT, true), 'FF111827'),
            'card_background_color' => self::normalize_argb_hex(get_term_meta($term_id, self::META_CATEGORY_STRIP_CARD_BACKGROUND, true), self::normalize_argb_hex(get_term_meta($term_id, self::META_CATEGORY_STRIP_BACKGROUND, true), '')),
            'border_color' => self::normalize_argb_hex(get_term_meta($term_id, self::META_CATEGORY_STRIP_BORDER, true), ''),
            'circle_background_color' => self::normalize_argb_hex(get_term_meta($term_id, self::META_CATEGORY_STRIP_CIRCLE_BACKGROUND, true), ''),
            'accent_color' => self::normalize_argb_hex(get_term_meta($term_id, self::META_CATEGORY_STRIP_ACCENT, true), ''),
            'text_color' => self::normalize_argb_hex(get_term_meta($term_id, self::META_CATEGORY_STRIP_TEXT, true), ''),
        );

        if ($public_only) {
            unset($item['depth']);
        }

        return $item;
    }

    /**
     * @return array<int, WP_Term>
     */
    public static function get_sorted_categories(bool $hide_empty = true): array
    {
        $terms = get_terms(array(
            'taxonomy' => 'product_cat',
            'hide_empty' => $hide_empty,
            'orderby' => 'term_order',
            'order' => 'ASC',
        ));

        if (is_wp_error($terms) || !is_array($terms)) {
            return array();
        }

        $positions = array();
        foreach ($terms as $index => $term) {
            $positions[(int) $term->term_id] = $index;
        }

        usort($terms, function ($a, $b) use ($positions) {
            $a_id = (int) $a->term_id;
            $b_id = (int) $b->term_id;
            $a_order = self::get_category_sort_order($a_id);
            $b_order = self::get_category_sort_order($b_id);

            if ($a_order !== $b_order && ($a_order > 0 || $b_order > 0)) {
                return $a_order <=> $b_order;
            }
            return ($positions[$a_id] ?? 0) <=> ($positions[$b_id] ?? 0);
        });

        return $terms;
    }

    /**
     * Flatten product categories using the same parent/child traversal expected in WordPress admin.
     *
     * @return array<int, array{term: WP_Term, depth: int}>
     */
    public static function get_admin_ordered_category_rows(bool $hide_empty = true): array
    {
        // By using 'name', we encourage third-party drag-and-drop plugins 
        // to natively inject their specific sort order into the WP query.
        $terms = get_terms(array(
            'taxonomy' => 'product_cat',
            'hide_empty' => $hide_empty,
            'orderby' => 'name',
            'order' => 'ASC',
        ));

        if (is_wp_error($terms) || !is_array($terms)) {
            return array();
        }

        $positions = array();
        $children_by_parent = array();

        foreach ($terms as $index => $term) {
            if (!$term instanceof WP_Term) {
                continue;
            }

            $term_id = (int) $term->term_id;
            $positions[$term_id] = (int) $index;
            $parent_id = isset($term->parent) ? (int) $term->parent : 0;
            if (!isset($children_by_parent[$parent_id])) {
                $children_by_parent[$parent_id] = array();
            }
            $children_by_parent[$parent_id][] = $term;
        }

        foreach ($children_by_parent as &$siblings) {
            usort($siblings, function ($a, $b) use ($positions) {
                $a_id = (int) $a->term_id;
                $b_id = (int) $b->term_id;
                $a_order = self::get_category_sort_order($a_id);
                $b_order = self::get_category_sort_order($b_id);

                // If explicit custom numeric order is used, respect it.
                // Otherwise, the natural order returned by get_terms (which respects plugins) is used via positions metadata.
                if ($a_order !== $b_order && ($a_order > 0 || $b_order > 0)) {
                    return $a_order <=> $b_order;
                }

                return ($positions[$a_id] ?? 0) <=> ($positions[$b_id] ?? 0);
            });
        }
        unset($siblings);

        $rows = array();
        $visited = array();

        $append_children = static function (
            int $parent_id,
            int $depth
        ) use (&$append_children, &$children_by_parent, &$rows, &$visited): void {
            $siblings = $children_by_parent[$parent_id] ?? array();
            foreach ($siblings as $term) {
                if (!$term instanceof WP_Term) {
                    continue;
                }

                $term_id = (int) $term->term_id;
                if (isset($visited[$term_id])) {
                    continue;
                }

                $visited[$term_id] = true;
                $rows[] = array(
                    'term' => $term,
                    'depth' => $depth,
                );
                $append_children($term_id, $depth + 1);
            }
        };

        $append_children(0, 0);

        foreach ($terms as $term) {
            if (!$term instanceof WP_Term) {
                continue;
            }

            $term_id = (int) $term->term_id;
            if (isset($visited[$term_id])) {
                continue;
            }

            $visited[$term_id] = true;
            $rows[] = array(
                'term' => $term,
                'depth' => 0,
            );
            $append_children($term_id, 1);
        }

        return $rows;
    }

    /**
     * @return array<int, array<string, mixed>>
     */
    public static function get_category_order_rows(int $term_id): array
    {
        global $wpdb;

        if ($term_id <= 0) {
            return array();
        }

        $table = self::category_product_order_table();

        $rows = $wpdb->get_results(
            $wpdb->prepare(
                "SELECT term_id, product_id, sort_order, pinned
                 FROM {$table}
                 WHERE term_id = %d
                 ORDER BY pinned DESC, sort_order ASC, id ASC",
                $term_id
            ),
            ARRAY_A
        );

        if (!is_array($rows)) {
            return array();
        }

        $out = array();
        foreach ($rows as $row) {
            if (!is_array($row)) {
                continue;
            }

            $out[] = array(
                'term_id' => (int) ($row['term_id'] ?? 0),
                'product_id' => (int) ($row['product_id'] ?? 0),
                'sort_order' => (int) ($row['sort_order'] ?? 0),
                'pinned' => ((int) ($row['pinned'] ?? 0)) === 1,
            );
        }

        return $out;
    }

    /**
     * @return array<int, array{pinned: bool, sort_order: int}>
     */
    public static function get_category_order_map(int $term_id): array
    {
        $rows = self::get_category_order_rows($term_id);
        $map = array();

        foreach ($rows as $row) {
            $product_id = (int) ($row['product_id'] ?? 0);
            if ($product_id <= 0) {
                continue;
            }

            $map[$product_id] = array(
                'pinned' => !empty($row['pinned']),
                'sort_order' => (int) ($row['sort_order'] ?? 0),
            );
        }

        return $map;
    }

    /**
     * @return array<int, int>
     */
    public static function get_category_product_ids_by_date(int $term_id, string $search = ''): array
    {
        if ($term_id <= 0) {
            return array();
        }

        $args = array(
            'post_type' => 'product',
            'post_status' => 'publish',
            'posts_per_page' => -1,
            'fields' => 'ids',
            'orderby' => 'date',
            'order' => 'DESC',
            'tax_query' => array(
                array(
                    'taxonomy' => 'product_cat',
                    'field' => 'term_id',
                    'terms' => array($term_id),
                ),
            ),
        );

        if ('' !== trim($search)) {
            $args['s'] = trim($search);
        }

        $query = new WP_Query($args);
        $ids = is_array($query->posts) ? $query->posts : array();

        return array_values(array_map('intval', $ids));
    }

    /**
     * @return array<int, int>
     */
    public static function get_category_product_ids_by_menu_order(int $term_id, string $search = ''): array
    {
        if ($term_id <= 0) {
            return array();
        }

        $args = array(
            'post_type' => 'product',
            'post_status' => 'publish',
            'posts_per_page' => -1,
            'fields' => 'ids',
            'orderby' => array(
                'menu_order' => 'ASC',
                'title' => 'ASC',
                'date' => 'DESC',
            ),
            'tax_query' => array(
                array(
                    'taxonomy' => 'product_cat',
                    'field' => 'term_id',
                    'terms' => array($term_id),
                ),
            ),
        );

        if ('' !== trim($search)) {
            $args['s'] = trim($search);
        }

        $query = new WP_Query($args);
        $ids = is_array($query->posts) ? $query->posts : array();

        return array_values(array_map('intval', $ids));
    }

    /**
     * @return array<int, int>
     */
    public static function get_manual_sorted_product_ids_for_category(int $term_id, string $search = ''): array
    {
        $all_ids = self::get_category_product_ids_by_menu_order($term_id, $search);
        if (empty($all_ids)) {
            return array();
        }

        $all_lookup = array_fill_keys($all_ids, true);

        $ordered_rows = self::get_category_order_rows($term_id);
        $ordered_ids = array();

        foreach ($ordered_rows as $row) {
            $product_id = (int) ($row['product_id'] ?? 0);
            if ($product_id <= 0) {
                continue;
            }
            if (!isset($all_lookup[$product_id])) {
                continue;
            }
            $ordered_ids[] = $product_id;
        }

        $ordered_ids = array_values(array_unique($ordered_ids));
        $remaining = array_values(array_diff($all_ids, $ordered_ids));

        return array_merge($ordered_ids, $remaining);
    }

    /**
     * @param array<int, int> $ids
     * @return array<int, WC_Product>
     */
    public static function get_products_by_ids(array $ids): array
    {
        $ids = array_values(array_filter(array_map('intval', $ids), function ($id) {
            return $id > 0;
        }));

        if (empty($ids)) {
            return array();
        }

        $query = new WP_Query(array(
            'post_type' => 'product',
            'post_status' => 'publish',
            'posts_per_page' => count($ids),
            'post__in' => $ids,
            'orderby' => 'post__in',
        ));

        $products = array();
        if (!empty($query->posts) && is_array($query->posts)) {
            foreach ($query->posts as $post) {
                $product = wc_get_product((int) $post->ID);
                if (!$product instanceof WC_Product) {
                    continue;
                }
                $products[(int) $post->ID] = $product;
            }
        }

        return $products;
    }

    public static function normalize_image_url(string $url): string
    {
        $url = trim($url);
        if ('' === $url) {
            return '';
        }

        if (0 === strpos($url, '//')) {
            $url = 'https:' . $url;
        }

        if (0 === strpos($url, '/')) {
            $url = rtrim(home_url('/'), '/') . $url;
        }

        if (0 === strpos($url, 'http://')) {
            $url = 'https://' . substr($url, 7);
        }

        return $url;
    }

    private static function normalize_image_url_or_null($url): ?string
    {
        if (!is_string($url)) {
            return null;
        }

        $normalized = self::normalize_image_url($url);
        return '' !== $normalized ? $normalized : null;
    }

    private static function attachment_image_url_or_null(int $attachment_id, string $size): ?string
    {
        if ($attachment_id <= 0) {
            return null;
        }

        $raw = wp_get_attachment_image_url($attachment_id, $size);
        if (!$raw) {
            return null;
        }

        return self::normalize_image_url_or_null((string) $raw);
    }

    /**
     * @return array{thumb:?string,medium:?string,large:?string}
     */
    private static function build_image_size_payload(int $attachment_id): array
    {
        $thumb = self::attachment_image_url_or_null($attachment_id, 'woocommerce_thumbnail');
        $medium = self::attachment_image_url_or_null($attachment_id, 'medium');
        $large = self::attachment_image_url_or_null($attachment_id, 'large');
        $full = self::attachment_image_url_or_null($attachment_id, 'full');

        $thumb = $thumb ?: $medium ?: $large ?: $full;
        $medium = $medium ?: $thumb ?: $large ?: $full;
        $large = $large ?: $full ?: $medium ?: $thumb;

        return array(
            'thumb' => $thumb ?: null,
            'medium' => $medium ?: null,
            'large' => $large ?: null,
        );
    }

    /**
     * Convert mixed Woo/meta price values to a nullable float.
     *
     * Handles localized separators and Arabic-Indic digits.
     */
    private static function parse_price_value($value): ?float
    {
        if (null === $value) {
            return null;
        }

        if (is_int($value) || is_float($value)) {
            return (float) $value;
        }

        $raw = trim((string) $value);
        if ('' === $raw) {
            return null;
        }

        // Normalize Arabic-Indic and Persian digits + localized separators.
        $raw = strtr($raw, array(
            "\u{0660}" => '0', "\u{0661}" => '1', "\u{0662}" => '2', "\u{0663}" => '3', "\u{0664}" => '4',
            "\u{0665}" => '5', "\u{0666}" => '6', "\u{0667}" => '7', "\u{0668}" => '8', "\u{0669}" => '9',
            "\u{06F0}" => '0', "\u{06F1}" => '1', "\u{06F2}" => '2', "\u{06F3}" => '3', "\u{06F4}" => '4',
            "\u{06F5}" => '5', "\u{06F6}" => '6', "\u{06F7}" => '7', "\u{06F8}" => '8', "\u{06F9}" => '9',
            "\u{066B}" => '.', "\u{066C}" => ',', "\u{060C}" => ',',
        ));

        $raw = preg_replace('/\s+/u', '', $raw);
        $raw = is_string($raw) ? $raw : '';

        // Keep only number-relevant characters.
        $raw = preg_replace('/[^0-9\-\.,]/', '', $raw);
        $raw = is_string($raw) ? $raw : '';
        if ('' === $raw || '-' === $raw) {
            return null;
        }

        $is_negative = '-' === substr($raw, 0, 1);
        $raw = str_replace('-', '', $raw);
        if ('' === $raw) {
            return null;
        }

        $has_dot = false !== strpos($raw, '.');
        $has_comma = false !== strpos($raw, ',');

        if ($has_dot && $has_comma) {
            // Mixed separators: the last separator is considered decimal.
            $last_dot = strrpos($raw, '.');
            $last_comma = strrpos($raw, ',');
            $decimal_sep = ($last_dot !== false && $last_dot > $last_comma) ? '.' : ',';
            $thousands_sep = '.' === $decimal_sep ? ',' : '.';

            $normalized = str_replace($thousands_sep, '', $raw);
            if (',' === $decimal_sep) {
                $normalized = str_replace(',', '.', $normalized);
            }
        } elseif ($has_dot || $has_comma) {
            // Single separator type: decide if it is thousands or decimal.
            $sep = $has_dot ? '.' : ',';
            $parts = explode($sep, $raw);

            if (count($parts) > 2) {
                $last = (string) array_pop($parts);
                $left = implode('', $parts);
                $normalized = strlen($last) <= 2 ? ($left . '.' . $last) : ($left . $last);
            } else {
                $left = (string) ($parts[0] ?? '');
                $right = (string) ($parts[1] ?? '');

                if ('' === $right) {
                    $normalized = $left;
                } elseif (3 === strlen($right) && '' !== $left) {
                    // Common thousands grouping: 12,500 or 12.500.
                    $normalized = $left . $right;
                } else {
                    $normalized = $left . '.' . $right;
                }
            }
        } else {
            $normalized = preg_replace('/[.,]/', '', $raw);
            $normalized = is_string($normalized) ? $normalized : '';
        }

        $normalized = preg_replace('/[^0-9\.]/', '', $normalized);
        $normalized = is_string($normalized) ? $normalized : '';

        // Keep only the first decimal point.
        $first_dot = strpos($normalized, '.');
        if (false !== $first_dot) {
            $int_part = substr($normalized, 0, $first_dot + 1);
            $frac_part = str_replace('.', '', substr($normalized, $first_dot + 1));
            $normalized = $int_part . $frac_part;
        }

        if ($is_negative) {
            $normalized = '-' . $normalized;
        }

        if ($normalized === '' || $normalized === '.' || $normalized === '-.') {
            return null;
        }

        return is_numeric($normalized) ? (float) $normalized : null;
    }

    /**
     * Read first valid positive price from known meta keys.
     *
     * @param array<int, string> $meta_keys
     */
    private static function first_price_from_meta_keys(int $product_id, array $meta_keys): ?float
    {
        if ($product_id <= 0) {
            return null;
        }

        foreach ($meta_keys as $meta_key) {
            $meta_key = trim((string) $meta_key);
            if ('' === $meta_key) {
                continue;
            }

            $raw = get_post_meta($product_id, $meta_key, true);
            $parsed = self::parse_price_value($raw);
            if (null !== $parsed && $parsed > 0) {
                return $parsed;
            }
        }

        return null;
    }

    /**
     * Scan all product meta keys for likely numeric price values.
     *
     * This is a final fallback for custom importers that save prices
     * in non-standard meta keys.
     *
     * @param array<int, string> $preferred_key_parts
     */
    private static function first_price_from_meta_scan(int $product_id, array $preferred_key_parts = array('price', 'regular_price', 'sale_price', "\u{0633}\u{0639}\u{0631}")): ?float
    {
        if ($product_id <= 0) {
            return null;
        }

        $all_meta = get_post_meta($product_id);
        if (!is_array($all_meta) || empty($all_meta)) {
            return null;
        }

        $normalized_parts = array_values(array_filter(array_map(function ($part) {
            return strtolower(trim((string) $part));
        }, $preferred_key_parts)));
        if (empty($normalized_parts)) {
            $normalized_parts = array('price');
        }

        $excluded_key_parts = array(
            'date',
            'timestamp',
            'currency',
            'hash',
            'nonce',
            'wc_average',
            'tax',
            'fee',
            'shipping',
        );

        foreach ($all_meta as $meta_key => $meta_values) {
            $key = strtolower(trim((string) $meta_key));
            if ('' === $key) {
                continue;
            }

            $is_preferred = false;
            foreach ($normalized_parts as $part) {
                if (false !== strpos($key, $part)) {
                    $is_preferred = true;
                    break;
                }
            }
            if (!$is_preferred) {
                continue;
            }

            $is_excluded = false;
            foreach ($excluded_key_parts as $part) {
                if (false !== strpos($key, $part)) {
                    $is_excluded = true;
                    break;
                }
            }
            if ($is_excluded) {
                continue;
            }

            $values = is_array($meta_values) ? $meta_values : array($meta_values);
            foreach ($values as $raw_value) {
                $parsed = self::parse_price_value($raw_value);
                if (null !== $parsed && $parsed > 0) {
                    return $parsed;
                }
            }
        }

        return null;
    }

    /**
     * Public wrapper for price parsing used by debug/admin tools.
     */
    public static function parse_price_for_debug($value): ?float
    {
        return self::parse_price_value($value);
    }

    /**
     * Collect likely price-like post meta values for diagnostics.
     *
     * @return array<int, array{key: string, raw: string, parsed: float}>
     */
    public static function get_product_price_meta_candidates(int $product_id, int $limit = 80): array
    {
        if ($product_id <= 0) {
            return array();
        }

        $all_meta = get_post_meta($product_id);
        if (!is_array($all_meta) || empty($all_meta)) {
            return array();
        }

        $limit = max(1, min(300, $limit));
        $candidates = array();
        $parts = array(
            'price',
            'regular',
            'sale',
            'amount',
            'cost',
            "\u{0633}\u{0639}\u{0631}",
            "\u{0627}\u{0644}\u{0633}\u{0639}\u{0631}",
        );

        foreach ($all_meta as $meta_key => $meta_values) {
            $key = trim((string) $meta_key);
            if ('' === $key) {
                continue;
            }

            $key_lc = strtolower($key);
            $is_candidate_key = false;
            foreach ($parts as $part) {
                if (false !== strpos($key_lc, strtolower((string) $part))) {
                    $is_candidate_key = true;
                    break;
                }
            }
            if (!$is_candidate_key) {
                continue;
            }

            $values = is_array($meta_values) ? $meta_values : array($meta_values);
            foreach ($values as $raw_value) {
                if (is_scalar($raw_value)) {
                    $raw_value_str = (string) $raw_value;
                } else {
                    $raw_value_str = (string) wp_json_encode($raw_value);
                }
                $parsed = self::parse_price_value($raw_value_str);
                if (null === $parsed) {
                    continue;
                }

                $candidates[] = array(
                    'key' => $key,
                    'raw' => $raw_value_str,
                    'parsed' => (float) $parsed,
                );
                if (count($candidates) >= $limit) {
                    return $candidates;
                }
            }
        }

        return $candidates;
    }

    /**
     * Resolve product prices from WooCommerce data with robust fallbacks.
     *
     * @return array{price: float, regular_price: float, sale_price: ?float}
     */
    public static function resolve_product_prices(WC_Product $product): array
    {
        $price = self::parse_price_value($product->get_price());
        $regular_price = self::parse_price_value($product->get_regular_price());
        $sale_price = self::parse_price_value($product->get_sale_price());
        $product_id = (int) $product->get_id();

        // Variable parents can have empty top-level price; use variation mins.
        if ($product instanceof WC_Product_Variable) {
            $variation_prices = $product->get_variation_prices(true);
            if (is_array($variation_prices)) {
                $parse_values = function (array $values): array {
                    $parsed_values = array();
                    foreach ($values as $value) {
                        $parsed = self::parse_price_value($value);
                        if (null !== $parsed) {
                            $parsed_values[] = (float) $parsed;
                        }
                    }
                    return $parsed_values;
                };

                $price_values = isset($variation_prices['price']) && is_array($variation_prices['price'])
                    ? $parse_values($variation_prices['price'])
                    : array();
                $regular_values = isset($variation_prices['regular_price']) && is_array($variation_prices['regular_price'])
                    ? $parse_values($variation_prices['regular_price'])
                    : array();
                $sale_values = isset($variation_prices['sale_price']) && is_array($variation_prices['sale_price'])
                    ? $parse_values($variation_prices['sale_price'])
                    : array();

                if ((null === $price || $price <= 0) && !empty($price_values)) {
                    $price = min($price_values);
                }
                if ((null === $regular_price || $regular_price <= 0) && !empty($regular_values)) {
                    $regular_price = min($regular_values);
                }
                if ((null === $sale_price || $sale_price <= 0) && !empty($sale_values)) {
                    $positive_sales = array_values(array_filter($sale_values, function ($v) {
                        return $v > 0;
                    }));
                    $sale_price = !empty($positive_sales) ? min($positive_sales) : $sale_price;
                }
            }
        }

        // Meta fallback for imported products that keep numeric strings in meta.
        if (null === $price || $price <= 0) {
            $price = self::first_price_from_meta_keys($product_id, array(
                '_price',
                'price',
                '_lexi_price',
                'lexi_price',
                '_product_price',
                'product_price',
                "\u{0633}\u{0639}\u{0631}",
                "\u{0627}\u{0644}\u{0633}\u{0639}\u{0631}",
            ));
            if (null === $price || $price <= 0) {
                $price = self::first_price_from_meta_scan($product_id, array('price', "\u{0633}\u{0639}\u{0631}"));
            }
        }
        if (null === $regular_price || $regular_price <= 0) {
            $regular_price = self::first_price_from_meta_keys($product_id, array(
                '_regular_price',
                'regular_price',
                '_lexi_regular_price',
                'lexi_regular_price',
                '_product_regular_price',
                "\u{0627}\u{0644}\u{0633}\u{0639}\u{0631}_\u{0627}\u{0644}\u{0623}\u{0635}\u{0644}\u{064A}",
            ));
            if (null === $regular_price || $regular_price <= 0) {
                $regular_price = self::first_price_from_meta_scan($product_id, array('regular_price', 'price', "\u{0633}\u{0639}\u{0631}"));
            }
        }
        if (null === $sale_price || $sale_price <= 0) {
            $sale_price = self::first_price_from_meta_keys($product_id, array(
                '_sale_price',
                'sale_price',
                '_lexi_sale_price',
                'lexi_sale_price',
                '_product_sale_price',
                "\u{0633}\u{0639}\u{0631}_\u{0627}\u{0644}\u{0628}\u{064A}\u{0639}",
            ));
            if (null === $sale_price || $sale_price <= 0) {
                $sale_price = self::first_price_from_meta_scan($product_id, array('sale_price', "\u{0633}\u{0639}\u{0631}"));
            }
        }

        if (null !== $sale_price && $sale_price <= 0) {
            $sale_price = null;
        }

        if (null !== $sale_price && null !== $regular_price && $regular_price > 0 && $sale_price >= $regular_price) {
            $sale_price = null;
        }

        if ((null === $price || $price <= 0) && null !== $sale_price && $sale_price > 0) {
            $price = $sale_price;
        }
        if ((null === $price || $price <= 0) && null !== $regular_price && $regular_price > 0) {
            $price = $regular_price;
        }
        if ((null === $regular_price || $regular_price <= 0) && null !== $price && $price > 0) {
            $regular_price = $price;
        }

        return array(
            'price' => (null !== $price && $price > 0) ? (float) $price : 0.0,
            'regular_price' => (null !== $regular_price && $regular_price > 0) ? (float) $regular_price : 0.0,
            'sale_price' => (null !== $sale_price && $sale_price > 0) ? (float) $sale_price : null,
        );
    }

    private static function normalize_price_or_null($value): ?float
    {
        $parsed = self::parse_price_value($value);
        if (null === $parsed || $parsed <= 0) {
            return null;
        }
        return (float) $parsed;
    }

    /**
     * Prefer the explicit Lexi flash-deal metadata when WooCommerce sale props
     * are not yet reflected in its price lookup caches.
     *
     * @return array{price:?float,regular_price:?float,sale_price:?float}
     */
    private static function apply_flash_deal_prices(
        WC_Product $product,
        ?float $price,
        ?float $regular_price,
        ?float $sale_price
    ): array {
        $flash_deal = self::get_flash_deal_meta($product);
        if ((bool) $flash_deal['active'] && null !== $flash_deal['price']) {
            $now_ts = time();
            $from_ts = (int) $flash_deal['from_ts'];
            $to_ts = (int) $flash_deal['to_ts'];

            // Check if current UTC time is inside the scheduled window
            $is_scheduled_active = true;
            if ($from_ts > 0 && $now_ts < $from_ts) {
                $is_scheduled_active = false;
            }
            if ($to_ts > 0 && $now_ts >= $to_ts) {
                $is_scheduled_active = false;
            }

            if ($is_scheduled_active) {
                $flash_price = (float) $flash_deal['price'];
                $reference_regular = null !== $regular_price && $regular_price > 0
                    ? $regular_price
                    : (null !== $price && $price > 0 ? $price : null);

                if (null === $reference_regular || $reference_regular <= 0 || $flash_price < $reference_regular) {
                    $sale_price = $flash_price;
                    $price = $flash_price;
                    if (null !== $reference_regular && $reference_regular > 0) {
                        $regular_price = $reference_regular;
                    }
                }
            }
        }

        return array(
            'price' => $price,
            'regular_price' => $regular_price,
            'sale_price' => $sale_price,
        );
    }

    private static function calculate_discount_percent(?float $regular_price, ?float $sale_price): ?int
    {
        if (null === $regular_price || null === $sale_price) {
            return null;
        }
        if ($regular_price <= 0 || $sale_price <= 0 || $sale_price >= $regular_price) {
            return null;
        }

        $percent = (int) round((($regular_price - $sale_price) / $regular_price) * 100);
        if ($percent <= 0) {
            return null;
        }

        return min(100, $percent);
    }

    /**
     * @return array<int, array<string, mixed>>
     */
    private static function build_category_payloads(int $product_id): array
    {
        $out = array();
        $terms = get_the_terms($product_id, 'product_cat');
        if (!$terms || is_wp_error($terms)) {
            return $out;
        }

        foreach ($terms as $term) {
            if (!is_object($term) || !isset($term->term_id)) {
                continue;
            }

            $out[] = array(
                'id' => (int) $term->term_id,
                'name' => isset($term->name) ? self::normalize_text(Lexi_Localization::term_name($term)) : '',
                'slug' => isset($term->slug) ? (string) $term->slug : '',
            );
        }

        return $out;
    }

    /**
     * @return array{
     *   price_min:?float,price_max:?float,
     *   regular_min:?float,regular_max:?float,
     *   sale_min:?float,sale_max:?float
     * }
     */
    private static function build_variable_price_ranges(WC_Product $product): array
    {
        $empty = array(
            'price_min' => null,
            'price_max' => null,
            'regular_min' => null,
            'regular_max' => null,
            'sale_min' => null,
            'sale_max' => null,
        );

        if (!($product instanceof WC_Product_Variable)) {
            return $empty;
        }

        $variation_prices = $product->get_variation_prices(true);
        if (!is_array($variation_prices)) {
            return $empty;
        }

        $parse_values = function (array $values): array {
            $parsed = array();
            foreach ($values as $raw) {
                $value = self::normalize_price_or_null($raw);
                if (null !== $value) {
                    $parsed[] = $value;
                }
            }
            return $parsed;
        };

        $price_values = isset($variation_prices['price']) && is_array($variation_prices['price'])
            ? $parse_values($variation_prices['price'])
            : array();
        $regular_values = isset($variation_prices['regular_price']) && is_array($variation_prices['regular_price'])
            ? $parse_values($variation_prices['regular_price'])
            : array();
        $sale_values = isset($variation_prices['sale_price']) && is_array($variation_prices['sale_price'])
            ? $parse_values($variation_prices['sale_price'])
            : array();

        return array(
            'price_min' => !empty($price_values) ? min($price_values) : null,
            'price_max' => !empty($price_values) ? max($price_values) : null,
            'regular_min' => !empty($regular_values) ? min($regular_values) : null,
            'regular_max' => !empty($regular_values) ? max($regular_values) : null,
            'sale_min' => !empty($sale_values) ? min($sale_values) : null,
            'sale_max' => !empty($sale_values) ? max($sale_values) : null,
        );
    }

    /**
     * @return array{
     *   stock_quantity:?int,total_in_stock:?int,variants_in_stock:?int,total_variants:?int
     * }
     */
    private static function build_stock_payload(WC_Product $product): array
    {
        $stock_quantity = $product->managing_stock() ? $product->get_stock_quantity() : null;
        $normalized_stock_quantity = is_numeric($stock_quantity) ? (int) $stock_quantity : null;

        $payload = array(
            'stock_quantity' => $normalized_stock_quantity,
            'total_in_stock' => null,
            'variants_in_stock' => null,
            'total_variants' => null,
        );

        if (!($product instanceof WC_Product_Variable)) {
            return $payload;
        }

        $children = $product->get_children();
        if (!is_array($children) || empty($children)) {
            return $payload;
        }

        $variants_in_stock = 0;
        $total_in_stock = 0;
        $total_variants = 0;

        foreach ($children as $variation_id) {
            $variation = wc_get_product((int) $variation_id);
            if (!$variation || !($variation instanceof WC_Product_Variation)) {
                continue;
            }
            if ('publish' !== get_post_status((int) $variation_id)) {
                continue;
            }

            $total_variants++;
            if ($variation->is_in_stock()) {
                $variants_in_stock++;
            }

            if ($variation->managing_stock()) {
                $qty = $variation->get_stock_quantity();
                if (is_numeric($qty) && (int) $qty > 0) {
                    $total_in_stock += (int) $qty;
                }
            }
        }

        $payload['variants_in_stock'] = $variants_in_stock;
        $payload['total_variants'] = $total_variants;
        $payload['total_in_stock'] = $total_in_stock > 0 ? $total_in_stock : 0;
        if (null === $payload['stock_quantity']) {
            $payload['stock_quantity'] = $payload['total_in_stock'];
        }

        return $payload;
    }

    /**
     * @return array<int, array<string, mixed>>
     */
    private static function build_product_attributes(WC_Product $product): array
    {
        $attributes = array();
        $raw_attributes = $product->get_attributes();
        if (!is_array($raw_attributes)) {
            return $attributes;
        }

        foreach ($raw_attributes as $attribute) {
            if (!$attribute instanceof WC_Product_Attribute) {
                continue;
            }

            $options = array();
            $option_labels = array();
            $attribute_name = (string) $attribute->get_name();
            if ($attribute->is_taxonomy()) {
                $terms = wc_get_product_terms($product->get_id(), $attribute_name, array('fields' => 'all'));
                foreach (is_array($terms) ? $terms : array() as $term) {
                    $options[] = self::normalize_text($term->name);
                    $option_labels[] = self::normalize_text(Lexi_Localization::term_name($term));
                }
            } else {
                foreach ($attribute->get_options() as $option) {
                    $options[] = self::normalize_text($option);
                    $option_labels[] = self::normalize_text(
                        Lexi_Localization::local_option_label($product, $attribute_name, (string) $option)
                    );
                }
            }

            $attributes[] = array(
                'name' => self::normalize_text(Lexi_Localization::attribute_label(
                    $product,
                    $attribute_name,
                    (string) wc_attribute_label($attribute_name)
                )),
                'slug' => $attribute_name,
                // Canonical values used for selection; show option_labels.
                'options' => $options,
                'option_labels' => $option_labels,
                'visible' => (bool) $attribute->get_visible(),
                'variation' => (bool) $attribute->get_variation(),
            );
        }

        return $attributes;
    }

    /**
     * @param array<int, array{pinned: bool, sort_order: int}>|null $order_map
     * @return array<string, mixed>
     */
    public static function format_product_for_api(WC_Product $product, ?int $context_term_id = null, ?array $order_map = null): array
    {
        $images = array();
        $card_images = array();
        $attachment_ids = $product->get_gallery_image_ids();
        $thumb_id = $product->get_image_id();

        if ($thumb_id) {
            array_unshift($attachment_ids, $thumb_id);
        }

        foreach (array_unique($attachment_ids) as $img_id) {
            $sizes = self::build_image_size_payload((int) $img_id);
            $src = isset($sizes['large']) && is_string($sizes['large'])
                ? $sizes['large']
                : (isset($sizes['medium']) && is_string($sizes['medium'])
                    ? $sizes['medium']
                    : (isset($sizes['thumb']) && is_string($sizes['thumb']) ? $sizes['thumb'] : ''));

            if ('' === trim($src)) {
                continue;
            }

            $images[] = array(
                'id' => (int) $img_id,
                'src' => $src,
                'thumb' => $sizes['thumb'],
                'medium' => $sizes['medium'],
                'large' => $sizes['large'],
                'alt' => self::normalize_text(Lexi_Localization::pick(
                    (string) (get_post_meta($img_id, '_wp_attachment_image_alt', true) ?: $product->get_name()),
                    $product->get_meta(Lexi_Localization::META_IMAGE_ALT)
                        ?: $product->get_meta(Lexi_Localization::META_NAME)
                )),
            );

            $card_url = isset($sizes['medium']) && is_string($sizes['medium'])
                ? $sizes['medium']
                : (isset($sizes['thumb']) && is_string($sizes['thumb'])
                    ? $sizes['thumb']
                    : (isset($sizes['large']) && is_string($sizes['large']) ? $sizes['large'] : ''));
            if ('' !== trim($card_url)) {
                $card_images[] = $card_url;
            }
        }

        $primary_image = array(
            'thumb' => null,
            'medium' => null,
            'large' => null,
        );
        if (!empty($images)) {
            $first = $images[0];
            $primary_image = array(
                'thumb' => isset($first['thumb']) && is_string($first['thumb']) ? $first['thumb'] : null,
                'medium' => isset($first['medium']) && is_string($first['medium']) ? $first['medium'] : null,
                'large' => isset($first['large']) && is_string($first['large']) ? $first['large'] : null,
            );
        }

        $featured_image = isset($primary_image['large']) && is_string($primary_image['large'])
            ? $primary_image['large']
            : (isset($primary_image['medium']) && is_string($primary_image['medium'])
                ? $primary_image['medium']
                : (isset($primary_image['thumb']) && is_string($primary_image['thumb']) ? $primary_image['thumb'] : null));
        $categories = self::build_category_payloads((int) $product->get_id());
        $category_ids = array_values(array_map('intval', wp_list_pluck($categories, 'id')));

        $prices = self::resolve_product_prices($product);
        $price = self::normalize_price_or_null($prices['price'] ?? null);
        $regular_price = self::normalize_price_or_null($prices['regular_price'] ?? null);
        $sale_price = self::normalize_price_or_null($prices['sale_price'] ?? null);

        if (null !== $sale_price && null !== $regular_price && $sale_price >= $regular_price) {
            $sale_price = null;
        }
        if (null === $price && null !== $sale_price) {
            $price = $sale_price;
        }
        if (null === $price && null !== $regular_price) {
            $price = $regular_price;
        }
        if (null === $regular_price && null !== $price) {
            $regular_price = $price;
        }

        $ranges = self::build_variable_price_ranges($product);
        if ($product instanceof WC_Product_Variable && null !== $ranges['price_min']) {
            $price = $ranges['price_min'];
        }
        if ($product instanceof WC_Product_Variable && null === $regular_price && null !== $ranges['regular_min']) {
            $regular_price = $ranges['regular_min'];
        }
        if ($product instanceof WC_Product_Variable && null === $sale_price && null !== $ranges['sale_min']) {
            $sale_price = $ranges['sale_min'];
        }
        $flash_prices = self::apply_flash_deal_prices($product, $price, $regular_price, $sale_price);
        $price = $flash_prices['price'];
        $regular_price = $flash_prices['regular_price'];
        $sale_price = $flash_prices['sale_price'];
        $flash_deal = self::get_flash_deal_meta($product);
        $sale_dates = self::effective_sale_dates($product);
        $date_on_sale_from = $sale_dates['from'];
        $date_on_sale_to = $sale_dates['to'];

        // Derived status for quick offers
        $now_ts = time();
        $deal_status = 'inactive';
        if ((bool) $flash_deal['active']) {
            if ($flash_deal['to_ts'] > 0 && $flash_deal['to_ts'] < $now_ts) {
                $deal_status = 'expired';
            } elseif ($flash_deal['from_ts'] > 0 && $flash_deal['from_ts'] > $now_ts) {
                $deal_status = 'scheduled';
            } else {
                $deal_status = 'active';
            }
        }

        $stock = self::build_stock_payload($product);
        $discount_percent = self::calculate_discount_percent($regular_price, $sale_price);

        $payload = array(
            // Stable contract core
            'id' => (int) $product->get_id(),
            'name' => self::normalize_text(Lexi_Localization::product_name($product)),
            'slug' => (string) $product->get_slug(),
            'type' => (string) $product->get_type(),
            'status' => (string) $product->get_status(),
            'sku' => (string) $product->get_sku(),
            'description' => self::normalize_text(wp_strip_all_tags(Lexi_Localization::product_description($product))),
            'short_description' => self::normalize_text(wp_strip_all_tags(Lexi_Localization::product_short_description($product))),
            'content_locale' => Lexi_Localization::current(),
            'translation_status' => Lexi_Localization::translation_status($product),
            'price' => $price,
            'regular_price' => $regular_price,
            'sale_price' => $sale_price,
            'currency' => (string) get_woocommerce_currency(),
            'discount_percent' => $discount_percent,
            'stock_status' => (string) $product->get_stock_status(),
            'stock_quantity' => $stock['stock_quantity'],
            'in_stock' => (bool) $product->is_in_stock(),
            'rating_avg' => (float) $product->get_average_rating(),
            'rating_count' => (int) $product->get_rating_count(),

            // Backward-compatible aliases already consumed by app
            'rating' => (float) $product->get_average_rating(),
            'reviews_count' => (int) $product->get_review_count(),

            // Media/categories
            'image' => $primary_image,
            'images' => $images,
            'card_images' => array_values(array_unique(array_values(array_filter($card_images, function ($url) {
                return is_string($url) && '' !== trim($url);
            })))),
            'featured_image' => $featured_image,
            'categories' => $categories,
            'category_ids' => $category_ids,

            // Variable helpers
            'price_min' => $ranges['price_min'],
            'price_max' => $ranges['price_max'],
            'regular_min' => $ranges['regular_min'],
            'regular_max' => $ranges['regular_max'],
            'sale_min' => $ranges['sale_min'],
            'sale_max' => $ranges['sale_max'],
            'total_in_stock' => $stock['total_in_stock'],
            'variants_in_stock' => $stock['variants_in_stock'],
            'total_variants' => $stock['total_variants'],

            // Extended commerce data
            'shipping_class_id' => $product->get_shipping_class_id() > 0 ? (int) $product->get_shipping_class_id() : null,
            'shipping_class' => (string) $product->get_shipping_class(),
            'tax_status' => (string) $product->get_tax_status(),
            'tax_class' => (string) $product->get_tax_class(),
            'attributes' => self::build_product_attributes($product),
            'variations' => self::extract_variations_for_api($product),

            'date_on_sale_from' => $date_on_sale_from,
            'date_on_sale_to' => $date_on_sale_to,
            'deal_status' => $deal_status,
            'created_at' => $product->get_date_created()
                ? $product->get_date_created()->format('c')
                : null,
            'wishlist_count' => self::get_wishlist_count_safe((int) $product->get_id()),
            'has_options' => $product->is_type('variable'),
            'has_variations' => $product->is_type('variable'),
            'variations_count' => $product->is_type('variable') ? count($product->get_children()) : 0,
            'attributes_count' => count($product->get_attributes()),
        );

        if (null !== $context_term_id && $context_term_id > 0) {
            $order = is_array($order_map) ? ($order_map[(int) $product->get_id()] ?? null) : null;
            $payload['pinned'] = is_array($order) ? (bool) ($order['pinned'] ?? false) : false;
            $payload['sort_order'] = is_array($order) ? (int) ($order['sort_order'] ?? 0) : null;
        }

        return $payload;
    }

    /**
     * Lightweight product formatter for listing endpoints.
     *
     * Keeps response keys backward-compatible while avoiding expensive
     * variation/attribute/gallery hydration used by detail endpoints.
     *
     * @param array<int, array{pinned: bool, sort_order: int}>|null $order_map
     * @return array<string, mixed>
     */
    public static function format_product_for_list_api(
        WC_Product $product,
        ?int $context_term_id = null,
        ?array $order_map = null
    ): array {
        $thumb_id = (int) $product->get_image_id();
        $primary_image = array(
            'thumb' => null,
            'medium' => null,
            'large' => null,
        );

        if ($thumb_id > 0) {
            $primary_image = self::build_image_size_payload($thumb_id);
        }

        $featured_image = isset($primary_image['medium']) && is_string($primary_image['medium']) && '' !== trim($primary_image['medium'])
            ? $primary_image['medium']
            : (
                isset($primary_image['thumb']) && is_string($primary_image['thumb']) && '' !== trim($primary_image['thumb'])
                    ? $primary_image['thumb']
                    : (
                        isset($primary_image['large']) && is_string($primary_image['large']) && '' !== trim($primary_image['large'])
                            ? $primary_image['large']
                            : null
                    )
            );

        $images = array();
        $card_images = array();
        if (is_string($featured_image) && '' !== trim($featured_image)) {
            $images[] = $featured_image;
            $card_images[] = $featured_image;
        }

        $gallery_ids = array_slice(array_values(array_map('intval', $product->get_gallery_image_ids())), 0, 2);
        foreach ($gallery_ids as $gallery_id) {
            if ($gallery_id <= 0) {
                continue;
            }

            $sizes = self::build_image_size_payload($gallery_id);
            $detail = isset($sizes['large']) && is_string($sizes['large']) && '' !== trim($sizes['large'])
                ? $sizes['large']
                : (
                    isset($sizes['medium']) && is_string($sizes['medium']) && '' !== trim($sizes['medium'])
                        ? $sizes['medium']
                        : (
                            isset($sizes['thumb']) && is_string($sizes['thumb']) && '' !== trim($sizes['thumb'])
                                ? $sizes['thumb']
                                : null
                        )
                );
            $card = isset($sizes['medium']) && is_string($sizes['medium']) && '' !== trim($sizes['medium'])
                ? $sizes['medium']
                : (
                    isset($sizes['thumb']) && is_string($sizes['thumb']) && '' !== trim($sizes['thumb'])
                        ? $sizes['thumb']
                        : $detail
                );

            if (is_string($detail) && '' !== trim($detail)) {
                $images[] = $detail;
            }
            if (is_string($card) && '' !== trim($card)) {
                $card_images[] = $card;
            }
        }

        $images = array_values(array_unique(array_values(array_filter($images, function ($url) {
            return is_string($url) && '' !== trim($url);
        }))));
        $card_images = array_values(array_unique(array_values(array_filter($card_images, function ($url) {
            return is_string($url) && '' !== trim($url);
        }))));

        $categories = self::build_category_payloads((int) $product->get_id());
        $category_ids = array_values(array_map('intval', wp_list_pluck($categories, 'id')));

        $prices = self::resolve_product_prices($product);
        $price = self::normalize_price_or_null($prices['price'] ?? null);
        $regular_price = self::normalize_price_or_null($prices['regular_price'] ?? null);
        $sale_price = self::normalize_price_or_null($prices['sale_price'] ?? null);

        if (null !== $sale_price && null !== $regular_price && $sale_price >= $regular_price) {
            $sale_price = null;
        }
        if (null === $price && null !== $sale_price) {
            $price = $sale_price;
        }
        if (null === $price && null !== $regular_price) {
            $price = $regular_price;
        }
        if (null === $regular_price && null !== $price) {
            $regular_price = $price;
        }
        $flash_prices = self::apply_flash_deal_prices($product, $price, $regular_price, $sale_price);
        $price = $flash_prices['price'];
        $regular_price = $flash_prices['regular_price'];
        $sale_price = $flash_prices['sale_price'];
        $flash_deal = self::get_flash_deal_meta($product);
        $sale_dates = self::effective_sale_dates($product);
        $date_on_sale_from = $sale_dates['from'];
        $date_on_sale_to = $sale_dates['to'];

        // Derived status for quick offers
        $now_ts = time();
        $deal_status = 'inactive';
        if ((bool) $flash_deal['active']) {
            if ($flash_deal['to_ts'] > 0 && $flash_deal['to_ts'] < $now_ts) {
                $deal_status = 'expired';
            } elseif ($flash_deal['from_ts'] > 0 && $flash_deal['from_ts'] > $now_ts) {
                $deal_status = 'scheduled';
            } else {
                $deal_status = 'active';
            }
        }

        $short_description = self::normalize_text(wp_strip_all_tags(Lexi_Localization::product_short_description($product)));
        $description = self::normalize_text(wp_strip_all_tags(Lexi_Localization::product_description($product)));

        if (function_exists('mb_substr') && mb_strlen($description) > 320) {
            $description = (string) mb_substr($description, 0, 320);
        } elseif (strlen($description) > 320) {
            $description = substr($description, 0, 320);
        }

        $payload = array(
            'id' => (int) $product->get_id(),
            'name' => self::normalize_text(Lexi_Localization::product_name($product)),
            'content_locale' => Lexi_Localization::current(),
            'slug' => (string) $product->get_slug(),
            'type' => (string) $product->get_type(),
            'status' => (string) $product->get_status(),
            'price' => $price,
            'regular_price' => $regular_price,
            'sale_price' => $sale_price,
            'stock_status' => (string) $product->get_stock_status(),
            'in_stock' => (bool) $product->is_in_stock(),
            'rating' => (float) $product->get_average_rating(),
            'reviews_count' => (int) $product->get_review_count(),
            'short_description' => $short_description,
            'description' => $description,
            'image' => $primary_image,
            'featured_image' => $featured_image,
            'images' => $images,
            'card_images' => $card_images,
            'categories' => $categories,
            'category_ids' => $category_ids,
            'date_on_sale_from' => $date_on_sale_from,
            'date_on_sale_to' => $date_on_sale_to,
            'deal_status' => $deal_status,
            'created_at' => $product->get_date_created() ? $product->get_date_created()->format('c') : null,
            'wishlist_count' => self::get_wishlist_count_safe((int) $product->get_id()),
            'total_sales' => (int) $product->get_total_sales(),
            'has_options' => $product->is_type('variable'),
            'has_variations' => $product->is_type('variable'),
            'variations_count' => $product->is_type('variable') ? count($product->get_children()) : 0,
            'attributes_count' => count($product->get_attributes()),
        );

        if (null !== $context_term_id && $context_term_id > 0) {
            $order = is_array($order_map) ? ($order_map[(int) $product->get_id()] ?? null) : null;
            $payload['pinned'] = is_array($order) ? (bool) ($order['pinned'] ?? false) : false;
            $payload['sort_order'] = is_array($order) ? (int) ($order['sort_order'] ?? 0) : null;
        }

        return $payload;
    }

    /**
     * Return normalized color variations for variable products.
     *
     * @return array<int, array<string, mixed>>
     */
    private static function extract_variations_for_api(WC_Product $product): array
    {
        if (!$product->is_type('variable') || !($product instanceof WC_Product_Variable)) {
            return array();
        }

        $result = array();
        $children = $product->get_children();
        foreach ($children as $variation_id) {
            $variation = wc_get_product((int) $variation_id);
            if (!$variation || !($variation instanceof WC_Product_Variation)) {
                continue;
            }

            if ('publish' !== get_post_status((int) $variation_id)) {
                continue;
            }

            $raw_attributes = $variation->get_attributes();
            $label_parts = array();
            $color_value = '';
            $color_display = '';

            foreach ($raw_attributes as $attr_key => $attr_value) {
                $value = trim((string) $attr_value);
                if ('' === $value) {
                    continue;
                }

                // If this is a taxonomy attribute (starts with pa_), we need to get the term name.
                $display = '';
                if (taxonomy_exists($attr_key)) {
                    $term = get_term_by('slug', $value, $attr_key);
                    if ($term && !is_wp_error($term)) {
                        $value = $term->name;
                        $display = Lexi_Localization::term_name($term);
                    }
                }
                if ('' === $display) {
                    $display = Lexi_Localization::local_option_label($product, (string) $attr_key, $value);
                }

                // Get the human-readable attribute label (e.g., "pa_color" -> "Color")
                $attr_label = Lexi_Localization::attribute_label(
                    $product,
                    (string) $attr_key,
                    (string) wc_attribute_label($attr_key, $variation)
                );

                if (false !== stripos((string) $attr_key, 'color') || false !== stripos((string) $attr_key, 'لون')) {
                    $color_value = $value;
                    $color_display = $display;
                }

                if ('' !== $attr_label && '' !== $display) {
                    $label_parts[] = $attr_label . ': ' . $display;
                } else if ('' !== $display) {
                    $label_parts[] = $display;
                }
            }

            $label = '';
            if (!empty($label_parts)) {
                $label = implode(' - ', $label_parts);
            }

            if ('' === $label) {
                $label = (string) $variation->get_name();
            }

            $prices = self::resolve_product_prices($variation);
            $price = self::normalize_price_or_null($prices['price'] ?? null);
            $regular_price = self::normalize_price_or_null($prices['regular_price'] ?? null);
            $sale_price = self::normalize_price_or_null($prices['sale_price'] ?? null);
            if (null !== $sale_price && null !== $regular_price && $sale_price >= $regular_price) {
                $sale_price = null;
            }
            if (null === $price && null !== $sale_price) {
                $price = $sale_price;
            }
            if (null === $price && null !== $regular_price) {
                $price = $regular_price;
            }
            if (null === $regular_price && null !== $price) {
                $regular_price = $price;
            }

            $image_url = '';

            $image_id = (int) $variation->get_image_id();
            if ($image_id <= 0) {
                $image_id = (int) $product->get_image_id();
            }
            if ($image_id > 0) {
                $raw = wp_get_attachment_image_url($image_id, 'woocommerce_single');
                if ($raw) {
                    $image_url = self::normalize_image_url((string) $raw);
                }
            }

            $result[] = array(
                'id' => (int) $variation->get_id(),
                'label' => $label,
                'color' => $color_value,
                'color_label' => $color_display,
                'price' => $price,
                'regular_price' => $regular_price,
                'sale_price' => $sale_price,
                'discount_percent' => self::calculate_discount_percent($regular_price, $sale_price),
                'in_stock' => (bool) $variation->is_in_stock(),
                'stock_status' => (string) $variation->get_stock_status(),
                'stock_quantity' => $variation->managing_stock() ? (int) ($variation->get_stock_quantity() ?? 0) : null,
                'image_url' => $image_url,
            );
        }

        return $result;
    }

    /**
     * @return array<int, array<string, mixed>>
     */
    public static function get_home_sections(bool $only_active = true): array
    {
        global $wpdb;

        $table = self::home_sections_table();
        $where = $only_active ? 'WHERE is_active = 1' : '';

        $rows = $wpdb->get_results(
            // All columns: title_en may not exist until the upgrade has run.
            "SELECT *
             FROM {$table}
             {$where}
             ORDER BY sort_order ASC, id ASC",
            ARRAY_A
        );

        if (!is_array($rows)) {
            return array();
        }

        $sections = array();
        foreach ($rows as $row) {
            if (!is_array($row)) {
                continue;
            }

            $sections[] = array(
                'id' => (int) ($row['id'] ?? 0),
                'title_ar' => self::normalize_text($row['title_ar'] ?? ''),
                'subtitle_ar' => self::normalize_text($row['subtitle_ar'] ?? ''),
                'title_en' => self::normalize_text($row['title_en'] ?? ''),
                'subtitle_en' => self::normalize_text($row['subtitle_en'] ?? ''),
                'type' => self::normalize_section_type((string) ($row['type'] ?? 'manual_products')),
                'layout' => sanitize_key((string) ($row['layout'] ?? '')),
                'show_view_all' => ((int) ($row['show_view_all'] ?? 0)) === 1,
                'view_all_url' => self::normalize_home_ad_banner_link((string) ($row['view_all_url'] ?? '')),
                'icon' => sanitize_key((string) ($row['icon'] ?? '')),
                'background_color' => self::normalize_argb_hex((string) ($row['background_color'] ?? ''), ''),
                'accent_color' => self::normalize_argb_hex((string) ($row['accent_color'] ?? ''), ''),
                'term_id' => isset($row['term_id']) ? (int) $row['term_id'] : null,
                'sort_order' => (int) ($row['sort_order'] ?? 0),
                'is_active' => ((int) ($row['is_active'] ?? 0)) === 1,
                'created_at' => (string) ($row['created_at'] ?? ''),
                'updated_at' => (string) ($row['updated_at'] ?? ''),
            );
        }

        return $sections;
    }

    /**
     * @return array<int, array<string, mixed>>
     */
    public static function get_home_section_items(int $section_id): array
    {
        global $wpdb;

        if ($section_id <= 0) {
            return array();
        }

        $table = self::home_section_items_table();

        $rows = $wpdb->get_results(
            $wpdb->prepare(
                "SELECT id, section_id, product_id, sort_order, pinned, created_at, updated_at
                 FROM {$table}
                 WHERE section_id = %d
                 ORDER BY pinned DESC, sort_order ASC, id ASC",
                $section_id
            ),
            ARRAY_A
        );

        if (!is_array($rows)) {
            return array();
        }

        $items = array();
        foreach ($rows as $row) {
            if (!is_array($row)) {
                continue;
            }

            $items[] = array(
                'id' => (int) ($row['id'] ?? 0),
                'section_id' => (int) ($row['section_id'] ?? 0),
                'product_id' => (int) ($row['product_id'] ?? 0),
                'sort_order' => (int) ($row['sort_order'] ?? 0),
                'pinned' => ((int) ($row['pinned'] ?? 0)) === 1,
                'created_at' => (string) ($row['created_at'] ?? ''),
                'updated_at' => (string) ($row['updated_at'] ?? ''),
            );
        }

        return $items;
    }

    public static function normalize_section_type(string $type): string
    {
        $type = strtolower(trim($type));
        $allowed = array(
            'manual_products',
            'category',
            'on_sale',
            'newest',
            'top_rated',
            'flash_deals',
            'hero_banner',
            'featured_picks',
            'new_arrivals',
            'best_sellers',
            'trending',
            'brand_rail',
            'promo_tiles',
            'product_discovery_tabs',
        );

        return in_array($type, $allowed, true) ? $type : 'manual_products';
    }

    /**
     * @return array<int, array<string, mixed>>
     */
    public static function get_home_ad_banners(bool $only_active = true): array
    {
        $raw = get_option(self::OPTION_HOME_AD_BANNERS, array());

        if (is_string($raw)) {
            $decoded = json_decode($raw, true);
            if (is_array($decoded)) {
                $raw = $decoded;
            }
        }

        if (!is_array($raw)) {
            return array();
        }

        $items = array();
        foreach ($raw as $index => $item) {
            if (!is_array($item)) {
                continue;
            }

            $normalized = self::normalize_home_ad_banner_row($item, $index + 1);
            if ('' === (string) ($normalized['image_url'] ?? '')) {
                continue;
            }

            if ($only_active && empty($normalized['is_active'])) {
                continue;
            }

            $items[] = $normalized;
        }

        usort($items, function ($a, $b) {
            $a_order = isset($a['sort_order']) ? (int) $a['sort_order'] : 0;
            $b_order = isset($b['sort_order']) ? (int) $b['sort_order'] : 0;
            if ($a_order === $b_order) {
                return strcmp((string) ($a['id'] ?? ''), (string) ($b['id'] ?? ''));
            }
            return $a_order <=> $b_order;
        });

        return array_values($items);
    }

    /**
     * @param array<int, array<string, mixed>> $items
     * @return array<int, array<string, mixed>>
     */
    /**
     * Save home ad banners, validating that each banner has an image.
     *
     * @param array $items Banners list.
     * @return array|WP_Error Normalized banners or WP_Error on validation failure.
     */
    public static function save_home_ad_banners(array $items)
    {
        $items = self::keep_banner_translations($items);

        $normalized_items = array();
        foreach ($items as $index => $item) {
            if (!is_array($item)) {
                continue;
            }

            $normalized = self::normalize_home_ad_banner_row($item, $index + 1);
            if ('' === (string) ($normalized['image_url'] ?? '')) {
                return new WP_Error(
                    'banner_image_required',
                    'صورة البانر مطلوبة قبل الحفظ.'
                );
            }

            $normalized_items[] = $normalized;
        }

        usort($normalized_items, function ($a, $b) {
            $a_order = isset($a['sort_order']) ? (int) $a['sort_order'] : 0;
            $b_order = isset($b['sort_order']) ? (int) $b['sort_order'] : 0;
            if ($a_order === $b_order) {
                return strcmp((string) ($a['id'] ?? ''), (string) ($b['id'] ?? ''));
            }
            return $a_order <=> $b_order;
        });

        $normalized_items = array_values($normalized_items);
        update_option(self::OPTION_HOME_AD_BANNERS, $normalized_items, false);

        $stored = get_option(self::OPTION_HOME_AD_BANNERS, array());
        if (!is_array($stored) || count($stored) !== count($normalized_items)) {
            return new WP_Error(
                'banner_save_verification_failed',
                'تم تنفيذ الحفظ لكن عدد البانرات المخزن لا يطابق العدد المطلوب.'
            );
        }

        return $normalized_items;
    }

    /**
     * @param array<string, mixed> $item
     * @return array<string, mixed>
     */
    /** Editors that do not know the English fields must not erase them. */
    private static function keep_banner_translations(array $items): array
    {
        $existing = array();
        foreach (self::get_home_ad_banners(false) as $banner) {
            $existing[(string) ($banner['id'] ?? '')] = $banner;
        }

        foreach ($items as $index => $item) {
            if (!is_array($item)) {
                continue;
            }
            $old = $existing[(string) ($item['id'] ?? '')] ?? array();
            foreach (array('title_en', 'subtitle_en', 'badge_en', 'cta_text_en', 'image_url_en') as $key) {
                if (!array_key_exists($key, $item) && !empty($old[$key])) {
                    $items[$index][$key] = $old[$key];
                }
            }
        }

        return $items;
    }

    private static function normalize_home_ad_banner_row(array $item, int $fallback_sort_order = 0): array
    {
        $id = '';
        if (isset($item['id'])) {
            $id = sanitize_key((string) $item['id']);
        }
        if ('' === $id) {
            $id = sanitize_key((string) wp_generate_uuid4());
        }

        $image_url = self::normalize_image_url((string) ($item['image_url'] ?? ''));
        $link_url = self::normalize_home_ad_banner_link((string) ($item['link_url'] ?? ''));
        $cta_text = self::normalize_text($item['cta_text'] ?? '');
        if ('' === $cta_text) {
            $cta_text = "\u{062a}\u{0633}\u{0648}\u{0642} \u{0627}\u{0644}\u{0622}\u{0646}";
        }

        $sort_order = isset($item['sort_order']) ? (int) $item['sort_order'] : $fallback_sort_order;
        if ($sort_order < 0) {
            $sort_order = 0;
        }

        return array(
            'id' => $id,
            'image_url' => $image_url,
            'link_url' => $link_url,
            'title_ar' => self::normalize_text($item['title_ar'] ?? ''),
            'subtitle_ar' => self::normalize_text($item['subtitle_ar'] ?? ''),
            'title_en' => self::normalize_text($item['title_en'] ?? ''),
            'subtitle_en' => self::normalize_text($item['subtitle_en'] ?? ''),
            'badge_en' => self::normalize_text($item['badge_en'] ?? ''),
            'cta_text_en' => self::normalize_text($item['cta_text_en'] ?? ''),
            'image_url_en' => self::normalize_image_url((string) ($item['image_url_en'] ?? '')),
            'badge' => self::normalize_text($item['badge'] ?? ''),
            'is_active' => self::bool_int($item['is_active'] ?? true) === 1,
            'sort_order' => $sort_order,
            'gradient_start' => self::normalize_argb_hex((string) ($item['gradient_start'] ?? ''), 'FF131313'),
            'gradient_end' => self::normalize_argb_hex((string) ($item['gradient_end'] ?? ''), 'FF2A2417'),
            'cta_text' => $cta_text,
            'text_color' => self::normalize_argb_hex((string) ($item['text_color'] ?? ($item['text_color_hex'] ?? '')), 'FFFFFFFF'),
            'badge_color' => self::normalize_argb_hex((string) ($item['badge_color'] ?? ($item['badge_color_hex'] ?? '')), 'FFFACB21'),
            'show_overlay' => self::bool_int($item['show_overlay'] ?? true) === 1,
            'show_title' => self::bool_int($item['show_title'] ?? true) === 1,
            'show_subtitle' => self::bool_int($item['show_subtitle'] ?? true) === 1,
            'show_cta' => self::bool_int($item['show_cta'] ?? true) === 1,
            'show_badge' => self::bool_int($item['show_badge'] ?? true) === 1,
            'show_scrim' => self::bool_int($item['show_scrim'] ?? true) === 1,
        );
    }

    public static function normalize_argb_hex($value, string $default = ''): string
    {
        $raw = strtoupper(trim((string) $value));
        $raw = ltrim($raw, '#');

        if (preg_match('/^[0-9A-F]{6}$/', $raw)) {
            return 'FF' . $raw;
        }

        if (preg_match('/^[0-9A-F]{8}$/', $raw)) {
            return $raw;
        }

        return $default;
    }

    private static function normalize_home_ad_banner_link(string $url): string
    {
        $url = trim($url);
        if ('' === $url) {
            return '';
        }

        // Keep app-internal links as relative paths (e.g. /deals, /categories/3/products).
        if (0 === strpos($url, '/')) {
            return $url;
        }

        if (0 === strpos($url, '//')) {
            $url = 'https:' . $url;
        }

        if (0 === strpos($url, 'http://')) {
            $url = 'https://' . substr($url, 7);
        }

        if (0 === strpos($url, 'https://')) {
            return esc_url_raw($url);
        }

        return '';
    }

    /**
     * True when product has a valid sell price (> 0).
     */
    public static function has_display_price(WC_Product $product): bool
    {
        $prices = self::resolve_product_prices($product);
        $price = self::normalize_price_or_null($prices['price'] ?? null);
        if (null !== $price && $price > 0) {
            return true;
        }

        if ($product instanceof WC_Product_Variable) {
            $ranges = self::build_variable_price_ranges($product);
            return null !== $ranges['price_min'] && $ranges['price_min'] > 0;
        }

        return false;
    }

    /**
     * @param array<string, mixed> $section
     * @return array<int, array<string, mixed>>
     */
    public static function resolve_products_for_section(array $section, int $limit = 12, bool $exclude_unpriced = true): array
    {
        $limit = max(1, min(50, $limit));
        $section_id = (int) ($section['id'] ?? 0);
        $type = self::normalize_section_type((string) ($section['type'] ?? 'manual_products'));

        // 1. Always prioritize manual items if they exist for this section ID
        if ($section_id > 0) {
            $manual_items = self::get_home_section_items($section_id);
            if (!empty($manual_items)) {
                $ids = array_values(array_filter(array_map(function ($row) {
                    return isset($row['product_id']) ? (int) $row['product_id'] : 0;
                }, $manual_items)));

                if (!empty($ids)) {
                    // Manual selection found, use it and ignore dynamic logic
                    if (count($ids) > $limit) {
                        $ids = array_slice($ids, 0, $limit);
                    }

                    $products = self::get_products_by_ids($ids);
                    $result = array();
                    foreach ($ids as $id) {
                        if (!isset($products[$id])) {
                            continue;
                        }
                        if ($exclude_unpriced && !self::has_display_price($products[$id])) {
                            continue;
                        }
                        $result[] = self::format_product_for_list_api($products[$id]);
                    }
                    return $result;
                }
            }
        }

        // 2. Fall back to dynamic logic if no manual items defined
        if ('category' === $type) {
            $term_id = isset($section['term_id']) ? (int) $section['term_id'] : 0;
            if ($term_id <= 0) {
                return array();
            }

            $ids = self::get_manual_sorted_product_ids_for_category($term_id);
            if (empty($ids)) {
                return array();
            }

            $ids = array_slice($ids, 0, $limit);
            $products = self::get_products_by_ids($ids);
            $order_map = self::get_category_order_map($term_id);

            $result = array();
            foreach ($ids as $id) {
                if (!isset($products[$id])) {
                    continue;
                }
                if ($exclude_unpriced && !self::has_display_price($products[$id])) {
                    continue;
                }
                $result[] = self::format_product_for_list_api($products[$id], $term_id, $order_map);
            }
            return $result;
        }

        $query_args = array(
            'post_type' => 'product',
            'post_status' => 'publish',
            'posts_per_page' => $limit,
            'fields' => 'ids',
            'ignore_sticky_posts' => true,
        );

        if ($exclude_unpriced) {
            $query_args['meta_query'] = array( // phpcs:ignore
                array(
                    'key' => '_price',
                    'value' => 0,
                    'compare' => '>',
                    'type' => 'NUMERIC',
                ),
            );
        }

        if ('newest' === $type || 'new_arrivals' === $type) {
            $query_args['orderby'] = 'date';
            $query_args['order'] = 'DESC';
        } elseif ('best_sellers' === $type) {
            $query_args['meta_key'] = 'total_sales';
            $query_args['orderby'] = 'meta_value_num';
            $query_args['order'] = 'DESC';
        } elseif ('trending' === $type) {
            $query_args['meta_key'] = 'total_sales';
            $query_args['orderby'] = array(
                'meta_value_num' => 'DESC',
                'date' => 'DESC',
            );
        } elseif ('top_rated' === $type) {
            $query_args['meta_key'] = '_wc_average_rating';
            $query_args['orderby'] = 'meta_value_num';
            $query_args['order'] = 'DESC';
        } elseif ('flash_deals' === $type) {
            $flash_ids = self::get_active_flash_deal_ids(false);
            if (empty($flash_ids)) {
                return array();
            }

            $query_args['post__in'] = $flash_ids;
            $query_args['orderby'] = 'date';
            $query_args['order'] = 'DESC';
        } elseif ('on_sale' === $type) {
            $sale_ids = wc_get_product_ids_on_sale();
            $sale_ids = array_values(array_filter(array_map('intval', is_array($sale_ids) ? $sale_ids : array())));
            if (empty($sale_ids)) {
                return array();
            }

            $query_args['post__in'] = $sale_ids;
            $query_args['orderby'] = 'date';
            $query_args['order'] = 'DESC';
        }

        $query = new WP_Query($query_args);
        if (!is_array($query->posts)) {
            return array();
        }

        $result = array();
        foreach ($query->posts as $post_id) {
            $product = wc_get_product((int) $post_id);
            if (!$product instanceof WC_Product) {
                continue;
            }
            if ($exclude_unpriced && !self::has_display_price($product)) {
                continue;
            }
            $result[] = self::format_product_for_list_api($product);
        }

        return $result;
    }

    public static function product_summary(int $product_id): ?array
    {
        $product = wc_get_product($product_id);
        if (!$product instanceof WC_Product) {
            return null;
        }
        if ('publish' !== get_post_status($product_id)) {
            return null;
        }

        $image = array(
            'thumb' => null,
            'medium' => null,
            'large' => null,
        );
        $image_url = '';
        $thumb_id = $product->get_image_id();
        if ($thumb_id) {
            $image = self::build_image_size_payload((int) $thumb_id);
            $image_url = isset($image['medium']) && is_string($image['medium'])
                ? $image['medium']
                : (isset($image['thumb']) && is_string($image['thumb'])
                    ? $image['thumb']
                    : (isset($image['large']) && is_string($image['large']) ? $image['large'] : ''));
        }

        return array(
            'id' => (int) $product->get_id(),
            'name' => self::normalize_text($product->get_name()),
            'image' => $image,
            'image_url' => $image_url,
            'price' => (float) ((self::resolve_product_prices($product))['price'] ?? 0.0),
            'in_stock' => (bool) $product->is_in_stock(),
        );
    }

    /**
     * @return array<int, int>
     */
    public static function get_active_flash_deal_ids(bool $include_upcoming = false): array
    {
        if (class_exists('Lexi_Quick_Offers') && is_callable(array('Lexi_Quick_Offers', 'expire_offers'))) {
            Lexi_Quick_Offers::expire_offers();
        }

        $meta_query_args = array(
            'post_type' => 'product',
            'post_status' => 'publish',
            'posts_per_page' => -1,
            'fields' => 'ids',
            'meta_query' => array(
                array(
                    'key' => '_lexi_flash_deal_active',
                    'value' => 'yes',
                    'compare' => '=',
                ),
            ),
        );
        $meta_query = new WP_Query($meta_query_args);

        $sale_ids = wc_get_product_ids_on_sale();
        $sale_ids = array_values(array_filter(array_map('intval', is_array($sale_ids) ? $sale_ids : array())));

        $candidate_ids = array();
        if (is_array($meta_query->posts)) {
            $candidate_ids = array_merge($candidate_ids, array_map('intval', $meta_query->posts));
        }
        if (!empty($sale_ids)) {
            $candidate_ids = array_merge($candidate_ids, $sale_ids);
        }
        $candidate_ids = array_values(array_unique(array_filter(array_map('intval', $candidate_ids))));

        $now_ts = time();
        $ids = array();

        if (empty($candidate_ids)) {
            return $ids;
        }

        foreach ($candidate_ids as $raw_id) {
            $product_id = (int) $raw_id;
            if ($product_id <= 0) {
                continue;
            }

            $product = wc_get_product($product_id);
            if ($product instanceof WC_Product_Variation) {
                $product_id = (int) $product->get_parent_id();
                $product = wc_get_product($product_id);
            }
            if (!$product instanceof WC_Product) {
                continue;
            }

            if (!self::is_flash_deal_valid_for_time($product, $now_ts, $include_upcoming)) {
                continue;
            }

            $ids[] = $product_id;
        }

        return array_values(array_unique(array_map('intval', $ids)));
    }

    /**
     * Get products with valid flash deals.
     *
     * @param bool $include_upcoming When true, include upcoming (not-yet-started) deals.
     * @return array<int, array<string, mixed>>
     */
    public static function get_flash_deals(bool $include_upcoming = true): array
    {
        $ids = self::get_active_flash_deal_ids($include_upcoming);
        if (empty($ids)) {
            return array();
        }

        $products = self::get_products_by_ids($ids);
        $result = array();
        foreach ($ids as $product_id) {
            if (!isset($products[$product_id])) {
                continue;
            }
            $result[] = self::format_product_for_api($products[$product_id]);
        }

        return $result;
    }

    /**
     * Build a stable cache token that changes when a Lexi flash deal crosses
     * its scheduled start/end boundary.
     */
    public static function flash_deals_cache_token(): string
    {
        // Saving a product bumps the content version, so the scan is only
        // repeated after a change, at a schedule boundary, or after a minute.
        $cache_key = 'lexi_flash_token_' . (int) get_option('lexi_home_content_version', 1);
        $cached = get_transient($cache_key);
        if (is_array($cached) && time() < (int) ($cached['until'] ?? 0)) {
            return (string) ($cached['token'] ?? 'none');
        }

        $until = time() + 60;
        $token = self::compute_flash_deals_token($until);
        set_transient($cache_key, array('token' => $token, 'until' => $until), 60);

        return $token;
    }

    /** @param int $until Lowered to the next start or end of a deal. */
    private static function compute_flash_deals_token(int &$until): string
    {
        $query = new WP_Query(array(
            'post_type' => 'product',
            'post_status' => 'publish',
            'posts_per_page' => -1,
            'fields' => 'ids',
            'no_found_rows' => true,
            'meta_query' => array(
                array(
                    'key' => '_lexi_flash_deal_active',
                    'value' => 'yes',
                    'compare' => '=',
                ),
            ),
        ));

        $ids = is_array($query->posts) ? array_values(array_filter(array_map('intval', $query->posts))) : array();
        if (empty($ids)) {
            return 'none';
        }

        $now_ts = time();
        $parts = array();

        foreach ($ids as $product_id) {
            if ($product_id <= 0) {
                continue;
            }

            $from_ts = max(0, (int) get_post_meta($product_id, '_lexi_flash_deal_from_ts', true));
            $to_ts = max(0, (int) get_post_meta($product_id, '_lexi_flash_deal_to_ts', true));
            if ($to_ts > 0 && $to_ts <= $now_ts) {
                continue;
            }

            $state = ($from_ts > 0 && $from_ts > $now_ts) ? 'upcoming' : 'active';
            foreach (array($from_ts, $to_ts) as $boundary) {
                if ($boundary > $now_ts) {
                    $until = min($until, $boundary);
                }
            }
            $price = (string) get_post_meta($product_id, '_lexi_flash_deal_price', true);
            $parts[] = implode(':', array($product_id, $state, $from_ts, $to_ts, $price));
        }

        if (empty($parts)) {
            return 'none';
        }

        sort($parts, SORT_STRING);
        return md5(implode('|', $parts));
    }

    /**
     * Flush public products list transients so merchandising changes appear
     * immediately in storefront listing endpoints.
     */
    public static function invalidate_products_list_cache(): void
    {
        self::delete_products_list_transients();

        delete_transient('lexi_home_sections');
        delete_transient('lexi_product_discovery_tabs');
        delete_transient('lexi_home_payload');

        self::bump_home_version();
    }

    /**
     * Lightweight product-change path used inside WooCommerce save hooks.
     */
    public static function mark_products_list_cache_dirty(int $product_id = 0, string $source_hook = ''): void
    {
        self::bump_home_version(false);

        if (defined('LEXI_PERFORMANCE_LOG') && LEXI_PERFORMANCE_LOG) {
            error_log(sprintf(
                '[Lexi Performance] event=product_cache_marked_dirty product_id=%d hook=%s',
                max(0, $product_id),
                sanitize_key($source_hook)
            ));
        }
    }

    /**
     * Run expensive product-list cleanup and silent FCM after the save request.
     *
     * @param array<string,mixed> $pending
     * @return array<string,mixed>
     */
    public static function process_deferred_products_list_cache_refresh(array $pending = array()): array
    {
        $started_at = microtime(true);
        $deleted_prefixes = self::delete_products_list_transients();

        delete_transient('lexi_home_sections');
        delete_transient('lexi_product_discovery_tabs');
        delete_transient('lexi_home_payload');

        $push = self::maybe_send_fcm_home_update();
        $products = isset($pending['products']) && is_array($pending['products']) ? $pending['products'] : array();

        return array(
            'products_count' => count($products),
            'deleted_prefixes' => $deleted_prefixes,
            'push_status' => (string) ($push['provider_status'] ?? 'skipped'),
            'duration_ms' => (int) round((microtime(true) - $started_at) * 1000),
        );
    }

    private static function delete_products_list_transients(): int
    {
        $prefixes = array(
            '_transient_lexi_products_list_v5_',
            '_transient_timeout_lexi_products_list_v5_',
            '_transient_lexi_products_list_v4_',
            '_transient_timeout_lexi_products_list_v4_',
            '_transient_lexi_products_list_v3_',
            '_transient_timeout_lexi_products_list_v3_',
            '_transient_lexi_home_sections_v2_',
            '_transient_timeout_lexi_home_sections_v2_',
            '_transient_lexi_categories_list_v2_',
            '_transient_timeout_lexi_categories_list_v2_',
            '_transient_lexi_home_sections_',
            '_transient_timeout_lexi_home_sections_',
            '_transient_lexi_product_discovery_tabs_',
            '_transient_timeout_lexi_product_discovery_tabs_',
            '_transient_lexi_home_payload_',
            '_transient_timeout_lexi_home_payload_',
        );

        return self::delete_transients_with_prefixes($prefixes);
    }

    /**
     * Bump home content version and send update notification.
     */
    public static function bump_home_version(bool $send_notification = true): void
    {
        $old_version = (int) get_option('lexi_home_content_version', 1);
        update_option('lexi_home_content_version', $old_version + 1, false);
        update_option('lexi_home_content_version_time', time(), false);

        if ($send_notification) {
            self::maybe_send_fcm_home_update();
        }
    }

    /**
     * Flush public shipping transients so checkout picks city/rate updates
     * immediately instead of waiting for TTL expiry.
     */
    public static function invalidate_shipping_cache(): void
    {
        Lexi_Localization::delete_transient_all('lexi_shipping_cities_v1');
        self::delete_transients_with_prefixes(array(
            '_transient_lexi_shipping_rate_v1_',
            '_transient_timeout_lexi_shipping_rate_v1_',
        ));
    }

    /**
     * Clear the narrow caches affected by product category ordering changes.
     */
    public static function invalidate_category_ordering_cache(): void
    {
        if (function_exists('clean_taxonomy_cache')) {
            clean_taxonomy_cache('product_cat');
        }

        delete_transient('lexi_categories_page_slugs_v1');
        self::invalidate_products_list_cache();
    }

    /**
     * @param array<int, string> $prefixes
     */
    private static function delete_transients_with_prefixes(array $prefixes): int
    {
        global $wpdb;
        $deleted = 0;

        // Prefix deletes only reach transients stored in wp_options. With an
        // object cache they live elsewhere, so retire them by epoch as well.
        Lexi_Localization::bump_cache_epoch();

        foreach ($prefixes as $prefix) {
            $safe_prefix = trim((string) $prefix);
            if ('' === $safe_prefix) {
                continue;
            }

            // phpcs:ignore WordPress.DB.DirectDatabaseQuery.DirectQuery,WordPress.DB.DirectDatabaseQuery.NoCaching
            $affected = $wpdb->query(
                $wpdb->prepare(
                    "DELETE FROM {$wpdb->options} WHERE option_name LIKE %s",
                    $wpdb->esc_like($safe_prefix) . '%'
                )
            );
            if (is_int($affected) && $affected > 0) {
                $deleted += $affected;
            }
        }

        return $deleted;
    }

    /**
     * @return array{active:bool,price:?float,from_ts:int,to_ts:int}
     */
    /**
     * Sale window the app should honour.
     *
     * A flash deal's window counts only while that deal is still running or
     * upcoming. When the deal flag is stale (the deal ended but the product
     * kept its sale price and meta), reporting the dead window made the app
     * hide a discount the customer is still charged for. In that case fall
     * back to the product's own WooCommerce sale dates.
     *
     * @return array{from:?int,to:?int}
     */
    public static function effective_sale_dates(WC_Product $product): array
    {
        $flash = self::get_flash_deal_meta($product);
        $now_ts = time();
        $flash_alive = (bool) $flash['active']
            && !((int) $flash['to_ts'] > 0 && (int) $flash['to_ts'] <= $now_ts);

        $from = $flash_alive && (int) $flash['from_ts'] > 0
            ? (int) $flash['from_ts']
            : ($product->get_date_on_sale_from() ? (int) $product->get_date_on_sale_from()->getTimestamp() : null);
        $to = $flash_alive && (int) $flash['to_ts'] > 0
            ? (int) $flash['to_ts']
            : ($product->get_date_on_sale_to() ? (int) $product->get_date_on_sale_to()->getTimestamp() : null);

        return array('from' => $from, 'to' => $to);
    }

    private static function get_flash_deal_meta(WC_Product $product): array
    {
        $price = self::normalize_price_or_null($product->get_meta('_lexi_flash_deal_price', true));

        return array(
            'active' => 'yes' === (string) $product->get_meta('_lexi_flash_deal_active', true),
            'price' => $price,
            'from_ts' => max(0, (int) $product->get_meta('_lexi_flash_deal_from_ts', true)),
            'to_ts' => max(0, (int) $product->get_meta('_lexi_flash_deal_to_ts', true)),
        );
    }

    private static function is_flash_deal_valid_for_time(
        WC_Product $product,
        int $now_ts,
        bool $include_upcoming,
        bool $include_expired = false
    ): bool {
        $flash_deal = self::get_flash_deal_meta($product);
        $prices = self::resolve_product_prices($product);
        $sale_price = isset($prices['sale_price']) ? (float) $prices['sale_price'] : 0.0;
        if ((bool) $flash_deal['active'] && null !== $flash_deal['price']) {
            $sale_price = (float) $flash_deal['price'];
        }
        $regular_price = isset($prices['regular_price']) ? (float) $prices['regular_price'] : 0.0;

        if ($sale_price <= 0 || $regular_price <= 0) {
            if (defined('WP_DEBUG') && WP_DEBUG) {
                error_log(sprintf('[Lexi Merch] Flash deal excluded for product %d: invalid_price (sale: %s, regular: %s)', $product->get_id(), $sale_price, $regular_price));
            }
            return false;
        }

        if ($sale_price >= $regular_price) {
            if (defined('WP_DEBUG') && WP_DEBUG) {
                error_log(sprintf('[Lexi Merch] Flash deal excluded for product %d: sale_price_greater_than_regular (sale: %s, regular: %s)', $product->get_id(), $sale_price, $regular_price));
            }
            return false;
        }

        $from = $product->get_date_on_sale_from();
        $to = $product->get_date_on_sale_to();

        $from_ts = $from ? (int) $from->getTimestamp() : 0;
        $to_ts = $to ? (int) $to->getTimestamp() : 0;
        if ((bool) $flash_deal['active']) {
            $from_ts = (int) $flash_deal['from_ts'] > 0 ? (int) $flash_deal['from_ts'] : $from_ts;
            $to_ts = (int) $flash_deal['to_ts'] > 0 ? (int) $flash_deal['to_ts'] : $to_ts;
        }

        if (!$include_expired && $to_ts > 0 && $to_ts <= $now_ts) {
            if (defined('WP_DEBUG') && WP_DEBUG) {
                error_log(sprintf('[Lexi Merch] Flash deal excluded for product %d: expired (to_ts: %d, now: %d)', $product->get_id(), $to_ts, $now_ts));
            }
            return false;
        }

        if (!$include_upcoming && $from_ts > 0 && $from_ts > $now_ts) {
            if (defined('WP_DEBUG') && WP_DEBUG) {
                error_log(sprintf('[Lexi Merch] Flash deal excluded for product %d: not_started (from_ts: %d, now: %d)', $product->get_id(), $from_ts, $now_ts));
            }
            return false;
        }

        if (!$include_upcoming && !$product->is_in_stock()) {
            if (defined('WP_DEBUG') && WP_DEBUG) {
                error_log(sprintf('[Lexi Merch] Flash deal excluded for product %d: out_of_stock', $product->get_id()));
            }
            return false;
        }

        return true;
    }

    public static function ensure_discovery_tabs_section_exists(): void
    {
        global $wpdb;
        $table = self::home_sections_table();
        
        if ($wpdb->get_var("SHOW TABLES LIKE '{$table}'") !== $table) {
            return;
        }

        $exists = $wpdb->get_var($wpdb->prepare(
            "SELECT COUNT(*) FROM {$table} WHERE type = %s",
            'product_discovery_tabs'
        ));

        if (!$exists) {
            $wpdb->insert(
                $table,
                array(
                    'title_ar' => 'اكتشف أفضل اختياراتنا',
                    'subtitle_ar' => 'المنتجات الرائجة والأفضل',
                    'type' => 'product_discovery_tabs',
                    'layout' => 'circle_navigation_tabs',
                    'show_view_all' => 0,
                    'view_all_url' => '',
                    'icon' => '',
                    'background_color' => '',
                    'accent_color' => '',
                    'term_id' => null,
                    'sort_order' => 5,
                    'is_active' => 1,
                    'created_at' => current_time('mysql', true),
                    'updated_at' => current_time('mysql', true),
                )
            );
            self::invalidate_products_list_cache();
        }
    }

    public static function get_discovery_tabs(): array
    {
        $defaults = array(
            array(
                'id' => 1,
                'key' => 'new_arrivals',
                'title_ar' => 'وصل حديثاً',
                'source' => 'auto_new_arrivals',
                'icon_key' => 'new',
                'icon_url' => '',
                'background_color' => 'FFEAF7FF',
                'accent_color' => 'FF3BA7FF',
                'is_active' => true,
                'sort_order' => 1,
                'limit' => 12,
                'product_ids' => array(),
            ),
            array(
                'id' => 2,
                'key' => 'best_sellers',
                'title_ar' => 'أفضل المبيعات',
                'source' => 'manual_products',
                'icon_key' => 'best_sellers',
                'icon_url' => '',
                'background_color' => 'FFFFF4D8',
                'accent_color' => 'FFFACB21',
                'is_active' => true,
                'sort_order' => 2,
                'limit' => 12,
                'product_ids' => array(),
            ),
            array(
                'id' => 3,
                'key' => 'trending',
                'title_ar' => 'الرائج الآن',
                'source' => 'manual_products',
                'icon_key' => 'trending',
                'icon_url' => '',
                'background_color' => 'FFF8E8FF',
                'accent_color' => 'FFD05BFF',
                'is_active' => true,
                'sort_order' => 3,
                'limit' => 12,
                'product_ids' => array(),
            ),
            array(
                'id' => 4,
                'key' => 'exclusive_online',
                'title_ar' => 'حصري أونلاين',
                'source' => 'manual_products',
                'icon_key' => 'exclusive_online',
                'icon_url' => '',
                'background_color' => 'FFE8EAFF',
                'accent_color' => 'FF6F7CFF',
                'is_active' => true,
                'sort_order' => 4,
                'limit' => 12,
                'product_ids' => array(),
            ),
            array(
                'id' => 5,
                'key' => 'weekly_offers',
                'title_ar' => 'العروض الأسبوعية',
                'source' => 'manual_products',
                'icon_key' => 'weekly_offers',
                'icon_url' => '',
                'background_color' => 'FFFFECE2',
                'accent_color' => 'FFFF763B',
                'is_active' => true,
                'sort_order' => 5,
                'limit' => 12,
                'product_ids' => array(),
            ),
            array(
                'id' => 6,
                'key' => 'clearance',
                'title_ar' => 'عروض التصفية',
                'source' => 'manual_products',
                'icon_key' => 'clearance',
                'icon_url' => '',
                'background_color' => 'FFE2E8FF',
                'accent_color' => 'FF4466FF',
                'is_active' => true,
                'sort_order' => 6,
                'limit' => 12,
                'product_ids' => array(),
            ),
            array(
                'id' => 7,
                'key' => 'refurbished',
                'title_ar' => 'منتجات مجددة',
                'source' => 'manual_products',
                'icon_key' => 'refurbished',
                'icon_url' => '',
                'background_color' => 'FFE2F9F0',
                'accent_color' => 'FF10B981',
                'is_active' => true,
                'sort_order' => 7,
                'limit' => 12,
                'product_ids' => array(),
            ),
        );

        $stored = get_option('lexi_product_discovery_tabs');
        if (!is_array($stored)) {
            return $defaults;
        }

        $tabs = array();
        foreach ($stored as $item) {
            if (!is_array($item)) {
                continue;
            }
            $tabs[] = array(
                'id' => (int) ($item['id'] ?? 0),
                'key' => (string) ($item['key'] ?? ''),
                'title_ar' => (string) ($item['title_ar'] ?? ''),
                'title_en' => (string) ($item['title_en'] ?? ''),
                'source' => (string) ($item['source'] ?? 'manual_products'),
                'icon_key' => (string) ($item['icon_key'] ?? ''),
                'icon_url' => (string) ($item['icon_url'] ?? ''),
                'background_color' => (string) ($item['background_color'] ?? ''),
                'accent_color' => (string) ($item['accent_color'] ?? ''),
                'is_active' => !isset($item['is_active']) || !empty($item['is_active']),
                'sort_order' => (int) ($item['sort_order'] ?? 0),
                'limit' => (int) ($item['limit'] ?? 12),
                'product_ids' => is_array($item['product_ids'] ?? null) ? array_map('intval', $item['product_ids']) : array(),
            );
        }

        usort($tabs, function($a, $b) {
            return $a['sort_order'] <=> $b['sort_order'];
        });

        return empty($tabs) ? $defaults : $tabs;
    }

    public static function save_discovery_tabs(array $tabs): bool
    {
        $tabs = array_values($tabs);
        update_option('lexi_product_discovery_tabs', $tabs);
        self::invalidate_products_list_cache();

        $stored = get_option('lexi_product_discovery_tabs', array());
        return is_array($stored)
            && wp_json_encode(array_values($stored)) === wp_json_encode($tabs);
    }

    public static function get_auto_new_arrivals(int $limit, bool $exclude_unpriced = true): array
    {
        $query_args = array(
            'post_type'      => 'product',
            'post_status'    => 'publish',
            'posts_per_page' => $limit,
            'orderby'        => 'date',
            'order'          => 'DESC',
            'tax_query'      => array(
                array(
                    'taxonomy' => 'product_visibility',
                    'field'    => 'name',
                    'terms'    => 'outofstock',
                    'operator' => 'NOT IN',
                ),
            ),
        );

        $query = new WP_Query($query_args);
        $result = array();
        if (!empty($query->posts) && is_array($query->posts)) {
            foreach ($query->posts as $post) {
                $product = wc_get_product((int) $post->ID);
                if (!$product instanceof WC_Product) {
                    continue;
                }
                if ($exclude_unpriced && !self::has_display_price($product)) {
                    continue;
                }
                $result[] = self::format_product_for_list_api($product);
            }
        }
        return $result;
    }

    public static function get_discovery_tabs_with_products(int $limit = 12, bool $exclude_unpriced = true): array
    {
        $tabs = self::get_discovery_tabs();
        $result = array();
        foreach ($tabs as $tab) {
            if (empty($tab['is_active'])) {
                continue;
            }

            $items = array();
            $tab_limit = isset($tab['limit']) ? (int) $tab['limit'] : $limit;
            if ($tab['source'] === 'auto_new_arrivals') {
                $items = self::get_auto_new_arrivals($tab_limit, $exclude_unpriced);
            } elseif ($tab['source'] === 'manual_products') {
                $ids = isset($tab['product_ids']) && is_array($tab['product_ids']) ? $tab['product_ids'] : array();
                if (!empty($ids)) {
                    if (count($ids) > $tab_limit) {
                        $ids = array_slice($ids, 0, $tab_limit);
                    }
                    $products = self::get_products_by_ids($ids);
                    foreach ($ids as $id) {
                        if (!isset($products[$id])) {
                            continue;
                        }
                        if ($exclude_unpriced && !self::has_display_price($products[$id])) {
                            continue;
                        }
                        $items[] = self::format_product_for_list_api($products[$id]);
                    }
                }
            }

            $result[] = array(
                'id' => (int) $tab['id'],
                'key' => sanitize_key($tab['key']),
                'title_ar' => self::normalize_text($tab['title_ar']),
                'title_en' => self::normalize_text($tab['title_en'] ?? ''),
                'source' => sanitize_key($tab['source']),
                'icon_key' => sanitize_key($tab['icon_key'] ?? ''),
                'icon_url' => esc_url_raw($tab['icon_url'] ?? ''),
                'background_color' => sanitize_text_field($tab['background_color'] ?? ''),
                'accent_color' => sanitize_text_field($tab['accent_color'] ?? ''),
                'is_active' => true,
                'sort_order' => (int) ($tab['sort_order'] ?? 0),
                'items' => $items,
            );
        }
        return $result;
    }

    public static function maybe_send_fcm_home_update(): array
    {
        if (class_exists('Lexi_Push')) {
            return Lexi_Push::queue_push_for_target(array(
                'target' => 'everyone',
                'audience' => 'customer',
                'type' => 'home_sections_updated',
                'data_only' => true,
                'extra_data' => array(
                    'type' => 'home_sections_updated',
                    'silent' => '1',
                    'display' => '0',
                    'data_only' => '1',
                    'version' => (string) get_option('lexi_home_content_version', 1),
                )
            ));
        }

        return array(
            'provider_status' => 'push_unavailable',
            'push_success' => 0,
            'push_failed' => 0,
        );
    }

    /**
     * Invalidate brands cache, bump version, and send notification.
     */
    public static function invalidate_brands_cache($term_id = 0): void
    {
        Lexi_Localization::delete_transient_all('lexi_public_brands_cache');

        self::delete_transients_with_prefixes(array(
            '_transient_lexi_public_brands',
            '_transient_timeout_lexi_public_brands',
            '_transient_lexi_home',
            '_transient_timeout_lexi_home',
        ));

        $version = time();
        update_option('lexi_brands_version', $version, false);
        update_option('lexi_brands_version_time', gmdate('c', $version), false);

        if ($term_id > 0) {
            update_term_meta((int) $term_id, 'lexi_brand_updated_at', gmdate('c', $version));
            update_term_meta((int) $term_id, 'lexi_brand_logo_version', $version);
        }

        self::invalidate_home_cache();
        // The type-specific invalidation below already refreshes the app.
        // Avoid enqueueing a second redundant broadcast for the same edit.
        self::bump_home_version(false);

        self::notify_content_updated('brands_updated');
    }

    public static function invalidate_categories_visual_cache($term_id = 0): void
    {
        delete_transient(self::TRANSIENT_CATEGORIES_STRIP);
        delete_transient(self::categories_strip_cache_key());

        self::delete_transients_with_prefixes(array(
            '_transient_lexi_categories_strip_payload',
            '_transient_timeout_lexi_categories_strip_payload',
            '_transient_lexi_categories_list_v2_',
            '_transient_timeout_lexi_categories_list_v2_',
            '_transient_lexi_home',
            '_transient_timeout_lexi_home',
        ));

        $version = time();
        update_option('lexi_categories_strip_version', $version, false);
        update_option('lexi_categories_strip_version_time', gmdate('c', $version), false);

        if ($term_id > 0) {
            update_term_meta((int) $term_id, 'lexi_category_visual_updated_at', gmdate('c', $version));
            update_term_meta((int) $term_id, 'lexi_category_visual_version', $version);
        }

        if (function_exists('clean_taxonomy_cache')) {
            clean_taxonomy_cache('product_cat');
        }

        self::invalidate_home_cache();
        // The type-specific invalidation below already refreshes the app.
        // Avoid enqueueing a second redundant broadcast for the same edit.
        self::bump_home_version(false);

        self::notify_content_updated('home_categories_strip_updated');
    }

    public static function is_brand_taxonomy($taxonomy): bool
    {
        return in_array((string) $taxonomy, array(
            'product_brand',
            'pwb-brand',
            'yith_product_brand',
            'berocket_brand',
            'brand',
            'pa_brand',
        ), true);
    }

    public static function notify_content_updated(string $type): void
    {
        if (!class_exists('Lexi_Push')) {
            return;
        }

        $version = 1;
        if ($type === 'brands_updated') {
            $version = (int) get_option('lexi_brands_version', 1);
        } elseif ($type === 'home_categories_strip_updated' || $type === 'home_categories_strip') {
            $version = (int) get_option('lexi_categories_strip_version', 1);
        } else {
            $version = (int) get_option('lexi_home_content_version', 1);
        }

        Lexi_Push::queue_push_for_target(array(
            'target' => 'everyone',
            'audience' => 'customer',
            'type' => $type,
            'data_only' => true,
            'extra_data' => array(
                'type' => $type,
                'silent' => '1',
                'display' => '0',
                'data_only' => '1',
                'version' => (string) $version,
            )
        ));
    }
}
