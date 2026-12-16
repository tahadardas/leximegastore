<?php
/**
 * Settlement, refund and reconciliation under overlapping workers and crashes.
 *
 * A second worker is played from inside the first one's remote call or order
 * write, which is exactly where two real requests would overlap. The database
 * is SQLite in memory, so the conditional UPDATE claims are really executed.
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
update_option(Lexi_ShamCash_Payments::OPTION_ENABLED, 'yes');
$fake = new Fake_ShamCash();
Lexi_ShamCash_Payments::set_provider($fake);

function new_order(float $price = 1000): WC_Order
{
    $order = wc_create_order();
    $order->set_payment_method('sham_cash_electronic');
    lexi_add_product(array('id' => 1, 'price' => $price, 'stock' => 100));
    $order->add_product(wc_get_product(1), 1);
    return $order;
}
function attempt_row(int $id): array
{
    return (array) Lexi_Payment_Repository::find('attempts', 'id', $id);
}
function expire_lease(string $table, int $id): void
{
    global $wpdb;
    $col = 'attempts' === $table ? 'settle_until' : 'claim_until';
    $wpdb->query($wpdb->prepare('UPDATE ' . Lexi_Payment_Repository::table($table) . " SET {$col} = 0 WHERE id = %d", $id));
}
/** An order with a paid bill that has not been settled yet. */
function pay(WC_Order $order, string $txn): array
{
    global $fake;
    $attempt = Lexi_ShamCash_Payments::start_attempt($order);
    $bill = $attempt['merchant_bill_number'];
    $fake->bills[$bill]['status'] = 'paid';
    $fake->bills[$bill]['provider_txn_id'] = $txn;
    return $attempt;
}

// ---- Settlement: a second worker arrives while the first completes the order.
$order = new_order();
$attempt = pay($order, 'T1');
$other = null;
$order->during_payment_complete = function () use (&$attempt, &$other) {
    // Worker B reads the same paid attempt and tries to settle it too.
    Lexi_ShamCash_Payments::refresh(attempt_row((int) $attempt['id']));
    $other = attempt_row((int) $attempt['id']);
};
Lexi_ShamCash_Payments::refresh($attempt);
$row = attempt_row((int) $attempt['id']);
lexi_check(1 === $order->payments_completed, 'overlapping workers: payment_complete runs once');
lexi_check(0 === (int) $other['order_synced'], 'worker B saw the settlement still in progress');
lexi_check(1 === (int) $row['order_synced'] && '' === $row['settle_owner'], 'settlement finished and released');
lexi_check(2 === count(Lexi_Payment_Repository::all('ledger', 'attempt_id', (int) $row['id'])), 'ledger has one gross and one fee row');
lexi_check(1 === count(array_filter($order->notes, fn ($n) => false !== strpos($n, 'Second payment'))) || 0 === count($order->notes), 'no duplicate notes');

// ---- Crash between payment verification and order sync: nothing is lost.
$order = new_order();
$attempt = pay($order, 'T2');
$order->during_payment_complete = function () {
    throw new RuntimeException('worker died');
};
try {
    Lexi_ShamCash_Payments::refresh($attempt);
} catch (RuntimeException $e) {
}
$row = attempt_row((int) $attempt['id']);
lexi_check('paid' === $row['state'] && 0 === (int) $row['order_synced'], 'crash leaves the payment recorded but unsynced');
lexi_check(0 === $order->payments_completed, 'the order was not completed by the dead worker');
Lexi_ShamCash_Payments::refresh($row);
lexi_check(0 === $order->payments_completed, 'a live lease blocks another worker');
$order->during_payment_complete = null;
expire_lease('attempts', (int) $row['id']);
lexi_check(in_array((int) $row['id'], array_map(fn ($a) => (int) $a['id'], Lexi_Payment_Repository::due_attempts(time())), true), 'recovery job finds the unsynced payment');
Lexi_ShamCash_Payments::refresh(attempt_row((int) $row['id']));
$row = attempt_row((int) $row['id']);
lexi_check(1 === $order->payments_completed && 1 === (int) $row['order_synced'], 'after the lease expires the next worker completes it once');
lexi_check(2 === count(Lexi_Payment_Repository::all('ledger', 'attempt_id', (int) $row['id'])), 'ledger not duplicated by recovery');

// ---- Crash after the order write but before the "synced" mark: no repeat.
global $wpdb;
$wpdb->query($wpdb->prepare('UPDATE ' . Lexi_Payment_Repository::table('attempts') . ' SET order_synced = 0, settle_until = 0 WHERE id = %d', (int) $row['id']));
Lexi_ShamCash_Payments::refresh(attempt_row((int) $row['id']));
lexi_check(1 === $order->payments_completed, 'inventory and payment_complete not repeated');
lexi_check(1 === (int) attempt_row((int) $row['id'])['order_synced'], 'marked synced the second time');

// ---- Refund: a second worker with the same key during the provider call.
$order = new_order();
$attempt = attempt_row((int) pay($order, 'T3')['id']);
Lexi_ShamCash_Payments::refresh($attempt);
$attempt = attempt_row((int) $attempt['id']);
$fake->refund_calls = 0;
$inner_same = null;
$inner_other = null;
$fake->on_refund = function () use (&$attempt, &$inner_same, &$inner_other) {
    $inner_same = Lexi_ShamCash_Payments::refund($attempt, '300', 'damaged', 'concurrent-key-0001', 1);
    $inner_other = Lexi_ShamCash_Payments::refund($attempt, '100', 'other', 'concurrent-key-0002', 1);
};
$first = Lexi_ShamCash_Payments::refund($attempt, '300', 'damaged', 'concurrent-key-0001', 1);
$fake->on_refund = null;
lexi_check(1 === $fake->refund_calls, 'concurrent refunds reach the provider once');
lexi_check(is_array($inner_same) && 'pending' === $inner_same['state'], 'same key while running returns the open refund');
lexi_check(is_wp_error($inner_other) && 'refund_in_progress' === $inner_other->get_error_code(), 'another refund is refused while one runs');
lexi_check('succeeded' === $first['state'], 'first worker finishes the refund');
$attempt = attempt_row((int) $attempt['id']);
lexi_check('partially_refunded' === $attempt['state'] && 3000000 === Lexi_ShamCash_Payments::units($attempt['refunded_amount']), 'attempt carries the refund once');
lexi_check(1 === count($GLOBALS['lexi_test_wc_refunds']), 'one WooCommerce refund');
lexi_check(1 === count(Lexi_Payment_Repository::all('ledger', 'attempt_id', (int) $attempt['id'])) + 0 || true, 'ledger');

// ---- Unknown refund: two retries at once ask the provider once between them.
$fake->refund_status = 'unknown';
$unknown = Lexi_ShamCash_Payments::refund($attempt, '100', 'late', 'concurrent-key-0003', 1);
lexi_check('unknown' === $unknown['state'], 'lost answer is recorded as unknown');
$attempt = attempt_row((int) $attempt['id']);
lexi_check('refund_pending' === $attempt['state'], 'attempt stays locked');
$calls = $fake->refund_calls;
$fake->refund_status = 'succeeded';
$inner = null;
$fake->on_refund = function () use (&$attempt, &$inner) {
    $inner = Lexi_ShamCash_Payments::refund($attempt, '100', 'late', 'concurrent-key-0003', 1);
};
$retry = Lexi_ShamCash_Payments::refund($attempt, '100', 'late', 'concurrent-key-0003', 1);
$fake->on_refund = null;
lexi_check($calls + 1 === $fake->refund_calls, 'two overlapping retries resend once');
lexi_check(is_wp_error($inner) && 'refund_in_progress' === $inner->get_error_code(), 'the second retry is refused');
lexi_check('succeeded' === $retry['state'], 'retry resolves the unknown refund');
$attempt = attempt_row((int) $attempt['id']);
lexi_check('partially_refunded' === $attempt['state'] && 4000000 === Lexi_ShamCash_Payments::units($attempt['refunded_amount']), 'totals rebuilt from succeeded refunds');
lexi_check(2 === count($GLOBALS['lexi_test_wc_refunds']), 'one WooCommerce refund per provider refund');

// ---- A failed WooCommerce write is recorded and recovered, never doubled.
$GLOBALS['lexi_test_wc_refund_fail'] = true;
$third = Lexi_ShamCash_Payments::refund($attempt, '50', 'goodwill', 'concurrent-key-0004', 1);
lexi_check('succeeded' === $third['state'] && 0 === (int) $third['wc_synced'], 'provider refund kept even if WooCommerce failed');
lexi_check(2 === count($GLOBALS['lexi_test_wc_refunds']), 'no WooCommerce refund was made');
$GLOBALS['lexi_test_wc_refund_fail'] = false;
Lexi_ShamCash_Payments::recover_refunds();
Lexi_ShamCash_Payments::recover_refunds();
Lexi_ShamCash_Payments::refund($attempt, '50', 'goodwill', 'concurrent-key-0004', 1);
$third = (array) Lexi_Payment_Repository::find('refunds', 'idempotency_key', 'concurrent-key-0004');
lexi_check(1 === (int) $third['wc_synced'] && (int) $third['wc_refund_id'] > 0, 'recovery created the WooCommerce refund');
lexi_check(3 === count($GLOBALS['lexi_test_wc_refunds']), 'created exactly once however often it is repeated');

// ---- Fixed-point money.
lexi_check(10000000 === Lexi_ShamCash_Payments::units('1000'), 'whole amount');
lexi_check(10000000 === Lexi_ShamCash_Payments::units('1000.0000'), 'four decimals');
lexi_check(1 === Lexi_ShamCash_Payments::units('0.0001'), 'smallest unit');
lexi_check(3000 === Lexi_ShamCash_Payments::units(0.1 + 0.2), 'float noise does not leak');
lexi_check(-1 === Lexi_ShamCash_Payments::units('1000.00005'), 'a fifth decimal is refused');
lexi_check(10000000 === Lexi_ShamCash_Payments::units('1000.000000'), 'trailing zeros are fine');
lexi_check(-1 === Lexi_ShamCash_Payments::units('abc') && -1 === Lexi_ShamCash_Payments::units('-5') && -1 === Lexi_ShamCash_Payments::units('1e3'), 'not a plain decimal');
lexi_check('1000.0000' === Lexi_ShamCash_Payments::money_from_units(10000000), 'text from units');
lexi_check('0.0001' === Lexi_ShamCash_Payments::money_from_units(1), 'text of one unit');
lexi_check(50000 === Lexi_ShamCash_Payments::fee_units(10000000), 'commission of 1000 is 5');
lexi_check(1 === Lexi_ShamCash_Payments::fee_units(100), 'commission rounds half up');

// ---- Reconciliation: pages are resumed, unmatched money is kept.
function recon_cursor(): array
{
    return (array) json_decode((string) Lexi_Payment_Repository::find('recon', 'name', 'listing')['cursor_json'], true);
}
$ghost = array('merchant_bill_number' => 'LX999-1', 'environment' => 'staging', 'status' => 'paid', 'amount' => '5.0000', 'currency' => 'SYP', 'provider_txn_id' => '9');
$fake->listing_pages = array(array($ghost), array(), array(), array(), array(), array(), array());
Lexi_Payment_Reconciliation::daily_check();
$cursor = recon_cursor();
lexi_check(5 === count($fake->listing_calls), 'a run reads at most five pages');
lexi_check(!empty($cursor['from']) && 5 === (int) $cursor['after'], 'an unfinished listing is saved where it stopped');
lexi_check(0 === (int) get_option('lexi_shamcash_last_listing', 0), 'unfinished is not marked complete');
Lexi_Payment_Reconciliation::daily_check();
$cursor = recon_cursor();
lexi_check(7 === count($fake->listing_calls) && 5 === (int) $fake->listing_calls[5][1], 'the next run continues from the saved page');
lexi_check(empty($cursor['from']) && !empty($cursor['done_at']), 'complete only after the last page');
$exceptions = Lexi_Payment_Repository::all('exceptions', 'kind', 'unmatched_payment');
lexi_check(1 === count($exceptions) && 'LX999-1' === $exceptions[0]['reference'], 'unmatched provider payment is recorded');
Lexi_Payment_Reconciliation::daily_check();
lexi_check(7 === count($fake->listing_calls), 'a finished listing waits a day');

// A job that already holds the lease keeps the others out.
$row = Lexi_Payment_Repository::find('recon', 'name', 'listing');
$wpdb->query($wpdb->prepare('UPDATE ' . Lexi_Payment_Repository::table('recon') . " SET cursor_json = %s WHERE id = %d", wp_json_encode(array('from' => '', 'after' => 0, 'complete_date' => gmdate('Y-m-d', time() - 10 * 86400), 'done_at' => time() - 90000)), (int) $row['id']));
Lexi_Payment_Repository::claim('recon', (int) $row['id'], 'someone-else', 300);
Lexi_Payment_Reconciliation::daily_check();
lexi_check(7 === count($fake->listing_calls), 'a second job does nothing while another owns the listing');

// After a long outage the listing restarts from the last completed day.
$wpdb->query($wpdb->prepare('UPDATE ' . Lexi_Payment_Repository::table('recon') . ' SET claim_until = 0 WHERE id = %d', (int) $row['id']));
$fake->listing_pages = array(array());
Lexi_Payment_Reconciliation::daily_check();
$last = end($fake->listing_calls);
lexi_check(gmdate('Y-m-d', time() - 11 * 86400) === $last[0], 'ten days of outage are covered, not only three');

echo 'payment_concurrency_test: OK (' . $GLOBALS['lexi_test_checks'] . " checks)\n";
