<?php
/**
 * Lexi Store Settings Page
 */

defined('ABSPATH') || exit;

class Lexi_Settings
{
    private const OPTION_APP_SETTINGS = 'lexi_app_settings';

    public static function init(): void
    {
        add_action('admin_menu', array(__CLASS__, 'add_admin_menu'));
    }

    public static function add_admin_menu(): void
    {
        add_submenu_page(
            'woocommerce',
            'إعدادات تطبيق Lexi',
            'إعدادات Lexi',
            'manage_options',
            'lexi-api-settings',
            array(__CLASS__, 'render_settings_page')
        );
    }

    public static function render_settings_page(): void
    {
        if (!current_user_can('manage_options')) {
            return;
        }

        // Handle form submission
        if (isset($_POST['lexi_settings_nonce']) && wp_verify_nonce(sanitize_text_field(wp_unslash($_POST['lexi_settings_nonce'])), 'lexi_save_settings')) {
            self::save_settings($_POST);
            echo '<div class="notice notice-success is-dismissible"><p>تم حفظ الإعدادات بنجاح.</p></div>';
        }

        // Handle clear tokens action
        if (isset($_POST['lexi_clear_tokens_btn'])) {
            if (!isset($_POST['lexi_clear_tokens_nonce']) || !wp_verify_nonce(sanitize_text_field(wp_unslash($_POST['lexi_clear_tokens_nonce'])), 'lexi_clear_tokens_action')) {
                echo '<div class="notice notice-error is-dismissible"><p>خطأ في التحقق من الأمان. يرجى المحاولة مرة أخرى.</p></div>';
            } else {
                if (class_exists('Lexi_Push')) {
                    Lexi_Push::clear_all_tokens();
                    echo '<div class="notice notice-success is-dismissible"><p>تم مسح جميع توكنات الإشعارات (FCM Tokens) بنجاح.</p></div>';
                }
            }
        }

        // Get current options
        $enabled = get_option('lexi_shamcash_enabled', 'yes');
        $account = get_option('lexi_shamcash_account_name', 'Lexi Mega Store');
        $qr = get_option('lexi_shamcash_qr_value', '');
        $barcode = get_option('lexi_shamcash_barcode_value', '');
        $inst_ar = get_option('lexi_shamcash_instructions_ar', 'يرجى كتابة رقم الطلب في ملاحظات التحويل ثم رفع صورة الإيصال.');
        $inst_en = get_option('lexi_shamcash_instructions_en', 'Please write the order number in the transfer notes and upload the receipt.');

        ?>
        <div class="wrap">
            <h1>إعدادات تطبيق Lexi Mega Store</h1>
            <form method="post" action="">
                <?php wp_nonce_field('lexi_save_settings', 'lexi_settings_nonce'); ?>
                
                <h2>المحتوى ثنائي اللغة</h2>
                <p>
                    <label>
                        <input type="checkbox" name="lexi_bilingual_content_enabled" value="yes"
                            <?php checked(get_option('lexi_bilingual_content_enabled', 'no'), 'yes'); ?> />
                        عرض المحتوى الإنجليزي للتطبيق عند اختيار اللغة الإنجليزية
                    </label>
                </p>

                <h2>الدفع الإلكتروني (شام كاش)</h2>
                <p>
                    <label>
                        <input type="checkbox" name="lexi_shamcash_electronic_enabled" value="yes"
                            <?php checked(get_option('lexi_shamcash_electronic_enabled', 'no'), 'yes'); ?> />
                        إتاحة الدفع الإلكتروني للعملاء (لا يؤثر على متابعة المدفوعات القائمة)
                    </label>
                </p>
                <?php if (!empty(Lexi_ShamCash_Payments::problems())): ?>
                    <div class="notice notice-warning inline">
                        <p>الدفع الإلكتروني غير متاح:</p>
                        <ul>
                            <?php foreach (Lexi_ShamCash_Payments::problems() as $problem): ?>
                                <li><code><?php echo esc_html($problem); ?></code></li>
                            <?php endforeach; ?>
                        </ul>
                    </div>
                <?php endif; ?>

                <h2>إعدادات الدفع (شام كاش)</h2>
                <table class="form-table">
                    <tr>
                        <th scope="row">تفعيل شام كاش في التطبيق</th>
                        <td>
                            <label>
                                <input type="checkbox" name="lexi_shamcash_enabled" value="yes" <?php checked($enabled, 'yes'); ?> />
                                تفعيل طريقة الدفع
                            </label>
                        </td>
                    </tr>
                    <tr>
                        <th scope="row">اسم الحساب (Account Name)</th>
                        <td>
                            <input type="text" name="lexi_shamcash_account_name" class="regular-text" value="<?php echo esc_attr($account); ?>" required />
                        </td>
                    </tr>
                    <tr>
                        <th scope="row">قيمة رمز الاستجابة السريعة (QR Value)</th>
                        <td>
                            <input type="text" name="lexi_shamcash_qr_value" class="large-text" value="<?php echo esc_attr($qr); ?>" required />
                        </td>
                    </tr>
                    <tr>
                        <th scope="row">قيمة الباركود (Barcode Value)</th>
                        <td>
                            <input type="text" name="lexi_shamcash_barcode_value" class="regular-text" value="<?php echo esc_attr($barcode); ?>" required />
                        </td>
                    </tr>
                    <tr>
                        <th scope="row">التعليمات (عربي)</th>
                        <td>
                            <textarea name="lexi_shamcash_instructions_ar" rows="4" class="large-text" required><?php echo esc_textarea($inst_ar); ?></textarea>
                        </td>
                    </tr>
                    <tr>
                        <th scope="row">التعليمات (إنكليزي)</th>
                        <td>
                            <textarea name="lexi_shamcash_instructions_en" rows="4" class="large-text"><?php echo esc_textarea($inst_en); ?></textarea>
                        </td>
                    </tr>
                </table>

                <?php submit_button('حفظ الإعدادات'); ?>
            </form>

            <hr />

            <h2>أدوات الإشعارات (Push Notifications Tools)</h2>
            <p>استخدم هذا الزر لمسح جميع التوكنات القديمة إذا واجهت مشكلة <code>SenderId mismatch</code> بعد تغيير مشروع Firebase.</p>
            <form method="post" action="" onsubmit="return confirm('هل أنت متأكد من رغبتك في مسح جميع التوكنات؟ سيؤدي هذا إلى إعادة تسجيل الأجهزة تلقائياً عند فتح التطبيق.');">
                <?php wp_nonce_field('lexi_clear_tokens_action', 'lexi_clear_tokens_nonce'); ?>
                <input type="submit" name="lexi_clear_tokens_btn" class="button button-secondary" value="مسح جميع التوكنات (FCM Tokens)" />
            </form>
        </div>
        <?php
    }

    private static function save_settings($data): void
    {
        update_option(
            'lexi_bilingual_content_enabled',
            isset($data['lexi_bilingual_content_enabled']) ? 'yes' : 'no'
        );
        do_action('lexi_translations_updated', 'settings', 0);
        update_option(
            Lexi_ShamCash_Payments::OPTION_ENABLED,
            isset($data['lexi_shamcash_electronic_enabled']) ? 'yes' : 'no'
        );

        $enabled = isset($data['lexi_shamcash_enabled']) ? 'yes' : 'no';
        update_option('lexi_shamcash_enabled', $enabled);

        if (isset($data['lexi_shamcash_account_name'])) {
            update_option('lexi_shamcash_account_name', sanitize_text_field(wp_unslash($data['lexi_shamcash_account_name'])));
        }
        if (isset($data['lexi_shamcash_qr_value'])) {
            update_option('lexi_shamcash_qr_value', sanitize_text_field(wp_unslash($data['lexi_shamcash_qr_value'])));
        }
        if (isset($data['lexi_shamcash_barcode_value'])) {
            update_option('lexi_shamcash_barcode_value', sanitize_text_field(wp_unslash($data['lexi_shamcash_barcode_value'])));
        }
        if (isset($data['lexi_shamcash_instructions_ar'])) {
            update_option('lexi_shamcash_instructions_ar', sanitize_textarea_field(wp_unslash($data['lexi_shamcash_instructions_ar'])));
        }
        if (isset($data['lexi_shamcash_instructions_en'])) {
            update_option('lexi_shamcash_instructions_en', sanitize_textarea_field(wp_unslash($data['lexi_shamcash_instructions_en'])));
        }
        
        update_option('lexi_shamcash_updated_at', gmdate('c'));
    }

    public static function default_app_settings(): array
    {
        return array(
            'maintenance_mode_enabled' => false,
            'maintenance_message_ar' => 'التطبيق تحت الصيانة حالياً. نعود قريباً.',
            'force_update_enabled' => false,
            'minimum_android_version' => '',
            'minimum_ios_version' => '',
            'latest_android_version' => '',
            'latest_ios_version' => '',
            'android_store_url' => '',
            'ios_store_url' => '',
            'support_whatsapp' => '',
            'support_phone' => '',
            'support_email' => '',
            'business_hours' => '',
            'currency_code' => 'SYP',
            'currency_symbol_ar' => 'ل.س',
            'default_locale' => 'ar_SY',
            'home_auto_refresh_seconds' => 60,
            'show_out_of_stock_products' => false,
            'enable_guest_checkout' => true,
            'enable_wishlist' => true,
            'enable_reviews' => true,
            'enable_quick_offers' => true,
            'enable_ai_recommendations' => true,
            'enable_categories_auto_scroll' => true,
        );
    }

    public static function get_app_settings(): array
    {
        $stored = get_option(self::OPTION_APP_SETTINGS, array());
        return self::sanitize_app_settings(is_array($stored) ? $stored : array());
    }

    public static function save_app_settings(array $settings): array
    {
        $normalized = self::sanitize_app_settings($settings);
        update_option(self::OPTION_APP_SETTINGS, $normalized, false);

        if (class_exists('Lexi_Merch')) {
            Lexi_Merch::invalidate_products_list_cache();
        }

        return self::get_app_settings();
    }

    public static function get_public_app_config(): array
    {
        $settings = self::get_app_settings();

        return array(
            'maintenance' => array(
                'enabled' => (bool) $settings['maintenance_mode_enabled'],
                'message_ar' => (string) $settings['maintenance_message_ar'],
            ),
            'versions' => array(
                'force_update_enabled' => (bool) $settings['force_update_enabled'],
                'minimum_android_version' => (string) $settings['minimum_android_version'],
                'minimum_ios_version' => (string) $settings['minimum_ios_version'],
                'latest_android_version' => (string) $settings['latest_android_version'],
                'latest_ios_version' => (string) $settings['latest_ios_version'],
                'android_store_url' => (string) $settings['android_store_url'],
                'ios_store_url' => (string) $settings['ios_store_url'],
            ),
            'support' => array(
                'whatsapp' => (string) $settings['support_whatsapp'],
                'phone' => (string) $settings['support_phone'],
                'email' => (string) $settings['support_email'],
                'business_hours' => (string) $settings['business_hours'],
            ),
            'features' => array(
                'show_out_of_stock_products' => (bool) $settings['show_out_of_stock_products'],
                'enable_guest_checkout' => (bool) $settings['enable_guest_checkout'],
                'enable_wishlist' => (bool) $settings['enable_wishlist'],
                'enable_reviews' => (bool) $settings['enable_reviews'],
                'enable_quick_offers' => (bool) $settings['enable_quick_offers'],
                'enable_ai_recommendations' => (bool) $settings['enable_ai_recommendations'],
                'enable_categories_auto_scroll' => (bool) $settings['enable_categories_auto_scroll'],
            ),
            'ui' => array(
                'currency_code' => (string) $settings['currency_code'],
                'currency_symbol_ar' => (string) $settings['currency_symbol_ar'],
                'default_locale' => (string) $settings['default_locale'],
                'home_auto_refresh_seconds' => (int) $settings['home_auto_refresh_seconds'],
            ),
            'version' => class_exists('Lexi_Merch') ? (string) get_option('lexi_home_content_version', 1) : '1',
        );
    }

    private static function sanitize_app_settings(array $settings): array
    {
        $defaults = self::default_app_settings();
        $merged = array_merge($defaults, $settings);
        $bools = array(
            'maintenance_mode_enabled',
            'force_update_enabled',
            'show_out_of_stock_products',
            'enable_guest_checkout',
            'enable_wishlist',
            'enable_reviews',
            'enable_quick_offers',
            'enable_ai_recommendations',
            'enable_categories_auto_scroll',
        );
        $normalized = array();

        foreach ($defaults as $key => $default) {
            if (in_array($key, $bools, true)) {
                $normalized[$key] = class_exists('Lexi_Merch') ? Lexi_Merch::bool_int($merged[$key] ?? $default) === 1 : !empty($merged[$key]);
                continue;
            }

            if (in_array($key, array('android_store_url', 'ios_store_url'), true)) {
                $normalized[$key] = esc_url_raw((string) ($merged[$key] ?? ''));
                continue;
            }

            if ('home_auto_refresh_seconds' === $key) {
                $normalized[$key] = min(3600, max(15, (int) ($merged[$key] ?? $default)));
                continue;
            }

            if ('support_email' === $key) {
                $email = sanitize_email((string) ($merged[$key] ?? ''));
                $normalized[$key] = is_email($email) ? $email : '';
                continue;
            }

            $normalized[$key] = sanitize_text_field((string) ($merged[$key] ?? $default));
        }

        return $normalized;
    }
}
