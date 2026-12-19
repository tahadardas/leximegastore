<?php
/**
 * Financial transition rules shared by every route that changes an order.
 *
 * Electronic orders are paid only by the payment engine, which records
 * verification in order meta. Staff and couriers can move fulfilment forward
 * after that, but can never mark money as received or walk it back.
 *
 * @package Lexi_API
 */

defined('ABSPATH') || exit;

class Lexi_Payment_Guard
{
    /** Written by the payment engine only. */
    public const META_VERIFIED = '_lexi_payment_verified';
    public const META_STATE = '_lexi_payment_state';

    /** Target for actions that start fulfilment without naming a status. */
    public const FULFIL = 'fulfil';

    private const FULFILMENT = array('processing', 'out-for-delivery', 'completed', self::FULFIL);

    /** States in which money may still move. */
    private const OPEN_STATES = array('created', 'pending', 'unknown', 'paid', 'refund_pending', 'partially_refunded');

    public static function is_electronic(WC_Order $order): bool
    {
        return Lexi_Order_Flow::is_electronic_order($order);
    }

    public static function is_verified(WC_Order $order): bool
    {
        return 'yes' === (string) $order->get_meta(self::META_VERIFIED);
    }

    public static function allows(WC_Order $order, string $target): bool
    {
        if (!self::is_electronic($order)) {
            return true;
        }

        $target = str_replace('_', '-', preg_replace('/^wc-/', '', strtolower($target)));
        if (self::is_verified($order)) {
            if (in_array($target, self::FULFILMENT, true)) {
                return true;
            }
            // Cancelling a paid order is only possible once fully refunded.
            return 'refunded' === (string) $order->get_meta(self::META_STATE) && 'cancelled' === $target;
        }

        if (in_array($target, array('cancelled', 'failed'), true)) {
            return !in_array((string) $order->get_meta(self::META_STATE), self::OPEN_STATES, true);
        }

        return false;
    }

    public static function deny(WC_Order $order, string $target): ?WP_REST_Response
    {
        if (self::allows($order, $target)) {
            return null;
        }

        return Lexi_Security::error(
            'electronic_payment_locked',
            'حالة هذا الطلب يتحكم بها نظام الدفع الإلكتروني ولا يمكن تغييرها يدوياً.',
            409
        );
    }

    public static function register(): void
    {
        // Backstop for wp-admin, bulk actions and third-party code.
        add_action('woocommerce_before_order_object_save', array(__CLASS__, 'enforce_on_save'), 5);
        add_action('woocommerce_order_status_failed', array(__CLASS__, 'restock_rejected_shamcash'), 20);
    }

    /** Undo any unverified move of an electronic order into a paid status. */
    public static function enforce_on_save($order): void
    {
        if (!$order instanceof WC_Order || !self::is_electronic($order) || self::is_verified($order)) {
            return;
        }

        $changes = $order->get_changes();
        $target = isset($changes['status']) ? (string) $changes['status'] : '';
        if (!in_array(str_replace('_', '-', $target), self::FULFILMENT, true)) {
            return;
        }

        $previous = (string) ($order->get_data()['status'] ?? '');
        $order->set_status('' !== $previous ? $previous : 'pending');
        $order->add_order_note('Blocked: this order has no verified electronic payment.');
    }

    /** WooCommerce restocks cancelled orders, but not failed ones. */
    public static function restock_rejected_shamcash($order_id): void
    {
        $order = wc_get_order($order_id);
        if ($order instanceof WC_Order && Lexi_Order_Flow::is_shamcash_order($order)) {
            wc_maybe_increase_stock_levels((int) $order_id);
        }
    }
}
