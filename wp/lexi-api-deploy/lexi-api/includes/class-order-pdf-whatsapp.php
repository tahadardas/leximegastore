<?php
/**
 * Admin order PDF export and WhatsApp sharing.
 *
 * @package Lexi_API
 */

defined('ABSPATH') || exit;

class Lexi_Order_PDF_WhatsApp
{
    private const OPTION = 'lexi_order_pdf_whatsapp_settings';
    private const CLEANUP_HOOK = 'lexi_order_pdf_cleanup';
    private const NONCE_ACTION = 'lexi_order_pdf_action';
    private const PUBLIC_ACTION = 'lexi_order_pdf_public';
    private const PUBLIC_TOKEN_PREFIX = 'lexi_order_pdf_token_';
    private const UPLOAD_SUBDIR = 'lexi-order-pdfs';
    private const LOG_SOURCE = 'lexi-order-pdf';

    /**
     * Register admin hooks.
     */
    public static function init(): void
    {
        add_action('admin_menu', array(__CLASS__, 'register_settings_page'));
        add_action('admin_init', array(__CLASS__, 'register_settings'));
        add_action('admin_notices', array(__CLASS__, 'render_admin_notices'));
        add_action('admin_enqueue_scripts', array(__CLASS__, 'enqueue_assets'));

        add_filter('woocommerce_admin_order_actions', array(__CLASS__, 'add_order_row_actions'), 20, 2);
        add_filter('bulk_actions-edit-shop_order', array(__CLASS__, 'add_bulk_pdf_action'));
        add_filter('bulk_actions-woocommerce_page_wc-orders', array(__CLASS__, 'add_bulk_pdf_action'));
        add_filter('handle_bulk_actions-edit-shop_order', array(__CLASS__, 'handle_bulk_pdf_action'), 20, 3);
        add_filter('handle_bulk_actions-woocommerce_page_wc-orders', array(__CLASS__, 'handle_bulk_pdf_action'), 20, 3);
        add_action('add_meta_boxes_shop_order', array(__CLASS__, 'register_order_meta_box'));
        add_action('add_meta_boxes_woocommerce_page_wc-orders', array(__CLASS__, 'register_order_meta_box'));

        add_action('admin_post_lexi_order_pdf_download', array(__CLASS__, 'handle_download'));
        add_action('admin_post_lexi_order_pdf_bulk_download', array(__CLASS__, 'handle_bulk_download'));
        add_action('admin_post_lexi_order_pdf_whatsapp', array(__CLASS__, 'handle_whatsapp_redirect'));
        add_action('admin_post_lexi_order_pdf_cloud_send', array(__CLASS__, 'handle_cloud_send'));
        add_action('admin_post_lexi_order_pdf_test_pdf', array(__CLASS__, 'handle_test_pdf'));
        add_action('admin_post_lexi_order_pdf_test_whatsapp', array(__CLASS__, 'handle_test_whatsapp'));
        add_action('admin_post_nopriv_' . self::PUBLIC_ACTION, array(__CLASS__, 'serve_public_pdf'));
        add_action('admin_post_' . self::PUBLIC_ACTION, array(__CLASS__, 'serve_public_pdf'));

        add_action(self::CLEANUP_HOOK, array(__CLASS__, 'cleanup_expired_files'));
        if (!wp_next_scheduled(self::CLEANUP_HOOK)) {
            wp_schedule_event(time() + HOUR_IN_SECONDS, 'daily', self::CLEANUP_HOOK);
        }
    }

    /**
     * @return array<string,mixed>
     */
    public static function default_settings(): array
    {
        return array(
            'enabled' => 1,
            'store_name' => (string) get_bloginfo('name'),
            'store_details' => '',
            'invoice_logo_url' => '',
            'admin_whatsapp' => '',
            'default_country_code' => '963',
            'whatsapp_message' => 'مرحبا، مرفق رابط فاتورة الطلب #{order_number} للعميل {customer_name}. إجمالي الطلب: {order_total}. رابط الفاتورة: {pdf_url}',
            'public_link_enabled' => 1,
            'link_ttl_minutes' => 1440,
            'auto_cleanup_enabled' => 1,
            'include_product_images' => 0,
            'include_sku' => 1,
            'include_order_notes' => 1,
            'footer_text' => 'هذه الفاتورة مولدة إلكترونيا من Lexi Mega Store.',
            'cloud_enabled' => 0,
            'cloud_phone_number_id' => '',
            'cloud_business_account_id' => '',
            'cloud_access_token' => '',
            'cloud_graph_version' => 'v20.0',
            'cloud_template_name' => '',
            'cloud_template_language' => 'ar',
            'cloud_message' => 'فاتورة الطلب #{order_number}',
        );
    }

    /**
     * @return array<string,mixed>
     */
    public static function settings(): array
    {
        $stored = get_option(self::OPTION, array());
        return self::sanitize_settings(is_array($stored) ? $stored : array());
    }

    public static function register_settings_page(): void
    {
        add_submenu_page(
            'woocommerce',
            'إعدادات PDF وواتساب',
            'PDF وواتساب',
            'manage_woocommerce',
            'lexi-order-pdf-whatsapp',
            array(__CLASS__, 'render_settings_page')
        );
    }

    public static function register_settings(): void
    {
        register_setting('lexi_order_pdf_whatsapp', self::OPTION, array(
            'type' => 'array',
            'sanitize_callback' => array(__CLASS__, 'sanitize_settings_from_form'),
            'default' => self::default_settings(),
        ));
    }

    /**
     * @param mixed $input
     * @return array<string,mixed>
     */
    public static function sanitize_settings_from_form($input): array
    {
        $incoming = is_array($input) ? $input : array();
        $existing = self::settings();
        $sanitized = self::sanitize_settings($incoming);

        $token = isset($incoming['cloud_access_token']) ? trim((string) wp_unslash($incoming['cloud_access_token'])) : '';
        if ('' === $token || self::is_masked_secret($token)) {
            $sanitized['cloud_access_token'] = (string) ($existing['cloud_access_token'] ?? '');
        }

        return $sanitized;
    }

    /**
     * @param array<string,mixed> $settings
     * @return array<string,mixed>
     */
    private static function sanitize_settings(array $settings): array
    {
        $defaults = self::default_settings();
        $merged = array_merge($defaults, $settings);
        $normalized = array();

        foreach ($defaults as $key => $default) {
            if (in_array($key, array('enabled', 'public_link_enabled', 'auto_cleanup_enabled', 'include_product_images', 'include_sku', 'include_order_notes', 'cloud_enabled'), true)) {
                $normalized[$key] = !empty($merged[$key]) ? 1 : 0;
                continue;
            }

            if (in_array($key, array('invoice_logo_url'), true)) {
                $normalized[$key] = esc_url_raw((string) ($merged[$key] ?? ''));
                continue;
            }

            if ('link_ttl_minutes' === $key) {
                $normalized[$key] = min(10080, max(10, (int) ($merged[$key] ?? $default)));
                continue;
            }

            if (in_array($key, array('store_details', 'whatsapp_message', 'footer_text', 'cloud_message'), true)) {
                $normalized[$key] = wp_kses_post((string) ($merged[$key] ?? ''));
                continue;
            }

            if ('admin_whatsapp' === $key || 'default_country_code' === $key) {
                $normalized[$key] = preg_replace('/\D+/', '', (string) ($merged[$key] ?? ''));
                continue;
            }

            if ('cloud_access_token' === $key) {
                $normalized[$key] = sanitize_text_field((string) ($merged[$key] ?? ''));
                continue;
            }

            if ('cloud_graph_version' === $key) {
                $version = sanitize_key((string) ($merged[$key] ?? $default));
                $normalized[$key] = preg_match('/^v\d+(_\d+)?$/', $version) ? str_replace('_', '.', $version) : 'v20.0';
                continue;
            }

            $normalized[$key] = sanitize_text_field((string) ($merged[$key] ?? $default));
        }

        return $normalized;
    }

    private static function is_masked_secret(string $value): bool
    {
        return (bool) preg_match('/^\*+.{0,8}$/', trim($value));
    }

    public static function render_settings_page(): void
    {
        if (!current_user_can('manage_woocommerce')) {
            wp_die(esc_html__('You do not have permission to access this page.', 'lexi-api'));
        }

        $settings = self::settings();
        $masked_token = '' !== (string) $settings['cloud_access_token']
            ? '********' . substr((string) $settings['cloud_access_token'], -4)
            : '';

        echo '<div class="wrap lexi-order-pdf-settings" dir="rtl">';
        echo '<h1>إعدادات PDF وواتساب</h1>';
        echo '<p>هذه الإعدادات تخص أزرار إدارة طلبات WooCommerce ولا تغير REST API الخاص بتطبيق الهاتف.</p>';
        echo '<form method="post" action="options.php">';
        settings_fields('lexi_order_pdf_whatsapp');
        echo '<table class="form-table" role="presentation">';
        self::render_checkbox_field($settings, 'enabled', 'تفعيل ميزة PDF');
        self::render_text_field($settings, 'store_name', 'اسم المتجر داخل الفاتورة');
        self::render_textarea_field($settings, 'store_details', 'بيانات المتجر');
        self::render_text_field($settings, 'invoice_logo_url', 'رابط شعار الفاتورة');
        self::render_text_field($settings, 'admin_whatsapp', 'رقم واتساب الإدارة', 'مثال: 9639xxxxxxxx بدون +');
        self::render_text_field($settings, 'default_country_code', 'مفتاح الاتصال الافتراضي');
        self::render_textarea_field($settings, 'whatsapp_message', 'نص رسالة واتساب');
        self::render_checkbox_field($settings, 'public_link_enabled', 'تفعيل رابط PDF العام الموقّع');
        self::render_number_field($settings, 'link_ttl_minutes', 'مدة صلاحية رابط PDF بالدقائق', 10, 10080);
        self::render_checkbox_field($settings, 'auto_cleanup_enabled', 'تفعيل التنظيف التلقائي للملفات المؤقتة');
        self::render_checkbox_field($settings, 'include_product_images', 'تضمين صور المنتجات');
        self::render_checkbox_field($settings, 'include_sku', 'تضمين SKU');
        self::render_checkbox_field($settings, 'include_order_notes', 'تضمين ملاحظات الطلب');
        self::render_textarea_field($settings, 'footer_text', 'نص تذييل الفاتورة');
        echo '</table>';
        echo '<h2>WhatsApp Cloud API</h2>';
        echo '<table class="form-table" role="presentation">';
        self::render_checkbox_field($settings, 'cloud_enabled', 'تفعيل الإرسال عبر WhatsApp Cloud API');
        self::render_text_field($settings, 'cloud_phone_number_id', 'Phone Number ID');
        self::render_text_field($settings, 'cloud_business_account_id', 'WhatsApp Business Account ID');
        self::render_secret_field(self::OPTION . '[cloud_access_token]', $masked_token, 'Access Token');
        self::render_text_field($settings, 'cloud_graph_version', 'إصدار Graph API');
        self::render_text_field($settings, 'cloud_template_name', 'اسم قالب الرسالة عند الحاجة');
        self::render_text_field($settings, 'cloud_template_language', 'لغة القالب');
        self::render_textarea_field($settings, 'cloud_message', 'نص مرفق مع المستند');
        echo '</table>';
        submit_button('حفظ الإعدادات');
        echo '</form>';
        self::render_settings_tools();
        echo '</div>';
    }

    public static function render_admin_notices(): void
    {
        if (!isset($_GET['lexi_pdf_notice'])) {
            return;
        }

        $notice = sanitize_key((string) wp_unslash($_GET['lexi_pdf_notice']));
        $messages = array(
            'lexi_pdf_whatsapp_missing_phone' => array('error', 'رقم واتساب الإدارة غير مضبوط.'),
            'lexi_pdf_cloud_failed' => array('error', 'فشل الإرسال عبر WhatsApp Cloud API. راجع ملاحظات الطلب وسجل WooCommerce.'),
            'lexi_pdf_cloud_sent' => array('success', 'تم إرسال ملف PDF عبر WhatsApp Cloud API.'),
            'lexi_pdf_link_failed' => array('error', 'تعذر إنشاء رابط PDF الموقّع.'),
            'test_pdf_ok' => array('success', 'إعدادات PDF محفوظة وجاهزة للاختبار عبر أحدث طلب.'),
            'test_whatsapp_missing_phone' => array('error', 'لا يمكن اختبار واتساب بدون رقم إدارة صالح.'),
        );

        if (!isset($messages[$notice])) {
            return;
        }

        $class = 'notice notice-' . $messages[$notice][0] . ' is-dismissible';
        echo '<div class="' . esc_attr($class) . '"><p>' . esc_html($messages[$notice][1]) . '</p></div>';
    }

    private static function render_settings_tools(): void
    {
        $latest_order = wc_get_orders(array(
            'limit' => 1,
            'orderby' => 'date',
            'order' => 'DESC',
            'return' => 'ids',
        ));
        $latest_order_id = !empty($latest_order) ? (int) $latest_order[0] : 0;

        echo '<hr><h2>أدوات الاختبار</h2>';
        echo '<p>تستخدم هذه الأزرار أحدث طلب متاح عند وجود طلبات.</p>';
        if ($latest_order_id > 0) {
            echo '<p><a class="button" href="' . esc_url(self::admin_action_url('lexi_order_pdf_download', $latest_order_id)) . '">اختبار إنشاء PDF</a> ';
            echo '<a class="button" target="_blank" rel="noopener" href="' . esc_url(self::admin_action_url('lexi_order_pdf_whatsapp', $latest_order_id)) . '">اختبار واتساب</a></p>';
        } else {
            echo '<p class="description">لا يوجد طلب لاستخدامه في الاختبار.</p>';
        }
    }

    /**
     * @param array<string,mixed> $settings
     */
    private static function render_checkbox_field(array $settings, string $key, string $label): void
    {
        echo '<tr><th scope="row">' . esc_html($label) . '</th><td><label><input type="checkbox" name="' . esc_attr(self::OPTION . '[' . $key . ']') . '" value="1" ' . checked(1, (int) ($settings[$key] ?? 0), false) . '> مفعّل</label></td></tr>';
    }

    /**
     * @param array<string,mixed> $settings
     */
    private static function render_text_field(array $settings, string $key, string $label, string $description = ''): void
    {
        echo '<tr><th scope="row"><label for="' . esc_attr($key) . '">' . esc_html($label) . '</label></th><td><input id="' . esc_attr($key) . '" type="text" class="regular-text" name="' . esc_attr(self::OPTION . '[' . $key . ']') . '" value="' . esc_attr((string) ($settings[$key] ?? '')) . '">';
        if ('' !== $description) {
            echo '<p class="description">' . esc_html($description) . '</p>';
        }
        echo '</td></tr>';
    }

    /**
     * @param array<string,mixed> $settings
     */
    private static function render_number_field(array $settings, string $key, string $label, int $min, int $max): void
    {
        echo '<tr><th scope="row"><label for="' . esc_attr($key) . '">' . esc_html($label) . '</label></th><td><input id="' . esc_attr($key) . '" type="number" min="' . esc_attr((string) $min) . '" max="' . esc_attr((string) $max) . '" name="' . esc_attr(self::OPTION . '[' . $key . ']') . '" value="' . esc_attr((string) ($settings[$key] ?? $min)) . '"></td></tr>';
    }

    /**
     * @param array<string,mixed> $settings
     */
    private static function render_textarea_field(array $settings, string $key, string $label): void
    {
        echo '<tr><th scope="row"><label for="' . esc_attr($key) . '">' . esc_html($label) . '</label></th><td><textarea id="' . esc_attr($key) . '" class="large-text" rows="4" name="' . esc_attr(self::OPTION . '[' . $key . ']') . '">' . esc_textarea((string) ($settings[$key] ?? '')) . '</textarea></td></tr>';
    }

    private static function render_secret_field(string $name, string $value, string $label): void
    {
        echo '<tr><th scope="row"><label for="cloud_access_token">' . esc_html($label) . '</label></th><td><input id="cloud_access_token" type="password" autocomplete="new-password" class="regular-text" name="' . esc_attr($name) . '" value="' . esc_attr($value) . '"><p class="description">اتركه كما هو للحفاظ على التوكن الحالي. لا يتم إرساله إلى JavaScript.</p></td></tr>';
    }

    public static function enqueue_assets($hook): void
    {
        $screen = function_exists('get_current_screen') ? get_current_screen() : null;
        $screen_id = $screen ? (string) $screen->id : '';
        $is_orders = in_array($screen_id, array('edit-shop_order', 'shop_order', 'woocommerce_page_wc-orders'), true);
        $is_settings = false !== strpos((string) $hook, 'lexi-order-pdf-whatsapp');

        if (!$is_orders && !$is_settings) {
            return;
        }

        wp_enqueue_style(
            'lexi-order-pdf-admin',
            LEXI_API_PLUGIN_URL . 'assets/css/order-pdf-admin.css',
            array(),
            LEXI_API_VERSION
        );
        wp_enqueue_script(
            'lexi-order-pdf-admin',
            LEXI_API_PLUGIN_URL . 'assets/js/order-pdf-admin.js',
            array(),
            LEXI_API_VERSION,
            true
        );
    }

    /**
     * @param array<string,array<string,mixed>> $actions
     * @param WC_Order $order
     * @return array<string,array<string,mixed>>
     */
    public static function add_order_row_actions(array $actions, $order): array
    {
        if (!($order instanceof WC_Order) || !self::is_enabled() || !current_user_can('manage_woocommerce')) {
            return $actions;
        }

        $order_id = (int) $order->get_id();
        $actions['lexi_pdf'] = array(
            'url' => self::admin_action_url('lexi_order_pdf_download', $order_id),
            'name' => 'تنزيل PDF',
            'action' => 'lexi_pdf',
        );
        $actions['lexi_whatsapp'] = array(
            'url' => self::admin_action_url('lexi_order_pdf_whatsapp', $order_id),
            'name' => 'واتساب',
            'action' => 'lexi_whatsapp',
        );

        if (self::cloud_ready()) {
            $actions['lexi_whatsapp_cloud'] = array(
                'url' => self::admin_action_url('lexi_order_pdf_cloud_send', $order_id),
                'name' => 'إرسال تلقائي',
                'action' => 'lexi_whatsapp_cloud',
            );
        }

        return $actions;
    }

    /**
     * @param array<string,string> $actions
     * @return array<string,string>
     */
    public static function add_bulk_pdf_action(array $actions): array
    {
        if (!self::is_enabled() || !current_user_can('manage_woocommerce')) {
            return $actions;
        }

        $actions['lexi_download_order_pdfs'] = 'تنزيل فواتير PDF';
        return $actions;
    }

    /**
     * @param string $redirect_to
     * @param string $action
     * @param array<int,int|string> $order_ids
     * @return string
     */
    public static function handle_bulk_pdf_action(string $redirect_to, string $action, array $order_ids): string
    {
        if ('lexi_download_order_pdfs' !== $action || !current_user_can('manage_woocommerce')) {
            return $redirect_to;
        }

        $ids = array_values(array_unique(array_filter(array_map('absint', $order_ids))));
        if (empty($ids)) {
            return add_query_arg('lexi_pdf_notice', 'lexi_pdf_bulk_empty', $redirect_to);
        }

        $token = wp_generate_password(32, false, false);
        set_transient('lexi_order_pdf_bulk_' . $token, $ids, 10 * MINUTE_IN_SECONDS);

        $url = add_query_arg(
            array(
                'action' => 'lexi_order_pdf_bulk_download',
                'token' => $token,
                '_wpnonce' => wp_create_nonce(self::NONCE_ACTION . '|lexi_order_pdf_bulk_download|' . $token),
            ),
            admin_url('admin-post.php')
        );

        return $url;
    }

    public static function register_order_meta_box(): void
    {
        if (!self::is_enabled()) {
            return;
        }

        add_meta_box(
            'lexi_order_pdf_whatsapp',
            'PDF وواتساب',
            array(__CLASS__, 'render_order_meta_box'),
            self::current_order_screen(),
            'side',
            'default'
        );
    }

    private static function current_order_screen(): string
    {
        $screen = function_exists('get_current_screen') ? get_current_screen() : null;
        return $screen && 'woocommerce_page_wc-orders' === (string) $screen->id ? 'woocommerce_page_wc-orders' : 'shop_order';
    }

    /**
     * @param WP_Post|WC_Order|mixed $object
     */
    public static function render_order_meta_box($object): void
    {
        $order = $object instanceof WC_Order ? $object : wc_get_order($object instanceof WP_Post ? (int) $object->ID : 0);
        if (!($order instanceof WC_Order)) {
            echo '<p>تعذر تحميل الطلب.</p>';
            return;
        }

        $order_id = (int) $order->get_id();
        echo '<div class="lexi-order-pdf-box">';
        echo '<a class="button button-primary" href="' . esc_url(self::admin_action_url('lexi_order_pdf_download', $order_id)) . '"><span class="dashicons dashicons-media-document"></span> تنزيل PDF</a>';
        echo '<a class="button" target="_blank" rel="noopener" href="' . esc_url(self::admin_action_url('lexi_order_pdf_whatsapp', $order_id)) . '"><span class="dashicons dashicons-whatsapp"></span> واتساب</a>';
        if (self::cloud_ready()) {
            echo '<a class="button" href="' . esc_url(self::admin_action_url('lexi_order_pdf_cloud_send', $order_id)) . '"><span class="dashicons dashicons-share-alt2"></span> إرسال تلقائي</a>';
        }
        echo '</div>';
    }

    private static function admin_action_url(string $action, int $order_id = 0): string
    {
        $url = add_query_arg(
            array(
                'action' => $action,
                'order_id' => $order_id,
            ),
            admin_url('admin-post.php')
        );

        return wp_nonce_url($url, self::NONCE_ACTION . '|' . $action . '|' . $order_id, '_wpnonce');
    }

    private static function is_enabled(): bool
    {
        $settings = self::settings();
        return !empty($settings['enabled']);
    }

    private static function cloud_ready(): bool
    {
        $settings = self::settings();
        return !empty($settings['cloud_enabled'])
            && '' !== trim((string) $settings['cloud_phone_number_id'])
            && '' !== trim((string) self::get_cloud_token());
    }

    private static function get_cloud_token(): string
    {
        if (defined('LEXI_WHATSAPP_CLOUD_ACCESS_TOKEN') && '' !== trim((string) LEXI_WHATSAPP_CLOUD_ACCESS_TOKEN)) {
            return trim((string) LEXI_WHATSAPP_CLOUD_ACCESS_TOKEN);
        }

        $settings = self::settings();
        return trim((string) ($settings['cloud_access_token'] ?? ''));
    }

    public static function handle_download(): void
    {
        $order = self::authorize_admin_order_action('lexi_order_pdf_download');
        try {
            $pdf = self::generate_pdf_binary($order);
            self::log_event($order, 'pdf_downloaded', 'success');
        } catch (Throwable $e) {
            self::log_event($order, 'pdf_generation_failed', 'error', array('code' => 'generation_failed'));
            wp_die(
                esc_html__('تعذر إنشاء ملف PDF حاليا. تحقق من تثبيت mPDF وامتدادات PHP المطلوبة.', 'lexi-api'),
                esc_html__('PDF generation failed', 'lexi-api'),
                array('response' => 500)
            );
        }

        if (!headers_sent()) {
            header('Content-Type: application/pdf');
            header('Content-Disposition: attachment; filename="' . self::filename($order) . '"');
            header('Content-Length: ' . strlen($pdf));
            header('X-Content-Type-Options: nosniff');
        }
        echo $pdf; // phpcs:ignore WordPress.Security.EscapeOutput.OutputNotEscaped
        exit;
    }

    public static function handle_bulk_download(): void
    {
        if (!current_user_can('manage_woocommerce')) {
            wp_die(
                esc_html__('You do not have permission to access these orders.', 'lexi-api'),
                esc_html__('Forbidden', 'lexi-api'),
                array('response' => 403)
            );
        }

        $token = isset($_GET['token']) ? sanitize_text_field(wp_unslash((string) $_GET['token'])) : '';
        check_admin_referer(self::NONCE_ACTION . '|lexi_order_pdf_bulk_download|' . $token);

        $ids = get_transient('lexi_order_pdf_bulk_' . $token);
        delete_transient('lexi_order_pdf_bulk_' . $token);
        if (!is_array($ids) || empty($ids)) {
            wp_die(
                esc_html__('No orders were selected or the download link expired.', 'lexi-api'),
                esc_html__('Bulk PDF download expired', 'lexi-api'),
                array('response' => 400)
            );
        }

        if (!class_exists('ZipArchive')) {
            wp_die(
                esc_html__('PHP ZipArchive extension is required to download multiple invoices as one file.', 'lexi-api'),
                esc_html__('ZipArchive missing', 'lexi-api'),
                array('response' => 500)
            );
        }

        $zip_path = wp_tempnam('lexi-order-invoices.zip');
        if (!is_string($zip_path) || '' === $zip_path) {
            wp_die(
                esc_html__('Unable to create a temporary ZIP file.', 'lexi-api'),
                esc_html__('ZIP creation failed', 'lexi-api'),
                array('response' => 500)
            );
        }

        $zip = new ZipArchive();
        if (true !== $zip->open($zip_path, ZipArchive::OVERWRITE)) {
            wp_delete_file($zip_path);
            wp_die(
                esc_html__('Unable to open a temporary ZIP file.', 'lexi-api'),
                esc_html__('ZIP creation failed', 'lexi-api'),
                array('response' => 500)
            );
        }

        $errors = array();
        $added = 0;
        foreach ($ids as $order_id) {
            $order = wc_get_order(absint($order_id));
            if (!($order instanceof WC_Order)) {
                $errors[] = 'Order #' . absint($order_id) . ': not found';
                continue;
            }

            try {
                $pdf = self::generate_pdf_binary($order);
                $zip->addFromString(self::filename($order), $pdf);
                $added++;
                self::log_event($order, 'pdf_bulk_downloaded', 'success');
            } catch (Throwable $e) {
                $errors[] = 'Order #' . (int) $order->get_id() . ': PDF generation failed';
                self::log_event($order, 'pdf_bulk_generation_failed', 'error', array('code' => 'generation_failed'));
            }
        }

        if (!empty($errors)) {
            $zip->addFromString('errors.txt', implode("\n", $errors));
        }
        $zip->close();

        if ($added <= 0) {
            wp_delete_file($zip_path);
            wp_die(
                esc_html__('No PDF invoices could be generated for the selected orders.', 'lexi-api'),
                esc_html__('Bulk PDF generation failed', 'lexi-api'),
                array('response' => 500)
            );
        }

        $filename = sanitize_file_name('lexi-order-invoices-' . gmdate('Ymd-His') . '.zip');
        header('Content-Type: application/zip');
        header('Content-Disposition: attachment; filename="' . $filename . '"');
        header('Content-Length: ' . filesize($zip_path));
        header('X-Content-Type-Options: nosniff');
        readfile($zip_path); // phpcs:ignore WordPress.WP.AlternativeFunctions.file_system_operations_readfile
        wp_delete_file($zip_path);
        exit;
    }

    public static function handle_whatsapp_redirect(): void
    {
        $order = self::authorize_admin_order_action('lexi_order_pdf_whatsapp');
        $settings = self::settings();
        $phone = self::normalize_international_phone((string) $settings['admin_whatsapp'], (string) $settings['default_country_code']);
        if ('' === $phone) {
            self::redirect_with_notice($order, 'lexi_pdf_whatsapp_missing_phone');
        }

        try {
            $public_url = self::create_public_pdf_link($order);
        } catch (Throwable $e) {
            self::log_event($order, 'whatsapp_link_failed', 'error', array('code' => 'pdf_link_failed'));
            $order->add_order_note('فشل إنشاء رابط PDF لواتساب.');
            $order->save();
            self::redirect_with_notice($order, 'lexi_pdf_link_failed');
        }
        $message = self::build_message($order, $public_url, (string) $settings['whatsapp_message']);
        self::log_event($order, 'whatsapp_link_opened', 'success');

        wp_safe_redirect('https://wa.me/' . rawurlencode($phone) . '?text=' . rawurlencode($message));
        exit;
    }

    public static function handle_cloud_send(): void
    {
        $order = self::authorize_admin_order_action('lexi_order_pdf_cloud_send');
        $result = self::send_cloud_document($order);

        if (is_wp_error($result)) {
            self::log_event($order, 'whatsapp_cloud_send_failed', 'error', array('code' => $result->get_error_code()));
            $order->add_order_note('فشل إرسال فاتورة PDF عبر WhatsApp Cloud API: ' . $result->get_error_message());
            $order->save();
            self::redirect_with_notice($order, 'lexi_pdf_cloud_failed');
        }

        self::log_event($order, 'whatsapp_cloud_sent', 'success');
        $order->add_order_note('تم إرسال فاتورة PDF عبر WhatsApp Cloud API.');
        $order->save();
        self::redirect_with_notice($order, 'lexi_pdf_cloud_sent');
    }

    public static function handle_test_pdf(): void
    {
        self::authorize_settings_action('lexi_order_pdf_test_pdf');
        wp_safe_redirect(add_query_arg('lexi_pdf_notice', 'test_pdf_ok', wp_get_referer() ?: admin_url('admin.php?page=lexi-order-pdf-whatsapp')));
        exit;
    }

    public static function handle_test_whatsapp(): void
    {
        self::authorize_settings_action('lexi_order_pdf_test_whatsapp');
        $settings = self::settings();
        $phone = self::normalize_international_phone((string) $settings['admin_whatsapp'], (string) $settings['default_country_code']);
        if ('' === $phone) {
            wp_safe_redirect(add_query_arg('lexi_pdf_notice', 'test_whatsapp_missing_phone', wp_get_referer() ?: admin_url('admin.php?page=lexi-order-pdf-whatsapp')));
            exit;
        }

        wp_safe_redirect('https://wa.me/' . rawurlencode($phone) . '?text=' . rawurlencode('اختبار إعدادات واتساب من Lexi Mega Store.'));
        exit;
    }

    private static function authorize_settings_action(string $action): void
    {
        if (!current_user_can('manage_woocommerce')) {
            wp_die(
                esc_html__('You do not have permission to do this.', 'lexi-api'),
                esc_html__('Forbidden', 'lexi-api'),
                array('response' => 403)
            );
        }

        check_admin_referer(self::NONCE_ACTION . '|' . $action . '|0');
    }

    private static function authorize_admin_order_action(string $action): WC_Order
    {
        if (!current_user_can('manage_woocommerce')) {
            wp_die(
                esc_html__('You do not have permission to access this order.', 'lexi-api'),
                esc_html__('Forbidden', 'lexi-api'),
                array('response' => 403)
            );
        }

        $order_id = isset($_GET['order_id']) ? absint($_GET['order_id']) : 0;
        check_admin_referer(self::NONCE_ACTION . '|' . $action . '|' . $order_id);

        $order = wc_get_order($order_id);
        if (!($order instanceof WC_Order)) {
            wp_die(
                esc_html__('Order not found.', 'lexi-api'),
                esc_html__('Not found', 'lexi-api'),
                array('response' => 404)
            );
        }

        return $order;
    }

    private static function generate_pdf_binary(WC_Order $order): string
    {
        if (!class_exists('\Mpdf\Mpdf')) {
            $autoload = LEXI_API_PLUGIN_DIR . 'vendor/autoload.php';
            if (is_readable($autoload)) {
                require_once $autoload;
            }
        }

        if (!class_exists('\Mpdf\Mpdf')) {
            throw new RuntimeException('mPDF is not installed.');
        }

        $settings = self::settings();
        $font_dir = LEXI_API_PLUGIN_DIR . 'assets/fonts';
        $temp_dir = self::ensure_temp_dir();
        $mpdf = new \Mpdf\Mpdf(array(
            'mode' => 'utf-8',
            'format' => 'A4',
            'orientation' => 'P',
            'tempDir' => $temp_dir,
            'fontDir' => array($font_dir),
            'fontdata' => array(
                'lateef' => array(
                    'R' => 'LateefRegOT.ttf',
                    'useOTL' => 0xFF,
                    'useKashida' => 75,
                ),
            ),
            'default_font' => 'lateef',
            'autoScriptToLang' => true,
            'autoLangToFont' => true,
            'margin_top' => 12,
            'margin_right' => 10,
            'margin_bottom' => 14,
            'margin_left' => 10,
        ));

        $mpdf->SetDirectionality('rtl');
        $mpdf->SetTitle('Invoice Order #' . $order->get_order_number());
        $mpdf->SetAuthor((string) $settings['store_name']);
        $mpdf->SetHTMLFooter('<div style="font-size:10px;color:#64748b;text-align:center;border-top:1px solid #e5e7eb;padding-top:6px;">' . esc_html((string) $settings['footer_text']) . ' - {PAGENO}/{nbpg}</div>');
        $mpdf->WriteHTML(self::build_pdf_html($order));

        return $mpdf->Output('', \Mpdf\Output\Destination::STRING_RETURN);
    }

    private static function build_pdf_html(WC_Order $order): string
    {
        $settings = self::settings();
        $order_number = (string) $order->get_order_number();
        $created = $order->get_date_created();
        $created_label = $created ? $created->date_i18n('Y-m-d H:i') : '';
        $customer_name = trim((string) $order->get_formatted_billing_full_name());
        $customer_name = '' !== $customer_name ? $customer_name : 'غير متوفر';
        $billing = wp_strip_all_tags((string) $order->get_formatted_billing_address());
        $shipping = wp_strip_all_tags((string) $order->get_formatted_shipping_address());
        $currency = (string) $order->get_currency();
        $logo = esc_url((string) $settings['invoice_logo_url']);

        if ('' === $logo && method_exists('Lexi_Invoices', 'resolve_brand_logo_url')) {
            $logo = '';
        }

        $rows = '';
        foreach ($order->get_items() as $item) {
            if (!($item instanceof WC_Order_Item_Product)) {
                continue;
            }
            $product = $item->get_product();
            $sku = $product ? (string) $product->get_sku() : '';
            $image = '';
            if (!empty($settings['include_product_images']) && $product) {
                $image_id = (int) $product->get_image_id();
                $image_url = $image_id > 0 ? wp_get_attachment_image_url($image_id, 'thumbnail') : '';
                if (is_string($image_url) && '' !== $image_url) {
                    $image = '<img class="product-img" src="' . esc_url($image_url) . '" alt="">';
                }
            }

            $meta_lines = array();
            foreach ($item->get_meta_data() as $meta) {
                $data = $meta->get_data();
                $key = isset($data['key']) ? (string) $data['key'] : '';
                if ('' === $key || 0 === strpos($key, '_')) {
                    continue;
                }
                $meta_lines[] = esc_html($key . ': ' . wp_strip_all_tags((string) ($data['value'] ?? '')));
            }
            $meta_html = !empty($meta_lines) ? '<div class="muted">' . implode('<br>', $meta_lines) . '</div>' : '';

            $qty = (float) $item->get_quantity();
            $unit = $qty > 0 ? ((float) $item->get_subtotal() / $qty) : 0;
            $discount = max(0, (float) $item->get_subtotal() - (float) $item->get_total());
            $rows .= '<tr>';
            $rows .= '<td>' . $image . '<strong>' . esc_html(Lexi_Order_Flow::format_order_item_name($item)) . '</strong>' . $meta_html . '</td>';
            if (!empty($settings['include_sku'])) {
                $rows .= '<td class="ltr">' . esc_html($sku ?: '-') . '</td>';
            }
            $rows .= '<td class="center">' . esc_html((string) $item->get_product_id()) . '</td>';
            $rows .= '<td class="center">' . esc_html((string) $qty) . '</td>';
            $rows .= '<td class="money">' . esc_html(self::money($unit, $currency)) . '</td>';
            $rows .= '<td class="money">' . esc_html(self::money($discount, $currency)) . '</td>';
            $rows .= '<td class="money">' . esc_html(self::money((float) $item->get_total_tax(), $currency)) . '</td>';
            $rows .= '<td class="money">' . esc_html(self::money((float) $item->get_total(), $currency)) . '</td>';
            $rows .= '</tr>';
        }

        if ('' === $rows) {
            $colspan = !empty($settings['include_sku']) ? 8 : 7;
            $rows = '<tr><td colspan="' . esc_attr((string) $colspan) . '">لا توجد منتجات.</td></tr>';
        }

        $notes = '';
        if (!empty($settings['include_order_notes'])) {
            $customer_note = trim((string) $order->get_customer_note());
            if ('' !== $customer_note) {
                $notes .= '<div class="note"><strong>ملاحظات العميل:</strong> ' . esc_html($customer_note) . '</div>';
            }
        }

        $store_details = wp_kses_post(nl2br((string) $settings['store_details']));
        $logo_html = '' !== $logo ? '<img class="logo" src="' . esc_url($logo) . '" alt="Logo">' : '';
        $sku_head = !empty($settings['include_sku']) ? '<th>SKU</th>' : '';

        return '<html dir="rtl" lang="ar"><head><meta charset="utf-8"><style>
            body{font-family:lateef,sans-serif;color:#111827;font-size:13px;line-height:1.7;direction:rtl;unicode-bidi:embed}
            .header{border-bottom:2px solid #111827;padding-bottom:12px;margin-bottom:14px}
            .logo{width:72px;height:72px;object-fit:contain;float:left}
            h1{font-size:24px;margin:0 0 4px}
            h2{font-size:15px;margin:16px 0 8px;color:#111827}
            .muted{color:#64748b;font-size:10px}
            .grid{width:100%;border-collapse:collapse;margin-bottom:10px}
            .grid td{width:33.33%;vertical-align:top;border:1px solid #e5e7eb;padding:8px;background:#f8fafc}
            table.items{width:100%;border-collapse:collapse}
            .items th{background:#111827;color:#fff;padding:7px;border:1px solid #111827;font-size:10px}
            .items td{border:1px solid #e5e7eb;padding:6px;vertical-align:top}
            .center{text-align:center}.money{text-align:left;direction:ltr;white-space:nowrap}.ltr{direction:ltr;text-align:left}
            .product-img{width:34px;height:34px;object-fit:cover;border:1px solid #e5e7eb;margin-left:6px}
            .totals{width:45%;margin-right:auto;border-collapse:collapse;margin-top:12px}
            .totals td{border:1px solid #e5e7eb;padding:6px}.grand td{font-weight:bold;background:#f8fafc}
            .note{border:1px solid #e5e7eb;background:#f8fafc;padding:8px;margin-top:10px}
        </style></head><body>
        <div class="header">' . $logo_html . '<h1>' . esc_html((string) $settings['store_name']) . '</h1><div>' . $store_details . '</div><div class="muted">تم إنشاء PDF بتاريخ ' . esc_html(current_time('Y-m-d H:i')) . '</div></div>
        <h2>معلومات الطلب</h2>
        <table class="grid"><tr>
        <td><strong>رقم الطلب:</strong> #' . esc_html($order_number) . '<br><strong>الرقم الداخلي:</strong> ' . esc_html((string) $order->get_id()) . '<br><strong>تاريخ الطلب:</strong> ' . esc_html($created_label) . '<br><strong>الحالة:</strong> ' . esc_html(wc_get_order_status_name($order->get_status())) . '</td>
        <td><strong>العميل:</strong> ' . esc_html($customer_name) . '<br><strong>الهاتف:</strong> ' . esc_html((string) $order->get_billing_phone()) . '<br><strong>البريد:</strong> ' . esc_html((string) $order->get_billing_email()) . '</td>
        <td><strong>الدفع:</strong> ' . esc_html((string) $order->get_payment_method_title()) . '<br><strong>حالة الدفع:</strong> ' . esc_html($order->is_paid() ? 'مدفوع' : 'غير مدفوع') . '<br><strong>Transaction ID:</strong> ' . esc_html((string) $order->get_transaction_id()) . '</td>
        </tr></table>
        <table class="grid"><tr><td><strong>عنوان الفاتورة</strong><br>' . esc_html($billing ?: 'غير متوفر') . '</td><td><strong>عنوان الشحن</strong><br>' . esc_html($shipping ?: 'غير متوفر') . '</td><td><strong>المدينة:</strong> ' . esc_html((string) $order->get_shipping_city()) . '<br><strong>الدولة:</strong> ' . esc_html((string) $order->get_shipping_country()) . '<br><strong>الرمز البريدي:</strong> ' . esc_html((string) $order->get_shipping_postcode()) . '</td></tr></table>
        <h2>تفاصيل المنتجات</h2>
        <table class="items"><thead><tr><th>المنتج</th>' . $sku_head . '<th>رقم المنتج</th><th>الكمية</th><th>السعر</th><th>الخصم</th><th>الضريبة</th><th>الإجمالي</th></tr></thead><tbody>' . $rows . '</tbody></table>
        <table class="totals">
        <tr><td>المجموع الفرعي</td><td class="money">' . esc_html(self::money((float) $order->get_subtotal(), $currency)) . '</td></tr>
        <tr><td>الخصومات</td><td class="money">' . esc_html(self::money((float) $order->get_discount_total(), $currency)) . '</td></tr>
        <tr><td>الشحن</td><td class="money">' . esc_html(self::money((float) $order->get_shipping_total(), $currency)) . '</td></tr>
        <tr><td>الضرائب</td><td class="money">' . esc_html(self::money((float) $order->get_total_tax(), $currency)) . '</td></tr>
        <tr><td>المبلغ المسترد</td><td class="money">' . esc_html(self::money((float) $order->get_total_refunded(), $currency)) . '</td></tr>
        <tr class="grand"><td>الإجمالي النهائي</td><td class="money">' . esc_html(self::money((float) $order->get_total(), $currency)) . '</td></tr>
        </table>' . $notes . '</body></html>';
    }

    private static function money(float $value, string $currency): string
    {
        return wc_format_decimal($value, 2) . ' ' . $currency;
    }

    private static function filename(WC_Order $order): string
    {
        return sanitize_file_name('invoice-order-' . $order->get_order_number() . '.pdf');
    }

    private static function create_public_pdf_link(WC_Order $order): string
    {
        $settings = self::settings();
        if (empty($settings['public_link_enabled'])) {
            throw new RuntimeException('Public PDF links are disabled.');
        }

        $upload_dir = self::ensure_pdf_upload_dir();
        $token = wp_generate_password(48, false, false);
        $expires = time() + ((int) $settings['link_ttl_minutes'] * MINUTE_IN_SECONDS);
        $filename = sanitize_file_name('order-' . $order->get_order_number() . '-' . $token . '.pdf');
        $path = trailingslashit($upload_dir['path']) . $filename;

        $pdf = self::generate_pdf_binary($order);
        if (false === file_put_contents($path, $pdf, LOCK_EX)) {
            throw new RuntimeException('Unable to write temporary PDF.');
        }

        set_transient(self::PUBLIC_TOKEN_PREFIX . $token, array(
            'order_id' => (int) $order->get_id(),
            'path' => $path,
            'filename' => self::filename($order),
            'expires' => $expires,
        ), max(MINUTE_IN_SECONDS, $expires - time()));

        $url = add_query_arg(array(
            'action' => self::PUBLIC_ACTION,
            'token' => $token,
            'expires' => $expires,
        ), admin_url('admin-post.php'));
        $sig = hash_hmac('sha256', $url, wp_salt('auth'));

        return add_query_arg('sig', $sig, $url);
    }

    public static function serve_public_pdf(): void
    {
        $token = isset($_GET['token']) ? sanitize_text_field(wp_unslash((string) $_GET['token'])) : '';
        $expires = isset($_GET['expires']) ? absint($_GET['expires']) : 0;
        $sig = isset($_GET['sig']) ? sanitize_text_field(wp_unslash((string) $_GET['sig'])) : '';

        if ('' === $token || !$expires || '' === $sig || time() > $expires) {
            status_header(403);
            exit('Expired or invalid link.');
        }

        $url = remove_query_arg('sig', self::current_url());
        $expected = hash_hmac('sha256', $url, wp_salt('auth'));
        if (!hash_equals($expected, $sig)) {
            status_header(403);
            exit('Invalid signature.');
        }

        $data = get_transient(self::PUBLIC_TOKEN_PREFIX . $token);
        if (!is_array($data) || empty($data['path']) || !is_readable((string) $data['path'])) {
            status_header(404);
            exit('File not found.');
        }

        $path = realpath((string) $data['path']);
        $base = realpath(self::ensure_pdf_upload_dir()['path']);
        if (!$path || !$base || 0 !== strpos($path, $base)) {
            status_header(403);
            exit('Invalid path.');
        }

        header('Content-Type: application/pdf');
        header('Content-Disposition: inline; filename="' . sanitize_file_name((string) ($data['filename'] ?? 'invoice.pdf')) . '"');
        header('Content-Length: ' . filesize($path));
        header('X-Content-Type-Options: nosniff');
        header('X-Robots-Tag: noindex, nofollow');
        readfile($path); // phpcs:ignore WordPress.WP.AlternativeFunctions.file_system_operations_readfile
        exit;
    }

    private static function current_url(): string
    {
        $scheme = is_ssl() ? 'https://' : 'http://';
        $host = isset($_SERVER['HTTP_HOST']) ? sanitize_text_field(wp_unslash((string) $_SERVER['HTTP_HOST'])) : wp_parse_url(home_url(), PHP_URL_HOST);
        $uri = isset($_SERVER['REQUEST_URI']) ? (string) wp_unslash($_SERVER['REQUEST_URI']) : '';
        return $scheme . $host . $uri;
    }

    /**
     * @return array{path:string,url:string}
     */
    private static function ensure_pdf_upload_dir(): array
    {
        $uploads = wp_upload_dir(null, false);
        $path = trailingslashit((string) $uploads['basedir']) . self::UPLOAD_SUBDIR;
        $url = trailingslashit((string) $uploads['baseurl']) . self::UPLOAD_SUBDIR;
        if (!is_dir($path)) {
            wp_mkdir_p($path);
        }

        $index = trailingslashit($path) . 'index.php';
        if (!file_exists($index)) {
            file_put_contents($index, "<?php\n// Silence is golden.\n"); // phpcs:ignore WordPress.WP.AlternativeFunctions.file_system_operations_file_put_contents
        }

        return array('path' => $path, 'url' => $url);
    }

    private static function ensure_temp_dir(): string
    {
        $uploads = wp_upload_dir(null, false);
        $path = trailingslashit((string) $uploads['basedir']) . self::UPLOAD_SUBDIR . '/tmp';
        if (!is_dir($path)) {
            wp_mkdir_p($path);
        }

        return $path;
    }

    private static function build_message(WC_Order $order, string $pdf_url, string $template): string
    {
        $customer_name = trim((string) $order->get_formatted_billing_full_name());
        $replacements = array(
            '{order_id}' => (string) $order->get_id(),
            '{order_number}' => (string) $order->get_order_number(),
            '{customer_name}' => '' !== $customer_name ? $customer_name : 'عميل',
            '{order_total}' => self::money((float) $order->get_total(), (string) $order->get_currency()),
            '{pdf_url}' => $pdf_url,
        );

        return strtr($template, $replacements);
    }

    private static function normalize_international_phone(string $phone, string $country_code): string
    {
        $digits = preg_replace('/\D+/', '', $phone);
        if (!is_string($digits) || '' === $digits) {
            return '';
        }
        if ('00' === substr($digits, 0, 2)) {
            $digits = substr($digits, 2);
        }
        if ('0' === substr($digits, 0, 1) && '' !== $country_code) {
            $digits = preg_replace('/^0+/', '', $digits);
            $digits = preg_replace('/\D+/', '', $country_code) . $digits;
        }

        return $digits;
    }

    private static function send_cloud_document(WC_Order $order)
    {
        $settings = self::settings();
        if (!self::cloud_ready()) {
            return new WP_Error('cloud_not_configured', 'إعدادات WhatsApp Cloud API غير مكتملة.');
        }

        $phone = self::normalize_international_phone((string) $settings['admin_whatsapp'], (string) $settings['default_country_code']);
        if ('' === $phone) {
            return new WP_Error('missing_phone', 'رقم واتساب الإدارة غير صالح.');
        }

        if (!function_exists('curl_file_create')) {
            return new WP_Error('curl_missing', 'امتداد cURL غير متاح لرفع الملف إلى Meta.');
        }

        $temp = wp_tempnam(self::filename($order));
        if (!is_string($temp) || '' === $temp) {
            return new WP_Error('temp_failed', 'تعذر إنشاء ملف مؤقت.');
        }

        try {
            $pdf = self::generate_pdf_binary($order);
            file_put_contents($temp, $pdf, LOCK_EX); // phpcs:ignore WordPress.WP.AlternativeFunctions.file_system_operations_file_put_contents
            $media_id = self::upload_to_meta_media($temp, self::filename($order), $settings);
            if (is_wp_error($media_id)) {
                return $media_id;
            }

            return self::send_meta_document_message((string) $media_id, $phone, $order, $settings);
        } finally {
            if (file_exists($temp)) {
                wp_delete_file($temp);
            }
        }
    }

    /**
     * @param array<string,mixed> $settings
     * @return string|WP_Error
     */
    private static function upload_to_meta_media(string $path, string $filename, array $settings)
    {
        $endpoint = 'https://graph.facebook.com/' . rawurlencode((string) $settings['cloud_graph_version']) . '/' . rawurlencode((string) $settings['cloud_phone_number_id']) . '/media';
        $ch = curl_init($endpoint);
        if (!$ch) {
            return new WP_Error('curl_init_failed', 'تعذر بدء الاتصال مع Meta.');
        }

        curl_setopt_array($ch, array(
            CURLOPT_POST => true,
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_TIMEOUT => 30,
            CURLOPT_HTTPHEADER => array('Authorization: Bearer ' . self::get_cloud_token()),
            CURLOPT_POSTFIELDS => array(
                'messaging_product' => 'whatsapp',
                'type' => 'application/pdf',
                'file' => curl_file_create($path, 'application/pdf', $filename),
            ),
        ));

        $body = curl_exec($ch);
        $code = (int) curl_getinfo($ch, CURLINFO_RESPONSE_CODE);
        $error = curl_error($ch);
        curl_close($ch);

        if (false === $body || $code < 200 || $code >= 300) {
            return new WP_Error('meta_media_upload_failed', 'فشل رفع ملف PDF إلى Meta.');
        }

        $decoded = json_decode((string) $body, true);
        $media_id = is_array($decoded) ? (string) ($decoded['id'] ?? '') : '';
        return '' !== $media_id ? $media_id : new WP_Error('meta_media_missing_id', 'استجابة Meta لا تحتوي على media_id.');
    }

    /**
     * @param array<string,mixed> $settings
     * @return true|WP_Error
     */
    private static function send_meta_document_message(string $media_id, string $phone, WC_Order $order, array $settings)
    {
        $endpoint = 'https://graph.facebook.com/' . rawurlencode((string) $settings['cloud_graph_version']) . '/' . rawurlencode((string) $settings['cloud_phone_number_id']) . '/messages';
        $payload = array(
            'messaging_product' => 'whatsapp',
            'to' => $phone,
            'type' => 'document',
            'document' => array(
                'id' => $media_id,
                'filename' => self::filename($order),
                'caption' => self::build_message($order, '', (string) $settings['cloud_message']),
            ),
        );

        $response = wp_remote_post($endpoint, array(
            'timeout' => 30,
            'headers' => array(
                'Authorization' => 'Bearer ' . self::get_cloud_token(),
                'Content-Type' => 'application/json',
            ),
            'body' => wp_json_encode($payload, JSON_UNESCAPED_UNICODE),
        ));

        if (is_wp_error($response)) {
            return $response;
        }

        $code = (int) wp_remote_retrieve_response_code($response);
        if ($code < 200 || $code >= 300) {
            return new WP_Error('meta_message_failed', 'فشل إرسال رسالة WhatsApp Cloud API.');
        }

        return true;
    }

    /**
     * @param array<string,mixed> $meta
     */
    private static function log_event(WC_Order $order, string $event, string $status, array $meta = array()): void
    {
        if (function_exists('wc_get_logger')) {
            wc_get_logger()->info(
                sprintf('%s order_id=%d status=%s', $event, (int) $order->get_id(), $status),
                array('source' => self::LOG_SOURCE)
            );
        }

        if (class_exists('Lexi_Order_Events')) {
            Lexi_Order_Events::log(
                (int) $order->get_id(),
                $event,
                'admin',
                get_current_user_id() ?: null,
                array_merge(array('status' => $status), $meta)
            );
        }
    }

    private static function redirect_with_notice(WC_Order $order, string $notice): void
    {
        $url = wp_get_referer();
        if (!$url) {
            $url = admin_url('admin.php?page=wc-orders&action=edit&id=' . (int) $order->get_id());
        }
        wp_safe_redirect(add_query_arg('lexi_pdf_notice', $notice, $url));
        exit;
    }

    public static function cleanup_expired_files(): void
    {
        $settings = self::settings();
        if (empty($settings['auto_cleanup_enabled'])) {
            return;
        }

        $dir = self::ensure_pdf_upload_dir()['path'];
        $max_age = ((int) $settings['link_ttl_minutes'] + 60) * MINUTE_IN_SECONDS;
        foreach (glob(trailingslashit($dir) . '*.pdf') ?: array() as $file) {
            if (!is_file($file)) {
                continue;
            }
            $mtime = (int) filemtime($file);
            if ($mtime > 0 && (time() - $mtime) > $max_age) {
                wp_delete_file($file);
            }
        }
    }
}
