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

        // Public active offers (for all users / app)
        register_rest_route($ns, '/quick-offers', array(
            'methods' => WP_REST_Server::READABLE,
            'callback' => array(__CLASS__, 'get_active'),
            'permission_callback' => array('Lexi_Security', 'public_access'),
        ));

        // Admin: all offers (draft/active/expired/cancelled)
        register_rest_route($ns, '/quick-offers/admin', array(
            'methods' => WP_REST_Server::READABLE,
            'callback' => array(__CLASS__, 'get_admin'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
        ));

        // Admin: create
        register_rest_route($ns, '/quick-offers', array(
            'methods' => WP_REST_Server::CREATABLE,
            'callback' => array(__CLASS__, 'create'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
        ));

        // Admin: update
        register_rest_route($ns, '/quick-offers/(?P<id>\d+)', array(
            'methods' => WP_REST_Server::EDITABLE,
            'callback' => array(__CLASS__, 'update'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
            'args' => array('id' => array('required' => true, 'sanitize_callback' => 'absint')),
        ));

        // Admin: delete
        register_rest_route($ns, '/quick-offers/(?P<id>\d+)', array(
            'methods' => WP_REST_Server::DELETABLE,
            'callback' => array(__CLASS__, 'delete'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
            'args' => array('id' => array('required' => true, 'sanitize_callback' => 'absint')),
        ));

        // Admin: activate
        register_rest_route($ns, '/quick-offers/(?P<id>\d+)/activate', array(
            'methods' => WP_REST_Server::CREATABLE,
            'callback' => array(__CLASS__, 'activate'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
            'args' => array('id' => array('required' => true, 'sanitize_callback' => 'absint')),
        ));

        // Admin: cancel
        register_rest_route($ns, '/quick-offers/(?P<id>\d+)/cancel', array(
            'methods' => WP_REST_Server::CREATABLE,
            'callback' => array(__CLASS__, 'cancel'),
            'permission_callback' => array('Lexi_Security', 'admin_access'),
            'args' => array('id' => array('required' => true, 'sanitize_callback' => 'absint')),
        ));

        // Version check (for cache invalidation)
        register_rest_route($ns, '/quick-offers/version', array(
            'methods' => WP_REST_Server::READABLE,
            'callback' => array(__CLASS__, 'version'),
            'permission_callback' => array('Lexi_Security', 'public_access'),
        ));
    }

    /**
     * GET /quick-offers
     * Public: returns currently active quick offers only.
     */
    public static function get_active(WP_REST_Request $request): WP_REST_Response
    {
        try {
            $offers = Lexi_Quick_Offers::get_active();

            return Lexi_Security::success_with_meta(
                array('offers' => $offers),
                array(
                    'server_time' => gmdate('c'),
                    'version' => Lexi_Quick_Offers::get_version(),
                    'count' => count($offers),
                )
            );
        } catch (Throwable $e) {
            error_log('[Lexi QuickOffers] get_active error: ' . $e->getMessage());
            return self::error_response('server_error', 'Unable to fetch quick offers.', 500);
        }
    }

    /**
     * GET /quick-offers/admin
     * Admin: returns all quick offers.
     */
    public static function get_admin(WP_REST_Request $request): WP_REST_Response
    {
        try {
            $offers = Lexi_Quick_Offers::get_all_admin();

            return Lexi_Security::success_with_meta(
                array('offers' => $offers),
                array(
                    'server_time' => gmdate('c'),
                    'version' => Lexi_Quick_Offers::get_version(),
                    'count' => count($offers),
                )
            );
        } catch (Throwable $e) {
            error_log('[Lexi QuickOffers] get_admin error: ' . $e->getMessage());
            return self::error_response('server_error', 'Unable to fetch quick offers.', 500);
        }
    }

    /**
     * POST /quick-offers
     * Admin: create a new quick offer.
     */
    public static function create(WP_REST_Request $request): WP_REST_Response
    {
        try {
            $body = (array) $request->get_json_params();

            $result = Lexi_Quick_Offers::create($body);

            if ('error' === ($result['_type'] ?? '')) {
                return self::error_response($result['code'] ?? 'error', $result['message'] ?? 'Error.', $result['status'] ?? 400);
            }

            $data = $result['data'] ?? array();
            $offer_id = isset($data['id']) ? (int) $data['id'] : 0;

            return Lexi_Security::success(array(
                'offer' => $data,
                'offer_id' => $offer_id,
                'message' => 'Quick offer created successfully.',
            ), 201);
        } catch (Throwable $e) {
            error_log('[Lexi QuickOffers] create error: ' . $e->getMessage());
            return self::error_response('server_error', 'تعذر إنشاء العرض السريع. يرجى مراجعة سجلات الخادم.', 500);
        }
    }

    /**
     * PUT /quick-offers/{id}
     * Admin: update an existing quick offer.
     */
    public static function update(WP_REST_Request $request): WP_REST_Response
    {
        try {
            $id = absint((int) $request->get_param('id'));
            $body = (array) $request->get_json_params();

            $result = Lexi_Quick_Offers::update($id, $body);

            if ('error' === ($result['_type'] ?? '')) {
                return self::error_response($result['code'] ?? 'error', $result['message'] ?? 'Error.', $result['status'] ?? 400);
            }

            return Lexi_Security::success(array(
                'offer' => $result['data'] ?? array(),
                'message' => 'Quick offer updated successfully.',
            ));
        } catch (Throwable $e) {
            error_log('[Lexi QuickOffers] update error: ' . $e->getMessage());
            return self::error_response('server_error', 'تعذر تحديث العرض السريع. يرجى مراجعة سجلات الخادم.', 500);
        }
    }

    /**
     * DELETE /quick-offers/{id}
     * Admin: delete a quick offer.
     */
    public static function delete(WP_REST_Request $request): WP_REST_Response
    {
        try {
            $id = absint((int) $request->get_param('id'));

            $result = Lexi_Quick_Offers::delete($id);

            if ('error' === ($result['_type'] ?? '')) {
                return self::error_response($result['code'] ?? 'error', $result['message'] ?? 'Error.', $result['status'] ?? 400);
            }

            return Lexi_Security::success(array('message' => 'Quick offer deleted.'));
        } catch (Throwable $e) {
            error_log('[Lexi QuickOffers] delete error: ' . $e->getMessage());
            return self::error_response('server_error', 'تعذر حذف العرض السريع. يرجى مراجعة سجلات الخادم.', 500);
        }
    }

    /**
     * POST /quick-offers/{id}/activate
     * Admin: activate a quick offer.
     */
    public static function activate(WP_REST_Request $request): WP_REST_Response
    {
        try {
            $id = absint((int) $request->get_param('id'));

            $result = Lexi_Quick_Offers::activate($id);

            if ('error' === ($result['_type'] ?? '')) {
                return self::error_response($result['code'] ?? 'error', $result['message'] ?? 'Error.', $result['status'] ?? 400);
            }

            return Lexi_Security::success(array(
                'message' => 'Quick offer activated.',
                'status' => $result['data']['status'] ?? 'active',
            ));
        } catch (Throwable $e) {
            error_log('[Lexi QuickOffers] activate error: ' . $e->getMessage());
            return self::error_response('server_error', 'تعذر تفعيل العرض السريع. يرجى مراجعة سجلات الخادم.', 500);
        }
    }

    /**
     * POST /quick-offers/{id}/cancel
     * Admin: cancel a quick offer.
     */
    public static function cancel(WP_REST_Request $request): WP_REST_Response
    {
        try {
            $id = absint((int) $request->get_param('id'));

            $result = Lexi_Quick_Offers::cancel($id);

            if ('error' === ($result['_type'] ?? '')) {
                return self::error_response($result['code'] ?? 'error', $result['message'] ?? 'Error.', $result['status'] ?? 400);
            }

            return Lexi_Security::success(array('message' => 'Quick offer cancelled.'));
        } catch (Throwable $e) {
            error_log('[Lexi QuickOffers] cancel error: ' . $e->getMessage());
            return self::error_response('server_error', 'تعذر إلغاء العرض السريع. يرجى مراجعة سجلات الخادم.', 500);
        }
    }

    /**
     * GET /quick-offers/version
     * Public: returns current version + server time + count for cache invalidation.
     * This is lightweight — does NOT load all offers.
     *
     * Response:
     * {
     *   "success": true,
     *   "data": {
     *     "version": "md5hash",
     *     "server_time": "2026-05-22T12:00:00+00:00",
     *     "count": 5
     *   }
     * }
     */
    public static function version(WP_REST_Request $request): WP_REST_Response
    {
        try {
            $version = Lexi_Quick_Offers::get_version();
            $count = Lexi_Quick_Offers::active_count();

            return Lexi_Security::success(array(
                'version' => $version,
                'server_time' => gmdate('c'),
                'count' => $count,
            ));
        } catch (Throwable $e) {
            error_log('[Lexi QuickOffers] version error: ' . $e->getMessage());
            return self::error_response('server_error', 'Unable to fetch version.', 500);
        }
    }

    private static function error_response(string $code, string $message, int $status = 400): WP_REST_Response
    {
        return Lexi_Security::error($code, $message, $status);
    }
}
