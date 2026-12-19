<?php
/**
 * Electronic ShamCash engine against a fake provider (no official contract).
 */

require __DIR__ . '/support/wp_stubs.php';
require __DIR__ . '/support/wc_stubs.php';

$includes = __DIR__ . '/../lexi-api-deploy/lexi-api/includes/';
foreach (array(
    'security', 'order-flow', 'payment-guard', 'proof-access', 'payment-repository',
    'shamcash-crypto', 'shamcash-client', 'shamcash-payments', 'payment-reconciliation', 'routes-shamcash',
) as $class) {
    require $includes . "class-{$class}.php";
}

require __DIR__ . '/support/fake_shamcash.php';

Lexi_Payment_Repository::create_tables();

function paid_order(float $price = 1000): WC_Order
{
    $order = wc_create_order();
    $order->set_payment_method('sham_cash_electronic');
    lexi_add_product(array('id' => 1, 'price' => $price, 'stock' => 100));
    $order->add_product(wc_get_product(1), 1);
    return $order;
}
function rows(string $name, int $id, string $column = 'attempt_id'): array
{
    return Lexi_Payment_Repository::all($name, $column, $id);
}

// Disabled and unimplemented by default.
lexi_check(!Lexi_ShamCash_Payments::is_available('SYP'), 'flag off means unavailable');
update_option(Lexi_ShamCash_Payments::OPTION_ENABLED, 'yes');
putenv('SHAMCASH_SYP_DIVISOR=');
lexi_check(!Lexi_ShamCash_Payments::is_available('SYP'), 'no stated pound unit means unavailable');
putenv('SHAMCASH_SYP_DIVISOR=1');
putenv('SHAMCASH_ENV=production');
lexi_check(!Lexi_ShamCash_Payments::is_available('SYP'), 'production needs its approval');
putenv('SHAMCASH_ENV=staging');
putenv('SHAMCASH_TEST_SITE=');
lexi_check(!Lexi_ShamCash_Payments::is_available('SYP'), 'staging keys never serve a live store');
putenv('SHAMCASH_TEST_SITE=yes');

$fake = new Fake_ShamCash();
Lexi_ShamCash_Payments::set_provider($fake);
lexi_check(Lexi_ShamCash_Payments::is_available('SYP'), 'available once everything is in place');
lexi_check(!Lexi_ShamCash_Payments::is_available('USD'), 'unsupported currency');

// One bill per order while one is open.
$order = paid_order();
$attempt = Lexi_ShamCash_Payments::start_attempt($order);
lexi_check('pending' === $attempt['state'], 'bill created');
lexi_check($attempt['id'] === Lexi_ShamCash_Payments::start_attempt($order)['id'], 'open bill is reused');
lexi_check(1 === count($fake->bills), 'one provider bill');

// A wrong amount is never accepted.
$bill = $attempt['merchant_bill_number'];
$fake->bills[$bill]['status'] = 'paid';
$fake->bills[$bill]['amount'] = '1.0000';
$attempt = Lexi_ShamCash_Payments::refresh($attempt);
lexi_check('unknown' === $attempt['state'] && !Lexi_Payment_Guard::is_verified($order), 'amount mismatch rejected');

// Correct confirmation completes exactly once, even when repeated.
$fake->bills[$bill]['amount'] = '1000.0000';
$fake->bills[$bill]['provider_txn_id'] = 'T1';
$attempt = Lexi_ShamCash_Payments::refresh($attempt);
Lexi_ShamCash_Payments::refresh($attempt);
Lexi_ShamCash_Payments::apply_bill($attempt, $fake->bills[$bill]);
lexi_check('paid' === $attempt['state'] && Lexi_Payment_Guard::is_verified($order), 'paid and verified');
lexi_check(1 === $order->payments_completed, 'payment_complete once');
lexi_check(2 === count(rows('ledger', (int) $attempt['id'])), 'one gross and one fee entry');
lexi_check(1000.0 === (float) rows('ledger', (int) $attempt['id'])[0]['amount'], 'gross is the full amount');
lexi_check(5.0 === (float) rows('ledger', (int) $attempt['id'])[1]['amount'], 'fee recorded separately');
lexi_check(is_wp_error(Lexi_ShamCash_Payments::start_attempt($order)), 'no second bill after payment');

// Refunds are capped and idempotent.
$key = 'refund-key-000000001';
lexi_check(is_wp_error(Lexi_ShamCash_Payments::refund($attempt, '1001', 'r', $key, 1)), 'cannot exceed paid amount');
$first = Lexi_ShamCash_Payments::refund($attempt, '400', 'damaged', $key, 1);
$again = Lexi_ShamCash_Payments::refund($attempt, '400', 'damaged', $key, 1);
lexi_check('succeeded' === $first['state'] && $again['id'] === $first['id'] && 1 === $fake->refund_calls, 'same key refunds once');
$attempt = Lexi_Payment_Repository::find('attempts', 'id', (int) $attempt['id']);
lexi_check('partially_refunded' === $attempt['state'], 'partial refund state');
lexi_check(is_wp_error(Lexi_ShamCash_Payments::refund($attempt, '700', 'r', 'refund-key-000000002', 1)), 'remaining amount enforced');
$fake->refund_status = 'unknown';
Lexi_ShamCash_Payments::refund($attempt, '100', 'r', 'refund-key-000000003', 1);
$attempt = Lexi_Payment_Repository::find('attempts', 'id', (int) $attempt['id']);
lexi_check('refund_pending' === $attempt['state'], 'unknown refund stays locked');
lexi_check(is_wp_error(Lexi_ShamCash_Payments::refund($attempt, '100', 'r', 'refund-key-000000004', 1)), 'no refund while locked');
// The same key may be asked again: ShamCash answers it with the first result.
$fake->refund_status = 'succeeded';
$retried = Lexi_ShamCash_Payments::refund($attempt, '100', 'r', 'refund-key-000000003', 1);
$attempt = Lexi_Payment_Repository::find('attempts', 'id', (int) $attempt['id']);
lexi_check('succeeded' === $retried['state'] && 'partially_refunded' === $attempt['state'], 'unknown refund resolved');
lexi_check(500.0 === (float) $attempt['refunded_amount'], 'refunded once per key');

// A timeout is unknown, never a reason for a second bill.
$order = paid_order();
$fake->create_error = 'timeout';
$attempt = Lexi_ShamCash_Payments::start_attempt($order);
$fake->create_error = null;
lexi_check('unknown' === $attempt['state'], 'timeout is unknown');
lexi_check($attempt['id'] === Lexi_ShamCash_Payments::start_attempt($order)['id'], 'no retry while unknown');

// A rejected bill can be retried; late success of the first is still recorded.
$order = paid_order();
$one = Lexi_ShamCash_Payments::start_attempt($order);
$fake->bills[$one['merchant_bill_number']]['status'] = 'expired';
$one = Lexi_ShamCash_Payments::refresh($one);
lexi_check('expired' === $one['state'], 'expired by the provider');
$two = Lexi_ShamCash_Payments::start_attempt($order);
lexi_check($two['id'] !== $one['id'], 'retry opens a new bill');
foreach (array($one, $two) as $late) {
    $fake->bills[$late['merchant_bill_number']]['status'] = 'paid';
    Lexi_ShamCash_Payments::refresh($late);
}
lexi_check(1 === $order->payments_completed, 'two payments complete the order once');
lexi_check(false !== strpos(implode(' ', $order->notes), 'Second payment'), 'duplicate flagged for refund');

// Webhook events are stored once and applied without querying the bill.
$order = paid_order();
$attempt = Lexi_ShamCash_Payments::start_attempt($order);
$event = array('event_uid' => $attempt['merchant_bill_number'] . ':4:901', 'merchant_bill_number' => $attempt['merchant_bill_number']);
update_option(Lexi_ShamCash_Payments::OPTION_ENABLED, 'no');
lexi_check(Lexi_Payment_Reconciliation::record($event), 'stored while new payments are off');
lexi_check(Lexi_Payment_Reconciliation::record($event), 'duplicate acknowledged');
lexi_check(1 === $order->payments_completed, 'processed once');
lexi_check('processed' === Lexi_Payment_Repository::find('events', 'event_uid', $event['event_uid'])['status'], 'event closed');
lexi_check('901' === Lexi_Payment_Repository::find('attempts', 'id', (int) $attempt['id'])['provider_txn_id'], 'transaction id kept');

// The daily listing finds money whose webhook never arrived.
update_option(Lexi_ShamCash_Payments::OPTION_ENABLED, 'yes');
$lost = paid_order();
$missed = Lexi_ShamCash_Payments::start_attempt($lost);
$fake->bills[$missed['merchant_bill_number']]['status'] = 'paid';
update_option('lexi_shamcash_last_listing', 0);
Lexi_Payment_Reconciliation::daily_check();
lexi_check(1 === $lost->payments_completed, 'found in the listing');

// Status needs the order's token.
$view = new WP_REST_Request(array('payment_id' => (int) $attempt['id']));
lexi_check(404 === Lexi_Routes_ShamCash::status($view)->get_status(), 'no token, no status');
$view = new WP_REST_Request(array(
    'payment_id' => (int) $attempt['id'],
    'payment_token' => Lexi_Proof_Access::order_token($order),
));
lexi_check(200 === Lexi_Routes_ShamCash::status($view)->get_status(), 'token grants status');

echo 'shamcash_electronic_test: OK (' . $GLOBALS['lexi_test_checks'] . " checks)\n";
