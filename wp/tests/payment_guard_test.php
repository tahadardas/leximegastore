<?php

declare(strict_types=1);

require __DIR__ . '/support/wp_stubs.php';
require __DIR__ . '/support/wc_stubs.php';

$includes = __DIR__ . '/../lexi-api-deploy/lexi-api/includes/';
require $includes . 'class-security.php';
require $includes . 'class-order-flow.php';
require $includes . 'class-payment-guard.php';
require $includes . 'class-proof-access.php';
require $includes . 'class-plugin.php';

/** Adds the change tracking the save hook relies on. */
class Lexi_Tracked_Order extends WC_Order
{
    public array $saved = array('status' => 'pending');
    public function get_changes(): array
    {
        return $this->props['status'] !== $this->saved['status'] ? array('status' => $this->props['status']) : array();
    }
    public function get_data(): array
    {
        return $this->saved;
    }
    public function set_status(string $status): void
    {
        $this->props['status'] = $status;
    }
}

function order(string $method, array $meta = array(), string $status = 'pending-verificat'): WC_Order
{
    $order = wc_create_order();
    $order->props = array('status' => $status, 'payment_method' => $method);
    $order->meta = $meta;
    return $order;
}

// Manual and COD orders are unaffected.
foreach (array('cod', 'sham_cash', 'shamcash') as $method) {
    lexi_check(Lexi_Payment_Guard::allows(order($method), 'completed'), "{$method} unrestricted");
}

$unpaid = order('sham_cash_electronic', array(Lexi_Payment_Guard::META_STATE => 'pending'));
lexi_check(!Lexi_Order_Flow::is_shamcash_order($unpaid), 'electronic never enters the proof workflow');
foreach (array('processing', 'completed', 'out-for-delivery', 'pending', 'on-hold', 'cancelled', Lexi_Payment_Guard::FULFIL) as $target) {
    lexi_check(!Lexi_Payment_Guard::allows($unpaid, $target), "unpaid electronic blocks {$target}");
}
lexi_check(409 === Lexi_Payment_Guard::deny($unpaid, 'completed')->get_status(), 'denial is a conflict');

$expired = order('sham_cash_electronic', array(Lexi_Payment_Guard::META_STATE => 'expired'));
lexi_check(Lexi_Payment_Guard::allows($expired, 'cancelled'), 'resolved unpaid order can be cancelled');

$paid = order('sham_cash_electronic', array(
    Lexi_Payment_Guard::META_STATE => 'paid',
    Lexi_Payment_Guard::META_VERIFIED => 'yes',
));
lexi_check(Lexi_Payment_Guard::allows($paid, 'wc-completed'), 'verified order can be fulfilled');
lexi_check(!Lexi_Payment_Guard::allows($paid, 'cancelled'), 'paid order cannot be cancelled by hand');

$backdoor = new Lexi_Tracked_Order(1);
$backdoor->props = array('status' => 'processing', 'payment_method' => 'sham_cash_electronic');
Lexi_Payment_Guard::enforce_on_save($backdoor);
lexi_check('pending' === $backdoor->get_status(), 'wp-admin cannot mark it paid');

// Expiry: cancels only abandoned proof-based orders and deletes nothing.
$GLOBALS['lexi_test_orders'] = array();
$abandoned = order('sham_cash');
$with_proof = order('sham_cash', array('_lexi_shamcash_proof_url' => 'https://example.test/p.jpg'));
$electronic = order('sham_cash_electronic', array(Lexi_Payment_Guard::META_STATE => 'unknown'));
$cod = order('cod', array(), 'on-hold');
$plugin = (new ReflectionClass('Lexi_Plugin'))->newInstanceWithoutConstructor();
$plugin->cleanup_old_shamcash_orders();
lexi_check('cancelled' === $abandoned->get_status(), 'abandoned order expires');
lexi_check('pending-verificat' === $with_proof->get_status(), 'uploaded proof is kept for staff');
lexi_check('pending-verificat' === $electronic->get_status(), 'electronic order is never expired here');
lexi_check('on-hold' === $cod->get_status(), 'COD untouched');
lexi_check(4 === count($GLOBALS['lexi_test_orders']), 'no order was deleted');

// Proof upload authorization.
$denied_code = static fn (?WP_REST_Response $r): string => (string) ($r?->get_data()['error']['code'] ?? '');
$legacy = order('sham_cash');
lexi_check(null === Lexi_Proof_Access::authorize($legacy, '', true), 'older app: phone adds a first proof');
lexi_check('phone_mismatch' === $denied_code(Lexi_Proof_Access::authorize($legacy, '', false)), 'wrong phone');
lexi_check('proof_already_uploaded' === $denied_code(Lexi_Proof_Access::authorize($with_proof, '', true)), 'phone cannot replace a proof');

$strict = order('sham_cash', array(Lexi_Proof_Access::META_TOKEN_REQUIRED => 'yes'));
lexi_check('proof_auth_required' === $denied_code(Lexi_Proof_Access::authorize($strict, '', true)), 'phone is not enough');
lexi_check(null === Lexi_Proof_Access::authorize($strict, Lexi_Proof_Access::order_token($strict), false), 'order token');
$strict->props['customer_id'] = 7;
$GLOBALS['lexi_test_user_id'] = 7;
lexi_check(null === Lexi_Proof_Access::authorize($strict, '', false), 'account owner');
$GLOBALS['lexi_test_user_id'] = 0;

echo "payment_guard_test: OK ({$GLOBALS['lexi_test_checks']} checks)\n";
