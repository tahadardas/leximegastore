<?php
/**
 * Main plugin bootstrap: singleton, custom order statuses, route loading.
 *
 * @package Lexi_API
 */

defined('ABSPATH') || exit;

class Lexi_Plugin
{
    private const HOOK_DAILY_SHAMCASH_CLEANUP = 'lexi_daily_cleanup_shamcash';
    private const HOOK_ASSIGNMENT_TTL_CLEANUP = 'lexi_assignment_ttl_cleanup';
    private const HOOK_QUICK_OFFERS_EXPIRE = 'lexi_quick_offers_expire';
    private const OPTION_SHAMCASH_METHOD_MIGRATION = 'lexi_shamcash_method_migrated_v1';
    private const ORDER_EVENTS_META_BOX_ID = 'lexi_order_events_audit';

    /** @var self|null */
    private static ?self $instance = null;

    /** @var array<string,bool> */
    private static array $request_cache_invalidations = array();

    /**
     * Singleton accessor.
     */
    public static function instance(): self
    {
        if (null === self::$instance) {
            self::$instance = new self();
        }

        return self::$instance;
    }

    private static function should_skip_request_cache_invalidation(string $scope, int $term_id): bool
    {
        $key = $scope . ':' . max(0, $term_id);

        if (isset(self::$request_cache_invalidations[$key])) {
            return true;
        }

        self::$request_cache_invalidations[$key] = true;
        return false;
    }

    /**
     * Constructor hooks.
     */
    private function __construct()
    {
        add_action('init', array($this, 'register_delivery_agent_role'), 5);

        add_action('init', array($this, 'register_order_statuses'));
        add_filter('wc_order_statuses', array($this, 'add_order_statuses'));
        add_filter('bulk_actions-edit-shop_order', array($this, 'add_bulk_actions'));
        add_action('admin_head', array($this, 'render_admin_order_status_styles'));
        add_action('add_meta_boxes_shop_order', array($this, 'register_order_events_meta_box'));
        add_action('add_meta_boxes_woocommerce_page_wc-orders', array($this, 'register_order_events_meta_box'));

        Lexi_Emails::init();

        add_action('rest_api_init', array($this, 'register_routes'));

        add_action('register_form', array($this, 'render_wp_register_phone_field'));
        add_filter('registration_errors', array($this, 'validate_wp_register_phone_field'), 10, 3);
        add_action('user_register', array($this, 'save_wp_register_phone_meta'));
        add_action('user_register', array(__CLASS__, 'notify_new_user_registration'), 20);

        add_action('woocommerce_order_status_completed', array($this, 'ai_track_purchase'));
        add_action('woocommerce_order_status_processing', array($this, 'ai_track_purchase'));

        add_action('lexi_ai_hourly_aggregation', array($this, 'ai_hourly_aggregation'));
        add_action('lexi_ai_daily_aggregation', array($this, 'ai_daily_aggregation'));

        add_filter('cron_schedules', array(__CLASS__, 'register_cron_schedules'));
        add_action(self::HOOK_DAILY_SHAMCASH_CLEANUP, array($this, 'cleanup_old_shamcash_orders'));
        add_action(self::HOOK_ASSIGNMENT_TTL_CLEANUP, array($this, 'cleanup_expired_assignments'));
        add_action(self::HOOK_QUICK_OFFERS_EXPIRE, array($this, 'expire_quick_offers'));

        if (class_exists('Lexi_Quick_Offers')) {
            add_action('lexi_quick_offers_updated', array('Lexi_Quick_Offers', 'send_fcm_notification'), 10, 2);
        }

        add_action('init', array($this, 'maybe_run_shamcash_method_migration'), 20);

        add_action('admin_menu', array($this, 'register_admin_dashboard_menu'));
        add_action('admin_enqueue_scripts', array($this, 'enqueue_admin_dashboard_assets'));

        add_action('save_post_product', array($this, 'invalidate_merchandising_cache'), 20);
        add_action('woocommerce_update_product', array($this, 'invalidate_merchandising_cache'), 20);
        add_action('created_product_cat', array($this, 'invalidate_category_ordering_cache'), 20);
        add_action('edited_product_cat', array($this, 'invalidate_category_ordering_cache'), 20);
        add_action('delete_product_cat', array($this, 'invalidate_category_ordering_cache'), 20);

        // Product category custom colors
        add_action('product_cat_add_form_fields', array($this, 'add_category_color_fields'), 10, 1);
        add_action('product_cat_edit_form_fields', array($this, 'edit_category_color_fields'), 10, 2);
        add_action('created_product_cat', array($this, 'save_category_colors'), 10, 1);
        add_action('edited_product_cat', array($this, 'save_category_colors'), 10, 1);
        add_action('admin_notices', array($this, 'render_category_color_admin_notices'));

        add_action('added_term_meta', array($this, 'maybe_invalidate_product_cat_order_cache'), 20, 4);
        add_action('updated_term_meta', array($this, 'maybe_invalidate_product_cat_order_cache'), 20, 4);
        add_action('deleted_term_meta', array($this, 'maybe_invalidate_product_cat_order_cache'), 20, 4);

        // Category Visual Settings monitoring
        add_action('added_term_meta', array($this, 'maybe_invalidate_product_cat_visual_cache'), 20, 4);
        add_action('updated_term_meta', array($this, 'maybe_invalidate_product_cat_visual_cache'), 20, 4);
        add_action('deleted_term_meta', array($this, 'maybe_invalidate_product_cat_visual_cache'), 20, 4);

        // Brands taxonomy & metadata monitoring
        add_action('created_term', array($this, 'maybe_invalidate_brand_taxonomy_cache'), 20, 3);
        add_action('edited_term', array($this, 'maybe_invalidate_brand_taxonomy_cache'), 20, 3);
        add_action('delete_term', array($this, 'maybe_invalidate_brand_taxonomy_cache'), 20, 3);
        add_action('added_term_meta', array($this, 'maybe_invalidate_brand_meta_cache'), 20, 4);
        add_action('updated_term_meta', array($this, 'maybe_invalidate_brand_meta_cache'), 20, 4);
        add_action('deleted_term_meta', array($this, 'maybe_invalidate_brand_meta_cache'), 20, 4);

        add_action('woocommerce_after_term_ordering', array($this, 'invalidate_category_ordering_cache'), 20);
    }

    /**
     * Periodic quick offers expiration check.
     */
    public function expire_quick_offers(): void
    {
        if (class_exists('Lexi_Quick_Offers')) {
            Lexi_Quick_Offers::expire_offers();
        }
    }

    /**
     * Keep public product list caches fresh after WordPress product edits.
     */
    public function invalidate_merchandising_cache(...$args): void
    {
        if (class_exists('Lexi_Merch')) {
            Lexi_Merch::invalidate_products_list_cache();
        }
    }

    /**
     * Keep public category/product ordering fresh after taxonomy edits.
     */
    public function invalidate_category_ordering_cache(...$args): void
    {
        if (class_exists('Lexi_Merch')) {
            Lexi_Merch::invalidate_category_ordering_cache();
        }
    }

    /**
     * WooCommerce product category drag sorting writes term meta directly.
     */
    public function maybe_invalidate_product_cat_order_cache($meta_id, $term_id, $meta_key, $meta_value): void
    {
        $key = (string) $meta_key;
        if ('order' !== $key && 'lexi_sort_order' !== $key) {
            return;
        }

        $term = get_term((int) $term_id, 'product_cat');
        if (!$term instanceof WP_Term || is_wp_error($term)) {
            return;
        }

        $this->invalidate_category_ordering_cache();
    }

    /**
     * Invalidate category strip visual cache when related meta keys change.
     */
    public function maybe_invalidate_product_cat_visual_cache($meta_id, $term_id, $meta_key, $meta_value = null): void
    {
        $key = (string) $meta_key;
        $visual_keys = array(
            'lexi_background_color',
            'lexi_circle_background_color',
            'lexi_accent_color',
            'lexi_strip_background_color',
            'lexi_strip_card_background_color',
            'lexi_strip_border_color',
            'lexi_strip_circle_background_color',
            'lexi_strip_accent_color',
            'lexi_strip_text_color',
            'lexi_visible_in_home_strip',
            'lexi_strip_label_ar',
            'lexi_strip_icon_url',
            'thumbnail_id',
            'order',
            'display_order',
        );

        if (!in_array($key, $visual_keys, true)) {
            return;
        }

        $term = get_term((int) $term_id, 'product_cat');
        if (!$term instanceof WP_Term || is_wp_error($term)) {
            return;
        }

        if (class_exists('Lexi_Merch')) {
            if (self::should_skip_request_cache_invalidation('category_visual', (int) $term_id)) {
                return;
            }

            Lexi_Merch::invalidate_categories_visual_cache((int) $term_id);
        }
    }

    /**
     * Invalidate brands cache when brand terms are created/edited/deleted.
     */
    public function maybe_invalidate_brand_taxonomy_cache($term_id, $tt_id, $taxonomy): void
    {
        if (class_exists('Lexi_Merch') && Lexi_Merch::is_brand_taxonomy($taxonomy)) {
            if (self::should_skip_request_cache_invalidation('brand', (int) $term_id)) {
                return;
            }

            Lexi_Merch::invalidate_brands_cache((int) $term_id);
        }
    }

    /**
     * Invalidate brands cache when brand metadata keys change.
     */
    public function maybe_invalidate_brand_meta_cache($meta_id, $term_id, $meta_key, $meta_value = null): void
    {
        $key = (string) $meta_key;
        $brand_keys = array(
            'lexi_brand_logo_url',
            'lexi_brand_image_url',
            'lexi_brand_logo_id',
            'thumbnail_id',
            'pwb_brand_image',
            'brand_thumbnail_id',
            'order',
            'display_order',
            'lexi_brand_sort_order',
            'lexi_brand_is_active',
        );

        if (!in_array($key, $brand_keys, true)) {
            return;
        }

        if (class_exists('Lexi_Merch')) {
            // Find which taxonomy this term belongs to
            $brand_taxonomies = array(
                'product_brand',
                'pwb-brand',
                'yith_product_brand',
                'berocket_brand',
                'brand',
                'pa_brand',
            );
            foreach ($brand_taxonomies as $taxonomy) {
                $term = get_term((int) $term_id, $taxonomy);
                if ($term instanceof WP_Term && !is_wp_error($term)) {
                    if (self::should_skip_request_cache_invalidation('brand', (int) $term_id)) {
                        return;
                    }

                    Lexi_Merch::invalidate_brands_cache((int) $term_id);
                    break;
                }
            }
        }
    }

    /**
     * Ensure all plugin schedules exist.
     */
    public static function ensure_scheduled_events(): void
    {
        if (!wp_next_scheduled(self::HOOK_DAILY_SHAMCASH_CLEANUP)) {
            wp_schedule_event(time(), 'daily', self::HOOK_DAILY_SHAMCASH_CLEANUP);
        }

        if (!wp_next_scheduled(self::HOOK_ASSIGNMENT_TTL_CLEANUP)) {
            wp_schedule_event(time(), 'lexi_every_five_minutes', self::HOOK_ASSIGNMENT_TTL_CLEANUP);
        }

        if (!wp_next_scheduled(self::HOOK_QUICK_OFFERS_EXPIRE)) {
            wp_schedule_event(time(), 'lexi_every_five_minutes', self::HOOK_QUICK_OFFERS_EXPIRE);
        }
    }

    /**
     * Activation-only maintenance tasks.
     */
    public static function run_on_activation_tasks(): void
    {
        self::ensure_scheduled_events();
        self::migrate_shamcash_payment_method_ids(true);
    }

    /**
     * Add short custom interval for assignment TTL cleanup.
     *
     * @param array<string,array<string,mixed>> $schedules
     * @return array<string,array<string,mixed>>
     */
    public static function register_cron_schedules(array $schedules): array
    {
        if (!isset($schedules['lexi_every_five_minutes'])) {
            $schedules['lexi_every_five_minutes'] = array(
                'interval' => 5 * MINUTE_IN_SECONDS,
                'display' => 'Every 5 Minutes (Lexi)',
            );
        }

        return $schedules;
    }

    /**
     * One-time migration for old ShamCash payment method id.
     */
    public function maybe_run_shamcash_method_migration(): void
    {
        self::migrate_shamcash_payment_method_ids(false);
    }

    public static function migrate_shamcash_payment_method_ids(bool $force = false): void
    {
        $already = get_option(self::OPTION_SHAMCASH_METHOD_MIGRATION, array());
        if (!$force && is_array($already) && !empty($already['done'])) {
            return;
        }

        $legacy_ids = wc_get_orders(array(
            'limit' => -1,
            'return' => 'ids',
            'payment_method' => Lexi_Order_Flow::PAYMENT_METHOD_SHAMCASH_LEGACY,
        ));
        $meta_ids = wc_get_orders(array(
            'limit' => -1,
            'return' => 'ids',
            'meta_key' => '_lexi_payment_method',
            'meta_value' => Lexi_Order_Flow::PAYMENT_METHOD_SHAMCASH_LEGACY,
        ));

        $candidate_ids = array_unique(array_map('intval', array_merge((array) $legacy_ids, (array) $meta_ids)));
        $migrated = 0;
        foreach ($candidate_ids as $order_id) {
            $order = wc_get_order((int) $order_id);
            if (!$order instanceof WC_Order) {
                continue;
            }

            $raw_method = strtolower(trim((string) $order->get_payment_method()));
            $meta_method = strtolower(trim((string) $order->get_meta('_lexi_payment_method')));
            if (
                $raw_method !== Lexi_Order_Flow::PAYMENT_METHOD_SHAMCASH_LEGACY &&
                $meta_method !== Lexi_Order_Flow::PAYMENT_METHOD_SHAMCASH_LEGACY
            ) {
                continue;
            }

            $order->set_payment_method(Lexi_Order_Flow::canonical_shamcash_payment_id());
            $order->update_meta_data('_lexi_payment_method', Lexi_Order_Flow::canonical_shamcash_payment_id());
            $order->save();
            $migrated++;
        }

        update_option(
            self::OPTION_SHAMCASH_METHOD_MIGRATION,
            array(
                'done' => true,
                'migrated_orders' => $migrated,
                'migrated_at' => current_time('mysql'),
            ),
            false
        );

        if (function_exists('wc_get_logger')) {
            wc_get_logger()->info(
                sprintf(
                    'ShamCash method migration finished. migrated_orders=%d canonical=%s',
                    $migrated,
                    Lexi_Order_Flow::canonical_shamcash_payment_id()
                ),
                array('source' => 'lexi-api')
            );
        }
    }

    /**
     * Track purchase in AI Core.
     *
     * @param int|string $order_id
     */
    public function ai_track_purchase($order_id): void
    {
        Lexi_AI_Core::instance()->record_purchase($order_id);
    }

    /**
     * AI hourly aggregation.
     */
    public function ai_hourly_aggregation(): void
    {
        Lexi_AI_Core::instance()->hourly_aggregation();
    }

    /**
     * AI daily aggregation.
     */
    public function ai_daily_aggregation(): void
    {
        Lexi_AI_Core::instance()->daily_aggregation();
    }

    /**
     * Delete incomplete ShamCash orders older than 3 days.
     */
    public function cleanup_old_shamcash_orders(): void
    {
        $orders = wc_get_orders(array(
            'status' => array(
                'pending',
                'on-hold',
                Lexi_Order_Flow::STATUS_PENDING_VERIFICATION,
                Lexi_Order_Flow::STATUS_PENDING_VERIFICATION_LEGACY,
            ),
            'date_created' => '<' . gmdate('Y-m-d H:i:s', time() - (3 * DAY_IN_SECONDS)),
            'limit' => -1,
        ));

        foreach ($orders as $order) {
            if (!$order instanceof WC_Order) {
                continue;
            }
            if (!Lexi_Order_Flow::is_shamcash_order($order)) {
                continue;
            }

            $order->delete(false);
        }
    }

    /**
     * Periodic assignment TTL cleanup.
     */
    public function cleanup_expired_assignments(): void
    {
        if (!class_exists('Lexi_Routes_Delivery')) {
            return;
        }

        Lexi_Routes_Delivery::expire_stale_assignments(200);
    }

    /**
     * Register custom order statuses.
     */
    public function register_order_statuses(): void
    {
        $pending_verification_args = array(
            'label' => 'بانتظار التحقق',
            'public' => true,
            'exclude_from_search' => false,
            'show_in_admin_all_list' => true,
            'show_in_admin_status_list' => true,
            'label_count' => _n_noop(
                'بانتظار التحقق <span class="count">(%s)</span>',
                'بانتظار التحقق <span class="count">(%s)</span>',
                'lexi-api'
            ),
        );

        // DB-safe status key (20 chars with `wc-` prefix).
        register_post_status('wc-pending-verificat', $pending_verification_args);
        // Compatibility alias for old code paths that still reference full slug.
        register_post_status('wc-pending-verification', $pending_verification_args);

        register_post_status('wc-out-for-delivery', array(
            'label' => 'خرج للتسليم',
            'public' => true,
            'exclude_from_search' => false,
            'show_in_admin_all_list' => true,
            'show_in_admin_status_list' => true,
            'label_count' => _n_noop(
                'خرج للتسليم <span class="count">(%s)</span>',
                'خرج للتسليم <span class="count">(%s)</span>',
                'lexi-api'
            ),
        ));

        register_post_status('wc-delivered-unpaid', array(
            'label' => 'تم التسليم - غير مسدد',
            'public' => true,
            'exclude_from_search' => false,
            'show_in_admin_all_list' => true,
            'show_in_admin_status_list' => true,
            'label_count' => _n_noop(
                'تم التسليم - غير مسدد <span class="count">(%s)</span>',
                'تم التسليم - غير مسدد <span class="count">(%s)</span>',
                'lexi-api'
            ),
        ));
    }

    /**
     * Ensure delivery agent role exists with required capabilities.
     */
    public function register_delivery_agent_role(): void
    {
        $capabilities = array(
            'read' => true,
            'lexi_delivery_agent' => true,
        );

        $role = get_role('delivery_agent');
        if (!$role) {
            add_role('delivery_agent', 'مندوب التوصيل', $capabilities);
            return;
        }

        foreach ($capabilities as $cap => $allowed) {
            if ($allowed) {
                $role->add_cap($cap);
            }
        }
    }

    /**
     * Add custom status entries to WooCommerce statuses dropdown.
     *
     * @param array<string,string> $statuses
     * @return array<string,string>
     */
    public function add_order_statuses(array $statuses): array
    {
        $statuses['wc-pending-verificat'] = 'بانتظار التحقق';
        $statuses['wc-pending-verification'] = 'بانتظار التحقق';
        $statuses['wc-out-for-delivery'] = 'خرج للتسليم';
        $statuses['wc-delivered-unpaid'] = 'تم التسليم - غير مسدد';

        return $statuses;
    }

    /**
     * Add custom status entries to bulk actions.
     *
     * @param array<string,string> $actions
     * @return array<string,string>
     */
    public function add_bulk_actions(array $actions): array
    {
        $actions['mark_pending-verificat'] = 'تغيير الحالة إلى بانتظار التحقق';
        $actions['mark_pending-verification'] = 'تغيير الحالة إلى بانتظار التحقق';
        $actions['mark_out-for-delivery'] = 'تغيير الحالة إلى خرج للتسليم';
        $actions['mark_delivered-unpaid'] = 'تغيير الحالة إلى تم التسليم - غير مسدد';

        return $actions;
    }

    /**
     * Custom Woo admin badge colors for operational statuses.
     */
    public function render_admin_order_status_styles(): void
    {
        if (!function_exists('get_current_screen')) {
            return;
        }
        $screen = get_current_screen();
        if (!$screen || $screen->id !== 'edit-shop_order') {
            return;
        }

        echo '<style>
            mark.order-status.status-out-for-delivery{background:#e6f7ff;color:#0369a1;}
            mark.order-status.status-delivered-unpaid{background:#fff7ed;color:#9a3412;}
            mark.order-status.status-pending-verificat{background:#fef9c3;color:#854d0e;}
            mark.order-status.status-pending-verification{background:#fef9c3;color:#854d0e;}
        </style>';
    }

    /**
     * Register order events meta box in Woo admin order details screen.
     */
    public function register_order_events_meta_box(): void
    {
        add_meta_box(
            self::ORDER_EVENTS_META_BOX_ID,
            'Lexi Order Events',
            array($this, 'render_order_events_meta_box'),
            'shop_order',
            'normal',
            'default'
        );

        add_meta_box(
            self::ORDER_EVENTS_META_BOX_ID,
            'Lexi Order Events',
            array($this, 'render_order_events_meta_box'),
            'woocommerce_page_wc-orders',
            'normal',
            'default'
        );
    }

    /**
     * @param WP_Post $post
     */
    public function render_order_events_meta_box($post): void
    {
        $order_id = isset($post->ID) ? (int) $post->ID : 0;
        if ($order_id <= 0 || !class_exists('Lexi_Order_Events')) {
            echo '<p>No events found.</p>';
            return;
        }

        $items = Lexi_Order_Events::list_by_order($order_id, 80);
        if (empty($items)) {
            echo '<p>No events found.</p>';
            return;
        }

        echo '<div style="max-height:360px;overflow:auto">';
        echo '<table class="widefat striped"><thead><tr>';
        echo '<th style="width:180px">Created</th>';
        echo '<th style="width:160px">Event</th>';
        echo '<th style="width:130px">Actor</th>';
        echo '<th>Payload</th>';
        echo '</tr></thead><tbody>';

        foreach ($items as $item) {
            $created_at = esc_html((string) ($item['created_at'] ?? ''));
            $event_type = esc_html((string) ($item['event_type'] ?? ''));
            $actor_role = esc_html((string) ($item['actor_role'] ?? 'system'));
            $actor_id = !empty($item['actor_id']) ? (int) $item['actor_id'] : null;
            $actor = $actor_id ? $actor_role . ' #' . $actor_id : $actor_role;
            $payload = isset($item['payload']) ? wp_json_encode($item['payload'], JSON_UNESCAPED_UNICODE) : '';

            echo '<tr>';
            echo '<td>' . $created_at . '</td>';
            echo '<td><code>' . $event_type . '</code></td>';
            echo '<td>' . esc_html($actor) . '</td>';
            echo '<td><code style="white-space:pre-wrap;word-break:break-word;display:block;">' .
                esc_html((string) $payload) .
                '</code></td>';
            echo '</tr>';
        }

        echo '</tbody></table></div>';
    }

    /**
     * Load and register all route classes.
     */
    public function register_routes(): void
    {
        $route_files = array(
            'class-routes-public.php'       => 'Lexi_Routes_Public',
            'class-routes-auth.php'         => 'Lexi_Routes_Auth',
            'class-routes-checkout.php'     => 'Lexi_Routes_Checkout',
            'class-routes-orders.php'       => 'Lexi_Routes_Orders',
            'class-routes-admin.php'        => 'Lexi_Routes_Admin',
            'class-routes-delivery.php'     => 'Lexi_Routes_Delivery',
            'class-routes-intel.php'        => 'Lexi_Routes_Intel',
            'class-routes-merch.php'        => 'Lexi_Routes_Merch',
            'class-routes-quick-offers.php' => 'Lexi_Routes_Quick_Offers',
            'class-routes-support.php'      => 'Lexi_Routes_Support',
            'class-routes-notifications.php'=> 'Lexi_Routes_Notifications',
            'class-ai-routes.php'           => 'Lexi_AI_Routes',
            'class-routes-coupons.php'      => 'Lexi_Routes_Coupons',
            'class-routes-wishlist.php'     => 'Lexi_Routes_Wishlist',
        );

        $missing_files = array();
        foreach ($route_files as $file => $class_name) {
            $path = LEXI_API_PLUGIN_DIR . 'includes/' . $file;
            if (!is_readable($path)) {
                $missing_files[] = 'includes/' . $file;
                error_log('[Lexi API] Missing required route file: ' . $file);
                continue;
            }
            require_once $path;
        }

        if (!empty($missing_files)) {
            add_action('admin_notices', function() use ($missing_files) {
                if (current_user_can('activate_plugins')) {
                    echo '<div class="notice notice-error"><p>';
                    echo '<strong>' . esc_html__('Lexi API: التثبيت غير مكتمل.', 'lexi-api') . '</strong> ';
                    echo esc_html__('بعض ملفات الـ Routes المطلوبة غير موجودة. يرجى إعادة رفع نسخة كاملة من الإضافة لضمان عمل الـ REST API بشكل سليم.', 'lexi-api');
                    echo '</p><ul>';
                    foreach ($missing_files as $file) {
                        echo '<li><code>' . esc_html($file) . '</code></li>';
                    }
                    echo '</ul></div>';
                }
            });
            return;
        }

        // Register each route if class exists
        if (class_exists('Lexi_Routes_Public')) {
            Lexi_Routes_Public::register();
        }
        if (class_exists('Lexi_Routes_Auth')) {
            Lexi_Routes_Auth::register();
        }
        if (class_exists('Lexi_Routes_Checkout')) {
            Lexi_Routes_Checkout::register();
        }
        if (class_exists('Lexi_Routes_Orders')) {
            Lexi_Routes_Orders::register();
        }
        if (class_exists('Lexi_Routes_Admin')) {
            Lexi_Routes_Admin::register();
        }
        if (class_exists('Lexi_Routes_Delivery')) {
            Lexi_Routes_Delivery::register();
        }
        if (class_exists('Lexi_Routes_Intel')) {
            Lexi_Routes_Intel::register();
        }
        if (class_exists('Lexi_Routes_Merch')) {
            Lexi_Routes_Merch::register();
        }
        if (class_exists('Lexi_Routes_Quick_Offers')) {
            Lexi_Routes_Quick_Offers::register();
        }
        if (class_exists('Lexi_Routes_Support')) {
            Lexi_Routes_Support::register();
        }
        if (class_exists('Lexi_Routes_Notifications')) {
            Lexi_Routes_Notifications::register();
        }
        if (class_exists('Lexi_AI_Routes')) {
            Lexi_AI_Routes::instance()->register_routes();
        }
        if (class_exists('Lexi_Routes_Coupons')) {
            Lexi_Routes_Coupons::register();
        }
        if (class_exists('Lexi_Routes_Wishlist')) {
            Lexi_Routes_Wishlist::register();
        }

        if (defined('WP_DEBUG') && WP_DEBUG) {
            $debug_file = LEXI_API_PLUGIN_DIR . 'includes/class-routes-debug.php';
            if (is_readable($debug_file)) {
                require_once $debug_file;
                if (class_exists('Lexi_Routes_Debug')) {
                    Lexi_Routes_Debug::register();
                }
            }
        }
    }

    /**
     * Render phone input on wp-login.php?action=register.
     */
    public function render_wp_register_phone_field(): void
    {
        $phone = '';
        if (isset($_POST['phone'])) {
            $phone = esc_attr(Lexi_Security::sanitize_phone(wp_unslash((string) $_POST['phone'])));
        }

        echo '<p>';
        echo '<label for="phone">رقم الهاتف<br />';
        echo '<input type="text" name="phone" id="phone" class="input" value="' . $phone . '" size="25" /></label>';
        echo '</p>';
    }

    /**
     * Validate phone input during native WP registration.
     *
     * @param WP_Error $errors
     * @param string $sanitized_user_login
     * @param string $user_email
     * @return WP_Error
     */
    public function validate_wp_register_phone_field($errors, $sanitized_user_login, $user_email)
    {
        $phone_raw = isset($_POST['phone']) ? wp_unslash((string) $_POST['phone']) : '';
        $phone = Lexi_Security::sanitize_phone($phone_raw);

        if ($phone === '') {
            $errors->add('phone_required', 'رقم الهاتف مطلوب.');
        } elseif (strlen($phone) < 9) {
            $errors->add('phone_invalid', 'رقم الهاتف غير صحيح.');
        }

        return $errors;
    }

    /**
     * Persist phone into Woo billing meta after native WP registration.
     */
    public function save_wp_register_phone_meta(int $user_id): void
    {
        if (!isset($_POST['phone'])) {
            return;
        }

        $phone = Lexi_Security::sanitize_phone(wp_unslash((string) $_POST['phone']));
        if ($phone === '') {
            return;
        }

        update_user_meta($user_id, 'billing_phone', $phone);
    }

    /**
     * Send email notification to management/accounting when a new user registers.
     */
    public static function notify_new_user_registration(int $user_id): void
    {
        if (class_exists('Lexi_Emails')) {
            Lexi_Emails::send_new_user_email($user_id);
        }
    }

    /**
     * Register custom Lexi Dashboard in WP Admin.
     */
    public function register_admin_dashboard_menu(): void
    {
        add_menu_page(
            'Lexi Dashboard',
            'Lexi Dashboard',
            'manage_options',
            'lexi-dashboard',
            array($this, 'render_admin_dashboard_page'),
            'dashicons-dashboard',
            2
        );
    }

    /**
     * Render the custom dashboard page.
     */
    public function render_admin_dashboard_page(): void
    {
        $template = LEXI_API_PLUGIN_DIR . 'includes/admin/admin-dashboard.php';
        if (file_exists($template)) {
            require_once $template;
        } else {
            echo '<div class="wrap"><h1>Lexi Dashboard</h1><p>Template not found.</p></div>';
        }
    }

    /**
     * Enqueue CSS and JS for the custom dashboard.
     */
    public function enqueue_admin_dashboard_assets($hook): void
    {
        $screen = function_exists('get_current_screen') ? get_current_screen() : null;
        $is_product_cat_screen = $screen && 'product_cat' === ($screen->taxonomy ?? '');
        if ($is_product_cat_screen) {
            wp_enqueue_style('wp-color-picker');
            wp_enqueue_script('wp-color-picker');
            wp_add_inline_script(
                'wp-color-picker',
                'jQuery(function($){$(".lexi-wp-color-picker").wpColorPicker({change:function(event,ui){$(event.target).val(ui.color.toString());},clear:function(event){$(event.target).val("");}});});'
            );
        }

        if ('toplevel_page_lexi-dashboard' !== $hook && false === strpos($hook, 'lexi-dashboard')) {
            return;
        }

        wp_enqueue_style(
            'lexi-admin-dashboard',
            LEXI_API_PLUGIN_URL . 'assets/css/admin-dashboard.css',
            array(),
            LEXI_API_VERSION
        );

        wp_enqueue_script(
            'lexi-admin-dashboard',
            LEXI_API_PLUGIN_URL . 'assets/js/admin-dashboard.js',
            array('jquery'),
            LEXI_API_VERSION,
            true
        );

        // Pass API settings to JS
        wp_localize_script('lexi-admin-dashboard', 'lexiAdminData', array(
            'root' => esc_url_raw(rest_url(LEXI_API_NAMESPACE)),
            'nonce' => wp_create_nonce('wp_rest'),
        ));
    }

    /**
     * Render category custom colors fields on the Add Category screen.
     */
    public function add_category_color_fields($taxonomy): void
    {
        ?>
        <?php wp_nonce_field('lexi_save_product_cat_colors', 'lexi_product_cat_colors_nonce'); ?>
        <div class="form-field term-color-wrap">
            <label for="lexi_background_color">لون الخلفية (Background Color)</label>
            <input type="text" class="lexi-wp-color-picker" name="lexi_background_color" id="lexi_background_color" value="" placeholder="#RRGGBB أو AARRGGBB" />
            <p>لون الخلفية المخصص للتصنيف بتنسيق Hex (مثال: #ffffff أو FFFFFFFF).</p>
        </div>
        <div class="form-field term-color-wrap">
            <label for="lexi_circle_background_color">لون خلفية الدائرة (Circle Background Color)</label>
            <input type="text" class="lexi-wp-color-picker" name="lexi_circle_background_color" id="lexi_circle_background_color" value="" placeholder="#RRGGBB أو AARRGGBB" />
            <p>لون خلفية الدائرة المخصص للتصنيف بتنسيق Hex (مثال: #eaf7ff أو FFEAF7FF).</p>
        </div>
        <div class="form-field term-color-wrap">
            <label for="lexi_accent_color">اللون المميز (Accent Color)</label>
            <input type="text" class="lexi-wp-color-picker" name="lexi_accent_color" id="lexi_accent_color" value="" placeholder="#RRGGBB أو AARRGGBB" />
            <p>اللون المميز المخصص للتصنيف بتنسيق Hex (مثال: #0073aa أو FF0073AA).</p>
        </div>
        <?php
    }

    /**
     * Render category custom colors fields on the Edit Category screen.
     */
    public function edit_category_color_fields($term, $taxonomy): void
    {
        $bg_color = get_term_meta($term->term_id, 'lexi_background_color', true);
        $circle_color = get_term_meta($term->term_id, 'lexi_circle_background_color', true);
        $accent_color = get_term_meta($term->term_id, 'lexi_accent_color', true);
        ?>
        <tr class="form-field term-color-wrap">
            <th scope="row"><label for="lexi_background_color">لون الخلفية (Background Color)</label></th>
            <td>
                <?php wp_nonce_field('lexi_save_product_cat_colors', 'lexi_product_cat_colors_nonce'); ?>
                <input type="text" class="lexi-wp-color-picker" name="lexi_background_color" id="lexi_background_color" value="<?php echo esc_attr($bg_color); ?>" placeholder="#RRGGBB أو AARRGGBB" />
                <p class="description">لون الخلفية المخصص للتصنيف بتنسيق Hex (مثال: #ffffff أو FFFFFFFF).</p>
            </td>
        </tr>
        <tr class="form-field term-color-wrap">
            <th scope="row"><label for="lexi_circle_background_color">لون خلفية الدائرة (Circle Background Color)</label></th>
            <td>
                <input type="text" class="lexi-wp-color-picker" name="lexi_circle_background_color" id="lexi_circle_background_color" value="<?php echo esc_attr($circle_color); ?>" placeholder="#RRGGBB أو AARRGGBB" />
                <p class="description">لون خلفية الدائرة المخصص للتصنيف بتنسيق Hex (مثال: #eaf7ff أو FFEAF7FF).</p>
            </td>
        </tr>
        <tr class="form-field term-color-wrap">
            <th scope="row"><label for="lexi_accent_color">اللون المميز (Accent Color)</label></th>
            <td>
                <input type="text" class="lexi-wp-color-picker" name="lexi_accent_color" id="lexi_accent_color" value="<?php echo esc_attr($accent_color); ?>" placeholder="#RRGGBB أو AARRGGBB" />
                <p class="description">اللون المميز المخصص للتصنيف بتنسيق Hex (مثال: #0073aa أو FF0073AA).</p>
            </td>
        </tr>
        <?php
    }

    /**
     * Validate and save the category color metadata values.
     */
    public function save_category_colors(int $term_id): void
    {
        if (
            !current_user_can('manage_product_terms') &&
            !current_user_can('manage_woocommerce') &&
            !current_user_can('manage_options')
        ) {
            return;
        }

        if (
            !isset($_POST['lexi_product_cat_colors_nonce']) ||
            !wp_verify_nonce(
                sanitize_text_field(wp_unslash($_POST['lexi_product_cat_colors_nonce'])),
                'lexi_save_product_cat_colors'
            )
        ) {
            return;
        }

        $keys = array('lexi_background_color', 'lexi_circle_background_color', 'lexi_accent_color');
        $errors = array();

        foreach ($keys as $key) {
            if (!isset($_POST[$key])) {
                continue;
            }

            $raw_val = trim((string) wp_unslash($_POST[$key]));

            if ('' === $raw_val) {
                delete_term_meta($term_id, $key);
                $check = get_term_meta($term_id, $key, true);
                if ('' !== $check) {
                    $errors[] = sprintf('فشل حذف اللون %s من قاعدة البيانات.', $key);
                }
                continue;
            }

            if (!$this->validate_hex_color($raw_val)) {
                $errors[] = sprintf('تنسيق اللون غير صالح للحقل %s: يجب أن يكون بتنسيق #RRGGBB أو AARRGGBB.', $key);
                continue;
            }

            $normalized_val = class_exists('Lexi_Merch')
                ? Lexi_Merch::normalize_argb_hex($raw_val, '')
                : strtoupper(ltrim($raw_val, '#'));

            update_term_meta($term_id, $key, $normalized_val);

            $saved_val = get_term_meta($term_id, $key, true);
            if ($saved_val !== $normalized_val) {
                $errors[] = sprintf('فشل حفظ القيمة المطلوبة للحقل %s (القيمة المسجلة لا تطابق المدخلة).', $key);
            }
        }

        if (!empty($errors)) {
            set_transient('lexi_cat_colors_errors_' . $term_id, $errors, 60);
            set_transient('lexi_cat_colors_errors_general', $errors, 60);
        }

        if (class_exists('Lexi_Merch')) {
            Lexi_Merch::invalidate_categories_strip_cache();
            Lexi_Merch::invalidate_home_cache();
            Lexi_Merch::invalidate_category_ordering_cache();
            Lexi_Merch::invalidate_products_list_cache();
            Lexi_Merch::bump_home_version();
        }
    }

    /**
     * Helper to validate hex color inputs.
     */
    private function validate_hex_color(string $color): bool
    {
        return (bool) preg_match('/^#?([a-fA-F0-9]{6}|[a-fA-F0-9]{8})$/', $color);
    }

    /**
     * Render validation and save errors as admin notices.
     */
    public function render_category_color_admin_notices(): void
    {
        if (!function_exists('get_current_screen')) {
            return;
        }
        $screen = get_current_screen();
        if (!$screen || 'edit-product_cat' !== $screen->id) {
            return;
        }

        $term_id = isset($_GET['tag_ID']) ? (int) $_GET['tag_ID'] : 0;
        $errors = array();

        if ($term_id > 0) {
            $transient_key = 'lexi_cat_colors_errors_' . $term_id;
            $saved_errors = get_transient($transient_key);
            if (is_array($saved_errors)) {
                $errors = $saved_errors;
                delete_transient($transient_key);
            }
        }

        $general_errors = get_transient('lexi_cat_colors_errors_general');
        if (is_array($general_errors)) {
            $errors = array_merge($errors, $general_errors);
            delete_transient('lexi_cat_colors_errors_general');
        }

        if (!empty($errors)) {
            echo '<div class="notice notice-error is-dismissible"><p>';
            echo '<strong>خطأ في حفظ ألوان التصنيف:</strong>';
            echo '</p><ul>';
            foreach ($errors as $error) {
                echo '<li>' . esc_html($error) . '</li>';
            }
            echo '</ul></div>';
        }
    }
}

