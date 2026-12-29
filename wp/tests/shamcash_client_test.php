<?php
/**
 * ShamCash wire format, against a local stand-in for the API.
 * Passing here does not prove ShamCash accepts it: see wp/tools/shamcash_check.php.
 */

require __DIR__ . '/support/wp_stubs.php';

$includes = __DIR__ . '/../lexi-api-deploy/lexi-api/includes/';
require $includes . 'class-shamcash-crypto.php';
require $includes . 'class-shamcash-client.php';

$secret = base64_encode(str_repeat('k', 32));
$key = Lexi_ShamCash_Crypto::key($secret);

// Encryption.
$token = Lexi_ShamCash_Crypto::encrypt('{"a":1}', $key);
$parts = explode('.', $token);
lexi_check(5 === count($parts) && '' === $parts[1], 'compact form with empty key segment');
lexi_check('{"a":1}' === Lexi_ShamCash_Crypto::decrypt($token, $key), 'round trip');
lexi_check(null === Lexi_ShamCash_Crypto::decrypt($token, str_repeat('x', 32)), 'other key rejected');
$parts[3] = ('A' === $parts[3][0] ? 'B' : 'A') . substr($parts[3], 1);
lexi_check(null === Lexi_ShamCash_Crypto::decrypt(implode('.', $parts), $key), 'tampering rejected');
lexi_check('' === Lexi_ShamCash_Crypto::key('short'), 'unusable secret');

// Stand-in API.
$sent = array();
$replies = array();
$transport = function (string $url, string $body) use (&$sent, &$replies, $key) {
    $envelope = json_decode($body, true);
    $sent[] = array(
        'url' => $url,
        'agent' => $envelope['agentKey'],
        'plain' => Lexi_ShamCash_Crypto::decrypt($envelope['encData'], $key),
    );
    return array_shift($replies);
};
function reply(int $result, ?array $data = null): array
{
    return array('status' => 200, 'body' => json_encode(array('result' => $result, 'succeeded' => 2500 === $result, 'data' => $data)));
}
function client(callable $transport, string $secret, int $divisor): Lexi_ShamCash_Client
{
    return new Lexi_ShamCash_Client(array(
        'environment' => 'staging', 'base_url' => 'https://p.example/services/',
        'agent_key' => 'agent', 'secret_key' => $secret, 'syp_divisor' => $divisor,
    ), $transport);
}
$bill = array(
    'merchant_bill_number' => 'LX5-1', 'amount' => '150000.0000', 'currency' => 'SYP',
    'redirect_url' => 'https://s.example/r', 'callback_url' => 'https://s.example/w',
);
$data = array('billNo' => 'LX5-1', 'paymentUrl' => 'https://pay.example/x', 'statusId' => 1, 'amount' => 1500, 'currencyId' => 2, 'tranId' => null);
$client = client($transport, $secret, 100);

$replies = array(reply(2500, $data));
$made = $client->create_bill($bill);
lexi_check('https://pay.example/x' === $made['payment_url'], 'bill created');
lexi_check('https://p.example/services/api/ElectronicPayment/createBill' === $sent[0]['url'], 'endpoint');
lexi_check('agent' === $sent[0]['agent'], 'agent key in the envelope');
lexi_check(false !== strpos($sent[0]['plain'], '"amount":1500.00,'), 'amount is a number in provider units');
$plain = json_decode($sent[0]['plain'], true);
lexi_check(2 === $plain['currencyId'] && 300 === $plain['exp'] - $plain['iat'], 'currency and token lifetime');

$count = count($sent);
lexi_check('shamcash_rejected' === $client->create_bill(array_merge($bill, array('amount' => '150000.5000')))->get_error_code()
    && count($sent) === $count, 'inexact amount is never sent');
lexi_check(array('USD') === client($transport, $secret, 0)->supported_currencies(), 'no pounds without a stated unit');

// Result codes decide whether a bill may exist.
$replies = array(reply(1701), reply(1000), null);
lexi_check('shamcash_rejected' === $client->create_bill($bill)->get_error_code(), 'rejection');
lexi_check('shamcash_error' === $client->create_bill($bill)->get_error_code(), 'general error stays unknown');
lexi_check('shamcash_no_answer' === $client->create_bill($bill)->get_error_code(), 'no answer stays unknown');

$replies = array(reply(1704), reply(2500, $data));
lexi_check('https://pay.example/x' === $client->create_bill($bill)['payment_url'], 'lost reply recovered');
$replies = array(reply(1704), reply(2500, array_merge($data, array('amount' => 9))));
lexi_check(is_wp_error($client->create_bill($bill)), 'another bill with this number is refused');

// Status.
$replies = array(reply(2500, array_merge($data, array('statusId' => 4, 'tranId' => 77))));
$status = $client->get_bill('LX5-1');
lexi_check('paid' === $status['status'] && '150000.0000' === $status['amount'] && '77' === $status['provider_txn_id'], 'paid, in store units');
$replies = array(reply(1703));
lexi_check('failed' === $client->get_bill('LX5-1')['status'], 'a bill that was never created');

// Webhooks.
$hook = function (array $payload) use ($key) {
    return json_encode(array('encData' => Lexi_ShamCash_Crypto::encrypt(json_encode($payload), $key)));
};
$event = $client->parse_webhook($hook(array('billNo' => 'LX5-1', 'statusId' => 4, 'iat' => time(), 'exp' => time() + 60)), array());
lexi_check('LX5-1:4:0' === $event['event_uid'] && 'LX5-1' === $event['merchant_bill_number'], 'webhook read');
lexi_check(is_wp_error($client->parse_webhook($hook(array('billNo' => 'LX5-1', 'iat' => 1, 'exp' => 2)), array())), 'expired webhook');
lexi_check(is_wp_error($client->parse_webhook('{"billNo":"LX5-1","statusId":4}', array())), 'unencrypted webhook');

// Refunds.
$refund = array('merchant_bill_number' => 'LX5-1', 'provider_txn_id' => '77', 'amount' => '5000.0000', 'currency' => 'SYP', 'idempotency_key' => 'key-0000000000001');
$replies = array(reply(2500, array('tranId' => 90)), reply(1708), null);
lexi_check('succeeded' === $client->refund($refund)['status'], 'refunded');
lexi_check('failed' === $client->refund($refund)['status'], 'over the balance');
lexi_check(is_wp_error($client->refund($refund)), 'no answer is not a failure');

// Listing: payments only.
$row = array('billNo' => 'LX5-1', 'amount' => 1500, 'currencyId' => 2, 'tranId' => 5, 'tranTypeId' => 1);
$replies = array(reply(2500, array('list' => array($row, array_merge($row, array('tranTypeId' => 2))), 'hasMore' => false, 'lastReturnedTranId' => 6)));
$page = $client->list_payments('2026-01-01', 0);
lexi_check(1 === count($page['payments']) && '150000.0000' === $page['payments'][0]['amount'], 'refunds are not payments');
lexi_check(false !== strpos($sent[count($sent) - 1]['url'], '/getTransactions'), 'listing endpoint');

// A fully refunded bill keeps no money.
$replies = array(reply(2500, array_merge($data, array('statusId' => 2))), reply(1703));
lexi_check('cancelled' === $client->get_bill('LX5-1')['status'], 'refunded status');
lexi_check('failed' === $client->refund($refund)['status'], 'refund of a missing bill');

echo 'shamcash_client_test: OK (' . $GLOBALS['lexi_test_checks'] . " checks)\n";
