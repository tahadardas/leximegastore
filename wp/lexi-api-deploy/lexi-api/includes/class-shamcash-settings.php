<?php
/**
 * WordPress screen "الربط بالشام كاش": keys and mode without editing code.
 *
 * Keys are stored encrypted with a key derived from the WordPress salts, are
 * never sent back to the browser, and constants in wp-config.php still win.
 *
 * @package Lexi_API
 */

defined('ABSPATH') || exit;

class Lexi_ShamCash_Settings
{
    public const OPTION = 'lexi_shamcash_config';
    public const PAGE = 'lexi-shamcash';
    private const STAGING_URL = 'https://dev.shamlogix.tech/services';
    private const MODES = array('staging' => 'التجريبي', 'production' => 'الإنتاج');

    public static function register(): void
    {
        add_action('admin_menu', array(__CLASS__, 'menu'));
    }

    public static function menu(): void
    {
        add_menu_page(
            'الربط بالشام كاش',
            'الربط بالشام كاش',
            'manage_options',
            self::PAGE,
            array(__CLASS__, 'render'),
            'dashicons-money-alt',
            3
        );
    }

    /** A stored value under the name of its wp-config constant, without the prefix. */
    public static function value(string $name): string
    {
        $stored = (array) get_option(self::OPTION, array());
        if (empty($stored)) {
            return '';
        }
        switch ($name) {
            case 'ENV':
                return (string) ($stored['mode'] ?? '');
            case 'SYP_DIVISOR':
                return (string) ($stored['syp_divisor'] ?? '');
            case 'PRODUCTION_APPROVED':
                return (string) ($stored['approved'] ?? '');
            case 'CALLBACK_URL':
                return rest_url('lexi/v1/payments/shamcash/electronic/webhook');
            case 'REDIRECT_URL':
                return rest_url('lexi/v1/payments/shamcash/electronic/return');
        }
        $env = Lexi_ShamCash_Payments::environment();
        if ('BASE_URL' === $name) {
            return (string) ($stored[$env]['base_url'] ?? '');
        }
        if ('AGENT_KEY' === $name) {
            return self::open((string) ($stored[$env]['agent_key'] ?? ''));
        }
        if ('SECRET_KEY' === $name) {
            return self::open((string) ($stored[$env]['secret_key'] ?? ''));
        }
        return '';
    }

    /**
     * Save the form. An empty key field keeps the saved key.
     *
     * @return string[] What was refused.
     */
    public static function save(array $input): array
    {
        $stored = (array) get_option(self::OPTION, array());
        $errors = array();
        $stored['mode'] = 'production' === ($input['mode'] ?? '') ? 'production' : 'staging';
        $stored['syp_divisor'] = '100' === ($input['syp_divisor'] ?? '') ? '100' : '1';
        $stored['approved'] = empty($input['approved']) ? '' : 'yes';

        foreach (self::MODES as $mode => $label) {
            $url = rtrim(trim((string) ($input[$mode . '_base_url'] ?? '')), '/');
            if ('' === $url || 0 === stripos($url, 'https://')) {
                $stored[$mode]['base_url'] = $url;
            } else {
                $errors[] = "رابط {$label} يجب أن يبدأ بـ https";
            }

            $agent = self::clean($input[$mode . '_agent_key'] ?? '');
            if ('' !== $agent) {
                $stored[$mode]['agent_key'] = self::seal($agent);
            }
            $secret = self::clean($input[$mode . '_secret_key'] ?? '');
            if ('' !== $secret) {
                if ('' === Lexi_ShamCash_Crypto::key($secret)) {
                    $errors[] = "المفتاح السري ({$label}) غير صحيح: يجب نسخه كاملاً (44 حرفاً)";
                } else {
                    $stored[$mode]['secret_key'] = self::seal($secret);
                }
            }
        }

        update_option(self::OPTION, $stored, false);
        update_option(Lexi_ShamCash_Payments::OPTION_ENABLED, empty($input['enabled']) ? 'no' : 'yes');

        return $errors;
    }

    /** Create a test bill with the staging keys and read it back. */
    public static function check()
    {
        $stored = (array) get_option(self::OPTION, array());
        $keys = (array) ($stored['staging'] ?? array());
        $secret = self::open((string) ($keys['secret_key'] ?? ''));
        $agent = self::open((string) ($keys['agent_key'] ?? ''));
        $base = (string) ($keys['base_url'] ?? '');
        if ('' === $agent || '' === Lexi_ShamCash_Crypto::key($secret) || '' === $base) {
            return new WP_Error('shamcash_not_configured', 'احفظ المفاتيح التجريبية أولاً.');
        }
        if (false === stripos($base, '//dev.')) {
            return new WP_Error('shamcash_not_configured', 'الفحص يعمل مع رابط التجربة (dev) فقط، لأنه ينشئ فاتورة.');
        }

        Lexi_Payment_Repository::ensure_tables();
        $client = new Lexi_ShamCash_Client(array(
            'environment' => 'staging',
            'base_url' => $base,
            'agent_key' => $agent,
            'secret_key' => $secret,
            'syp_divisor' => 1,
        ));
        $number = 'LXADMIN-' . time();
        $bill = $client->create_bill(array(
            'merchant_bill_number' => $number,
            'amount' => '100',
            'currency' => 'SYP',
            'redirect_url' => self::value('REDIRECT_URL'),
            'callback_url' => self::value('CALLBACK_URL'),
        ));
        if (is_wp_error($bill)) {
            return $bill;
        }
        $status = $client->get_bill($number);

        return is_wp_error($status) ? $status : array('number' => $number, 'url' => $bill['payment_url']);
    }

    public static function render(): void
    {
        if (!current_user_can('manage_options')) {
            return;
        }

        $errors = array();
        $saved = false;
        $checked = null;
        if ('POST' === ($_SERVER['REQUEST_METHOD'] ?? '')) {
            check_admin_referer('lexi_shamcash_save');
            if (isset($_POST['lexi_check'])) {
                $checked = self::check();
            } else {
                $errors = self::save((array) wp_unslash($_POST));
                $saved = true;
            }
        }

        $stored = (array) get_option(self::OPTION, array());
        $mode = (string) ($stored['mode'] ?? 'staging');
        $enabled = 'yes' === get_option(Lexi_ShamCash_Payments::OPTION_ENABLED, 'no');
        $problems = Lexi_ShamCash_Payments::problems();
        ?>
        <div class="wrap" dir="rtl">
            <h1>الربط بالشام كاش</h1>
            <?php if ($saved && empty($errors)) : ?>
                <div class="notice notice-success"><p>تم الحفظ.</p></div>
            <?php endif; ?>
            <?php foreach ($errors as $error) : ?>
                <div class="notice notice-error"><p><?php echo esc_html($error); ?></p></div>
            <?php endforeach; ?>
            <?php if (is_wp_error($checked)) : ?>
                <div class="notice notice-error"><p>فشل الفحص: <?php echo esc_html($checked->get_error_message()); ?></p></div>
            <?php elseif (is_array($checked)) : ?>
                <div class="notice notice-success"><p>
                    الربط يعمل. أُنشئت فاتورة تجريبية بقيمة 100 ل.س (<?php echo esc_html($checked['number']); ?>).
                    <a href="<?php echo esc_url($checked['url']); ?>" target="_blank" rel="noopener">افتح صفحة الدفع</a>
                </p></div>
            <?php endif; ?>

            <?php if (!empty($problems)) : ?>
                <div class="notice notice-warning inline"><p><strong>الدفع الإلكتروني لا يظهر للزبائن:</strong></p>
                    <ul>
                        <?php foreach ($problems as $problem) : ?>
                            <li><?php echo esc_html($problem); ?></li>
                        <?php endforeach; ?>
                    </ul>
                </div>
            <?php elseif ($enabled) : ?>
                <div class="notice notice-success inline"><p><strong>الدفع الإلكتروني متاح للزبائن.</strong></p></div>
            <?php else : ?>
                <div class="notice notice-info inline"><p>الإعداد مكتمل. فعّل الخيار في الأسفل ليظهر الدفع للزبائن.</p></div>
            <?php endif; ?>

            <form method="post" autocomplete="off">
                <?php wp_nonce_field('lexi_shamcash_save'); ?>
                <table class="form-table">
                    <tr>
                        <th scope="row">الوضع الحالي</th>
                        <td>
                            <label><input type="radio" name="mode" value="staging" <?php checked($mode, 'staging'); ?> /> تجريبي</label>
                            &nbsp;&nbsp;
                            <label><input type="radio" name="mode" value="production" <?php checked($mode, 'production'); ?> /> إنتاج (أموال حقيقية)</label>
                        </td>
                    </tr>
                    <tr>
                        <th scope="row">أسعار المتجر</th>
                        <td>
                            <select name="syp_divisor">
                                <option value="1" <?php selected($stored['syp_divisor'] ?? '1', '1'); ?>>بالليرة السورية الجديدة</option>
                                <option value="100" <?php selected($stored['syp_divisor'] ?? '1', '100'); ?>>بالليرة السورية القديمة</option>
                            </select>
                        </td>
                    </tr>
                </table>

                <?php foreach (self::MODES as $key => $label) : ?>
                    <h2>مفاتيح <?php echo esc_html($label); ?></h2>
                    <table class="form-table">
                        <tr>
                            <th scope="row">رابط الخادم (Base URL)</th>
                            <td><input type="url" class="regular-text" dir="ltr" name="<?php echo esc_attr($key); ?>_base_url"
                                value="<?php echo esc_attr($stored[$key]['base_url'] ?? ('staging' === $key ? self::STAGING_URL : '')); ?>" /></td>
                        </tr>
                        <?php foreach (array('agent_key' => 'مفتاح الوكيل (Agent Key)', 'secret_key' => 'المفتاح السري (Secret Key)') as $field => $title) :
                            $has = !empty($stored[$key][$field]); ?>
                            <tr>
                                <th scope="row"><?php echo esc_html($title); ?></th>
                                <td>
                                    <input type="password" class="regular-text" dir="ltr" autocomplete="new-password"
                                        name="<?php echo esc_attr($key . '_' . $field); ?>" value="" />
                                    <p class="description"><?php echo $has ? '✔ محفوظ. اتركه فارغاً لإبقائه.' : 'غير محفوظ بعد.'; ?></p>
                                </td>
                            </tr>
                        <?php endforeach; ?>
                    </table>
                <?php endforeach; ?>

                <h2>التفعيل</h2>
                <p><label><input type="checkbox" name="approved" value="yes" <?php checked($stored['approved'] ?? '', 'yes'); ?> />
                    وافقت شركة شام كاش خطياً على تشغيل الإنتاج</label></p>
                <p><label><input type="checkbox" name="enabled" value="yes" <?php checked($enabled); ?> />
                    إظهار الدفع الإلكتروني للزبائن</label></p>

                <p>
                    <button type="submit" class="button button-primary">حفظ</button>
                    <button type="submit" class="button" name="lexi_check" value="1">فحص المفاتيح التجريبية المحفوظة</button>
                </p>
            </form>

            <p class="description">المفاتيح التجريبية أموالها غير حقيقية، لذلك لا يظهر الدفع بها لزبائن المتجر، ويمكنك فحصها من الزر أعلاه.</p>
        </div>
        <?php
    }

    /** Copying from a PDF can bring spaces and line breaks along. */
    private static function clean($value): string
    {
        return (string) preg_replace('/[^\x21-\x7E]/', '', (string) $value);
    }

    private static function box_key(): string
    {
        return hash('sha256', 'lexi-shamcash|' . wp_salt('auth'), true);
    }

    private static function seal(string $plain): string
    {
        return Lexi_ShamCash_Crypto::encrypt($plain, self::box_key());
    }

    private static function open(string $sealed): string
    {
        return '' === $sealed ? '' : (string) Lexi_ShamCash_Crypto::decrypt($sealed, self::box_key());
    }
}
