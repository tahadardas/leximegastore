<?php

declare(strict_types=1);

define('ABSPATH', __DIR__ . '/');

class WC_Order
{
    private string $payment_method;

    /** @var array<string,mixed> */
    private array $meta;

    /** @param array<string,mixed> $meta */
    public function __construct(string $payment_method, array $meta = array())
    {
        $this->payment_method = $payment_method;
        $this->meta = $meta;
    }

    public function get_payment_method(): string
    {
        return $this->payment_method;
    }

    public function get_meta(string $key)
    {
        return $this->meta[$key] ?? '';
    }
}

function esc_url_raw(string $url): string
{
    return trim($url);
}

function wp_get_attachment_url(int $attachment_id)
{
    return $attachment_id === 77
        ? 'https://leximega.store/wp-content/uploads/proof-77.jpg'
        : false;
}

require_once dirname(__DIR__) . '/lexi-api-deploy/lexi-api/includes/class-order-flow.php';

function assert_same($expected, $actual, string $message): void
{
    if ($expected !== $actual) {
        fwrite(STDERR, $message . PHP_EOL);
        fwrite(STDERR, 'Expected: ' . var_export($expected, true) . PHP_EOL);
        fwrite(STDERR, 'Actual: ' . var_export($actual, true) . PHP_EOL);
        exit(1);
    }
}

assert_same(
    Lexi_Order_Flow::PAYMENT_METHOD_COD,
    Lexi_Order_Flow::resolve_order_payment_method(
        new WC_Order('cod', array('_lexi_payment_method' => 'sham_cash'))
    ),
    'Native WooCommerce COD method must win over stale ShamCash meta.'
);

assert_same(
    Lexi_Order_Flow::PAYMENT_METHOD_SHAMCASH,
    Lexi_Order_Flow::resolve_order_payment_method(
        new WC_Order('', array('_lexi_payment_method' => 'shamcash'))
    ),
    'Legacy ShamCash meta must remain supported when the native method is empty.'
);

assert_same(
    'https://leximega.store/wp-content/uploads/proof-77.jpg',
    Lexi_Order_Flow::resolve_shamcash_proof_url(
        new WC_Order('sham_cash', array('_lexi_shamcash_proof_attachment_id' => 77))
    ),
    'A stored proof attachment id must resolve when URL meta is missing.'
);

fwrite(STDOUT, "order_flow_test: OK\n");
