<?php
/**
 * Who may upload a ShamCash proof, and how the image is stored and served.
 *
 * @package Lexi_API
 */

defined('ABSPATH') || exit;

class Lexi_Proof_Access
{
    /** Set on orders whose client understands the order token. */
    public const META_TOKEN_REQUIRED = '_lexi_proof_token_required';
    public const META_FILE = '_lexi_shamcash_proof_file';

    private const SUBDIR = '/lexi-private/proofs';
    private const MAX_ATTEMPTS = 10;

    public static function order_token(WC_Order $order): string
    {
        return hash_hmac('sha256', 'proof:' . $order->get_id() . ':' . $order->get_order_key(), wp_salt('auth'));
    }

    /**
     * Ownership or the order token. Orders placed by older app builds may still
     * use the phone number, but only to add a first proof.
     */
    public static function authorize(WC_Order $order, string $token, bool $phone_matches): ?WP_REST_Response
    {
        $rate_key = 'lexi_proof_rl_' . (int) $order->get_id();
        $attempts = (int) get_transient($rate_key);
        if ($attempts >= self::MAX_ATTEMPTS) {
            return Lexi_Security::error('rate_limited', 'تم تجاوز عدد المحاولات. حاول لاحقاً.', 429);
        }
        set_transient($rate_key, $attempts + 1, 10 * MINUTE_IN_SECONDS);

        $user_id = is_user_logged_in() ? (int) get_current_user_id() : 0;
        if ($user_id > 0 && (int) $order->get_customer_id() === $user_id) {
            return null;
        }
        if ('' !== $token && hash_equals(self::order_token($order), $token)) {
            return null;
        }

        if ('yes' === (string) $order->get_meta(self::META_TOKEN_REQUIRED)) {
            return Lexi_Security::error(
                'proof_auth_required',
                'سجّل الدخول بحساب الطلب أو استخدم نفس الجهاز الذي أنشأ الطلب لرفع الإيصال.',
                403
            );
        }
        if (!$phone_matches) {
            return Lexi_Security::error('phone_mismatch', 'بيانات الطلب غير صحيحة.', 403);
        }
        if ('' !== Lexi_Order_Flow::resolve_shamcash_proof_url($order)) {
            return Lexi_Security::error('proof_already_uploaded', 'تم رفع إيصال لهذا الطلب مسبقاً.', 409);
        }

        return null;
    }

    /**
     * Move a validated upload into the private directory under a random name.
     *
     * @return array<string,mixed> wp_handle_upload() result.
     */
    public static function store(array $file, string $extension, array $mimes): array
    {
        $to_private = static function (array $dirs): array {
            $dirs['subdir'] = self::SUBDIR;
            $dirs['path'] = $dirs['basedir'] . self::SUBDIR;
            $dirs['url'] = $dirs['baseurl'] . self::SUBDIR;
            return $dirs;
        };

        $file['name'] = bin2hex(random_bytes(16)) . '.' . preg_replace('/[^a-z0-9]/', '', strtolower($extension));

        add_filter('upload_dir', $to_private);
        try {
            $directory = (string) wp_upload_dir()['path'];
            self::protect_directory($directory);
            return (array) wp_handle_upload($file, array('test_form' => false, 'mimes' => $mimes));
        } finally {
            remove_filter('upload_dir', $to_private);
        }
    }

    /** A URL that only holders of the order data can know. */
    public static function proof_url(int $order_id, string $file_name): string
    {
        return add_query_arg(
            'sig',
            self::signature($order_id, $file_name),
            rest_url(LEXI_API_NAMESPACE . '/payments/shamcash/proof-file/' . $order_id)
        );
    }

    public static function register_routes(): void
    {
        register_rest_route(LEXI_API_NAMESPACE, '/payments/shamcash/proof-file/(?P<order_id>\d+)', array(
            'methods' => WP_REST_Server::READABLE,
            'callback' => array(__CLASS__, 'serve'),
            'permission_callback' => array('Lexi_Security', 'public_access'),
        ));
    }

    public static function serve(WP_REST_Request $request)
    {
        $order_id = absint($request->get_param('order_id'));
        $order = wc_get_order($order_id);
        $file_name = $order ? basename((string) $order->get_meta(self::META_FILE)) : '';
        $signature = (string) $request->get_param('sig');

        if ('' === $file_name || !hash_equals(self::signature($order_id, $file_name), $signature)) {
            return Lexi_Security::error('not_found', 'الملف غير موجود.', 404);
        }

        $path = wp_upload_dir()['basedir'] . self::SUBDIR . '/' . $file_name;
        if (!is_readable($path)) {
            return Lexi_Security::error('not_found', 'الملف غير موجود.', 404);
        }

        $type = wp_check_filetype($path);
        header('Content-Type: ' . ($type['type'] ?: 'application/octet-stream'));
        header('Content-Length: ' . (string) filesize($path));
        header('Cache-Control: private, no-store');
        header('X-Content-Type-Options: nosniff');
        readfile($path);
        exit;
    }

    private static function signature(int $order_id, string $file_name): string
    {
        return hash_hmac('sha256', 'proof-file:' . $order_id . ':' . $file_name, wp_salt('auth'));
    }

    private static function protect_directory(string $directory): void
    {
        if (!wp_mkdir_p($directory)) {
            return;
        }
        if (!file_exists($directory . '/.htaccess')) {
            file_put_contents($directory . '/.htaccess', "Require all denied\n");
        }
        if (!file_exists($directory . '/index.php')) {
            file_put_contents($directory . '/index.php', "<?php\n// Silence is golden.\n");
        }
    }
}
