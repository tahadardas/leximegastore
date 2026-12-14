<?php
/**
 * REST routes for electronic ShamCash payments.
 *
 * Customers reach a payment with their account or the order's payment token.
 * Status is read from this site only; the app never polls the provider.
 *
 * @package Lexi_API
 */

defined('ABSPATH') || exit;

class Lexi_Routes_ShamCash
{
    private const BASE = '/payments/shamcash/electronic';
    private const MAX_WEBHOOK_BYTES = 65536;

    public static function register(): void
    {
        $public = array('Lexi_Security', 'public_access');
        $routes = array(
            array(self::BASE . '/create', 'POST', 'create', $public),
            array(self::BASE . '/retry', 'POST', 'create', $public),
            array(self::BASE . '/status/(?P<payment_id>\d+)', 'GET', 'status', $public),
            array(self::BASE . '/webhook', 'POST', 'webhook', $public),
            array(self::BASE . '/return', 'GET', 'handle_return', $public),
            array('/admin' . self::BASE . '/refund', 'POST', 'refund', array('Lexi_Security', 'admin_access')),
            array('/admin' . self::BASE . '/(?P<order_id>\d+)', 'GET', 'history', array('Lexi_Security', 'admin_access')),
        );
        foreach ($routes as [$path, $method, $callback, $permission]) {
            register_rest_route(LEXI_API_NAMESPACE, $path, array(
                'methods' => $method,
                'callback' => array(__CLASS__, $callback),
                'permission_callback' => $permission,
            ));
        }
    }

    /** Start a payment for an unpaid electronic order, or retry a resolved one. */
    public static function create(WP_REST_Request $request): WP_REST_Response
    {
        $body = (array) $request->get_json_params();
        $order = wc_get_order(absint($body['order_id'] ?? 0));
        if (!$order instanceof WC_Order || !Lexi_Order_Flow::is_electronic_order($order)) {
            return self::not_found();
        }
        if (!self::owns($order, (string) ($body['payment_token'] ?? ''))) {
            return self::not_found();
        }
        if (!self::rate_limit('pay_' . (int) $order->get_id(), 10)) {
            return Lexi_Security::error('rate_limited', 'تم تجاوز عدد المحاولات. حاول لاحقاً.', 429);
        }

        $attempt = Lexi_ShamCash_Payments::start_attempt($order);
        if (is_wp_error($attempt)) {
            return self::failure($attempt);
        }

        return self::no_cache(Lexi_Security::success(self::payload($attempt)));
    }

    public static function status(WP_REST_Request $request): WP_REST_Response
    {
        $attempt = Lexi_Payment_Repository::find('attempts', 'id', absint($request->get_param('payment_id')));
        $order = $attempt ? wc_get_order((int) $attempt['order_id']) : false;
        $token = (string) ($request->get_header('x_lexi_payment_token') ?: $request->get_param('payment_token'));
        if (!$order instanceof WC_Order || !self::owns($order, $token)) {
            return self::not_found();
        }

        return self::no_cache(Lexi_Security::success(self::payload($attempt)));
    }

    public static function webhook(WP_REST_Request $request): WP_REST_Response
    {
        $raw = (string) $request->get_body();
        if ('' === $raw || strlen($raw) > self::MAX_WEBHOOK_BYTES) {
            return Lexi_Security::error('invalid_webhook', 'Invalid request.', 400);
        }
        $event = Lexi_ShamCash_Payments::provider()->parse_webhook($raw, (array) $request->get_headers());
        if (is_wp_error($event)) {
            // 503 while unimplemented, so a real provider would retry later.
            $status = 'shamcash_not_configured' === $event->get_error_code() ? 503 : 401;
            return Lexi_Security::error('webhook_rejected', 'Webhook rejected.', $status);
        }
        if (!Lexi_Payment_Reconciliation::record($event)) {
            return Lexi_Security::error('webhook_not_stored', 'Try again.', 503);
        }

        return self::no_cache(Lexi_Security::success(array('received' => true)));
    }

    /** Where the hosted page sends the customer back. It proves nothing. */
    public static function handle_return(WP_REST_Request $request): WP_REST_Response
    {
        // A person reads this in a browser, so it is a page rather than JSON.
        header('Content-Type: text/html; charset=utf-8');
        header('Cache-Control: no-store');
        echo '<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">'
            . '<body style="font-family:sans-serif;text-align:center;padding:48px 24px">'
            . '<h2 dir="rtl">عد إلى تطبيق ليكسي للاطلاع على حالة الدفع.</h2>'
            . '<p>Return to the Lexi app to see the payment status.</p></body>';
        exit;
    }

    public static function refund(WP_REST_Request $request): WP_REST_Response
    {
        $body = (array) $request->get_json_params();
        $attempt = Lexi_Payment_Repository::find('attempts', 'id', absint($body['payment_id'] ?? 0));
        if (null === $attempt) {
            return self::not_found();
        }
        $result = Lexi_ShamCash_Payments::refund(
            $attempt,
            (string) ($body['amount'] ?? ''),
            sanitize_textarea_field((string) ($body['reason'] ?? '')),
            sanitize_text_field((string) ($body['idempotency_key'] ?? '')),
            (int) get_current_user_id()
        );
        if (is_wp_error($result)) {
            return self::failure($result);
        }

        return self::no_cache(Lexi_Security::success($result));
    }

    public static function history(WP_REST_Request $request): WP_REST_Response
    {
        $order_id = absint($request->get_param('order_id'));
        $attempts = Lexi_Payment_Repository::all('attempts', 'order_id', $order_id);
        foreach ($attempts as &$attempt) {
            unset($attempt['payment_url'], $attempt['idempotency_key']);
            $attempt['refunds'] = Lexi_Payment_Repository::all('refunds', 'attempt_id', (int) $attempt['id']);
        }
        unset($attempt);

        return self::no_cache(Lexi_Security::success(array(
            'payments' => $attempts,
            'ledger' => Lexi_Payment_Repository::all('ledger', 'order_id', $order_id),
            'configuration_problems' => Lexi_ShamCash_Payments::problems(),
        )));
    }

    /** @return array<string,mixed> */
    public static function payload(array $attempt): array
    {
        $open = 'pending' === $attempt['state'] && '' !== (string) $attempt['payment_url'];

        return array(
            'payment_id' => (int) $attempt['id'],
            'order_id' => (int) $attempt['order_id'],
            'state' => (string) $attempt['state'],
            'amount' => (float) $attempt['amount'],
            'currency' => (string) $attempt['currency'],
            'payment_url' => $open ? (string) $attempt['payment_url'] : '',
            'expires_at' => (int) $attempt['expires_at'],
            'can_retry' => in_array($attempt['state'], array('failed', 'expired', 'cancelled'), true),
        );
    }

    private static function owns(WC_Order $order, string $token): bool
    {
        $user_id = is_user_logged_in() ? (int) get_current_user_id() : 0;
        if ($user_id > 0 && (int) $order->get_customer_id() === $user_id) {
            return true;
        }
        return '' !== $token && hash_equals(Lexi_Proof_Access::order_token($order), $token);
    }

    private static function rate_limit(string $key, int $max): bool
    {
        $count = (int) get_transient('lexi_rl_' . $key);
        if ($count >= $max) {
            return false;
        }
        set_transient('lexi_rl_' . $key, $count + 1, 10 * MINUTE_IN_SECONDS);
        return true;
    }

    /** One answer for missing and foreign orders, so ids cannot be probed. */
    private static function not_found(): WP_REST_Response
    {
        return Lexi_Security::error('payment_not_found', 'تعذر العثور على عملية الدفع.', 404);
    }

    private static function failure(WP_Error $error): WP_REST_Response
    {
        $status = 'payment_not_available' === $error->get_error_code() ? 503 : 409;
        if ('invalid_refund' === $error->get_error_code()) {
            $status = 422;
        }
        return Lexi_Security::error($error->get_error_code(), $error->get_error_message(), $status);
    }

    private static function no_cache(WP_REST_Response $response): WP_REST_Response
    {
        $response->header('Cache-Control', 'no-store, private');
        return $response;
    }
}
