<?php
/** @package Lexi_API */
defined('ABSPATH') || exit;

class Lexi_Routes_Merch
{
    public static function register(): void
    {
        $ns = LEXI_API_NAMESPACE;

        register_rest_route($ns, '/admin/merch/deals', array(
            'methods' => WP_REST_Server::READABLE,
            'callback' => array(__CLASS__, 'admin_get_deals'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
        ));

        register_rest_route($ns, '/admin/merch/categories', array(
            array('methods' => WP_REST_Server::READABLE, 'callback' => array(__CLASS__, 'admin_get_categories'), 'permission_callback' => array('Lexi_Security', 'admin_access')),
            array('methods' => WP_REST_Server::EDITABLE, 'callback' => array(__CLASS__, 'admin_patch_categories'), 'permission_callback' => array('Lexi_Security', 'admin_access')),
        ));

        register_rest_route($ns, '/admin/merch/categories-strip', array(
            'methods' => WP_REST_Server::READABLE,
            'callback' => array(__CLASS__, 'admin_get_categories_strip'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
        ));

        register_rest_route($ns, '/admin/merch/categories-strip/settings', array(
            'methods' => WP_REST_Server::EDITABLE,
            'callback' => array(__CLASS__, 'admin_patch_categories_strip_settings'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
        ));

        register_rest_route($ns, '/admin/merch/categories-strip/items', array(
            'methods' => WP_REST_Server::EDITABLE,
            'callback' => array(__CLASS__, 'admin_patch_categories_strip_items'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
        ));

        register_rest_route($ns, '/admin/merch/categories-strip/items/(?P<id>\d+)', array(
            'methods' => WP_REST_Server::EDITABLE,
            'callback' => array(__CLASS__, 'admin_patch_categories_strip_item'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
            'args' => array('id' => array('required' => true, 'sanitize_callback' => 'absint')),
        ));

        register_rest_route($ns, '/admin/merch/categories-strip/reorder', array(
            'methods' => WP_REST_Server::CREATABLE,
            'callback' => array(__CLASS__, 'admin_reorder_categories_strip'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
        ));

        register_rest_route($ns, '/admin/merch/categories-strip/items/(?P<id>\d+)/reset-colors', array(
            'methods' => WP_REST_Server::CREATABLE,
            'callback' => array(__CLASS__, 'admin_reset_categories_strip_item_colors'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
            'args' => array('id' => array('required' => true, 'sanitize_callback' => 'absint')),
        ));

        register_rest_route($ns, '/admin/merch/category-products', array(
            'methods' => WP_REST_Server::READABLE,
            'callback' => array(__CLASS__, 'admin_get_category_products'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
            'args' => array(
                'term_id' => array('required' => true, 'sanitize_callback' => 'absint'),
                'search' => array('required' => false, 'sanitize_callback' => 'sanitize_text_field'),
                'page' => array('required' => false, 'sanitize_callback' => 'absint', 'default' => 1),
                'per_page' => array('required' => false, 'sanitize_callback' => 'absint', 'default' => 50),
            ),
        ));

        register_rest_route($ns, '/admin/merch/category-products/bulk', array(
            'methods' => WP_REST_Server::EDITABLE,
            'callback' => array(__CLASS__, 'admin_patch_category_products_bulk'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
        ));

        register_rest_route($ns, '/admin/merch/home-sections', array(
            array('methods' => WP_REST_Server::READABLE, 'callback' => array(__CLASS__, 'admin_get_home_sections'), 'permission_callback' => array('Lexi_Security', 'admin_access')),
            array('methods' => WP_REST_Server::CREATABLE, 'callback' => array(__CLASS__, 'admin_create_home_section'), 'permission_callback' => array('Lexi_Security', 'admin_access')),
        ));

        register_rest_route($ns, '/admin/merch/home-sections/reorder', array(
            'methods' => WP_REST_Server::EDITABLE,
            'callback' => array(__CLASS__, 'admin_reorder_home_sections'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
        ));

        register_rest_route($ns, '/admin/merch/home-sections/(?P<id>\d+)', array(
            array('methods' => WP_REST_Server::EDITABLE, 'callback' => array(__CLASS__, 'admin_patch_home_section'), 'permission_callback' => array('Lexi_Security', 'admin_access')),
            array('methods' => WP_REST_Server::DELETABLE, 'callback' => array(__CLASS__, 'admin_delete_home_section'), 'permission_callback' => array('Lexi_Security', 'admin_access')),
        ));

        register_rest_route($ns, '/admin/merch/home-sections/(?P<id>\d+)/items', array(
            array('methods' => WP_REST_Server::READABLE, 'callback' => array(__CLASS__, 'admin_get_home_section_items'), 'permission_callback' => array('Lexi_Security', 'admin_access')),
            array('methods' => WP_REST_Server::EDITABLE, 'callback' => array(__CLASS__, 'admin_patch_home_section_items'), 'permission_callback' => array('Lexi_Security', 'admin_access')),
        ));

        register_rest_route($ns, '/admin/merch/ad-banners', array(
            array('methods' => WP_REST_Server::READABLE, 'callback' => array(__CLASS__, 'admin_get_ad_banners'), 'permission_callback' => array('Lexi_Security', 'admin_access')),
            array('methods' => WP_REST_Server::EDITABLE, 'callback' => array(__CLASS__, 'admin_patch_ad_banners'), 'permission_callback' => array('Lexi_Security', 'admin_access')),
        ));

        register_rest_route($ns, '/admin/merch/ad-banners/(?P<id>[A-Za-z0-9_-]+)', array(
            'methods' => WP_REST_Server::DELETABLE,
            'callback' => array(__CLASS__, 'admin_delete_ad_banner'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
            'args' => array('id' => array('required' => true, 'sanitize_callback' => 'sanitize_key')),
        ));

        register_rest_route($ns, '/admin/merch/deals/schedule', array(
            'methods' => WP_REST_Server::CREATABLE,
            'callback' => array(__CLASS__, 'admin_schedule_deal'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
        ));

        register_rest_route($ns, '/admin/merch/deals/(?P<id>\d+)', array(
            'methods' => WP_REST_Server::DELETABLE,
            'callback' => array(__CLASS__, 'admin_delete_deal'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
            'args' => array('id' => array('required' => true, 'sanitize_callback' => 'absint')),
        ));

        register_rest_route($ns, '/admin/merch/reviews/pending', array(
            'methods' => WP_REST_Server::READABLE,
            'callback' => array(__CLASS__, 'admin_get_pending_reviews'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
        ));

        register_rest_route($ns, '/admin/merch/reviews/(?P<id>\d+)/approve', array(
            'methods' => WP_REST_Server::CREATABLE,
            'callback' => array(__CLASS__, 'admin_approve_review'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
            'args' => array('id' => array('required' => true, 'sanitize_callback' => 'absint')),
        ));

        register_rest_route($ns, '/admin/merch/reviews', array(
            'methods' => WP_REST_Server::READABLE,
            'callback' => array(__CLASS__, 'admin_get_reviews'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
            'args' => array(
                'status' => array('default' => 'hold', 'sanitize_callback' => 'sanitize_text_field'),
                'page' => array('default' => 1, 'sanitize_callback' => 'absint'),
                'per_page' => array('default' => 20, 'sanitize_callback' => 'absint'),
            ),
        ));

        register_rest_route($ns, '/admin/merch/reviews/(?P<id>\d+)', array(
            array('methods' => WP_REST_Server::EDITABLE, 'callback' => array(__CLASS__, 'admin_patch_review'), 'permission_callback' => array('Lexi_Security', 'admin_access')),
            array('methods' => WP_REST_Server::DELETABLE, 'callback' => array(__CLASS__, 'admin_delete_review'), 'permission_callback' => array('Lexi_Security', 'admin_access')),
            'args' => array('id' => array('required' => true, 'sanitize_callback' => 'absint')),
        ));

        register_rest_route($ns, '/admin/merch/brands', array(
            array(
                'methods' => WP_REST_Server::READABLE,
                'callback' => array(__CLASS__, 'admin_get_brands'),
                'permission_callback' => array('Lexi_Security', 'admin_access'),
            ),
            array(
                'methods' => WP_REST_Server::CREATABLE,
                'callback' => array(__CLASS__, 'admin_create_brand'),
                'permission_callback' => array('Lexi_Security', 'admin_access'),
            ),
        ));

        register_rest_route($ns, '/admin/merch/brands/(?P<id>\d+)', array(
            array(
                'methods' => WP_REST_Server::EDITABLE,
                'callback' => array(__CLASS__, 'admin_update_brand'),
                'permission_callback' => array('Lexi_Security', 'admin_access'),
                'args' => array('id' => array('required' => true, 'sanitize_callback' => 'absint')),
            ),
            array(
                'methods' => WP_REST_Server::DELETABLE,
                'callback' => array(__CLASS__, 'admin_delete_brand'),
                'permission_callback' => array('Lexi_Security', 'admin_access'),
                'args' => array('id' => array('required' => true, 'sanitize_callback' => 'absint')),
            ),
        ));

        register_rest_route($ns, '/admin/merch/brands/reorder', array(
            'methods' => WP_REST_Server::CREATABLE,
            'callback' => array(__CLASS__, 'admin_reorder_brands'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
        ));

        // Discovery Tabs CRUD & Selection
        register_rest_route($ns, '/admin/merch/discovery-tabs', array(
            array('methods' => WP_REST_Server::READABLE, 'callback' => array(__CLASS__, 'admin_get_discovery_tabs'), 'permission_callback' => array('Lexi_Security', 'admin_access')),
            array('methods' => WP_REST_Server::CREATABLE, 'callback' => array(__CLASS__, 'admin_create_discovery_tab'), 'permission_callback' => array('Lexi_Security', 'admin_access')),
        ));

        register_rest_route($ns, '/admin/merch/discovery-tabs/reorder', array(
            'methods' => WP_REST_Server::CREATABLE,
            'callback' => array(__CLASS__, 'admin_reorder_discovery_tabs'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
        ));

        register_rest_route($ns, '/admin/merch/discovery-tabs/(?P<id>\d+)', array(
            array('methods' => WP_REST_Server::EDITABLE, 'callback' => array(__CLASS__, 'admin_update_discovery_tab'), 'permission_callback' => array('Lexi_Security', 'admin_access')),
            array('methods' => WP_REST_Server::DELETABLE, 'callback' => array(__CLASS__, 'admin_delete_discovery_tab'), 'permission_callback' => array('Lexi_Security', 'admin_access')),
        ));

        register_rest_route($ns, '/admin/merch/discovery-tabs/(?P<id>\d+)/items', array(
            array('methods' => WP_REST_Server::READABLE, 'callback' => array(__CLASS__, 'admin_get_discovery_tab_items'), 'permission_callback' => array('Lexi_Security', 'admin_access')),
            array('methods' => WP_REST_Server::CREATABLE, 'callback' => array(__CLASS__, 'admin_add_discovery_tab_item'), 'permission_callback' => array('Lexi_Security', 'admin_access')),
        ));

        register_rest_route($ns, '/admin/merch/discovery-tabs/(?P<id>\d+)/items/reorder', array(
            'methods' => WP_REST_Server::CREATABLE,
            'callback' => array(__CLASS__, 'admin_reorder_discovery_tab_items'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
        ));

        register_rest_route($ns, '/admin/merch/discovery-tabs/(?P<id>\d+)/items/(?P<product_id>\d+)', array(
            'methods' => WP_REST_Server::DELETABLE,
            'callback' => array(__CLASS__, 'admin_delete_discovery_tab_item'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
        ));
    }

    public static function admin_get_deals(WP_REST_Request $request): WP_REST_Response
    {
        return Lexi_Security::success(array('items' => Lexi_Merch::get_flash_deals(true, true)));
    }

    public static function admin_get_categories(WP_REST_Request $request): WP_REST_Response
    {
        $rows = Lexi_Merch::get_admin_ordered_category_rows(false);
        $items = array();
        foreach ($rows as $index => $row) {
            $term = isset($row['term']) && $row['term'] instanceof WP_Term
                ? $row['term']
                : null;
            if (!$term instanceof WP_Term) {
                continue;
            }

            $depth = max(0, (int) ($row['depth'] ?? 0));
            $term_id = (int) $term->term_id;
            $term_name = self::normalize_text((string) $term->name);
            $thumb_id = (int) get_term_meta($term_id, 'thumbnail_id', true);
            $image_url = '';
            if ($thumb_id > 0) {
                $raw = wp_get_attachment_image_url($thumb_id, 'woocommerce_thumbnail');
                if ($raw) {
                    $image_url = Lexi_Merch::normalize_image_url((string) $raw);
                }
            }
            $items[] = array(
                'id' => $term_id,
                'name' => $term_name,
                'display_name' => self::build_category_display_name($term_name, $depth),
                'slug' => (string) $term->slug,
                'count' => (int) $term->count,
                'parent_id' => isset($term->parent) ? (int) $term->parent : 0,
                'depth' => $depth,
                'image_url' => $image_url,
                'sort_order' => Lexi_Merch::get_category_sort_order($term_id),
                'admin_order_index' => (int) $index,
                'order_index' => (int) $index,
            );
        }
        return Lexi_Security::success(array('items' => $items));
    }

    public static function admin_patch_categories(WP_REST_Request $request): WP_REST_Response
    {
        $body = (array) $request->get_json_params();
        $items = isset($body['items']) && is_array($body['items']) ? $body['items'] : array();
        if (empty($items)) {
            return Lexi_Security::error('items_required', 'Categories list is required.', 422);
        }

        foreach ($items as $item) {
            if (!is_array($item)) {
                continue;
            }
            $term_id = absint((int) ($item['id'] ?? 0));
            if ($term_id <= 0) {
                continue;
            }
            $term = get_term($term_id, 'product_cat');
            if (!$term || is_wp_error($term)) {
                continue;
            }
            Lexi_Merch::set_category_sort_order($term_id, max(0, (int) ($item['sort_order'] ?? 0)), false);
        }

        Lexi_Merch::invalidate_category_ordering_cache();

        return Lexi_Security::success(array(
            'message' => 'Categories order saved.',
            'items' => Lexi_Merch::get_admin_categories_strip_items(),
            'home_version' => (string) get_option('lexi_home_content_version', 1),
        ));
    }

    public static function admin_get_categories_strip(WP_REST_Request $request): WP_REST_Response
    {
        $response = Lexi_Security::success(array(
            'settings' => Lexi_Merch::get_categories_strip_settings(),
            'items' => Lexi_Merch::get_admin_categories_strip_items(),
            'home_version' => (string) get_option('lexi_home_content_version', 1),
        ));
        $response->header('Cache-Control', 'no-store, no-cache, must-revalidate, max-age=0');
        $response->header('Pragma', 'no-cache');
        $response->header('Expires', '0');
        return $response;
    }

    public static function admin_patch_categories_strip_settings(WP_REST_Request $request): WP_REST_Response
    {
        $settings = (array) $request->get_json_params();
        $saved = Lexi_Merch::save_categories_strip_settings($settings);
        if (is_wp_error($saved)) {
            return Lexi_Security::error($saved->get_error_code(), $saved->get_error_message(), 422);
        }

        return Lexi_Security::success(array(
            'message' => 'تم حفظ إعدادات شريط التصنيفات.',
            'settings' => $saved,
            'items' => Lexi_Merch::get_admin_categories_strip_items(),
            'home_version' => (string) get_option('lexi_home_content_version', 1),
        ));
    }

    public static function admin_patch_categories_strip_items(WP_REST_Request $request): WP_REST_Response
    {
        $body = (array) $request->get_json_params();
        $items = isset($body['items']) && is_array($body['items']) ? $body['items'] : array();
        if (empty($items)) {
            return Lexi_Security::error('items_required', 'Categories strip items are required.', 422);
        }

        $saved = array();
        foreach ($items as $item) {
            if (!is_array($item)) {
                continue;
            }
            $term_id = absint((int) ($item['id'] ?? 0));
            if ($term_id <= 0) {
                continue;
            }
            $updated = Lexi_Merch::update_category_strip_item($term_id, $item);
            if (is_wp_error($updated)) {
                return Lexi_Security::error($updated->get_error_code(), $updated->get_error_message(), 422);
            }
            $saved[] = $updated;
        }

        return Lexi_Security::success(array(
            'message' => 'تم حفظ تصنيفات الشريط.',
            'items' => Lexi_Merch::get_admin_categories_strip_items(),
            'saved_items' => $saved,
            'home_version' => (string) get_option('lexi_home_content_version', 1),
        ));
    }

    public static function admin_patch_categories_strip_item(WP_REST_Request $request): WP_REST_Response
    {
        $term_id = absint((int) $request->get_param('id'));
        $body = (array) $request->get_json_params();
        $body['id'] = $term_id;

        $updated = Lexi_Merch::update_category_strip_item($term_id, $body);
        if (is_wp_error($updated)) {
            return Lexi_Security::error($updated->get_error_code(), $updated->get_error_message(), 422);
        }

        return Lexi_Security::success(array(
            'message' => 'تم حفظ إعدادات التصنيف.',
            'item' => $updated,
            'items' => Lexi_Merch::get_admin_categories_strip_items(),
            'home_version' => (string) get_option('lexi_home_content_version', 1),
        ));
    }

    public static function admin_reorder_categories_strip(WP_REST_Request $request): WP_REST_Response
    {
        $body = (array) $request->get_json_params();
        $ids = isset($body['ids']) && is_array($body['ids']) ? $body['ids'] : array();
        $items = Lexi_Merch::reorder_categories_strip($ids);
        if (is_wp_error($items)) {
            return Lexi_Security::error($items->get_error_code(), $items->get_error_message(), 422);
        }

        return Lexi_Security::success(array(
            'message' => 'تم حفظ ترتيب التصنيفات.',
            'items' => $items,
            'home_version' => (string) get_option('lexi_home_content_version', 1),
        ));
    }

    public static function admin_reset_categories_strip_item_colors(WP_REST_Request $request): WP_REST_Response
    {
        $term_id = absint((int) $request->get_param('id'));
        $item = Lexi_Merch::reset_category_strip_colors($term_id);
        if (is_wp_error($item)) {
            return Lexi_Security::error($item->get_error_code(), $item->get_error_message(), 422);
        }

        return Lexi_Security::success(array(
            'message' => 'تمت إعادة تعيين ألوان التصنيف.',
            'item' => $item,
            'items' => Lexi_Merch::get_admin_categories_strip_items(),
            'home_version' => (string) get_option('lexi_home_content_version', 1),
        ));
    }

    public static function admin_get_category_products(WP_REST_Request $request): WP_REST_Response
    {
        $term_id = absint((int) $request->get_param('term_id'));
        $search = trim((string) $request->get_param('search'));
        $page = max(1, (int) $request->get_param('page'));
        $per_page = min(100, max(1, (int) $request->get_param('per_page')));

        $term = get_term($term_id, 'product_cat');
        if (!$term || is_wp_error($term)) {
            return Lexi_Security::error('term_not_found', 'Category not found.', 404);
        }

        $all_ids = Lexi_Merch::get_category_product_ids_by_menu_order($term_id, $search);
        $order_rows = Lexi_Merch::get_category_order_rows($term_id);
        $order_map = Lexi_Merch::get_category_order_map($term_id);

        $lookup = array_fill_keys($all_ids, true);
        $ordered_ids = array();
        foreach ($order_rows as $row) {
            $product_id = (int) ($row['product_id'] ?? 0);
            if ($product_id > 0 && isset($lookup[$product_id])) {
                $ordered_ids[] = $product_id;
            }
        }

        $ordered_ids = array_values(array_unique($ordered_ids));
        $remaining_ids = array_values(array_diff($all_ids, $ordered_ids));
        $combined_ids = array_merge($ordered_ids, $remaining_ids);

        $total = count($combined_ids);
        $offset = ($page - 1) * $per_page;
        $paged_ids = array_slice($combined_ids, $offset, $per_page);
        $products = Lexi_Merch::get_products_by_ids($paged_ids);

        $items = array();
        foreach ($paged_ids as $product_id) {
            if (!isset($products[$product_id])) {
                continue;
            }
            $summary = Lexi_Merch::product_summary((int) $product_id);
            if (!is_array($summary)) {
                continue;
            }
            $order_data = $order_map[$product_id] ?? null;
            $summary['pinned'] = is_array($order_data) ? (bool) ($order_data['pinned'] ?? false) : false;
            $summary['sort_order'] = is_array($order_data) ? (int) ($order_data['sort_order'] ?? 0) : null;
            $summary['in_stock'] = (bool) $products[$product_id]->is_in_stock();
            $items[] = $summary;
        }

        return Lexi_Security::success(array(
            'items' => $items,
            'page' => $page,
            'per_page' => $per_page,
            'total' => $total,
            'total_pages' => (int) ceil($total / max(1, $per_page)),
        ));
    }

    public static function admin_patch_category_products_bulk(WP_REST_Request $request): WP_REST_Response
    {
        global $wpdb;

        $body = (array) $request->get_json_params();
        $term_id = absint((int) ($body['term_id'] ?? 0));
        $items = isset($body['items']) && is_array($body['items']) ? $body['items'] : array();
        $replace_all = Lexi_Merch::bool_int($body['replace_all'] ?? false) === 1;

        if ($term_id <= 0) {
            return Lexi_Security::error('term_required', 'Category is required.', 422);
        }
        $term = get_term($term_id, 'product_cat');
        if (!$term || is_wp_error($term)) {
            return Lexi_Security::error('term_not_found', 'Category not found.', 404);
        }

        $table = Lexi_Merch::category_product_order_table();
        $now = Lexi_Merch::now();
        $valid_ids = array();

        foreach ($items as $index => $item) {
            if (!is_array($item)) {
                continue;
            }
            $product_id = absint((int) ($item['product_id'] ?? 0));
            if ($product_id <= 0) {
                continue;
            }
            $product = wc_get_product($product_id);
            if (!$product instanceof WC_Product || 'publish' !== get_post_status($product_id)) {
                continue;
            }

            $valid_ids[] = $product_id;
            $wpdb->replace(
                $table,
                array(
                    'term_id' => $term_id,
                    'product_id' => $product_id,
                    'sort_order' => max(0, (int) ($item['sort_order'] ?? ($index + 1))),
                    'pinned' => Lexi_Merch::bool_int($item['pinned'] ?? false),
                    'created_at' => $now,
                    'updated_at' => $now,
                ),
                array('%d', '%d', '%d', '%d', '%s', '%s')
            );
        }

        $valid_ids = array_values(array_unique(array_filter(array_map('intval', $valid_ids))));

        if ($replace_all) {
            if (empty($valid_ids)) {
                $wpdb->query($wpdb->prepare("DELETE FROM {$table} WHERE term_id = %d", $term_id));
            } else {
                $placeholders = implode(',', array_fill(0, count($valid_ids), '%d'));
                $params = array_merge(array($term_id), $valid_ids);
                $sql = $wpdb->prepare("DELETE FROM {$table} WHERE term_id = %d AND product_id NOT IN ({$placeholders})", $params);
                $wpdb->query($sql);
            }
        }

        error_log(sprintf('[Lexi Merch] Category bulk save term=%d items=%d replace_all=%d', $term_id, count($valid_ids), $replace_all ? 1 : 0));
        Lexi_Merch::invalidate_products_list_cache();

        return Lexi_Security::success(array(
            'message' => 'Category product order saved.',
            'saved_items' => count($valid_ids),
        ));
    }
    public static function admin_get_home_sections(WP_REST_Request $request): WP_REST_Response
    {
        global $wpdb;

        $sections = Lexi_Merch::get_home_sections(false);
        $items_table = Lexi_Merch::home_section_items_table();
        $result = array();

        foreach ($sections as $section) {
            $id = (int) ($section['id'] ?? 0);
            $count = (int) $wpdb->get_var($wpdb->prepare("SELECT COUNT(*) FROM {$items_table} WHERE section_id = %d", $id));

            $term_name = null;
            $term_id = isset($section['term_id']) ? (int) $section['term_id'] : 0;
            if ($term_id > 0) {
                $term = get_term($term_id, 'product_cat');
                if ($term && !is_wp_error($term)) {
                    $term_name = (string) $term->name;
                }
            }

            $section['items_count'] = $count;
            $section['term_name'] = $term_name;
            $result[] = $section;
        }

        return Lexi_Security::success(array('items' => $result));
    }

    public static function admin_create_home_section(WP_REST_Request $request): WP_REST_Response
    {
        global $wpdb;

        $body = (array) $request->get_json_params();
        $title_ar = trim(sanitize_text_field(self::normalize_text($body['title_ar'] ?? '')));
        $subtitle_ar = trim(sanitize_text_field(self::normalize_text($body['subtitle_ar'] ?? '')));
        $type = Lexi_Merch::normalize_section_type((string) ($body['type'] ?? 'manual_products'));
        $layout = sanitize_key((string) ($body['layout'] ?? ''));
        $show_view_all = Lexi_Merch::bool_int($body['show_view_all'] ?? false);
        $view_all_url = self::normalize_home_section_url((string) ($body['view_all_url'] ?? ''));
        $icon = sanitize_key((string) ($body['icon'] ?? ''));
        $background_color = self::normalize_optional_argb_color($body['background_color'] ?? '', 'background_color');
        if (is_wp_error($background_color)) {
            return Lexi_Security::error($background_color->get_error_code(), $background_color->get_error_message(), 422);
        }
        $accent_color = self::normalize_optional_argb_color($body['accent_color'] ?? '', 'accent_color');
        if (is_wp_error($accent_color)) {
            return Lexi_Security::error($accent_color->get_error_code(), $accent_color->get_error_message(), 422);
        }
        $term_id = isset($body['term_id']) && (int) $body['term_id'] > 0 ? absint((int) $body['term_id']) : null;
        $is_active = Lexi_Merch::bool_int($body['is_active'] ?? true);
        $sort_order = isset($body['sort_order']) ? (int) $body['sort_order'] : 0;

        if ('' === $title_ar) {
            return Lexi_Security::error('title_required', 'Section title is required.', 422);
        }

        if ('category' === $type) {
            $term = get_term((int) $term_id, 'product_cat');
            if (!$term || is_wp_error($term)) {
                return Lexi_Security::error('term_required', 'Category is required for this section type.', 422);
            }
        }

        $table = Lexi_Merch::home_sections_table();
        $now = Lexi_Merch::now();

        $insert_data = array(
            'title_ar' => $title_ar,
            'subtitle_ar' => $subtitle_ar,
            'type' => $type,
            'layout' => $layout,
            'show_view_all' => $show_view_all,
            'view_all_url' => $view_all_url,
            'icon' => $icon,
            'background_color' => $background_color,
            'accent_color' => $accent_color,
            'term_id' => $term_id,
            'sort_order' => max(0, $sort_order),
            'is_active' => $is_active,
            'created_at' => $now,
            'updated_at' => $now,
        );
        $insert_format = array('%s', '%s', '%s', '%s', '%d', '%s', '%s', '%s', '%s', null === $term_id ? null : '%d', '%d', '%d', '%s', '%s');

        $ok = $wpdb->insert($table, $insert_data, $insert_format);

        if (false === $ok) {
            return Lexi_Security::error('create_failed', 'Unable to create section right now.', 500);
        }

        Lexi_Merch::invalidate_products_list_cache();

        $new_id = (int) $wpdb->insert_id;
        return Lexi_Security::success(array(
            'id' => $new_id,
            'message' => 'Section created.',
            'item' => self::get_section($new_id),
            'home_version' => (string) get_option('lexi_home_content_version'),
        ), 201);
    }

    public static function admin_patch_home_section(WP_REST_Request $request): WP_REST_Response
    {
        global $wpdb;

        $id = absint((int) $request->get_param('id'));
        $section = self::get_section($id);
        if (!is_array($section)) {
            return Lexi_Security::error('section_not_found', 'Section not found.', 404);
        }

        $body = (array) $request->get_json_params();
        $data = array();
        $format = array();

        if (array_key_exists('title_ar', $body)) {
            $title = trim(sanitize_text_field(self::normalize_text($body['title_ar'])));
            if ('' === $title) {
                return Lexi_Security::error('title_required', 'Section title is required.', 422);
            }
            $data['title_ar'] = $title;
            $format[] = '%s';
        }
        if (array_key_exists('subtitle_ar', $body)) {
            $data['subtitle_ar'] = trim(sanitize_text_field(self::normalize_text($body['subtitle_ar'])));
            $format[] = '%s';
        }
        foreach (array('title_en', 'subtitle_en') as $translated) {
            if (array_key_exists($translated, $body)) {
                Lexi_Merch::ensure_translation_columns();
                $data[$translated] = trim(sanitize_text_field(self::normalize_text($body[$translated])));
                $format[] = '%s';
            }
        }
        if (array_key_exists('type', $body)) {
            $data['type'] = Lexi_Merch::normalize_section_type((string) $body['type']);
            $format[] = '%s';
        }
        if (array_key_exists('layout', $body)) {
            $data['layout'] = sanitize_key((string) $body['layout']);
            $format[] = '%s';
        }
        if (array_key_exists('show_view_all', $body)) {
            $data['show_view_all'] = Lexi_Merch::bool_int($body['show_view_all']);
            $format[] = null === $data['term_id'] ? null : '%d';
        }
        if (array_key_exists('view_all_url', $body)) {
            $data['view_all_url'] = self::normalize_home_section_url((string) $body['view_all_url']);
            $format[] = '%s';
        }
        if (array_key_exists('icon', $body)) {
            $data['icon'] = sanitize_key((string) $body['icon']);
            $format[] = '%s';
        }
        if (array_key_exists('background_color', $body)) {
            $background_color = self::normalize_optional_argb_color($body['background_color'], 'background_color');
            if (is_wp_error($background_color)) {
                return Lexi_Security::error($background_color->get_error_code(), $background_color->get_error_message(), 422);
            }
            $data['background_color'] = $background_color;
            $format[] = '%s';
        }
        if (array_key_exists('accent_color', $body)) {
            $accent_color = self::normalize_optional_argb_color($body['accent_color'], 'accent_color');
            if (is_wp_error($accent_color)) {
                return Lexi_Security::error($accent_color->get_error_code(), $accent_color->get_error_message(), 422);
            }
            $data['accent_color'] = $accent_color;
            $format[] = '%s';
        }
        if (array_key_exists('term_id', $body)) {
            $val = $body['term_id'];
            if (null === $val || '' === $val || 0 === (int) $val) {
                $data['term_id'] = null;
            } else {
                $term_id = absint((int) $val);
                $term = get_term($term_id, 'product_cat');
                if (!$term || is_wp_error($term)) {
                    return Lexi_Security::error('term_not_found', 'Category not found.', 422);
                }
                $data['term_id'] = $term_id;
            }
            $format[] = '%d';
        }
        if (array_key_exists('sort_order', $body)) {
            $data['sort_order'] = max(0, (int) $body['sort_order']);
            $format[] = '%d';
        }
        if (array_key_exists('is_active', $body)) {
            $data['is_active'] = Lexi_Merch::bool_int($body['is_active']);
            $format[] = '%d';
        }

        if (empty($data)) {
            return Lexi_Security::error('missing_fields', 'No fields to update.', 422);
        }

        $final_type = isset($data['type']) ? (string) $data['type'] : (string) ($section['type'] ?? 'manual_products');
        if ('category' === $final_type) {
            $final_term_id = array_key_exists('term_id', $data) ? (int) $data['term_id'] : (int) ($section['term_id'] ?? 0);
            $term = get_term($final_term_id, 'product_cat');
            if (!$term || is_wp_error($term)) {
                return Lexi_Security::error('term_required', 'Category is required for this section type.', 422);
            }
        }

        $data['updated_at'] = Lexi_Merch::now();
        $format[] = '%s';

        $ok = $wpdb->update(Lexi_Merch::home_sections_table(), $data, array('id' => $id), $format, array('%d'));
        if (false === $ok) {
            return Lexi_Security::error('update_failed', 'Unable to update section right now.', 500);
        }

        Lexi_Merch::invalidate_products_list_cache();

        return Lexi_Security::success(array(
            'message' => 'Section updated.',
            'item' => self::get_section($id),
            'home_version' => (string) get_option('lexi_home_content_version'),
        ));
    }

    public static function admin_delete_home_section(WP_REST_Request $request): WP_REST_Response
    {
        global $wpdb;

        $id = absint((int) $request->get_param('id'));
        $section = self::get_section($id);
        if (!is_array($section)) {
            return Lexi_Security::error('section_not_found', 'Section not found.', 404);
        }

        $wpdb->delete(Lexi_Merch::home_section_items_table(), array('section_id' => $id), array('%d'));
        $deleted = $wpdb->delete(Lexi_Merch::home_sections_table(), array('id' => $id), array('%d'));
        if (false === $deleted) {
            return Lexi_Security::error('delete_failed', 'Unable to delete section right now.', 500);
        }
        if (0 === (int) $deleted) {
            return Lexi_Security::error('section_not_deleted', 'Section was not deleted.', 404);
        }

        Lexi_Merch::invalidate_products_list_cache();

        return Lexi_Security::success(array(
            'message' => 'Section deleted.',
            'id' => $id,
            'deleted' => true,
            'home_version' => (string) get_option('lexi_home_content_version'),
        ));
    }

    public static function admin_reorder_home_sections(WP_REST_Request $request): WP_REST_Response
    {
        global $wpdb;

        $body = (array) $request->get_json_params();
        $items = isset($body['items']) && is_array($body['items']) ? $body['items'] : array();
        if (empty($items)) {
            return Lexi_Security::error('items_required', 'Sections list is required.', 422);
        }

        $table = Lexi_Merch::home_sections_table();
        $now = Lexi_Merch::now();

        foreach ($items as $item) {
            if (!is_array($item)) {
                continue;
            }
            $id = absint((int) ($item['id'] ?? 0));
            if ($id <= 0) {
                continue;
            }
            $sort_order = max(0, (int) ($item['sort_order'] ?? 0));
            $wpdb->update($table, array('sort_order' => $sort_order, 'updated_at' => $now), array('id' => $id), array('%d', '%s'), array('%d'));
        }

        Lexi_Merch::invalidate_products_list_cache();

        return Lexi_Security::success(array('message' => 'Sections order saved.'));
    }

    public static function admin_get_home_section_items(WP_REST_Request $request): WP_REST_Response
    {
        $id = absint((int) $request->get_param('id'));
        $section = self::get_section($id);
        if (!is_array($section)) {
            return Lexi_Security::error('section_not_found', 'Section not found.', 404);
        }

        $rows = Lexi_Merch::get_home_section_items($id);
        $items = array();
        foreach ($rows as $row) {
            $product_id = (int) ($row['product_id'] ?? 0);
            if ($product_id <= 0) {
                continue;
            }
            $summary = Lexi_Merch::product_summary($product_id);
            if (!is_array($summary)) {
                continue;
            }
            $summary['pinned'] = !empty($row['pinned']);
            $summary['sort_order'] = (int) ($row['sort_order'] ?? 0);
            $items[] = $summary;
        }

        return Lexi_Security::success(array('section' => $section, 'items' => $items));
    }

    public static function admin_patch_home_section_items(WP_REST_Request $request): WP_REST_Response
    {
        global $wpdb;

        $section_id = absint((int) $request->get_param('id'));
        $section = self::get_section($section_id);
        if (!is_array($section)) {
            return Lexi_Security::error('section_not_found', 'Section not found.', 404);
        }

        $body = (array) $request->get_json_params();
        $items = isset($body['items']) && is_array($body['items']) ? $body['items'] : array();

        $table = Lexi_Merch::home_section_items_table();
        $now = Lexi_Merch::now();
        $valid_ids = array();
        $rejected_items = array();

        foreach ($items as $index => $item) {
            if (!is_array($item)) {
                continue;
            }
            $product_id = absint((int) ($item['product_id'] ?? 0));
            if ($product_id <= 0) {
                $rejected_items[] = array(
                    'product_id' => $product_id,
                    'reason' => 'رقم المنتج غير صالح.'
                );
                continue;
            }
            $product = wc_get_product($product_id);
            if (!$product instanceof WC_Product || 'publish' !== get_post_status($product_id)) {
                $rejected_items[] = array(
                    'product_id' => $product_id,
                    'reason' => 'المنتج غير موجود أو غير منشور.'
                );
                continue;
            }

            $valid_ids[] = $product_id;
            $wpdb->replace(
                $table,
                array(
                    'section_id' => $section_id,
                    'product_id' => $product_id,
                    'sort_order' => max(0, (int) ($item['sort_order'] ?? ($index + 1))),
                    'pinned' => Lexi_Merch::bool_int($item['pinned'] ?? false),
                    'created_at' => $now,
                    'updated_at' => $now,
                ),
                array('%d', '%d', '%d', '%d', '%s', '%s')
            );
        }

        $valid_ids = array_values(array_unique(array_filter(array_map('intval', $valid_ids))));

        if (empty($valid_ids) && !empty($items) && !empty($rejected_items)) {
            return Lexi_Security::error(
                'all_products_invalid',
                'جميع المنتجات المرسلة غير صالحة أو غير منشورة.',
                422,
                array('rejected_items' => $rejected_items)
            );
        }

        if (empty($valid_ids)) {
            $wpdb->query($wpdb->prepare("DELETE FROM {$table} WHERE section_id = %d", $section_id));
        } else {
            $placeholders = implode(',', array_fill(0, count($valid_ids), '%d'));
            $params = array_merge(array($section_id), $valid_ids);
            $sql = $wpdb->prepare("DELETE FROM {$table} WHERE section_id = %d AND product_id NOT IN ({$placeholders})", $params);
            $wpdb->query($sql);
        }

        error_log(sprintf('[Lexi Merch] Home section items save section=%d items=%d', $section_id, count($valid_ids)));
        Lexi_Merch::invalidate_products_list_cache();
        return Lexi_Security::success(array(
            'message' => 'Home section items saved.',
            'saved_items' => count($valid_ids),
            'rejected_items' => $rejected_items,
            'home_version' => (string) get_option('lexi_home_content_version'),
        ));
    }

    public static function admin_get_ad_banners(WP_REST_Request $request): WP_REST_Response
    {
        return Lexi_Security::success(array(
            'items' => Lexi_Merch::get_home_ad_banners(false),
            'home_version' => (string) get_option('lexi_home_content_version'),
        ));
    }

    public static function admin_patch_ad_banners(WP_REST_Request $request): WP_REST_Response
    {
        $body = (array) $request->get_json_params();
        $items = isset($body['items']) && is_array($body['items']) ? $body['items'] : array();
        $saved = Lexi_Merch::save_home_ad_banners($items);
        if (is_wp_error($saved)) {
            return Lexi_Security::error($saved->get_error_code(), $saved->get_error_message(), 422);
        }
        Lexi_Merch::invalidate_products_list_cache();
        return Lexi_Security::success(array(
            'message' => 'Ad banners saved successfully.',
            'items' => $saved,
            'count' => count($saved),
            'home_version' => (string) get_option('lexi_home_content_version'),
        ));
    }

    public static function admin_delete_ad_banner(WP_REST_Request $request): WP_REST_Response
    {
        $id = sanitize_key((string) $request->get_param('id'));
        if ('' === $id) {
            return Lexi_Security::error('banner_id_required', 'Banner ID is required.', 422);
        }

        $banners = Lexi_Merch::get_home_ad_banners(false);
        $filtered = array();
        $found = false;
        foreach ($banners as $banner) {
            if ((string) ($banner['id'] ?? '') !== $id) {
                $filtered[] = $banner;
            } else {
                $found = true;
            }
        }
        if (!$found) {
            return Lexi_Security::error('banner_not_found', 'Banner not found.', 404);
        }
        Lexi_Merch::save_home_ad_banners($filtered);
        Lexi_Merch::invalidate_products_list_cache();
        return Lexi_Security::success(array(
            'message' => 'Banner deleted.',
            'id' => $id,
            'deleted' => true,
            'home_version' => (string) get_option('lexi_home_content_version'),
        ));
    }

    public static function admin_get_pending_reviews(WP_REST_Request $request): WP_REST_Response
    {
        $request->set_param('status', 'hold');
        return self::admin_get_reviews($request);
    }

    public static function admin_approve_review(WP_REST_Request $request): WP_REST_Response
    {
        $request->set_param('status', 'approve');
        return self::admin_patch_review($request);
    }

    public static function admin_delete_review(WP_REST_Request $request): WP_REST_Response
    {
        $request->set_param('status', 'delete');
        return self::admin_patch_review($request);
    }

    private static function get_section(int $id): ?array
    {
        global $wpdb;

        if ($id <= 0) {
            return null;
        }

        $table = Lexi_Merch::home_sections_table();
        $row = $wpdb->get_row(
            $wpdb->prepare(
                "SELECT * FROM {$table} WHERE id = %d",
                $id
            ),
            ARRAY_A
        );

        if (!is_array($row)) {
            return null;
        }

        $term_name = null;
        $term_id = isset($row['term_id']) ? (int) $row['term_id'] : 0;
        if ($term_id > 0) {
            $term = get_term($term_id, 'product_cat');
            if ($term && !is_wp_error($term)) {
                $term_name = self::normalize_text($term->name);
            }
        }

        $items_count = (int) $wpdb->get_var(
            $wpdb->prepare(
                'SELECT COUNT(*) FROM ' . Lexi_Merch::home_section_items_table() . ' WHERE section_id = %d',
                $id
            )
        );

        return array(
            'id' => (int) ($row['id'] ?? 0),
            'title_ar' => self::normalize_text($row['title_ar'] ?? ''),
            'subtitle_ar' => self::normalize_text($row['subtitle_ar'] ?? ''),
            'title_en' => self::normalize_text($row['title_en'] ?? ''),
            'subtitle_en' => self::normalize_text($row['subtitle_en'] ?? ''),
            'type' => Lexi_Merch::normalize_section_type((string) ($row['type'] ?? 'manual_products')),
            'layout' => sanitize_key((string) ($row['layout'] ?? '')),
            'show_view_all' => ((int) ($row['show_view_all'] ?? 0)) === 1,
            'view_all_url' => (string) ($row['view_all_url'] ?? ''),
            'icon' => (string) ($row['icon'] ?? ''),
            'background_color' => Lexi_Merch::normalize_argb_hex((string) ($row['background_color'] ?? ''), ''),
            'accent_color' => Lexi_Merch::normalize_argb_hex((string) ($row['accent_color'] ?? ''), ''),
            'term_id' => isset($row['term_id']) ? (int) $row['term_id'] : null,
            'term_name' => $term_name,
            'items_count' => $items_count,
            'sort_order' => (int) ($row['sort_order'] ?? 0),
            'is_active' => ((int) ($row['is_active'] ?? 0)) === 1,
            'created_at' => (string) ($row['created_at'] ?? ''),
            'updated_at' => (string) ($row['updated_at'] ?? ''),
        );
    }

    private static function normalize_text($value): string
    {
        if (class_exists('Lexi_Text')) {
            return Lexi_Text::normalize($value);
        }
        return (string) $value;
    }

    private static function build_category_display_name(string $name, int $depth): string
    {
        if ($depth <= 0) {
            return $name;
        }

        return str_repeat('-- ', $depth) . $name;
    }

    public static function admin_schedule_deal(WP_REST_Request $request): WP_REST_Response
    {
        $body = (array) $request->get_json_params();

        $product_id = absint((int) ($body['product_id'] ?? 0));
        $sale_price = (float) ($body['sale_price'] ?? 0);
        $date_from = sanitize_text_field((string) ($body['date_from'] ?? ''));
        $date_to = sanitize_text_field((string) ($body['date_to'] ?? ''));

        if ($product_id <= 0) {
            return Lexi_Security::error('product_required', 'Product is required.', 422);
        }

        $product = wc_get_product($product_id);
        if (!$product || !($product instanceof WC_Product)) {
            return Lexi_Security::error('product_not_found', 'Product not found.', 404);
        }

        $prices = Lexi_Merch::resolve_product_prices($product);
        $regular_price = isset($prices['regular_price']) ? (float) $prices['regular_price'] : 0.0;
        if ($regular_price <= 0 && isset($prices['price'])) {
            $regular_price = (float) $prices['price'];
        }

        if ($sale_price <= 0) {
            $product->set_sale_price('');
            $product->set_date_on_sale_from('');
            $product->set_date_on_sale_to('');
            $product->delete_meta_data('_lexi_flash_deal_active');
            $product->delete_meta_data('_lexi_flash_deal_from_ts');
            $product->delete_meta_data('_lexi_flash_deal_to_ts');
            $product->delete_meta_data('_lexi_flash_deal_price');
            $product->save();
            if (function_exists('wc_delete_product_transients')) {
                wc_delete_product_transients($product_id);
            }
            clean_post_cache($product_id);
            Lexi_Merch::invalidate_products_list_cache();
            return Lexi_Security::success(array('message' => 'Deal removed.'));
        }

        if ($regular_price > 0 && $sale_price >= $regular_price) {
            return Lexi_Security::error('invalid_sale_price', 'Sale price must be lower than the product price.', 422);
        }

        $from_ts = is_numeric($date_from) ? (int) $date_from : strtotime($date_from);
        $to_ts = is_numeric($date_to) ? (int) $date_to : strtotime($date_to);
        if (!$from_ts || !$to_ts || $to_ts <= $from_ts) {
            return Lexi_Security::error('invalid_dates', 'Invalid deal date range.', 422);
        }

        try {
            $product->set_sale_price((string) $sale_price);
            $product->set_date_on_sale_from($from_ts);
            $product->set_date_on_sale_to($to_ts);
            $product->update_meta_data('_lexi_flash_deal_active', 'yes');
            $product->update_meta_data('_lexi_flash_deal_from_ts', (string) $from_ts);
            $product->update_meta_data('_lexi_flash_deal_to_ts', (string) $to_ts);
            $product->update_meta_data('_lexi_flash_deal_price', (string) $sale_price);
            $product->save();
            if (function_exists('wc_delete_product_transients')) {
                wc_delete_product_transients($product_id);
            }
            clean_post_cache($product_id);
            Lexi_Merch::invalidate_products_list_cache();

            return Lexi_Security::success(array(
                'message' => 'Deal scheduled.',
                'product_id' => $product_id,
                'sale_price' => $sale_price,
                'starts' => date('Y-m-d H:i:s', $from_ts),
                'ends' => date('Y-m-d H:i:s', $to_ts),
            ));
        } catch (\Exception $e) {
            return Lexi_Security::error('update_failed', 'Unable to save deal: ' . $e->getMessage(), 500);
        }
    }

    public static function admin_get_reviews(WP_REST_Request $request): WP_REST_Response
    {
        $status = sanitize_text_field((string) $request->get_param('status'));
        $page = max(1, (int) $request->get_param('page'));
        $per_page = min(100, max(1, (int) $request->get_param('per_page')));

        $comment_status = 'hold';
        if (in_array($status, array('approved', 'approve'), true)) {
            $comment_status = 'approve';
        } elseif ('trash' === $status) {
            $comment_status = 'trash';
        }

        $query = new WP_Comment_Query();
        $comments = $query->query(array(
            'status' => $comment_status,
            'type' => 'review',
            'number' => $per_page,
            'offset' => ($page - 1) * $per_page,
            'orderby' => 'comment_date_gmt',
            'order' => 'DESC',
        ));

        if (!is_array($comments)) {
            $comments = array();
        }

        $items = array();
        foreach ($comments as $comment) {
            if (!$comment instanceof WP_Comment) {
                continue;
            }

            $product_id = (int) $comment->comment_post_ID;
            $product = wc_get_product($product_id);
            $rating = (int) get_comment_meta($comment->comment_ID, 'rating', true);

            $items[] = array(
                'id' => (int) $comment->comment_ID,
                'product_id' => $product_id,
                'product_name' => $product instanceof WC_Product ? self::normalize_text($product->get_name()) : '',
                'author_name' => self::normalize_text($comment->comment_author),
                'content' => self::normalize_text($comment->comment_content),
                'rating' => $rating,
                'status' => self::normalize_review_status($comment->comment_approved),
                'created_at' => (string) $comment->comment_date_gmt,
            );
        }

        $total = (int) get_comments(array(
            'status' => $comment_status,
            'type' => 'review',
            'count' => true,
        ));

        return Lexi_Security::success(array(
            'items' => $items,
            'page' => $page,
            'per_page' => $per_page,
            'total' => $total,
            'total_pages' => (int) ceil($total / max(1, $per_page)),
        ));
    }

    public static function admin_patch_review(WP_REST_Request $request): WP_REST_Response
    {
        $id = absint((int) $request->get_param('id'));
        if ($id <= 0) {
            return Lexi_Security::error('review_required', 'Review ID is required.', 422);
        }

        $comment = get_comment($id);
        if (!$comment instanceof WP_Comment) {
            return Lexi_Security::error('review_not_found', 'Review not found.', 404);
        }

        $body = (array) $request->get_json_params();
        $status = strtolower(trim(sanitize_text_field((string) ($body['status'] ?? ''))));
        if ('' === $status) {
            return Lexi_Security::error('status_required', 'Status is required.', 422);
        }

        if (in_array($status, array('delete', 'deleted'), true)) {
            wp_delete_comment($id, true);
            return Lexi_Security::success(array('message' => 'Review deleted.'));
        }

        $mapped = '';
        if (in_array($status, array('approved', 'approve', '1'), true)) {
            $mapped = 'approve';
        } elseif (in_array($status, array('hold', 'pending', '0'), true)) {
            $mapped = 'hold';
        } elseif ('trash' === $status) {
            $mapped = 'trash';
        }

        if ('' === $mapped) {
            return Lexi_Security::error('invalid_status', 'Invalid review status.', 422);
        }

        $ok = wp_set_comment_status($id, $mapped, true);
        if (!$ok) {
            return Lexi_Security::error('update_failed', 'Unable to update review status right now.', 500);
        }

        return Lexi_Security::success(array('message' => 'Review updated.'));
    }

    private static function normalize_review_status($approved): string
    {
        if ('1' === (string) $approved || 'approve' === (string) $approved) {
            return 'approved';
        }
        if ('trash' === (string) $approved) {
            return 'trash';
        }
        return 'hold';
    }

    public static function admin_delete_deal(WP_REST_Request $request): WP_REST_Response
    {
        $product_id = absint((int) $request->get_param('id'));

        if ($product_id <= 0) {
            return Lexi_Security::error('product_required', 'Product ID is required.', 422);
        }

        $product = wc_get_product($product_id);
        if (!$product || !($product instanceof WC_Product)) {
            return Lexi_Security::error('product_not_found', 'Product not found.', 404);
        }

        try {
            $product->set_sale_price('');
            $product->set_date_on_sale_from('');
            $product->set_date_on_sale_to('');
            $product->delete_meta_data('_lexi_flash_deal_active');
            $product->delete_meta_data('_lexi_flash_deal_from_ts');
            $product->delete_meta_data('_lexi_flash_deal_to_ts');
            $product->delete_meta_data('_lexi_flash_deal_price');
            $product->save();

            if (function_exists('wc_delete_product_transients')) {
                wc_delete_product_transients($product_id);
            }
            clean_post_cache($product_id);
            Lexi_Merch::invalidate_products_list_cache();

            return Lexi_Security::success(array(
                'message' => 'Deal removed/cancelled successfully.',
                'product_id' => $product_id,
            ));
        } catch (\Exception $e) {
            return Lexi_Security::error('delete_failed', 'Unable to delete deal: ' . $e->getMessage(), 500);
        }
    }

    private static function normalize_home_section_url(string $url): string
    {
        $url = trim($url);
        if ('' === $url) {
            return '';
        }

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

    public static function admin_get_brands(WP_REST_Request $request): WP_REST_Response
    {
        if (!class_exists('Lexi_Routes_Public')) {
            return Lexi_Security::error('public_routes_missing', 'Public routes class not found.', 500);
        }

        $taxonomy = Lexi_Routes_Public::resolve_brand_taxonomy();
        if ('' === $taxonomy) {
            return Lexi_Security::success(array('items' => array(), 'brands_version' => (int) get_option('lexi_brands_version', 1)));
        }

        $terms = get_terms(array(
            'taxonomy'   => $taxonomy,
            'hide_empty' => false,
        ));

        if (is_wp_error($terms) || empty($terms)) {
            return Lexi_Security::success(array('items' => array(), 'brands_version' => (int) get_option('lexi_brands_version', 1)));
        }

        $items = array();
        foreach ($terms as $term) {
            $term_id = (int) $term->term_id;
            $is_active_meta = get_term_meta($term_id, 'lexi_brand_is_active', true);
            $is_active = ('' === $is_active_meta) ? true : filter_var($is_active_meta, FILTER_VALIDATE_BOOLEAN);
            $logo_url = Lexi_Routes_Public::resolve_brand_logo_url($term_id);
            $sort_order = (int) get_term_meta($term_id, 'lexi_brand_sort_order', true);

            $items[] = array(
                'id'             => $term_id,
                'name'           => self::normalize_text($term->name),
                'slug'           => (string) $term->slug,
                'logo_url'       => $logo_url,
                'image_url'      => $logo_url,
                'logo'           => $logo_url,
                'image'          => $logo_url,
                'thumbnail'      => $logo_url,
                'is_active'      => $is_active,
                'sort_order'     => $sort_order,
                'products_count' => (int) $term->count,
            );
        }

        usort($items, function($a, $b) {
            if ($a['sort_order'] !== $b['sort_order']) {
                return $a['sort_order'] <=> $b['sort_order'];
            }
            return strcasecmp($a['name'], $b['name']);
        });

        return Lexi_Security::success(array(
            'items' => $items,
            'brands_version' => (int) get_option('lexi_brands_version', 1),
        ));
    }

    public static function admin_create_brand(WP_REST_Request $request): WP_REST_Response
    {
        if (!class_exists('Lexi_Routes_Public')) {
            return Lexi_Security::error('public_routes_missing', 'Public routes class not found.', 500);
        }

        $taxonomy = Lexi_Routes_Public::resolve_brand_taxonomy();
        if ('' === $taxonomy) {
            return Lexi_Security::error('no_brand_taxonomy', 'Brand taxonomy not registered.', 500);
        }

        $body = (array) $request->get_json_params();
        $name = isset($body['name']) ? trim(sanitize_text_field($body['name'])) : '';
        if ('' === $name) {
            return Lexi_Security::error('name_required', 'Brand name is required.', 422);
        }

        $slug = isset($body['slug']) ? trim(sanitize_title($body['slug'])) : '';
        if ('' === $slug) {
            $slug = sanitize_title($name);
        }

        $term_data = wp_insert_term($name, $taxonomy, array('slug' => $slug));
        if (is_wp_error($term_data)) {
            return Lexi_Security::error('create_failed', $term_data->get_error_message(), 400);
        }

        $term_id = (int) $term_data['term_id'];

        $logo_url = isset($body['logo_url']) ? esc_url_raw($body['logo_url']) : '';
        $is_active = isset($body['is_active']) ? filter_var($body['is_active'], FILTER_VALIDATE_BOOLEAN) : true;
        $sort_order = isset($body['sort_order']) ? (int) $body['sort_order'] : 0;

        update_term_meta($term_id, 'lexi_brand_logo_url', $logo_url);
        update_term_meta($term_id, 'lexi_brand_is_active', $is_active ? '1' : '0');
        update_term_meta($term_id, 'lexi_brand_sort_order', $sort_order);

        Lexi_Merch::invalidate_brands_cache($term_id);
        $new_version = (int) get_option('lexi_brands_version', 1);
        Lexi_Merch::invalidate_products_list_cache();

        return Lexi_Security::success(array(
            'id' => $term_id,
            'name' => $name,
            'slug' => $slug,
            'logo_url' => $logo_url,
            'image_url' => $logo_url,
            'logo' => $logo_url,
            'image' => $logo_url,
            'thumbnail' => $logo_url,
            'is_active' => $is_active,
            'sort_order' => $sort_order,
            'products_count' => 0,
            'brands_version' => $new_version,
            'message' => 'Brand created successfully.',
        ), 201);
    }

    public static function admin_update_brand(WP_REST_Request $request): WP_REST_Response
    {
        if (!class_exists('Lexi_Routes_Public')) {
            return Lexi_Security::error('public_routes_missing', 'Public routes class not found.', 500);
        }

        $taxonomy = Lexi_Routes_Public::resolve_brand_taxonomy();
        if ('' === $taxonomy) {
            return Lexi_Security::error('no_brand_taxonomy', 'Brand taxonomy not registered.', 500);
        }

        $term_id = absint((int) $request->get_param('id'));
        $term = get_term($term_id, $taxonomy);
        if (!$term || is_wp_error($term)) {
            return Lexi_Security::error('brand_not_found', 'Brand not found.', 404);
        }

        $body = (array) $request->get_json_params();
        $update_args = array();

        if (isset($body['name'])) {
            $name = trim(sanitize_text_field($body['name']));
            if ('' !== $name) {
                $update_args['name'] = $name;
            }
        }

        if (isset($body['slug'])) {
            $slug = trim(sanitize_title($body['slug']));
            if ('' !== $slug) {
                $update_args['slug'] = $slug;
            }
        }

        if (!empty($update_args)) {
            $updated = wp_update_term($term_id, $taxonomy, $update_args);
            if (is_wp_error($updated)) {
                return Lexi_Security::error('update_failed', $updated->get_error_message(), 400);
            }
        }

        if (isset($body['logo_url'])) {
            update_term_meta($term_id, 'lexi_brand_logo_url', esc_url_raw($body['logo_url']));
        }

        if (isset($body['is_active'])) {
            $is_active = filter_var($body['is_active'], FILTER_VALIDATE_BOOLEAN);
            update_term_meta($term_id, 'lexi_brand_is_active', $is_active ? '1' : '0');
        }

        if (isset($body['sort_order'])) {
            update_term_meta($term_id, 'lexi_brand_sort_order', (int) $body['sort_order']);
        }

        Lexi_Merch::invalidate_brands_cache($term_id);
        $new_version = (int) get_option('lexi_brands_version', 1);
        Lexi_Merch::invalidate_products_list_cache();

        $updated_term = get_term($term_id, $taxonomy);
        $logo_url = (string) get_term_meta($term_id, 'lexi_brand_logo_url', true);
        $is_active_meta = get_term_meta($term_id, 'lexi_brand_is_active', true);
        $is_active = ('' === $is_active_meta) ? true : filter_var($is_active_meta, FILTER_VALIDATE_BOOLEAN);
        $sort_order = (int) get_term_meta($term_id, 'lexi_brand_sort_order', true);

        return Lexi_Security::success(array(
            'message' => 'Brand updated successfully.',
            'item' => array(
                'id' => $term_id,
                'name' => self::normalize_text($updated_term->name),
                'slug' => (string) $updated_term->slug,
                'logo_url' => $logo_url,
                'image_url' => $logo_url,
                'logo' => $logo_url,
                'image' => $logo_url,
                'thumbnail' => $logo_url,
                'is_active' => $is_active,
                'sort_order' => $sort_order,
                'products_count' => (int) $updated_term->count,
            ),
            'brands_version' => $new_version,
        ));
    }

    public static function admin_delete_brand(WP_REST_Request $request): WP_REST_Response
    {
        if (!class_exists('Lexi_Routes_Public')) {
            return Lexi_Security::error('public_routes_missing', 'Public routes class not found.', 500);
        }

        $taxonomy = Lexi_Routes_Public::resolve_brand_taxonomy();
        if ('' === $taxonomy) {
            return Lexi_Security::error('no_brand_taxonomy', 'Brand taxonomy not registered.', 500);
        }

        $term_id = absint((int) $request->get_param('id'));
        $term = get_term($term_id, $taxonomy);
        if (!$term || is_wp_error($term)) {
            return Lexi_Security::error('brand_not_found', 'Brand not found.', 404);
        }

        $deleted = wp_delete_term($term_id, $taxonomy);
        if (is_wp_error($deleted)) {
            return Lexi_Security::error('delete_failed', $deleted->get_error_message(), 400);
        }
        if (false === $deleted) {
            return Lexi_Security::error('brand_not_deleted', 'Brand was not deleted.', 404);
        }

        Lexi_Merch::invalidate_brands_cache($term_id);
        $new_version = (int) get_option('lexi_brands_version', 1);
        Lexi_Merch::invalidate_products_list_cache();

        return Lexi_Security::success(array(
            'message' => 'Brand deleted successfully.',
            'id' => $term_id,
            'deleted' => true,
            'brands_version' => $new_version,
        ));
    }

    public static function admin_reorder_brands(WP_REST_Request $request): WP_REST_Response
    {
        if (!class_exists('Lexi_Routes_Public')) {
            return Lexi_Security::error('public_routes_missing', 'Public routes class not found.', 500);
        }

        $taxonomy = Lexi_Routes_Public::resolve_brand_taxonomy();
        if ('' === $taxonomy) {
            return Lexi_Security::error('no_brand_taxonomy', 'Brand taxonomy not registered.', 500);
        }

        $body = (array) $request->get_json_params();
        $items = isset($body['items']) && is_array($body['items']) ? $body['items'] : array();
        if (empty($items)) {
            return Lexi_Security::error('items_required', 'Brands reorder list is required.', 422);
        }

        foreach ($items as $item) {
            if (!is_array($item)) {
                continue;
            }
            $term_id = absint((int) ($item['id'] ?? 0));
            if ($term_id <= 0) {
                continue;
            }
            $sort_order = max(0, (int) ($item['sort_order'] ?? 0));
            update_term_meta($term_id, 'lexi_brand_sort_order', $sort_order);
        }

        Lexi_Merch::invalidate_brands_cache(0);
        $new_version = (int) get_option('lexi_brands_version', 1);
        Lexi_Merch::invalidate_products_list_cache();

        return Lexi_Security::success(array(
            'message' => 'Brands reordered successfully.',
            'brands_version' => $new_version,
        ));
    }

    public static function admin_get_discovery_tabs(WP_REST_Request $request): WP_REST_Response
    {
        $tabs = Lexi_Merch::get_discovery_tabs();
        return Lexi_Security::success(array(
            'items' => $tabs,
            'home_version' => (string) get_option('lexi_home_content_version'),
        ));
    }

    public static function admin_create_discovery_tab(WP_REST_Request $request): WP_REST_Response
    {
        $body = (array) $request->get_json_params();
        $tabs = Lexi_Merch::get_discovery_tabs();

        $max_id = 0;
        foreach ($tabs as $t) {
            if ($t['id'] > $max_id) {
                $max_id = $t['id'];
            }
        }
        $new_id = $max_id + 1;

        $background_color = self::normalize_optional_argb_color($body['background_color'] ?? '', 'background_color');
        if (is_wp_error($background_color)) {
            return Lexi_Security::error($background_color->get_error_code(), $background_color->get_error_message(), 422);
        }
        $accent_color = self::normalize_optional_argb_color($body['accent_color'] ?? '', 'accent_color');
        if (is_wp_error($accent_color)) {
            return Lexi_Security::error($accent_color->get_error_code(), $accent_color->get_error_message(), 422);
        }

        $new_tab = array(
            'id' => $new_id,
            'key' => sanitize_key($body['key'] ?? 'tab_' . $new_id),
            'title_ar' => sanitize_text_field($body['title_ar'] ?? ''),
            'source' => sanitize_key($body['source'] ?? 'manual_products'),
            'icon_key' => sanitize_key($body['icon_key'] ?? ''),
            'icon_url' => esc_url_raw($body['icon_url'] ?? ''),
            'background_color' => $background_color,
            'accent_color' => $accent_color,
            'is_active' => !isset($body['is_active']) || !empty($body['is_active']),
            'sort_order' => (int) ($body['sort_order'] ?? count($tabs)),
            'limit' => (int) ($body['limit'] ?? 12),
            'product_ids' => array(),
        );

        $tabs[] = $new_tab;
        if (!Lexi_Merch::save_discovery_tabs($tabs)) {
            return Lexi_Security::error('tab_save_verification_failed', 'تم تنفيذ الحفظ لكن التبويب لم يثبت في التخزين.', 500);
        }

        $new_tab['home_version'] = (string) get_option('lexi_home_content_version');
        return Lexi_Security::success($new_tab);
    }

    public static function admin_reorder_discovery_tabs(WP_REST_Request $request): WP_REST_Response
    {
        $body = (array) $request->get_json_params();
        $orders = isset($body['orders']) && is_array($body['orders']) ? $body['orders'] : array();

        $tabs = Lexi_Merch::get_discovery_tabs();
        $tab_map = array();
        foreach ($tabs as $t) {
            $tab_map[$t['id']] = $t;
        }

        foreach ($orders as $order) {
            if (!is_array($order)) {
                continue;
            }
            $id = (int) ($order['id'] ?? 0);
            $sort = (int) ($order['sort_order'] ?? 0);
            if (isset($tab_map[$id])) {
                $tab_map[$id]['sort_order'] = $sort;
            }
        }

        $new_tabs = array_values($tab_map);
        usort($new_tabs, function($a, $b) {
            return $a['sort_order'] <=> $b['sort_order'];
        });

        if (!Lexi_Merch::save_discovery_tabs($new_tabs)) {
            return Lexi_Security::error('tabs_reorder_verification_failed', 'تم تنفيذ الترتيب لكن التبويبات لم تثبت في التخزين.', 500);
        }
        return Lexi_Security::success(array(
            'message' => 'Tabs reordered successfully.',
            'items' => $new_tabs,
            'home_version' => (string) get_option('lexi_home_content_version'),
        ));
    }

    public static function admin_update_discovery_tab(WP_REST_Request $request): WP_REST_Response
    {
        $id = (int) $request->get_param('id');
        $body = (array) $request->get_json_params();
        $tabs = Lexi_Merch::get_discovery_tabs();

        $found_index = -1;
        for ($i = 0; $i < count($tabs); $i++) {
            if ($tabs[$i]['id'] === $id) {
                $found_index = $i;
                break;
            }
        }

        if ($found_index === -1) {
            return Lexi_Security::error('tab_not_found', 'Discovery tab not found.', 404);
        }

        $tab = $tabs[$found_index];
        if (isset($body['key'])) {
            $tab['key'] = sanitize_key($body['key']);
        }
        if (isset($body['title_en'])) {
            $tab['title_en'] = sanitize_text_field($body['title_en']);
        }
        if (isset($body['title_ar'])) {
            $tab['title_ar'] = sanitize_text_field($body['title_ar']);
        }
        if (isset($body['source'])) {
            $tab['source'] = sanitize_key($body['source']);
        }
        if (isset($body['icon_key'])) {
            $tab['icon_key'] = sanitize_key($body['icon_key']);
        }
        if (isset($body['icon_url'])) {
            $tab['icon_url'] = esc_url_raw($body['icon_url']);
        }
        if (isset($body['background_color'])) {
            $background_color = self::normalize_optional_argb_color($body['background_color'], 'background_color');
            if (is_wp_error($background_color)) {
                return Lexi_Security::error($background_color->get_error_code(), $background_color->get_error_message(), 422);
            }
            $tab['background_color'] = $background_color;
        }
        if (isset($body['accent_color'])) {
            $accent_color = self::normalize_optional_argb_color($body['accent_color'], 'accent_color');
            if (is_wp_error($accent_color)) {
                return Lexi_Security::error($accent_color->get_error_code(), $accent_color->get_error_message(), 422);
            }
            $tab['accent_color'] = $accent_color;
        }
        if (isset($body['is_active'])) {
            $tab['is_active'] = !empty($body['is_active']);
        }
        if (isset($body['sort_order'])) {
            $tab['sort_order'] = (int) $body['sort_order'];
        }
        if (isset($body['limit'])) {
            $tab['limit'] = (int) $body['limit'];
        }

        $tabs[$found_index] = $tab;
        if (!Lexi_Merch::save_discovery_tabs($tabs)) {
            return Lexi_Security::error('tab_save_verification_failed', 'تم تنفيذ الحفظ لكن التبويب لم يثبت في التخزين.', 500);
        }

        $tab['home_version'] = (string) get_option('lexi_home_content_version');
        return Lexi_Security::success($tab);
    }

    public static function admin_delete_discovery_tab(WP_REST_Request $request): WP_REST_Response
    {
        $id = (int) $request->get_param('id');
        $tabs = Lexi_Merch::get_discovery_tabs();

        $new_tabs = array();
        $found = false;
        foreach ($tabs as $tab) {
            if ($tab['id'] === $id) {
                $found = true;
                continue;
            }
            $new_tabs[] = $tab;
        }

        if (!$found) {
            return Lexi_Security::error('tab_not_found', 'Discovery tab not found.', 404);
        }

        if (!Lexi_Merch::save_discovery_tabs($new_tabs)) {
            return Lexi_Security::error('tab_delete_verification_failed', 'تم تنفيذ الحذف لكن التبويبات لم تثبت في التخزين.', 500);
        }
        return Lexi_Security::success(array(
            'message' => 'Tab deleted successfully.',
            'id' => $id,
            'deleted' => true,
            'home_version' => (string) get_option('lexi_home_content_version'),
        ));
    }

    public static function admin_get_discovery_tab_items(WP_REST_Request $request): WP_REST_Response
    {
        $id = (int) $request->get_param('id');
        $tabs = Lexi_Merch::get_discovery_tabs();

        $found_tab = null;
        foreach ($tabs as $tab) {
            if ($tab['id'] === $id) {
                $found_tab = $tab;
                break;
            }
        }

        if (!$found_tab) {
            return Lexi_Security::error('tab_not_found', 'Discovery tab not found.', 404);
        }

        $product_ids = isset($found_tab['product_ids']) && is_array($found_tab['product_ids']) ? $found_tab['product_ids'] : array();
        if (empty($product_ids)) {
            return Lexi_Security::success(array(
                'items' => array(),
                'tab_id' => $id,
                'product_ids' => array(),
                'items_count' => 0,
                'home_version' => (string) get_option('lexi_home_content_version'),
            ));
        }

        $products = Lexi_Merch::get_products_by_ids($product_ids);
        $result = array();
        foreach ($product_ids as $pid) {
            if (isset($products[$pid])) {
                $result[] = Lexi_Merch::format_product_for_list_api($products[$pid]);
            }
        }

        return Lexi_Security::success(array(
            'items' => $result,
            'tab_id' => $id,
            'product_ids' => array_values(array_map('intval', $product_ids)),
            'items_count' => count($result),
            'home_version' => (string) get_option('lexi_home_content_version'),
        ));
    }

    public static function admin_add_discovery_tab_item(WP_REST_Request $request): WP_REST_Response
    {
        $id = (int) $request->get_param('id');
        $body = (array) $request->get_json_params();
        $product_id = (int) ($body['product_id'] ?? 0);
        $product = wc_get_product($product_id);
        if (!$product instanceof WC_Product || 'publish' !== get_post_status($product_id)) {
            return Lexi_Security::error('product_not_available', 'المنتج غير موجود أو غير منشور.', 422);
        }

        $tabs = Lexi_Merch::get_discovery_tabs();
        $found_index = -1;
        for ($i = 0; $i < count($tabs); $i++) {
            if ($tabs[$i]['id'] === $id) {
                $found_index = $i;
                break;
            }
        }

        if ($found_index === -1) {
            return Lexi_Security::error('tab_not_found', 'Discovery tab not found.', 404);
        }

        $tab = $tabs[$found_index];
        if (!is_array($tab['product_ids'])) {
            $tab['product_ids'] = array();
        }

        if (in_array($product_id, $tab['product_ids'], true)) {
            return Lexi_Security::error(
                'product_already_in_tab',
                'هذا المنتج مضاف مسبقاً لهذا التبويب.',
                409
            );
        }

        $tab['product_ids'][] = $product_id;
        $tabs[$found_index] = $tab;
        if (!Lexi_Merch::save_discovery_tabs($tabs)) {
            return Lexi_Security::error('tab_item_save_verification_failed', 'تم تنفيذ الإضافة لكن منتجات التبويب لم تثبت في التخزين.', 500);
        }

        return Lexi_Security::success(array(
            'message' => 'Product added to tab successfully.',
            'tab_id' => $id,
            'product_ids' => $tab['product_ids'],
            'items_count' => count($tab['product_ids']),
            'home_version' => (string) get_option('lexi_home_content_version'),
        ));
    }

    public static function admin_reorder_discovery_tab_items(WP_REST_Request $request): WP_REST_Response
    {
        $id = (int) $request->get_param('id');
        $body = (array) $request->get_json_params();
        $product_ids = isset($body['product_ids']) && is_array($body['product_ids']) ? array_map('intval', $body['product_ids']) : array();

        $tabs = Lexi_Merch::get_discovery_tabs();
        $found_index = -1;
        for ($i = 0; $i < count($tabs); $i++) {
            if ($tabs[$i]['id'] === $id) {
                $found_index = $i;
                break;
            }
        }

        if ($found_index === -1) {
            return Lexi_Security::error('tab_not_found', 'Discovery tab not found.', 404);
        }

        $current_ids = isset($tabs[$found_index]['product_ids']) && is_array($tabs[$found_index]['product_ids'])
            ? array_values(array_unique(array_map('intval', $tabs[$found_index]['product_ids'])))
            : array();
        $product_ids = array_values(array_unique(array_filter(array_map('intval', $product_ids))));

        $current_sorted = $current_ids;
        $requested_sorted = $product_ids;
        sort($current_sorted, SORT_NUMERIC);
        sort($requested_sorted, SORT_NUMERIC);
        if ($current_sorted !== $requested_sorted) {
            return Lexi_Security::error(
                'invalid_reorder_items',
                'قائمة الترتيب يجب أن تحتوي نفس منتجات التبويب الحالية بدون إضافة أو حذف.',
                422,
                array(
                    'current_product_ids' => $current_ids,
                    'requested_product_ids' => $product_ids,
                )
            );
        }

        $tabs[$found_index]['product_ids'] = $product_ids;
        if (!Lexi_Merch::save_discovery_tabs($tabs)) {
            return Lexi_Security::error('tab_items_reorder_verification_failed', 'تم تنفيذ الترتيب لكن منتجات التبويب لم تثبت في التخزين.', 500);
        }

        return Lexi_Security::success(array(
            'message' => 'Items reordered successfully.',
            'tab_id' => $id,
            'product_ids' => $product_ids,
            'items_count' => count($product_ids),
            'home_version' => (string) get_option('lexi_home_content_version'),
        ));
    }

    public static function admin_delete_discovery_tab_item(WP_REST_Request $request): WP_REST_Response
    {
        $id = (int) $request->get_param('id');
        $product_id = (int) $request->get_param('product_id');

        $tabs = Lexi_Merch::get_discovery_tabs();
        $found_index = -1;
        for ($i = 0; $i < count($tabs); $i++) {
            if ($tabs[$i]['id'] === $id) {
                $found_index = $i;
                break;
            }
        }

        if ($found_index === -1) {
            return Lexi_Security::error('tab_not_found', 'Discovery tab not found.', 404);
        }

        $tab = $tabs[$found_index];
        if (!isset($tab['product_ids']) || !is_array($tab['product_ids'])) {
            return Lexi_Security::error('invalid_tab_products', 'قائمة منتجات التبويب غير صالحة.', 422);
        }

        $tab['product_ids'] = array_values(array_unique(array_map('intval', $tab['product_ids'])));
        $key = array_search($product_id, $tab['product_ids'], true);
        if (false === $key) {
            return Lexi_Security::error(
                'product_not_in_tab',
                'المنتج غير موجود داخل هذا التبويب.',
                404
            );
        }

        unset($tab['product_ids'][$key]);
        $tab['product_ids'] = array_values($tab['product_ids']);

        $tabs[$found_index] = $tab;
        if (!Lexi_Merch::save_discovery_tabs($tabs)) {
            return Lexi_Security::error('tab_item_delete_verification_failed', 'تم تنفيذ الحذف لكن منتجات التبويب لم تثبت في التخزين.', 500);
        }

        return Lexi_Security::success(array(
            'message' => 'تم حذف المنتج من التبويب.',
            'tab_id' => $id,
            'product_id' => $product_id,
            'remaining_product_ids' => $tab['product_ids'],
            'items_count' => count($tab['product_ids']),
            'home_version' => (string) get_option('lexi_home_content_version'),
            'removed' => true,
        ));
    }

    /**
     * Normalize optional admin color payloads without silently accepting invalid values.
     *
     * @param mixed  $value Raw request value.
     * @param string $field Field name for the REST error code.
     * @return string|WP_Error
     */
    private static function normalize_optional_argb_color($value, string $field)
    {
        $raw = strtoupper(trim(str_replace('#', '', (string) $value)));
        if ('' === $raw) {
            return '';
        }

        if (6 === strlen($raw) && preg_match('/^[0-9A-F]{6}$/', $raw)) {
            return 'FF' . $raw;
        }

        if (8 === strlen($raw) && preg_match('/^[0-9A-F]{8}$/', $raw)) {
            return $raw;
        }

        return new WP_Error(
            'invalid_' . sanitize_key($field),
            'لون غير صالح. استخدم #RRGGBB أو AARRGGBB.'
        );
    }
}
