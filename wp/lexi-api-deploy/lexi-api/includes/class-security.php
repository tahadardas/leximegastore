<?php
/**
 * Security helpers: permission callbacks, response formatting, signed URLs.
 *
 * @package Lexi_API
 */

defined('ABSPATH') || exit;

class Lexi_Security
{

    /* ── Response Helpers ───────────────────────────────────── */

    /**
     * Wrap data in a consistent success envelope.
     *
     * @param mixed $data    Payload.
     * @param int   $status  HTTP status code.
     * @return WP_REST_Response
     */
    public static function success($data = null, int $status = 200): WP_REST_Response
    {
        return new WP_REST_Response(
            array(
                'success' => true,
                'data' => $data,
            ),
            $status
        );
    }

    /**
     * Success response with meta (server time, version, count).
     *
     * @param mixed $data    Payload.
     * @param array $meta    Metadata (server_time, version, count, etc).
     * @param int   $status  HTTP status code.
     * @return WP_REST_Response
     */
    public static function success_with_meta($data = null, array $meta = array(), int $status = 200): WP_REST_Response
    {
        $response = array(
            'success' => true,
            'data' => $data,
        );
        if (!empty($meta)) {
            $response['meta'] = $meta;
        }
        return new WP_REST_Response($response, $status);
    }

    /**
     * Wrap error in a consistent error envelope.
     *
     * @param string $code    Machine-readable code.
     * @param string $message Human-readable message (Arabic).
     * @param int    $status  HTTP status code.
     * @param mixed  $details Optional extra detail.
     * @return WP_REST_Response
     */
    public static function error(string $code, string $message, int $status = 400, $details = null): WP_REST_Response
    {
        $error = array(
            'code' => $code,
            'message' => $message,
        );
        if (null !== $details) {
            $error['details'] = $details;
        }

        return new WP_REST_Response(
            array(
                'success' => false,
                'error' => $error,
            ),
            $status
        );
    }

    /* ── Permission Callbacks ──────────────────────────────── */

    /**
     * REST permission callback: public (always allowed).
     */
    public static function public_access(): bool
    {
        return true;
    }

    /**
     * REST permission callback: current user must be logged in AND
     * have store/admin capabilities.
     *
     * Works with WordPress session cookies and JWT Auth plugins
     * (the JWT plugin sets the current user from the Authorization header
     * before permission callbacks fire — no custom logic needed here).
     */
    public static function admin_access()
    {
        if (!is_user_logged_in()) {
            return new WP_Error(
                'rest_forbidden',
                'بيانات الدخول غير صحيحة.',
                array('status' => 401)
            );
        }

        if (current_user_can('manage_woocommerce') || current_user_can('manage_options')) {
            return true;
        }

        $user = wp_get_current_user();
        $roles = is_array($user->roles) ? $user->roles : array();
        if (in_array('administrator', $roles, true) || in_array('shop_manager', $roles, true)) {
            return true;
        }

        return new WP_Error(
            'rest_forbidden',
            'ليست لديك صلاحية الوصول إلى لوحة التحكم.',
            array('status' => 403)
        );
    }

    /**
     * REST permission callback: any authenticated user.
     *
     * Works with both WordPress cookies and JWT (Authorization: Bearer ...).
     */
    public static function customer_access(): bool
    {
        return is_user_logged_in();
    }

    /**
     * REST permission callback: delivery agents only.
     */
    public static function delivery_access()
    {
        if (!is_user_logged_in()) {
            return new WP_Error(
                'rest_forbidden',
                'بيانات الدخول غير صحيحة.',
                array('status' => 401)
            );
        }

        if (current_user_can('lexi_delivery_agent')) {
            return true;
        }

        $user = wp_get_current_user();
        $roles = is_array($user->roles) ? $user->roles : array();
        return in_array('delivery_agent', $roles, true);
    }

    /* ── Sanitization ──────────────────────────────────────── */

    /**
     * Canonical key used ONLY to compare two phone numbers.
     *
     * Tolerates Arabic-Indic digits, spaces, "+963"/"00963" prefixes and a
     * missing leading zero, so "0933 123 456", "+963933123456" and
     * "933123456" all yield the same key. Never store or display this value.
     */
    public static function phone_match_key(string $phone): string
    {
        $phone = strtr($phone, array(
            '٠' => '0', '١' => '1', '٢' => '2', '٣' => '3', '٤' => '4',
            '٥' => '5', '٦' => '6', '٧' => '7', '٨' => '8', '٩' => '9',
            '۰' => '0', '۱' => '1', '۲' => '2', '۳' => '3', '۴' => '4',
            '۵' => '5', '۶' => '6', '۷' => '7', '۸' => '8', '۹' => '9',
        ));
        $digits = (string) preg_replace('/\D+/', '', $phone);
        if (0 === strpos($digits, '00963')) {
            $digits = substr($digits, 5);
        } elseif (0 === strpos($digits, '963')) {
            $digits = substr($digits, 3);
        }
        $digits = ltrim($digits, '0');

        return strlen($digits) >= 8 ? $digits : '';
    }

    /**
     * Normalize a Syrian phone number to digits-only, stripping +963 / 00963.
     *
     * @param string $phone Raw phone input.
     * @return string Sanitized phone.
     */
    public static function sanitize_phone(string $phone): string
    {
        $phone = preg_replace('/[^\d+]/', '', $phone);
        // Strip international prefix.
        $phone = preg_replace('/^(\+963|00963)/', '0', $phone);
        return $phone;
    }

    /**
     * Validate an uploaded file using server-side type detection.
     *
     * @param array $file          One entry from WP_REST_Request::get_file_params().
     * @param array $allowed_mimes Either ext=>mime map or a list of MIME strings.
     * @param int   $max_bytes     Maximum accepted file size.
     * @return array|WP_Error {mime, ext, size, mimes} on success.
     */
    public static function validate_uploaded_file_type(array $file, array $allowed_mimes, int $max_bytes)
    {
        $tmp_name = isset($file['tmp_name']) ? (string) $file['tmp_name'] : '';
        $name = isset($file['name']) ? sanitize_file_name((string) $file['name']) : '';

        if ('' === $tmp_name || '' === $name || !file_exists($tmp_name)) {
            return new WP_Error('invalid_upload', 'ملف الرفع غير صالح.');
        }

        $actual_size = (int) @filesize($tmp_name);
        if ($actual_size <= 0) {
            $actual_size = (int) ($file['size'] ?? 0);
        }
        if ($actual_size <= 0) {
            return new WP_Error('empty_file', 'الملف فارغ أو غير قابل للقراءة.');
        }
        if ($max_bytes > 0 && $actual_size > $max_bytes) {
            return new WP_Error('file_too_large', 'حجم الملف يتجاوز الحد المسموح.');
        }

        if (function_exists('is_uploaded_file') && !is_uploaded_file($tmp_name)) {
            return new WP_Error('invalid_upload_source', 'مصدر ملف الرفع غير موثوق.');
        }

        $mimes = self::normalize_allowed_mimes($allowed_mimes);
        if (empty($mimes)) {
            return new WP_Error('invalid_mime_policy', 'سياسة أنواع الملفات غير صالحة.');
        }

        require_once ABSPATH . 'wp-admin/includes/file.php';
        $checked = wp_check_filetype_and_ext($tmp_name, $name, $mimes);
        $mime = isset($checked['type']) ? (string) $checked['type'] : '';
        $ext = isset($checked['ext']) ? (string) $checked['ext'] : '';

        if ('' === $mime || '' === $ext || !in_array($mime, array_values($mimes), true)) {
            return new WP_Error('invalid_file_type', 'نوع الملف غير مدعوم أو لا يطابق محتوى الملف.');
        }

        if ('svg' === strtolower($ext) || 'image/svg+xml' === strtolower($mime)) {
            return new WP_Error('invalid_file_type', 'ملفات SVG غير مسموحة.');
        }

        return array(
            'mime' => $mime,
            'ext' => $ext,
            'size' => $actual_size,
            'mimes' => $mimes,
        );
    }

    /**
     * @param array $allowed_mimes
     * @return array<string,string>
     */
    private static function normalize_allowed_mimes(array $allowed_mimes): array
    {
        $known = array(
            'jpg|jpeg|jpe' => 'image/jpeg',
            'png' => 'image/png',
            'webp' => 'image/webp',
            'gif' => 'image/gif',
            'pdf' => 'application/pdf',
        );

        $mimes = array();
        foreach ($allowed_mimes as $key => $value) {
            $mime = trim((string) $value);
            if ('' === $mime) {
                continue;
            }
            if (is_string($key) && '' !== trim($key) && !is_numeric($key)) {
                $mimes[trim($key)] = $mime;
                continue;
            }
            foreach ($known as $ext => $known_mime) {
                if ($known_mime === $mime) {
                    $mimes[$ext] = $mime;
                    break;
                }
            }
        }

        return $mimes;
    }

    /* ── Signed URLs (HMAC, time-limited) ──────────────────── */

    /**
     * Generate an HMAC-signed URL with expiry.
     *
     * @param string $base_url The URL to sign.
     * @param int    $ttl      Time-to-live in seconds (default 3600 = 1 hour).
     * @return string Signed URL.
     */
    public static function generate_signed_url(string $base_url, int $ttl = 3600): string
    {
        $expires = time() + $ttl;
        $url = add_query_arg('expires', $expires, $base_url);
        $sig = hash_hmac('sha256', $url, wp_salt('auth'));
        return add_query_arg('sig', $sig, $url);
    }

    /**
     * Verify a signed URL.
     *
     * @param WP_REST_Request $request Request containing `expires` and `sig` params.
     * @return bool|WP_REST_Response True on valid, error response on invalid.
     */
    public static function verify_signed_request(WP_REST_Request $request)
    {
        $expires = absint($request->get_param('expires'));
        $sig = sanitize_text_field($request->get_param('sig'));

        if (!$expires || !$sig) {
            return self::error('invalid_signature', 'رابط غير صالح.', 403);
        }

        if (time() > $expires) {
            return self::error('link_expired', 'انتهت صلاحية الرابط.', 403);
        }

        // Reconstruct the URL that was signed.
        $current_url = rest_url($request->get_route());
        $params = $request->get_query_params();
        unset($params['sig']);
        $url_to_check = add_query_arg($params, $current_url);

        $expected_sig = hash_hmac('sha256', $url_to_check, wp_salt('auth'));

        if (!hash_equals($expected_sig, $sig)) {
            return self::error('invalid_signature', 'توقيع الرابط غير صالح.', 403);
        }

        return true;
    }
}
