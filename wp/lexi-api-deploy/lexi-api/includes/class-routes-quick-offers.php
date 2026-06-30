<?php
/**
 * Quick Offers REST API endpoints.
 *
 * @package Lexi_API
 */

defined('ABSPATH') || exit;

class Lexi_Routes_Quick_Offers
{
    public static function register(): void
    {
        $ns = LEXI_API_NAMESPACE;

        register_rest_route($ns, '/quick-offers', array(
            'methods' => WP_REST_Server::READABLE,
            'callback' => array(__CLASS__, 'get_active'),
            'permission_callback' => array('Lexi_Security', 'public_access'),
        ));

        register_rest_route($ns, '/quick-offers/admin', array(
            'methods' => WP_REST_Server::READABLE,
            'callback' => array(__CLASS__, 'get_admin'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
        ));

        register_rest_route($ns, '/quick-offers', array(
            'methods' => WP_REST_Server::CREATABLE,
            'callback' => array(__CLASS__, 'create'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
            'args' => self::offer_args(true),
        ));

        register_rest_route($ns, '/quick-offers/(?P<id>\d+)', array(
            'methods' => WP_REST_Server::EDITABLE,
            'callback' => array(__CLASS__, 'update'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
            'args' => array_merge(self::id_arg(), self::offer_args(false)),
        ));

        register_rest_route($ns, '/quick-offers/(?P<id>\d+)', array(
            'methods' => WP_REST_Server::DELETABLE,
            'callback' => array(__CLASS__, 'delete'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
            'args' => self::id_arg(),
        ));

        register_rest_route($ns, '/quick-offers/(?P<id>\d+)/activate', array(
            'methods' => WP_REST_Server::CREATABLE,
            'callback' => array(__CLASS__, 'activate'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
            'args' => self::id_arg(),
        ));

        register_rest_route($ns, '/quick-offers/(?P<id>\d+)/cancel', array(
            'methods' => WP_REST_Server::CREATABLE,
            'callback' => array(__CLASS__, 'cancel'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
            'args' => self::id_arg(),
        ));

        register_rest_route($ns, '/quick-offers/version', array(
            'methods' => WP_REST_Server::READABLE,
            'callback' => array(__CLASS__, 'version'),
            'permission_callback' => array('Lexi_Security', 'public_access'),
        ));
    }

    public static function get_active(WP_REST_Request $request): WP_REST_Response
    {
        try {
            $offers = Lexi_Quick_Offers::get_active();
            $next_refresh_ts = Lexi_Quick_Offers::calculate_next_refresh_time();
            $next_refresh_at = $next_refresh_ts > 0 ? gmdate('Y-m-d\TH:i:s+00:00', $next_refresh_ts) : '';

            return self::no_cache_response(Lexi_Security::success_with_meta(
                array('offers' => $offers),
                array(
                    'server_time' => Lexi_Quick_Offers::server_time_iso8601_utc(),
                    'server_timezone' => (function_exists('wp_timezone') ? wp_timezone()->getName() : 'UTC'),
                    'version' => Lexi_Quick_Offers::get_version(),
                    'next_refresh_at' => $next_refresh_at,
                    'count' => count($offers),
                )
            ));
        } catch (Throwable $e) {
            error_log('[Lexi QuickOffers] get_active error: ' . $e->getMessage());
            return self::error_response('server_error', 'تعذر جلب العروض السريعة حالياً.', 500);
        }
    }

    public static function get_admin(WP_REST_Request $request): WP_REST_Response
    {
        try {
            $offers = Lexi_Quick_Offers::get_all_admin();
            $next_refresh_ts = Lexi_Quick_Offers::calculate_next_refresh_time();
            $next_refresh_at = $next_refresh_ts > 0 ? gmdate('Y-m-d\TH:i:s+00:00', $next_refresh_ts) : '';

            return self::no_cache_response(Lexi_Security::success_with_meta(
                array('offers' => $offers),
                array(
                    'server_time' => Lexi_Quick_Offers::server_time_iso8601_utc(),
                    'server_timezone' => (function_exists('wp_timezone') ? wp_timezone()->getName() : 'UTC'),
                    'version' => Lexi_Quick_Offers::get_version(),
                    'next_refresh_at' => $next_refresh_at,
                    'count' => count($offers),
                )
            ));
        } catch (Throwable $e) {
            error_log('[Lexi QuickOffers] get_admin error: ' . $e->getMessage());
            return self::error_response('server_error', 'تعذر جلب عروض الإدارة حالياً.', 500);
        }
    }

    public static function create(WP_REST_Request $request): WP_REST_Response
    {
        $body = array();

        try {
            $body = self::request_body($request);
            $result = Lexi_Quick_Offers::create($body);

            if ('error' === ($result['_type'] ?? '')) {
                return self::error_response($result['code'] ?? 'error', $result['message'] ?? 'تعذر حفظ العرض السريع.', (int) ($result['status'] ?? 400));
            }

            $offer = is_array($result['data'] ?? null) ? $result['data'] : array();
            $offer_id = isset($offer['id']) ? (int) $offer['id'] : 0;

            return self::no_cache_response(Lexi_Security::success(array(
                'offer' => $offer,
                'offer_id' => $offer_id,
                'message' => 'تم إنشاء العرض السريع بنجاح.',
                'version' => Lexi_Quick_Offers::get_version(),
            ), (int) ($result['status'] ?? 201)));
        } catch (Throwable $e) {
            global $wpdb;
            error_log('[Lexi QuickOffers] create fatal: ' . $e->getMessage()
                . ' | file: ' . $e->getFile() . ':' . $e->getLine()
                . ' | product_id: ' . (isset($body['product_id']) ? $body['product_id'] : 'N/A')
                . ' | sale_price: ' . (isset($body['sale_price']) ? $body['sale_price'] : 'N/A')
                . ' | user_id: ' . get_current_user_id()
                . ' | wpdb_last_error: ' . (isset($wpdb) ? $wpdb->last_error : 'N/A'));
            return self::error_response('server_error', 'تعذر إنشاء العرض السريع. يرجى مراجعة سجلات الخادم.', 500);
        }
    }

    public static function update(WP_REST_Request $request): WP_REST_Response
    {
        $id = 0;

        try {
            $id = absint((int) $request->get_param('id'));
            $body = self::request_body($request);

            $result = Lexi_Quick_Offers::update($id, $body);

            if ('error' === ($result['_type'] ?? '')) {
                return self::error_response($result['code'] ?? 'error', $result['message'] ?? 'تعذر تحديث العرض السريع.', (int) ($result['status'] ?? 400));
            }

            $offer = is_array($result['data'] ?? null) ? $result['data'] : array();
            $offer_id = isset($offer['id']) ? (int) $offer['id'] : $id;

            return self::no_cache_response(Lexi_Security::success(array(
                'offer' => $offer,
                'offer_id' => $offer_id,
                'message' => 'تم تحديث العرض السريع بنجاح.',
                'version' => Lexi_Quick_Offers::get_version(),
            ), (int) ($result['status'] ?? 200)));
        } catch (Throwable $e) {
            global $wpdb;
            error_log('[Lexi QuickOffers] update fatal: ' . $e->getMessage()
                . ' | id: ' . ($id ?: 'N/A')
                . ' | user_id: ' . get_current_user_id()
                . ' | wpdb_last_error: ' . (isset($wpdb) ? $wpdb->last_error : 'N/A'));
            return self::error_response('server_error', 'تعذر تحديث العرض السريع. يرجى مراجعة سجلات الخادم.', 500);
        }
    }

    public static function delete(WP_REST_Request $request): WP_REST_Response
    {
        $id = 0;

        try {
            $id = absint((int) $request->get_param('id'));
            $result = Lexi_Quick_Offers::delete($id);

            if ('error' === ($result['_type'] ?? '')) {
                return self::error_response($result['code'] ?? 'error', $result['message'] ?? 'تعذر حذف العرض السريع.', (int) ($result['status'] ?? 400));
            }

            $data = is_array($result['data'] ?? null) ? $result['data'] : array();

            return self::no_cache_response(Lexi_Security::success(array_merge(array(
                'message' => 'تم حذف العرض السريع.',
            ), $data), (int) ($result['status'] ?? 200)));
        } catch (Throwable $e) {
            global $wpdb;
            error_log('[Lexi QuickOffers] delete fatal: ' . $e->getMessage()
                . ' | id: ' . ($id ?: 'N/A')
                . ' | user_id: ' . get_current_user_id()
                . ' | wpdb_last_error: ' . (isset($wpdb) ? $wpdb->last_error : 'N/A'));
            return self::error_response('server_error', 'تعذر حذف العرض السريع. يرجى مراجعة سجلات الخادم.', 500);
        }
    }

    public static function activate(WP_REST_Request $request): WP_REST_Response
    {
        $id = 0;

        try {
            $id = absint((int) $request->get_param('id'));
            $result = Lexi_Quick_Offers::activate($id);

            if ('error' === ($result['_type'] ?? '')) {
                return self::error_response($result['code'] ?? 'error', $result['message'] ?? 'تعذر تفعيل العرض السريع.', (int) ($result['status'] ?? 400));
            }

            $data = is_array($result['data'] ?? null) ? $result['data'] : array();
            $offer = is_array($data['offer'] ?? null) ? $data['offer'] : null;

            return self::no_cache_response(Lexi_Security::success(array(
                'offer' => $offer,
                'offer_id' => $id,
                'message' => $data['message'] ?? 'تم تفعيل العرض السريع.',
                'status' => $data['status'] ?? ($offer['status'] ?? 'active'),
                'version' => $data['version'] ?? Lexi_Quick_Offers::get_version(),
            ), (int) ($result['status'] ?? 200)));
        } catch (Throwable $e) {
            global $wpdb;
            error_log('[Lexi QuickOffers] activate fatal: ' . $e->getMessage()
                . ' | id: ' . ($id ?: 'N/A')
                . ' | wpdb_last_error: ' . (isset($wpdb) ? $wpdb->last_error : 'N/A'));
            return self::error_response('server_error', 'تعذر تفعيل العرض السريع. يرجى مراجعة سجلات الخادم.', 500);
        }
    }

    public static function cancel(WP_REST_Request $request): WP_REST_Response
    {
        $id = 0;

        try {
            $id = absint((int) $request->get_param('id'));
            $result = Lexi_Quick_Offers::cancel($id);

            if ('error' === ($result['_type'] ?? '')) {
                return self::error_response($result['code'] ?? 'error', $result['message'] ?? 'تعذر إلغاء العرض السريع.', (int) ($result['status'] ?? 400));
            }

            $data = is_array($result['data'] ?? null) ? $result['data'] : array();
            $offer = is_array($data['offer'] ?? null) ? $data['offer'] : null;

            return self::no_cache_response(Lexi_Security::success(array(
                'offer' => $offer,
                'offer_id' => $id,
                'message' => $data['message'] ?? 'تم إلغاء العرض السريع.',
                'status' => 'cancelled',
                'version' => $data['version'] ?? Lexi_Quick_Offers::get_version(),
            ), (int) ($result['status'] ?? 200)));
        } catch (Throwable $e) {
            global $wpdb;
            error_log('[Lexi QuickOffers] cancel fatal: ' . $e->getMessage()
                . ' | id: ' . ($id ?: 'N/A')
                . ' | wpdb_last_error: ' . (isset($wpdb) ? $wpdb->last_error : 'N/A'));
            return self::error_response('server_error', 'تعذر إلغاء العرض السريع. يرجى مراجعة سجلات الخادم.', 500);
        }
    }

    public static function version(WP_REST_Request $request): WP_REST_Response
    {
        try {
            $next_refresh_ts = Lexi_Quick_Offers::calculate_next_refresh_time();
            $next_refresh_at = $next_refresh_ts > 0 ? gmdate('Y-m-d\TH:i:s+00:00', $next_refresh_ts) : '';

            return self::no_cache_response(Lexi_Security::success(array(
                'version' => Lexi_Quick_Offers::get_version(),
                'server_time' => Lexi_Quick_Offers::server_time_iso8601_utc(),
                'server_timezone' => (function_exists('wp_timezone') ? wp_timezone()->getName() : 'UTC'),
                'next_refresh_at' => $next_refresh_at,
                'count' => Lexi_Quick_Offers::active_count(),
            )));
        } catch (Throwable $e) {
            error_log('[Lexi QuickOffers] version error: ' . $e->getMessage());
            return self::error_response('server_error', 'تعذر جلب نسخة العروض السريعة.', 500);
        }
    }

    private static function id_arg(): array
    {
        return array(
            'id' => array(
                'sanitize_callback' => 'absint',
            ),
        );
    }

    private static function offer_args(bool $for_create): array
    {
        return array(
            'product_id' => array(
                'sanitize_callback' => 'absint',
            ),
            'regular_price' => array(
                'sanitize_callback' => array(__CLASS__, 'sanitize_float_arg'),
            ),
            'sale_price' => array(
                'sanitize_callback' => array(__CLASS__, 'sanitize_float_arg'),
            ),
            'discount_type' => array(
                'sanitize_callback' => 'sanitize_text_field',
            ),
            'discount_value' => array(
                'sanitize_callback' => array(__CLASS__, 'sanitize_float_arg'),
            ),
            'duration_minutes' => array(
                'sanitize_callback' => 'absint',
            ),
            'duration_hours' => array(
                'sanitize_callback' => 'absint',
            ),
            'starts_at' => array(
                'sanitize_callback' => 'sanitize_text_field',
            ),
            'ends_at' => array(
                'sanitize_callback' => 'sanitize_text_field',
            ),
            'priority' => array(
                'sanitize_callback' => 'absint',
            ),
            'stock_scope' => array(
                'sanitize_callback' => 'sanitize_text_field',
            ),
            'max_quantity_per_user' => array(
                'sanitize_callback' => function ($value) {
                    return null === $value || '' === trim((string) $value) ? null : absint((int) $value);
                },
            ),
            'source' => array(
                'sanitize_callback' => 'sanitize_text_field',
            ),
        );
    }

    public static function sanitize_float_arg($value): float
    {
        if (is_int($value) || is_float($value)) {
            return (float) $value;
        }

        $value = trim((string) $value);
        if ('' === $value) {
            return 0.0;
        }

        $value = str_replace(',', '.', $value);
        return is_numeric($value) ? (float) $value : 0.0;
    }

    private static function request_body(WP_REST_Request $request): array
    {
        $body = $request->get_json_params();
        if (!is_array($body)) {
            $body = $request->get_body_params();
        }
        if (!is_array($body)) {
            $body = array();
        }

        unset($body['id']);

        return $body;
    }

    private static function error_response(string $code, string $message, int $status = 400): WP_REST_Response
    {
        return self::no_cache_response(Lexi_Security::error($code, $message, $status));
    }

    private static function no_cache_response(WP_REST_Response $response): WP_REST_Response
    {
        $version = Lexi_Quick_Offers::get_version();
        $response->header('Cache-Control', 'no-store, no-cache, must-revalidate, max-age=0');
        $response->header('Pragma', 'no-cache');
        $response->header('Expires', '0');
        $response->header('X-Lexi-Quick-Offers-Version', $version);
        return $response;
    }
}
