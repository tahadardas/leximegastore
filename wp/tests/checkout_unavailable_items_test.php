<?php

declare(strict_types=1);

require __DIR__ . '/support/wp_stubs.php';
require __DIR__ . '/support/wc_stubs.php';

$includes = __DIR__ . '/../lexi-api-deploy/lexi-api/includes/';
foreach (array('security', 'order-flow', 'proof-access', 'checkout-idempotency', 'routes-checkout') as $class) {
    require $includes . "class-{$class}.php";
}

lexi_add_product(array('id' => 1, 'stock' => 10));
lexi_add_product(array('id' => 2, 'type' => 'variable'));
lexi_add_product(array('id' => 3, 'type' => 'variation', 'parent_id' => 2, 'stock' => 5));
lexi_add_product(array('id' => 4, 'status' => 'trash'));
lexi_add_product(array('id' => 5, 'status' => 'draft'));
lexi_add_product(array('id' => 6, 'status' => 'private'));
lexi_add_product(array('id' => 7, 'type' => 'variation', 'parent_id' => 2, 'status' => 'trash'));
// Product 99 and variation 98 were deleted permanently: they do not exist.

$line = static fn (int $product, int $variation = 0): array =>
    array('product_id' => $product, 'variation_id' => $variation, 'qty' => 1);

$n = 0;
function send(string $route, array $items, int $n): WP_REST_Response
{
    $GLOBALS['lexi_test_transients'] = array();
    $key = 'key-unavailable-' . str_pad((string) $n, 8, '0');
    if ('guest_checkout' === $route) {
        $body = array(
            'billing' => array('first_name' => 'Test', 'phone' => '0999000111', 'address_1' => 'Main'),
            'shipping_city_id' => 1,
            'items' => $items,
            'payment_method' => 'cod',
            'idempotency_key' => $key,
        );
    } else {
        $body = array(
            'customer' => array('name' => 'Test Buyer', 'phone' => '0999000111'),
            'address' => array('city_id' => 1, 'street' => 'Main'),
            'items' => $items,
            'payment_method' => 'cod',
            'idempotency_key' => $key,
        );
    }
    return Lexi_Routes_Checkout::$route(new WP_REST_Request($body));
}

$cases = array(
    'trashed product' => array($line(4), 'invalid_items'),
    'draft product' => array($line(5), 'invalid_items'),
    'private product' => array($line(6), 'invalid_items'),
    'deleted product' => array($line(99), 'invalid_items'),
    'trashed variation' => array($line(2, 7), 'invalid_variation'),
    'deleted variation' => array($line(2, 98), 'invalid_variation'),
);
foreach (array('create_order', 'guest_checkout') as $route) {
    foreach ($cases as $label => [$bad, $code]) {
        $response = send($route, array($line(1), $bad), ++$n);
        $error = $response->get_data()['error'] ?? array();
        lexi_check(422 === $response->get_status() && $code === ($error['code'] ?? ''), "{$route}: {$label} is refused");
        lexi_check(
            array(array('product_id' => $bad['product_id'], 'variation_id' => $bad['variation_id'])) === ($error['details']['unavailable_items'] ?? null),
            "{$route}: {$label} is named in the response"
        );
    }
}

$response = send('create_order', array($line(4), $line(1), $line(2, 98), $line(99)), ++$n);
lexi_check(
    array(4, 2, 99) === array_column($response->get_data()['error']['details']['unavailable_items'] ?? array(), 'product_id'),
    'every unavailable line is reported at once'
);
lexi_check(array() === $GLOBALS['lexi_test_orders'], 'no order was created');
lexi_check(10 === wc_get_product(1)->p['stock'], 'stock is untouched');

echo "checkout_unavailable_items_test: OK\n";
