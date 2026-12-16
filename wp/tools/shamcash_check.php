<?php
/**
 * Confirms the client against ShamCash staging: creates one test bill, reads it back.
 *
 * Needs no WordPress. Run from a machine that can reach ShamCash, with
 * SHAMCASH_BASE_URL, SHAMCASH_AGENT_KEY and SHAMCASH_SECRET_KEY set:
 *
 *   php wp/tools/shamcash_check.php [amount] [USD|SYP]
 *
 * Staging only. Keys are never printed.
 */

if ('cli' !== PHP_SAPI) {
    exit(1);
}
define('ABSPATH', __DIR__);

class WP_Error
{
    public function __construct(private string $code = '', private string $message = '')
    {
    }
    public function get_error_code(): string
    {
        return $this->code;
    }
    public function get_error_message(): string
    {
        return $this->message;
    }
}
function is_wp_error($value): bool
{
    return $value instanceof WP_Error;
}
function wp_json_encode($data, int $options = 0)
{
    return json_encode($data, $options);
}

$includes = __DIR__ . '/../lexi-api-deploy/lexi-api/includes/';
require $includes . 'class-shamcash-crypto.php';
require $includes . 'class-shamcash-client.php';

$base = (string) getenv('SHAMCASH_BASE_URL');
$agent = (string) getenv('SHAMCASH_AGENT_KEY');
$secret = (string) getenv('SHAMCASH_SECRET_KEY');
if (0 !== stripos($base, 'https://') || '' === $agent || '' === Lexi_ShamCash_Crypto::key($secret)) {
    fwrite(STDERR, "Set SHAMCASH_BASE_URL (https), SHAMCASH_AGENT_KEY and SHAMCASH_SECRET_KEY.\n");
    exit(1);
}
if (false === stripos($base, '//dev.')) {
    fwrite(STDERR, "This check creates a bill, so it only runs against a staging (dev.) address.\n");
    exit(1);
}

$transport = function (string $url, string $body): ?array {
    $context = stream_context_create(array('http' => array(
        'method' => 'POST',
        'header' => "Content-Type: application/json\r\nAccept: application/json\r\n",
        'content' => $body,
        'timeout' => 30,
        'ignore_errors' => true,
        'follow_location' => 0,
    )));
    $reply = @file_get_contents($url, false, $context);
    if (false === $reply) {
        return null;
    }
    preg_match('/\s(\d{3})\s/', $http_response_header[0] ?? '', $match);
    echo 'HTTP ' . ($match[1] ?? '?') . "\n";
    return array('status' => (int) ($match[1] ?? 0), 'body' => $reply);
};

// Divisor 1: the amount is sent exactly as typed.
$client = new Lexi_ShamCash_Client(array(
    'environment' => 'staging', 'base_url' => $base, 'agent_key' => $agent,
    'secret_key' => $secret, 'syp_divisor' => 1,
), $transport);
$amount = $argv[1] ?? '1';
$currency = strtoupper($argv[2] ?? 'USD');
$number = 'LXCHECK-' . time();

$bill = $client->create_bill(array(
    'merchant_bill_number' => $number, 'amount' => $amount, 'currency' => $currency,
    'redirect_url' => 'https://example.com/return', 'callback_url' => 'https://example.com/webhook',
));
if (is_wp_error($bill)) {
    fwrite(STDERR, 'createBill failed: ' . $bill->get_error_code() . ' ' . $bill->get_error_message() . "\n");
    exit(1);
}
echo "createBill OK: {$number}\nPayment page: {$bill['payment_url']}\n";

$status = $client->get_bill($number);
if (is_wp_error($status)) {
    fwrite(STDERR, 'getBillInfo failed: ' . $status->get_error_code() . ' ' . $status->get_error_message() . "\n");
    exit(1);
}
echo "getBillInfo OK: {$status['status']} {$status['amount']} {$status['currency']}\n";
