<?php

declare(strict_types=1);

require __DIR__ . '/support/wp_stubs.php';
require __DIR__ . '/support/wc_stubs.php';

$includes = __DIR__ . '/../lexi-api-deploy/lexi-api/includes/';
require $includes . 'class-security.php';
require $includes . 'class-order-flow.php';
require $includes . 'class-proof-access.php';
require $includes . 'class-checkout-idempotency.php';
require $includes . 'class-routes-checkout.php';
foreach (array('payment-guard', 'payment-repository', 'shamcash-crypto', 'shamcash-client', 'shamcash-payments', 'routes-shamcash') as $class) {
    require $includes . "class-{$class}.php";
}

lexi_add_product(array('id' => 1, 'stock' => 10));
lexi_add_product(array('id' => 2, 'type' => 'variable'));
lexi_add_product(array('id' => 3, 'type' => 'variation', 'parent_id' => 2, 'stock' => 5, 'managed_by' => 2));
lexi_add_product(array('id' => 4, 'status' => 'draft'));
lexi_add_product(array('id' => 5, 'sold_individually' => true));

function payload(array $items, ?string $key = 'key-aaaaaaaaaaaaaaaa', string $phone = '0999000111'): array
{
    $body = array(
        'customer' => array('name' => 'Test Buyer', 'phone' => $phone),
        'address' => array('city_id' => 1, 'street' => 'Main street'),
        'items' => $items,
        'payment_method' => 'cod',
        'checkout_session' => 'session-bbbbbbbbbbbbbbbb',
    );
    if (null !== $key) {
        $body['idempotency_key'] = $key;
    }
    return $body;
}
function checkout(array $body): WP_REST_Response
{
    $GLOBALS['lexi_test_transients'] = array();
    return Lexi_Routes_Checkout::create_order(new WP_REST_Request($body));
}
function code(WP_REST_Response $r): string
{
    return (string) ($r->get_data()['error']['code'] ?? '');
}
function order_count(): int
{
    return count($GLOBALS['lexi_test_orders']);
}
function stock(int $id): int
{
    return wc_get_product($id)->p['stock'];
}
$line = static fn (int $product, int $qty = 1, int $variation = 0): array =>
    array('product_id' => $product, 'variation_id' => $variation, 'qty' => $qty);

// The table is absent until first use.
$first = checkout(payload(array($line(1, 2))));
lexi_check(201 === $first->get_status(), 'first checkout creates an order');
$order_id = $first->get_data()['data']['order_id'];
lexi_check(8 === stock(1), 'stock reduced once');

$replay = checkout(payload(array($line(1, 2))));
lexi_check(201 === $replay->get_status(), 'identical replay succeeds');
lexi_check($order_id === $replay->get_data()['data']['order_id'], 'replay returns the same order');
lexi_check(!empty($replay->get_data()['data']['attach_device']['attach_token']), 'replay re-issues the attach token');
lexi_check(1 === order_count() && 8 === stock(1), 'replay creates nothing and keeps stock');
lexi_check(1 === Lexi_Notifications::$admin_cod, 'replay does not notify again');

$conflict = checkout(payload(array($line(1, 3))));
lexi_check(409 === $conflict->get_status() && 'idempotency_conflict' === code($conflict), 'same key, new cart conflicts');

// A second request while the first is still running.
$body = payload(array($line(1)), 'key-running-aaaaaaaa');
$running = Lexi_Checkout_Idempotency::begin(
    'session:session-bbbbbbbbbbbbbbbb',
    'key-running-aaaaaaaa',
    Lexi_Checkout_Idempotency::payload_hash($body)
);
$concurrent = checkout($body);
lexi_check(409 === $concurrent->get_status() && 'checkout_in_progress' === code($concurrent), 'concurrent request is refused');
lexi_check(1 === order_count(), 'concurrent request creates no order');

// The running request died after creating a half-built order.
$half = wc_create_order();
Lexi_Checkout_Idempotency::bind_order($running, $half->get_id());
$GLOBALS['wpdb']->query('UPDATE ' . Lexi_Checkout_Idempotency::table() . ' SET locked_until = 1 WHERE locked_until > 0');
$resumed = checkout($body);
lexi_check(201 === $resumed->get_status(), 'stale attempt is taken over');
lexi_check('trash' === $half->get_status(), 'unacknowledged half order is discarded');

// Validation failures release the key so the customer can fix and resend.
$bad = checkout(payload(array($line(1, 50)), 'key-toomany-aaaaaaaa'));
lexi_check('insufficient_stock' === code($bad), 'quantity above stock is rejected');
$fixed = checkout(payload(array($line(1, 1)), 'key-toomany-aaaaaaaa'));
lexi_check(201 === $fixed->get_status(), 'rejected key can be reused');

$before = order_count();
$cases = array(
    'insufficient_stock' => array($line(1, 4), $line(1, 4)),
    'invalid_quantity' => array(array('product_id' => 1, 'qty' => 0)),
    'variation_required' => array($line(2)),
    'invalid_variation' => array($line(1, 1, 3)),
    'invalid_items' => array($line(4)),
    'sold_individually' => array($line(5, 2)),
);
$n = 0;
foreach ($cases as $expected => $items) {
    $result = checkout(payload($items, 'key-case-' . str_pad((string) ++$n, 16, '0')));
    lexi_check($expected === code($result), "expected {$expected}, got " . code($result));
}
lexi_check($before === order_count(), 'invalid carts create no orders');

lexi_check(201 === checkout(payload(array($line(2, 5, 3)), 'key-variation-aaaaaaa'))->get_status(), 'variation with parent stock');

// Clients without a key may place identical independent orders.
$count = order_count();
checkout(payload(array($line(1)), null));
checkout(payload(array($line(1)), null));
lexi_check($count + 2 === order_count(), 'legacy identical orders are not merged');

// Electronic payment is refused until a verified provider exists.
$electronic = payload(array($line(1)), 'key-electronic-aaaaaaa');
$electronic['payment_method'] = 'sham_cash_electronic';
$electronic['client_capabilities'] = array('open_payment_url');
$count = order_count();
$refused = checkout($electronic);
lexi_check(503 === $refused->get_status() && 'payment_not_available' === code($refused), 'blocked without a provider');
lexi_check($count === order_count(), 'no order for an unavailable method');

// With a provider in place: one unpaid order, one bill, same answer on replay.
require __DIR__ . '/support/fake_shamcash.php';
$fake = new Fake_ShamCash();
Lexi_ShamCash_Payments::set_provider($fake);
Lexi_Payment_Repository::create_tables();
update_option(Lexi_ShamCash_Payments::OPTION_ENABLED, 'yes');

$old_app = $electronic;
unset($old_app['client_capabilities']);
$old_app['idempotency_key'] = 'key-oldapp-aaaaaaaaaaa';
lexi_check('payment_not_available' === code(checkout($old_app)), 'old app builds are refused');

$count = order_count();
$stock_before = stock(1);
$created = checkout($electronic);
$action = $created->get_data()['data']['next_action'];
lexi_check(201 === $created->get_status() && 'open_payment_url' === $action['type'], 'returns the payment page');
lexi_check($action['payment_id'] > 0 && '' !== $action['payment_token'], 'returns how to follow the payment');
lexi_check('pending' === $created->get_data()['data']['status'], 'order is unpaid');
lexi_check($stock_before - 1 === stock(1), 'stock is held');
$again = checkout($electronic);
lexi_check($created->get_data()['data']['order_id'] === $again->get_data()['data']['order_id'], 'replay keeps the order');
lexi_check($count + 1 === order_count() && 1 === count($fake->bills), 'one order and one bill');

echo "checkout_idempotency_test: OK ({$GLOBALS['lexi_test_checks']} checks)\n";
