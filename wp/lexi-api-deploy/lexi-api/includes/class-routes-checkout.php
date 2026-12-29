<?php
/**
 * Checkout REST routes: create Woo orders from Flutter checkout wizard.
 *
 * @package Lexi_API
 */

defined('ABSPATH') || exit;

class Lexi_Routes_Checkout
{
    private const LOG_SOURCE = 'lexi-api';
    private const ATTACH_TOKEN_TTL_SECONDS = 15 * MINUTE_IN_SECONDS;
    private const STOCK_HOLD_MINUTES = 10;
    private const MAX_ORDERS_PER_WINDOW = 10;

    /**
     * Register checkout routes.
     */
    public static function register(): void
    {
        register_rest_route(LEXI_API_NAMESPACE, '/checkout/create-order', array(
            'methods' => WP_REST_Server::CREATABLE,
            'callback' => array(__CLASS__, 'create_order'),
            'permission_callback' => array('Lexi_Security', 'public_access'),
        ));

        // Backward-compatible route used by older app builds.
        register_rest_route(LEXI_API_NAMESPACE, '/checkout/guest', array(
            'methods' => WP_REST_Server::CREATABLE,
            'callback' => array(__CLASS__, 'guest_checkout'),
            'permission_callback' => array('Lexi_Security', 'public_access'),
        ));
    }

    /**
     * POST /checkout/create-order
     */
    public static function create_order(WP_REST_Request $request): WP_REST_Response
    {
        $body = (array) $request->get_json_params();
        return self::create_order_from_payload($body);
    }

    /**
     * POST /checkout/guest (legacy input adapter)
     */
    public static function guest_checkout(WP_REST_Request $request): WP_REST_Response
    {
        $legacy = (array) $request->get_json_params();
        $payload = self::map_legacy_payload($legacy);
        return self::create_order_from_payload($payload);
    }

    /**
     * Idempotent entry point shared by both checkout routes.
     */
    private static function create_order_from_payload(array $body): WP_REST_Response
    {
        $key = trim((string) ($body['idempotency_key'] ?? ''));
        if ('' !== $key && !Lexi_Checkout_Idempotency::is_valid_key($key)) {
            return Lexi_Security::error('invalid_idempotency_key', 'معرف محاولة الطلب غير صالح.', 422);
        }

        $phone = Lexi_Security::sanitize_phone((string) ($body['customer']['phone'] ?? ''));
        $scope = Lexi_Checkout_Idempotency::scope(
            trim((string) ($body['checkout_session'] ?? '')),
            is_user_logged_in() ? (int) get_current_user_id() : 0,
            $phone
        );
        $attempt = Lexi_Checkout_Idempotency::begin($scope, $key, Lexi_Checkout_Idempotency::payload_hash($body));

        if ('error' === $attempt['status']) {
            self::log_error('[CHECKOUT] idempotency registry unavailable');
            return Lexi_Security::error('checkout_unavailable', 'تعذر إنشاء الطلب حالياً. حاول مرة أخرى.', 503);
        }
        if ('conflict' === $attempt['status']) {
            return Lexi_Security::error(
                'idempotency_conflict',
                'تغيرت بيانات الطلب بعد إرساله. راجع طلباتي قبل المتابعة.',
                409,
                array('order_id' => (int) $attempt['order_id'])
            );
        }
        if ('in_progress' === $attempt['status']) {
            $response = Lexi_Security::error(
                'checkout_in_progress',
                'طلبك قيد المعالجة. انتظر لحظات ثم حاول مرة أخرى.',
                409
            );
            $response->header('Retry-After', '5');
            return $response;
        }
        if ('replay' === $attempt['status']) {
            return self::replay_response($attempt);
        }

        if ('resume' === $attempt['status'] && $attempt['order_id'] > 0) {
            $previous = wc_get_order($attempt['order_id']);
            if ($previous instanceof WC_Order) {
                if (self::is_committed_order($previous)) {
                    return self::finish_resumed_order($attempt, $previous, $body);
                }
                // Half-built order that was never acknowledged to the customer.
                wc_maybe_increase_stock_levels((int) $previous->get_id());
                $previous->delete(false);
            }
        }

        $rate_key = 'lexi_checkout_rl_' . substr(hash('sha256', $phone), 0, 32);
        $recent_orders = (int) get_transient($rate_key);
        if ($recent_orders >= self::MAX_ORDERS_PER_WINDOW) {
            Lexi_Checkout_Idempotency::release($attempt);
            $response = Lexi_Security::error('rate_limited', 'تم تجاوز عدد المحاولات. حاول لاحقاً.', 429);
            $response->header('Retry-After', (string) (10 * MINUTE_IN_SECONDS));
            return $response;
        }

        $response = self::execute_checkout($body, $attempt);
        if (201 !== (int) $response->get_status()) {
            Lexi_Checkout_Idempotency::release($attempt);
            return $response;
        }

        set_transient($rate_key, $recent_orders + 1, 10 * MINUTE_IN_SECONDS);
        self::record_completed_attempt($attempt, $response);

        return $response;
    }

    /** Anything past "pending" was accepted and may already have moved stock. */
    private static function is_committed_order(WC_Order $order): bool
    {
        // Electronic orders stay "pending" until paid; a bill makes them real.
        if ((int) $order->get_meta(Lexi_ShamCash_Payments::META_ATTEMPT) > 0) {
            return true;
        }
        return !in_array((string) $order->get_status(), array('pending', 'auto-draft', 'checkout-draft', 'trash'), true);
    }

    private static function record_completed_attempt(array $attempt, WP_REST_Response $response): void
    {
        $envelope = (array) $response->get_data();
        $data = isset($envelope['data']) && is_array($envelope['data']) ? $envelope['data'] : array();
        // The attach token is a one-time secret and is re-issued on replay.
        unset($data['attach_device'], $data['next_action']['attach_device']);

        Lexi_Checkout_Idempotency::complete($attempt, (int) ($data['order_id'] ?? 0), $data);
    }

    private static function replay_response(array $attempt): WP_REST_Response
    {
        $data = is_array($attempt['response']) ? $attempt['response'] : array();
        if (empty($data)) {
            return Lexi_Security::error('checkout_failed', 'تعذر استرجاع الطلب السابق. راجع طلباتي.', 409);
        }

        $order = wc_get_order((int) $attempt['order_id']);
        if ($order instanceof WC_Order) {
            $data = self::with_attach_payload($order, $data);
        }

        return Lexi_Security::success($data, 201);
    }

    private static function finish_resumed_order(array $attempt, WC_Order $order, array $body): WP_REST_Response
    {
        $delivery_location = self::prepare_delivery_location(
            isset($body['delivery_location']) && is_array($body['delivery_location']) ? $body['delivery_location'] : array(),
            (string) $order->get_billing_address_1(),
            (string) $order->get_customer_note(),
            (string) $order->get_billing_city()
        );
        if ($delivery_location instanceof WP_REST_Response) {
            Lexi_Checkout_Idempotency::release($attempt);
            return $delivery_location;
        }

        $data = self::build_success_data($order, self::order_method($order), $delivery_location);
        Lexi_Checkout_Idempotency::complete($attempt, (int) $order->get_id(), $data);

        return Lexi_Security::success(self::with_attach_payload($order, $data), 201);
    }

    private static function order_method(WC_Order $order): string
    {
        if (Lexi_Order_Flow::is_electronic_order($order)) {
            return Lexi_Order_Flow::PAYMENT_METHOD_SHAMCASH_ELECTRONIC;
        }
        return Lexi_Order_Flow::is_shamcash_order($order) ? Lexi_Order_Flow::PAYMENT_METHOD_SHAMCASH : 'cod';
    }

    private static function with_attach_payload(WC_Order $order, array $data): array
    {
        $token_data = self::issue_attach_token($order);
        $order->save();
        $attach_payload = self::build_attach_payload($order, $token_data);
        if ('upload_proof' === ($data['next_action']['type'] ?? '')) {
            $data['next_action']['proof_token'] = Lexi_Proof_Access::order_token($order);
        }
        $data['next_action']['attach_device'] = $attach_payload;
        $data['attach_device'] = $attach_payload;

        return $data;
    }

    /**
     * Response body for an accepted order, without the one-time attach token.
     */
    private static function build_success_data(WC_Order $order, string $method, array $delivery_location): array
    {
        $next_action = array('type' => 'done');
        $public_status = (string) $order->get_status();

        if (Lexi_Order_Flow::PAYMENT_METHOD_SHAMCASH_ELECTRONIC === $method) {
            $next_action = self::electronic_next_action($order);
        } elseif ('cod' !== $method) {
            $public_status = 'pending-verification';
            $next_action = array(
                'type' => 'upload_proof',
                'upload_url' => '/wp-json/' . LEXI_API_NAMESPACE . '/payments/shamcash/proof',
                'upload_endpoint' => '/wp-json/' . LEXI_API_NAMESPACE . '/payments/shamcash/proof',
                'account_name' => get_option('lexi_shamcash_account_name', ''),
                'qr_value' => get_option('lexi_shamcash_qr_value', ''),
                'barcode_value' => get_option('lexi_shamcash_barcode_value', ''),
                'instructions_ar' => get_option(
                    'lexi_shamcash_instructions_ar',
                    'يرجى كتابة رقم الطلب في ملاحظات التحويل ثم رفع صورة الإيصال.'
                ),
            );
        }

        return array(
            'order_id' => (int) $order->get_id(),
            'order_number' => (string) $order->get_order_number(),
            'status' => $public_status,
            'total' => (float) $order->get_total(),
            'currency' => (string) $order->get_currency(),
            'next_action' => $next_action,
            'delivery_location' => self::delivery_location_response_payload($delivery_location),
        );
    }

    /**
     * Open (or find) the bill for an electronic order. The order stays valid if
     * the provider cannot be reached: the app can resume from its status.
     *
     * @return array<string,mixed>
     */
    private static function electronic_next_action(WC_Order $order): array
    {
        $attempt = Lexi_ShamCash_Payments::start_attempt($order);
        $action = array(
            'type' => 'payment_pending',
            'payment_id' => 0,
            'payment_url' => '',
            'expires_at' => 0,
            'payment_token' => Lexi_Proof_Access::order_token($order),
        );
        if (is_wp_error($attempt)) {
            self::log_error('[CHECKOUT] Electronic payment not started: ' . $attempt->get_error_code());
            return $action;
        }

        $payload = Lexi_Routes_ShamCash::payload($attempt);
        $action['payment_id'] = $payload['payment_id'];
        $action['payment_url'] = $payload['payment_url'];
        $action['expires_at'] = $payload['expires_at'];
        if ('' !== $payload['payment_url']) {
            $action['type'] = 'open_payment_url';
        }

        return $action;
    }

    /**
     * Atomic hold on the ordered quantities while the order is still pending.
     */
    private static function reserve_stock(WC_Order $order): ?WP_REST_Response
    {
        $class = '\Automattic\WooCommerce\Checkout\Helpers\ReserveStock';
        if (!class_exists($class)) {
            return null;
        }

        try {
            (new $class())->reserve_stock_for_order($order, self::STOCK_HOLD_MINUTES);
        } catch (\Exception $e) {
            self::log_error('[CHECKOUT] stock reservation refused: ' . $e->getMessage());
            return Lexi_Security::error('out_of_stock', 'الكمية المطلوبة لم تعد متوفرة بالمخزون.', 422);
        }

        return null;
    }

    private static function execute_checkout(array $body, array $attempt): WP_REST_Response
    {
        $customer = isset($body['customer']) && is_array($body['customer']) ? $body['customer'] : array();
        $address = isset($body['address']) && is_array($body['address']) ? $body['address'] : array();
        $delivery_location_input = isset($body['delivery_location']) && is_array($body['delivery_location'])
            ? $body['delivery_location']
            : array();
        $items = isset($body['items']) && is_array($body['items']) ? $body['items'] : array();

        $name = sanitize_text_field((string) ($customer['name'] ?? ''));
        $phone = Lexi_Security::sanitize_phone((string) ($customer['phone'] ?? ''));
        $email = sanitize_email((string) ($customer['email'] ?? ''));
        $city_id = absint($address['city_id'] ?? 0);
        $street = sanitize_text_field((string) ($address['street'] ?? ''));
        $notes = sanitize_textarea_field((string) ($address['notes'] ?? ''));
        $device_token = sanitize_text_field((string) ($body['device_token'] ?? ''));
        $method = self::normalize_payment_method((string) ($body['payment_method'] ?? ''));

        if ('' === $name || '' === $phone || $city_id <= 0 || empty($items) || '' === $method) {
            return Lexi_Security::error('missing_fields', 'يرجى إكمال بيانات الطلب قبل المتابعة.', 422);
        }

        if (Lexi_Order_Flow::PAYMENT_METHOD_SHAMCASH === $method) {
            $shamcash_enabled = 'yes' === (string) get_option('lexi_shamcash_enabled', 'yes');
            $shamcash_qr = trim((string) get_option('lexi_shamcash_qr_value', ''));
            $shamcash_barcode = trim((string) get_option('lexi_shamcash_barcode_value', ''));

            if (!$shamcash_enabled || '' === $shamcash_qr || '' === $shamcash_barcode) {
                return Lexi_Security::error(
                    'payment_not_configured',
                    'طريقة الدفع شام كاش غير متاحة حالياً لأن إعداداتها غير مكتملة.',
                    503
                );
            }
        }

        $electronic = Lexi_Order_Flow::PAYMENT_METHOD_SHAMCASH_ELECTRONIC === $method;
        if ($electronic) {
            // Old app builds cannot open a hosted payment page.
            $capabilities = (array) ($body['client_capabilities'] ?? array());
            $currency = function_exists('get_woocommerce_currency') ? (string) get_woocommerce_currency() : '';
            if (
                !in_array('open_payment_url', $capabilities, true)
                || !Lexi_ShamCash_Payments::is_available($currency)
            ) {
                return Lexi_Security::error('payment_not_available', 'الدفع الإلكتروني غير متاح حالياً.', 503);
            }
        }

        $city = Lexi_Shipping_Cities::get_by_id($city_id);
        if (!$city || !(bool) ($city['is_active'] ?? false)) {
            return Lexi_Security::error('invalid_city', 'مدينة الشحن غير متاحة حالياً.', 422);
        }

        $prepared_items = self::prepare_items($items);
        if ($prepared_items instanceof WP_REST_Response) {
            return $prepared_items;
        }

        $delivery_location = self::prepare_delivery_location(
            $delivery_location_input,
            $street,
            $notes,
            (string) $city['name']
        );
        if ($delivery_location instanceof WP_REST_Response) {
            return $delivery_location;
        }

        self::logger()->info(
            sprintf(
                '[CHECKOUT] create-order request method=%s user_id=%d city_id=%d items=%d',
                $method,
                (int) get_current_user_id(),
                $city_id,
                count($prepared_items)
            ),
            array('source' => self::LOG_SOURCE)
        );

        $order = null;
        try {
            $order = wc_create_order();
            if (is_wp_error($order)) {
                self::log_error('[CHECKOUT] wc_create_order failed: ' . $order->get_error_message());
                return Lexi_Security::error('checkout_failed', 'تعذر إنشاء الطلب حالياً. حاول مرة أخرى.', 500);
            }

            Lexi_Checkout_Idempotency::bind_order($attempt, (int) $order->get_id());

            foreach ($prepared_items as $line) {
                $order->add_product($line['product'], (int) $line['qty']);
            }
            $subtotal_before_discount = self::prepared_items_subtotal($prepared_items);

            $customer_id = is_user_logged_in() ? get_current_user_id() : 0;
            if ($customer_id > 0) {
                $order->set_customer_id((int) $customer_id);
            }

            list($first_name, $last_name) = self::split_name($name);
            $order->set_billing_first_name($first_name);
            $order->set_billing_last_name($last_name);
            $order->set_billing_phone($phone);
            if ('' !== $email) {
                $order->set_billing_email($email);
            }
            $order->set_billing_address_1($street);
            $order->set_billing_city((string) $city['name']);
            $order->set_billing_country('SY');

            $order->set_shipping_first_name($first_name);
            $order->set_shipping_last_name($last_name);
            $order->set_shipping_address_1($street);
            $order->set_shipping_city((string) $city['name']);
            $order->set_shipping_country('SY');

            if ('' !== $notes) {
                $order->set_customer_note($notes);
            }

            $shipping_item = new WC_Order_Item_Shipping();
            $shipping_item->set_method_title('شحن إلى ' . (string) $city['name']);
            $shipping_item->set_method_id('lexi_city_shipping_removed_before_coupon');

            // Apply Coupon
            $coupon_code = sanitize_text_field((string) ($body['coupon'] ?? ''));
            if ('' !== $coupon_code) {
                $apply_result = $order->apply_coupon($coupon_code);
                if (is_wp_error($apply_result)) {
                    $coupon_message = trim((string) $apply_result->get_error_message());
                    if ('' === $coupon_message) {
                        $coupon_message = 'الكوبون غير صالح أو لا ينطبق على السلة الحالية.';
                    }
                    $order->delete(true);
                    return Lexi_Security::error(
                        'invalid_coupon',
                        $coupon_message,
                        422,
                        array(
                            'coupon_code' => $coupon_code,
                        )
                    );
                }

                if (false === $apply_result) {
                    $order->delete(true);
                    return Lexi_Security::error(
                        'invalid_coupon',
                        'الكوبون غير صالح أو لا ينطبق على السلة الحالية.',
                        422,
                        array(
                            'coupon_code' => $coupon_code,
                        )
                    );
                }
            }

            if ('cod' === $method) {
                $order->set_payment_method('cod');
                $order->set_payment_method_title('الدفع عند الاستلام');
            } elseif ($electronic) {
                $order->set_payment_method(Lexi_Order_Flow::PAYMENT_METHOD_SHAMCASH_ELECTRONIC);
                $order->set_payment_method_title('شام كاش (دفع إلكتروني)');
            } else {
                $order->set_payment_method(Lexi_Order_Flow::canonical_shamcash_payment_id());
                $order->set_payment_method_title('شام كاش');
            }

            $order->calculate_totals(false);
            $subtotal_after_discount = max(0.0, $subtotal_before_discount - (float) $order->get_discount_total());
            $shipping_rule = Lexi_Shipping_Settings::evaluate(
                (float) $city['price'],
                $subtotal_before_discount,
                $subtotal_after_discount
            );
            $shipping_item = new WC_Order_Item_Shipping();
            $shipping_item->set_method_title('Shipping to ' . (string) $city['name']);
            $shipping_item->set_method_id('lexi_city_shipping');
            $shipping_item->set_total((float) $shipping_rule['rate']);
            $order->add_item($shipping_item);

            $order->update_meta_data('_lexi_phone', $phone);
            if ('' !== $device_token) {
                $order->update_meta_data('_lexi_device_token', $device_token);
            }
            $order->update_meta_data('_lexi_payment_method', $method);
            $order->update_meta_data('_lexi_city_id', (int) $city_id);
            $order->update_meta_data('_lexi_city_name', (string) $city['name']);
            $order->update_meta_data('_lexi_shipping_price', (float) $shipping_rule['rate']);
            $order->update_meta_data('_lexi_free_shipping_applied', (bool) $shipping_rule['free_shipping_applied'] ? 'yes' : 'no');
            $order->update_meta_data('_lexi_free_shipping_threshold', (float) $shipping_rule['free_shipping_threshold']);
            $order->update_meta_data('_lexi_shipping_price_original', (float) $shipping_rule['original_rate']);
            $order->update_meta_data('_lexi_shipping_price_final', (float) $shipping_rule['rate']);

            // Backward compatibility for previous app/admin screens.
            $order->update_meta_data('_lexi_shipping_city_id', (int) $city_id);
            $order->update_meta_data('_lexi_shipping_city_name', (string) $city['name']);
            self::save_delivery_location_meta($order, $delivery_location);

            $order->update_meta_data('_lexi_source', 'flutter_app');
            // Only clients that send an idempotency key know about the token.
            if ('' !== trim((string) ($body['idempotency_key'] ?? ''))) {
                $order->update_meta_data(Lexi_Proof_Access::META_TOKEN_REQUIRED, 'yes');
            }
            $order->update_meta_data('_lexi_created_at', current_time('mysql'));
            if (Lexi_Order_Flow::PAYMENT_METHOD_SHAMCASH === $method) {
                $order->update_meta_data('_lexi_decision', 'pending');
            }

            $order->calculate_totals();
            $order->save();
            self::log_order_state($order, 'after_initial_save');

            $reservation_error = self::reserve_stock($order);
            if (null !== $reservation_error) {
                $order->delete(true);
                return $reservation_error;
            }

            if (class_exists('Lexi_Order_Events')) {
                Lexi_Order_Events::log(
                    (int) $order->get_id(),
                    'order_created',
                    $customer_id > 0 ? 'customer' : 'system',
                    $customer_id > 0 ? $customer_id : null,
                    array(
                        'payment_method' => $method,
                        'total' => (float) $order->get_total(),
                        'currency' => (string) $order->get_currency(),
                    )
                );
            }

            Lexi_Notifications::append_timeline(
                $order,
                'created',
                sprintf('تم إنشاء الطلب رقم #%s.', $order->get_order_number())
            );

            if ('cod' === $method) {
                $order->update_status('processing', 'طلب جديد - الدفع عند الاستلام.');
                Lexi_Notifications::notify_admin_new_cod_order($order);
            } elseif ($electronic) {
                // Unpaid: hold the stock, announce nothing until money arrives.
                $order->update_status('pending', 'بانتظار الدفع الإلكتروني.');
                wc_maybe_reduce_stock_levels((int) $order->get_id());
                wc_release_stock_for_order($order);
            } else {
                $order->update_status(
                    Lexi_Order_Flow::pending_verification_storage_status(),
                    'طلب شام كاش بانتظار رفع إيصال الدفع.'
                );
                // WooCommerce does not know the custom status, so hold the
                // stock explicitly (once: it flags _order_stock_reduced).
                wc_maybe_reduce_stock_levels((int) $order->get_id());
                wc_release_stock_for_order($order);
                if (class_exists('Lexi_Emails')) {
                    Lexi_Emails::send_internal_order_email_once($order, 'checkout_shamcash_created');
                    Lexi_Emails::trigger_new_order_email((int) $order->get_id());
                }
            }

            $data = self::build_success_data($order, $method, $delivery_location);
            self::log_order_state($order, 'before_response');

            return Lexi_Security::success(self::with_attach_payload($order, $data), 201);
        } catch (\Throwable $e) {
            self::log_error('[CHECKOUT] Exception: ' . $e->getMessage());
            if ($order instanceof WC_Order) {
                if (self::is_committed_order($order)) {
                    // The order exists and was accepted: a retry must not create another.
                    $data = self::build_success_data($order, $method, $delivery_location);
                    return Lexi_Security::success(self::with_attach_payload($order, $data), 201);
                }
                $order->delete(true);
            }
            return Lexi_Security::error('checkout_failed', 'تعذر إنشاء الطلب حالياً. حاول مرة أخرى.', 500);
        }
    }

    private static function map_legacy_payload(array $legacy): array
    {
        $billing = isset($legacy['billing']) && is_array($legacy['billing']) ? $legacy['billing'] : array();
        $items = isset($legacy['items']) && is_array($legacy['items']) ? $legacy['items'] : array();
        $customer_name = trim(
            sanitize_text_field((string) ($billing['first_name'] ?? '')) . ' ' .
            sanitize_text_field((string) ($billing['last_name'] ?? ''))
        );

        $normalized_items = array();
        foreach ($items as $item) {
            if (!is_array($item)) {
                continue;
            }
            $normalized_items[] = array(
                'product_id' => absint($item['product_id'] ?? 0),
                'variation_id' => absint($item['variation_id'] ?? 0) ?: null,
                'qty' => max(1, absint($item['qty'] ?? $item['quantity'] ?? 1)),
            );
        }

        $method = self::normalize_payment_method((string) ($legacy['payment_method'] ?? ''));
        if ('' === $method && 'shamcash' === strtolower((string) ($legacy['payment_method'] ?? ''))) {
            $method = 'sham_cash';
        }

        return array(
            'customer' => array(
                'name' => $customer_name,
                'phone' => (string) ($billing['phone'] ?? ''),
                'email' => (string) ($billing['email'] ?? ''),
            ),
            'address' => array(
                'city_id' => absint($legacy['shipping_city_id'] ?? 0),
                'street' => (string) ($billing['address_1'] ?? ''),
                'notes' => (string) ($legacy['customer_note'] ?? ''),
            ),
            'items' => $normalized_items,
            'payment_method' => $method,
            'coupon' => (string) ($legacy['coupon'] ?? ''),
            'idempotency_key' => (string) ($legacy['idempotency_key'] ?? ''),
            'checkout_session' => (string) ($legacy['checkout_session'] ?? ''),
            'device_token' => (string) ($legacy['device_token'] ?? ''),
            'delivery_location' => isset($legacy['delivery_location']) && is_array($legacy['delivery_location'])
                ? $legacy['delivery_location']
                : array(),
        );
    }

    /**
     * Validate cart lines and merge duplicates of the same product/variation.
     *
     * @param array<int, mixed> $items
     * @return array<int, array<string, mixed>>|WP_REST_Response
     */
    private static function prepare_items(array $items)
    {
        $lines = array();

        foreach ($items as $item) {
            if (!is_array($item)) {
                continue;
            }

            $product_id = absint($item['product_id'] ?? 0);
            $variation_id = absint($item['variation_id'] ?? 0);
            $raw_qty = $item['qty'] ?? 1;
            if (!is_numeric($raw_qty) || (float) $raw_qty < 1 || (float) $raw_qty !== floor((float) $raw_qty)) {
                return Lexi_Security::error('invalid_quantity', 'الكمية المطلوبة غير صالحة.', 422);
            }

            if ($product_id <= 0) {
                return Lexi_Security::error('invalid_items', 'أحد المنتجات غير صالح.', 422);
            }

            $key = $product_id . ':' . $variation_id;
            if (!isset($lines[$key])) {
                $lines[$key] = array('product_id' => $product_id, 'variation_id' => $variation_id, 'qty' => 0);
            }
            $lines[$key]['qty'] += (int) $raw_qty;
        }

        if (empty($lines)) {
            return Lexi_Security::error('empty_cart', 'السلة فارغة.', 422);
        }

        $unavailable = self::unavailable_lines_error($lines);
        if (null !== $unavailable) {
            return $unavailable;
        }

        $prepared = array();
        $stock_demand = array();

        foreach ($lines as $line) {
            $parent_product = wc_get_product($line['product_id']);

            if ($parent_product->is_type('variable') && $line['variation_id'] <= 0) {
                return Lexi_Security::error(
                    'variation_required',
                    'يرجى اختيار النوع قبل إضافة المنتج إلى السلة.',
                    422
                );
            }

            $product = $parent_product;
            if ($line['variation_id'] > 0) {
                $variation = wc_get_product($line['variation_id']);
                if ((int) $variation->get_parent_id() !== $line['product_id']) {
                    return Lexi_Security::error('invalid_variation', 'الخيار المحدد لا يتبع هذا المنتج.', 422);
                }

                $product = $variation;
            }

            if (!$product->is_in_stock()) {
                return Lexi_Security::error('out_of_stock', 'أحد المنتجات غير متوفر بالمخزون.', 422);
            }

            $prices = Lexi_Merch::resolve_product_prices($product);
            $price = (float) ($prices['price'] ?? 0.0);
            if ($price <= 0) {
                return Lexi_Security::error('invalid_price', 'سعر أحد المنتجات غير صالح.', 422);
            }

            // Keep checkout totals correct even when Woo _price is stale/zero.
            if ((float) $product->get_price() <= 0) {
                $product->set_price((string) $price);
            }

            if (!$product->is_purchasable()) {
                return Lexi_Security::error('invalid_items', 'أحد المنتجات غير متاح للشراء حالياً.', 422);
            }

            if ($product->is_sold_individually() && $line['qty'] > 1) {
                return Lexi_Security::error('sold_individually', 'هذا المنتج يباع بقطعة واحدة لكل طلب.', 422);
            }

            // Variations may share the parent's stock, so check the combined demand.
            $managed_id = (int) $product->get_stock_managed_by_id();
            $stock_demand[$managed_id] = ($stock_demand[$managed_id] ?? 0) + $line['qty'];
            if ($product->managing_stock() && !$product->has_enough_stock($stock_demand[$managed_id])) {
                return Lexi_Security::error(
                    'insufficient_stock',
                    'الكمية المطلوبة أكبر من المتوفر بالمخزون.',
                    422,
                    array('product_id' => $line['product_id'], 'variation_id' => $line['variation_id'])
                );
            }

            $prepared[] = array(
                'product' => $product,
                'qty' => $line['qty'],
            );
        }

        return $prepared;
    }

    /**
     * Refuse removed products (deleted, trashed or unpublished) and name every
     * such line, so the app can offer to take exactly those out of the cart.
     *
     * @param array<string, array<string, int>> $lines
     */
    private static function unavailable_lines_error(array $lines): ?WP_REST_Response
    {
        $unavailable = array();
        $code = '';
        $message = '';

        foreach ($lines as $line) {
            $product = wc_get_product($line['product_id']);
            if (!$product instanceof WC_Product || 'publish' !== $product->get_status()) {
                $line_code = 'invalid_items';
                $line_message = 'أحد المنتجات غير متاح حالياً.';
            } else {
                if ($line['variation_id'] <= 0) {
                    continue;
                }
                $variation = wc_get_product($line['variation_id']);
                if ($variation instanceof WC_Product && $variation->is_type('variation') && 'publish' === $variation->get_status()) {
                    continue;
                }
                $line_code = 'invalid_variation';
                $line_message = 'الخيار المحدد غير صالح.';
            }

            if ('' === $code) {
                $code = $line_code;
                $message = $line_message;
            }
            $unavailable[] = array('product_id' => $line['product_id'], 'variation_id' => $line['variation_id']);
        }

        if (empty($unavailable)) {
            return null;
        }

        return Lexi_Security::error($code, $message, 422, array('unavailable_items' => $unavailable));
    }

    private static function prepared_items_subtotal(array $prepared_items): float
    {
        $subtotal = 0.0;
        foreach ($prepared_items as $line) {
            if (!is_array($line) || empty($line['product']) || !($line['product'] instanceof WC_Product)) {
                continue;
            }
            $subtotal += max(0.0, (float) $line['product']->get_price()) * max(1, (int) ($line['qty'] ?? 1));
        }

        return $subtotal;
    }

    /**
     * @return array<string,mixed>|WP_REST_Response
     */
    private static function prepare_delivery_location(
        array $raw,
        string $fallback_full_address,
        string $fallback_notes,
        string $fallback_city
    ) {
        $full_address = self::sanitize_limited_text(
            (string) ($raw['full_address'] ?? $fallback_full_address),
            500,
            true
        );
        if ('' === $full_address) {
            return Lexi_Security::error(
                'missing_delivery_address',
                'Delivery address is required.',
                422
            );
        }

        $lat = self::sanitize_optional_coordinate($raw['lat'] ?? null, -90.0, 90.0);
        if (false === $lat) {
            return Lexi_Security::error('invalid_delivery_lat', 'Invalid latitude value.', 422);
        }
        $lng = self::sanitize_optional_coordinate($raw['lng'] ?? null, -180.0, 180.0);
        if (false === $lng) {
            return Lexi_Security::error('invalid_delivery_lng', 'Invalid longitude value.', 422);
        }
        if ((null !== $lat && null === $lng) || (null === $lat && null !== $lng)) {
            return Lexi_Security::error(
                'invalid_delivery_coordinates',
                'Latitude and longitude must be provided together.',
                422
            );
        }

        $accuracy = self::sanitize_optional_float($raw['accuracy_meters'] ?? null);
        if (false === $accuracy) {
            return Lexi_Security::error('invalid_delivery_accuracy', 'Invalid location accuracy.', 422);
        }

        $city = self::sanitize_limited_text((string) ($raw['city'] ?? $fallback_city), 120);
        $area = self::sanitize_limited_text((string) ($raw['area'] ?? ''), 160);
        $street = self::sanitize_limited_text((string) ($raw['street'] ?? ''), 255);
        $building = self::sanitize_limited_text((string) ($raw['building'] ?? ''), 160);
        $notes = self::sanitize_limited_text((string) ($raw['notes'] ?? $fallback_notes), 1000, true);
        $captured_at = self::sanitize_limited_text((string) ($raw['captured_at'] ?? ''), 40);

        if ('' === $captured_at && null !== $lat && null !== $lng) {
            $captured_at = (string) current_time('mysql');
        } elseif ('' !== $captured_at) {
            $timestamp = strtotime($captured_at);
            $captured_at = $timestamp ? gmdate('Y-m-d H:i:s', (int) $timestamp) : '';
        }

        $maps = self::build_maps_urls($lat, $lng);

        return array(
            'lat' => $lat,
            'lng' => $lng,
            'accuracy_meters' => $accuracy,
            'full_address' => $full_address,
            'city' => $city,
            'area' => $area,
            'street' => $street,
            'building' => $building,
            'notes' => $notes,
            'captured_at' => $captured_at,
            'maps_open_url' => $maps['open'],
            'maps_navigate_url' => $maps['navigate'],
        );
    }

    /**
     * @param array<string,mixed> $location
     */
    private static function save_delivery_location_meta(WC_Order $order, array $location): void
    {
        $order->update_meta_data('_lexi_delivery_lat', null !== $location['lat'] ? (float) $location['lat'] : '');
        $order->update_meta_data('_lexi_delivery_lng', null !== $location['lng'] ? (float) $location['lng'] : '');
        $order->update_meta_data('_lexi_delivery_accuracy', null !== $location['accuracy_meters'] ? (float) $location['accuracy_meters'] : '');
        $order->update_meta_data('_lexi_delivery_full_address', (string) ($location['full_address'] ?? ''));
        $order->update_meta_data('_lexi_delivery_city', (string) ($location['city'] ?? ''));
        $order->update_meta_data('_lexi_delivery_area', (string) ($location['area'] ?? ''));
        $order->update_meta_data('_lexi_delivery_street', (string) ($location['street'] ?? ''));
        $order->update_meta_data('_lexi_delivery_building', (string) ($location['building'] ?? ''));
        $order->update_meta_data('_lexi_delivery_notes', (string) ($location['notes'] ?? ''));
        $order->update_meta_data('_lexi_delivery_captured_at', (string) ($location['captured_at'] ?? ''));
        $order->update_meta_data('_lexi_maps_open_url', (string) ($location['maps_open_url'] ?? ''));
        $order->update_meta_data('_lexi_maps_navigate_url', (string) ($location['maps_navigate_url'] ?? ''));
    }

    /**
     * @param array<string,mixed> $location
     * @return array<string,mixed>
     */
    private static function delivery_location_response_payload(array $location): array
    {
        return array(
            'lat' => $location['lat'] ?? null,
            'lng' => $location['lng'] ?? null,
            'accuracy_meters' => $location['accuracy_meters'] ?? null,
            'full_address' => (string) ($location['full_address'] ?? ''),
            'city' => (string) ($location['city'] ?? ''),
            'area' => (string) ($location['area'] ?? ''),
            'street' => (string) ($location['street'] ?? ''),
            'building' => (string) ($location['building'] ?? ''),
            'notes' => (string) ($location['notes'] ?? ''),
            'captured_at' => (string) ($location['captured_at'] ?? ''),
            'maps_open_url' => (string) ($location['maps_open_url'] ?? ''),
            'maps_navigate_url' => (string) ($location['maps_navigate_url'] ?? ''),
        );
    }

    private static function sanitize_limited_text(string $value, int $max_length = 255, bool $allow_new_lines = false): string
    {
        $sanitized = $allow_new_lines ? sanitize_textarea_field($value) : sanitize_text_field($value);
        $sanitized = trim((string) $sanitized);
        if (strlen($sanitized) > $max_length) {
            $sanitized = substr($sanitized, 0, $max_length);
        }

        return $sanitized;
    }

    /**
     * @return float|null|false
     */
    private static function sanitize_optional_coordinate($raw_value, float $min, float $max)
    {
        if (null === $raw_value) {
            return null;
        }

        $raw = trim((string) $raw_value);
        if ('' === $raw) {
            return null;
        }
        if (!is_numeric($raw)) {
            return false;
        }

        $value = (float) $raw;
        if ($value < $min || $value > $max) {
            return false;
        }

        return $value;
    }

    /**
     * @return float|null|false
     */
    private static function sanitize_optional_float($raw_value)
    {
        if (null === $raw_value) {
            return null;
        }

        $raw = trim((string) $raw_value);
        if ('' === $raw) {
            return null;
        }
        if (!is_numeric($raw)) {
            return false;
        }

        $value = (float) $raw;
        if ($value < 0) {
            return false;
        }

        return $value;
    }

    /**
     * @return array{open:string,navigate:string}
     */
    private static function build_maps_urls($lat, $lng): array
    {
        if (null === $lat || null === $lng) {
            return array('open' => '', 'navigate' => '');
        }

        $destination = self::format_coordinate((float) $lat) . ',' . self::format_coordinate((float) $lng);

        return array(
            'open' => 'https://www.google.com/maps/search/?api=1&query=' . $destination,
            'navigate' => 'https://www.google.com/maps/dir/?api=1&destination=' . $destination . '&travelmode=driving',
        );
    }

    private static function format_coordinate(float $value): string
    {
        return rtrim(rtrim(sprintf('%.6F', $value), '0'), '.');
    }

    private static function normalize_payment_method(string $raw): string
    {
        $value = Lexi_Order_Flow::normalize_payment_method($raw);
        $accepted = array(
            'cod',
            Lexi_Order_Flow::PAYMENT_METHOD_SHAMCASH,
            Lexi_Order_Flow::PAYMENT_METHOD_SHAMCASH_ELECTRONIC,
        );
        if (in_array($value, $accepted, true)) {
            return $value;
        }

        return '';
    }

    /**
     * @return array{0:string,1:string}
     */
    private static function split_name(string $name): array
    {
        $name = trim($name);
        if ('' === $name) {
            return array('عميل', '');
        }

        $parts = preg_split('/\s+/', $name, 2);
        $first = sanitize_text_field((string) ($parts[0] ?? 'عميل'));
        $last = sanitize_text_field((string) ($parts[1] ?? ''));

        return array($first, $last);
    }

    /**
     * @return array{token:string,expires_at:int,expires_at_iso:string}
     */
    private static function issue_attach_token(WC_Order $order): array
    {
        $token = wp_generate_password(40, false, false);
        $expires_at = time() + self::ATTACH_TOKEN_TTL_SECONDS;
        $token_hash = hash_hmac('sha256', $token, wp_salt('auth'));

        $order->update_meta_data('_lexi_attach_token_hash', $token_hash);
        $order->update_meta_data('_lexi_attach_token_expires', (string) $expires_at);
        $order->update_meta_data('_lexi_attach_token_issued_at', (string) time());

        return array(
            'token' => $token,
            'expires_at' => $expires_at,
            'expires_at_iso' => gmdate('c', $expires_at),
        );
    }

    /**
     * @param array{token:string,expires_at:int,expires_at_iso:string} $token_data
     * @return array<string,mixed>
     */
    private static function build_attach_payload(WC_Order $order, array $token_data): array
    {
        $endpoint = '/wp-json/' . LEXI_API_NAMESPACE . '/orders/' . (int) $order->get_id() . '/attach-device';

        return array(
            'endpoint' => $endpoint,
            'attach_token' => (string) ($token_data['token'] ?? ''),
            'expires_at' => (string) ($token_data['expires_at_iso'] ?? ''),
            'expires_in' => max(0, absint($token_data['expires_at'] ?? 0) - time()),
        );
    }

    private static function logger(): WC_Logger
    {
        return wc_get_logger();
    }

    private static function log_error(string $message): void
    {
        self::logger()->error($message, array('source' => self::LOG_SOURCE));
    }

    private static function log_order_state(WC_Order $order, string $stage): void
    {
        $order_id = (int) $order->get_id();
        $post = $order_id > 0 ? get_post($order_id) : null;

        self::logger()->info(
            sprintf(
                '[CHECKOUT] %s order_id=%d order_number=%s wc_status=%s post_status=%s post_type=%s payment_method=%s lexi_payment_method=%s',
                $stage,
                $order_id,
                (string) $order->get_order_number(),
                (string) $order->get_status(),
                $post ? (string) $post->post_status : 'n/a',
                $post ? (string) $post->post_type : 'n/a',
                (string) $order->get_payment_method(),
                (string) $order->get_meta('_lexi_payment_method')
            ),
            array('source' => self::LOG_SOURCE)
        );
    }
}
