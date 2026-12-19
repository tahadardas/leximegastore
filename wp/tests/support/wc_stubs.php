<?php
/**
 * WooCommerce stubs: products, orders and stock bookkeeping.
 */

declare(strict_types=1);

$GLOBALS['lexi_test_products'] = array();
$GLOBALS['lexi_test_orders'] = array();

class WC_Product
{
    public function __construct(public array $p)
    {
        $this->p += array(
            'status' => 'publish', 'type' => 'simple', 'price' => 100.0, 'parent_id' => 0,
            'stock' => null, 'backorders' => false, 'sold_individually' => false, 'managed_by' => 0,
        );
    }
    public function get_id(): int
    {
        return $this->p['id'];
    }
    public function get_status(): string
    {
        return $this->p['status'];
    }
    public function get_name(): string
    {
        return $this->p['name'] ?? '';
    }
    public function get_description(): string
    {
        return $this->p['description'] ?? '';
    }
    public function get_short_description(): string
    {
        return $this->p['short_description'] ?? '';
    }
    public function get_meta(string $key)
    {
        return $this->p['meta'][$key] ?? '';
    }
    public function is_type(string $type): bool
    {
        return $this->p['type'] === $type;
    }
    public function get_parent_id(): int
    {
        return $this->p['parent_id'];
    }
    public function get_price(): float
    {
        return (float) $this->p['price'];
    }
    public function set_price(string $price): void
    {
        $this->p['price'] = (float) $price;
    }
    public function is_purchasable(): bool
    {
        return true;
    }
    public function is_sold_individually(): bool
    {
        return $this->p['sold_individually'];
    }
    public function managing_stock(): bool
    {
        return null !== $this->p['stock'];
    }
    public function get_stock_managed_by_id(): int
    {
        return $this->p['managed_by'] ?: $this->p['id'];
    }
    public function has_enough_stock(int $qty): bool
    {
        return $this->p['backorders'] || !$this->managing_stock() || $this->p['stock'] >= $qty;
    }
    public function is_in_stock(): bool
    {
        return $this->p['backorders'] || !$this->managing_stock() || $this->p['stock'] > 0;
    }
}

function lexi_add_product(array $props): void
{
    $GLOBALS['lexi_test_products'][$props['id']] = new WC_Product($props);
}
function wc_get_product($id)
{
    return $GLOBALS['lexi_test_products'][(int) $id] ?? false;
}

class WC_Order_Item_Shipping
{
    public float $total = 0.0;
    public function set_method_title(string $v): void
    {
    }
    public function set_method_id(string $v): void
    {
    }
    public function set_total(float $v): void
    {
        $this->total = $v;
    }
}

class WC_Order
{
    public array $meta = array();
    public array $lines = array();
    public array $props = array('status' => 'pending', 'payment_method' => '');
    public float $shipping = 0.0;
    public bool $stock_reduced = false;

    public function __construct(public int $id = 0)
    {
    }
    public function get_id(): int
    {
        return $this->id;
    }
    public function get_order_number(): string
    {
        return (string) $this->id;
    }
    public function get_status(): string
    {
        return $this->props['status'];
    }
    public function add_product(WC_Product $product, int $qty): void
    {
        $this->lines[] = array('product' => $product, 'qty' => $qty);
    }
    public function add_item(WC_Order_Item_Shipping $item): void
    {
        $this->shipping += $item->total;
    }
    public function calculate_totals(bool $taxes = true): void
    {
    }
    public function get_total(): float
    {
        $total = $this->shipping;
        foreach ($this->lines as $line) {
            $total += $line['product']->get_price() * $line['qty'];
        }
        return $total;
    }
    public function get_discount_total(): float
    {
        return 0.0;
    }
    public function get_currency(): string
    {
        return 'SYP';
    }
    public function get_payment_method(): string
    {
        return $this->props['payment_method'];
    }
    public function get_meta(string $key)
    {
        return $this->meta[$key] ?? '';
    }
    public function update_meta_data(string $key, $value): void
    {
        $this->meta[$key] = $value;
    }
    public array $notes = array();
    public int $payments_completed = 0;
    /** A test hook run inside payment_complete (another worker, a crash). */
    public $during_payment_complete = null;
    public function payment_complete(string $txn = ''): void
    {
        if (is_callable($this->during_payment_complete)) {
            ($this->during_payment_complete)($this);
        }
        $this->payments_completed++;
        $this->props['date_paid'] = time();
        $this->props['status'] = 'processing';
    }
    public function add_order_note(string $note, ...$rest): void
    {
        $this->notes[] = $note;
    }
    public function save(): void
    {
    }
    public function delete(bool $force = false): void
    {
        if ($force) {
            unset($GLOBALS['lexi_test_orders'][$this->id]);
        } else {
            $this->props['status'] = 'trash';
        }
    }
    public function update_status(string $status, string $note = ''): void
    {
        $this->props['status'] = $status;
        if ('processing' === $status) {
            wc_maybe_reduce_stock_levels($this->id);
        }
    }
    public function __call(string $name, array $args)
    {
        if (0 === strpos($name, 'set_')) {
            $this->props[substr($name, 4)] = $args[0];
            return null;
        }
        return $this->props[substr($name, 4)] ?? '';
    }
}

function get_woocommerce_currency(): string
{
    return 'SYP';
}
function wc_create_order(): WC_Order
{
    static $next = 1000;
    $order = new WC_Order(++$next);
    $GLOBALS['lexi_test_orders'][$order->id] = $order;
    return $order;
}
function wc_get_order($id)
{
    return $GLOBALS['lexi_test_orders'][(int) $id] ?? false;
}
function wc_maybe_reduce_stock_levels($id): void
{
    $order = wc_get_order($id);
    if (!$order || $order->stock_reduced) {
        return;
    }
    foreach ($order->lines as $line) {
        if ($line['product']->managing_stock()) {
            $line['product']->p['stock'] -= $line['qty'];
        }
    }
    $order->stock_reduced = true;
}
function wc_maybe_increase_stock_levels($id): void
{
    $order = wc_get_order($id);
    if (!$order || !$order->stock_reduced) {
        return;
    }
    foreach ($order->lines as $line) {
        if ($line['product']->managing_stock()) {
            $line['product']->p['stock'] += $line['qty'];
        }
    }
    $order->stock_reduced = false;
}
function wc_release_stock_for_order($order): void
{
}

class Lexi_Shipping_Cities
{
    public static function get_by_id(int $id): ?array
    {
        return 1 === $id ? array('name' => 'Damascus', 'price' => 10.0, 'is_active' => true) : null;
    }
}
class Lexi_Shipping_Settings
{
    public static function evaluate(float $price, float $before, float $after): array
    {
        return array('rate' => $price, 'free_shipping_applied' => false, 'free_shipping_threshold' => 0.0, 'original_rate' => $price);
    }
}
class Lexi_Merch
{
    public static function resolve_product_prices(WC_Product $product): array
    {
        return array('price' => $product->get_price());
    }
}
class Lexi_Notifications
{
    public static int $admin_cod = 0;
    public static function append_timeline(...$args): void
    {
    }
    public static function notify_admin_new_cod_order(WC_Order $order): void
    {
        self::$admin_cod++;
    }
}

function wc_get_orders(array $args): array
{
    $found = array();
    foreach ($GLOBALS['lexi_test_orders'] as $order) {
        if (isset($args['status']) && !in_array($order->get_status(), (array) $args['status'], true)) {
            continue;
        }
        if (isset($args['payment_method']) && $order->get_payment_method() !== $args['payment_method']) {
            continue;
        }
        $found[] = $order;
    }
    $limit = (int) ($args['limit'] ?? -1);
    return array_slice($found, (int) ($args['offset'] ?? 0), $limit > 0 ? $limit : null);
}


/** Order refunds recorded by the stub, and a switch to make creation fail. */
$GLOBALS['lexi_test_wc_refunds'] = array();
$GLOBALS['lexi_test_wc_refund_fail'] = false;
function wc_create_refund(array $args)
{
    if (!empty($GLOBALS['lexi_test_wc_refund_fail'])) {
        return new WP_Error('refund_failed', 'x');
    }
    $GLOBALS['lexi_test_wc_refunds'][] = $args;
    $id = count($GLOBALS['lexi_test_wc_refunds']);
    return new class($id) {
        public function __construct(private int $id)
        {
        }
        public function get_id(): int
        {
            return $this->id;
        }
    };
}
