<?php
/**
 * Boundary between the payment engine and the ShamCash e-payment API.
 *
 * Follows ShamCash "Electronic Payment" API document version 1.0.0
 * (https://shamcash.sy/sc-epay-doc.pdf). Confirm on ShamCash staging
 * (wp/tools/shamcash_check.php) before production.
 *
 * @package Lexi_API
 */

defined('ABSPATH') || exit;

interface Lexi_ShamCash_Provider
{
    /** Configured well enough to talk to the provider. */
    public function is_ready(): bool;

    /** @return string[] Store currency codes the provider accepts. */
    public function supported_currencies(): array;

    /**
     * @param array{merchant_bill_number:string,amount:string,currency:string,redirect_url:string,callback_url:string} $bill
     * @return array{provider_ref:string,payment_url:string,expires_at:int}|WP_Error
     */
    public function create_bill(array $bill);

    /**
     * The authoritative status of a bill, with the amount in store units.
     *
     * @return array{merchant_bill_number:string,environment:string,status:string,amount:string,currency:string,provider_txn_id:string}|WP_Error
     *         status is pending, paid, failed, expired, cancelled or unknown.
     */
    public function get_bill(string $merchant_bill_number);

    /**
     * Authenticate a webhook. The event_uid is "bill:statusId:tranId".
     *
     * @return array{event_uid:string,merchant_bill_number:string}|WP_Error
     */
    public function parse_webhook(string $raw_body, array $headers);

    /**
     * @param array{merchant_bill_number:string,provider_txn_id:string,amount:string,currency:string,idempotency_key:string} $refund
     * @return array{status:string,provider_ref:string}|WP_Error status is succeeded, failed or unknown.
     */
    public function refund(array $refund);

    /**
     * One page of money received, for daily reconciliation.
     *
     * @return array{payments:array<int,array<string,string>>,has_more:bool,last_id:int}|WP_Error
     *         Each payment has the shape get_bill() returns.
     */
    public function list_payments(string $from_date, int $after_id);
}

class Lexi_ShamCash_Unavailable_Client implements Lexi_ShamCash_Provider
{
    public function is_ready(): bool
    {
        return false;
    }

    public function supported_currencies(): array
    {
        return array();
    }

    public function create_bill(array $bill)
    {
        return self::refuse();
    }

    public function get_bill(string $merchant_bill_number)
    {
        return self::refuse();
    }

    public function parse_webhook(string $raw_body, array $headers)
    {
        return self::refuse();
    }

    public function refund(array $refund)
    {
        return self::refuse();
    }

    public function list_payments(string $from_date, int $after_id)
    {
        return self::refuse();
    }

    private static function refuse(): WP_Error
    {
        return new WP_Error('shamcash_not_configured', 'ShamCash is not configured.');
    }
}

class Lexi_ShamCash_Client implements Lexi_ShamCash_Provider
{
    /** A bill that is not paid in this time expires at ShamCash. */
    public const BILL_LIFETIME = 600;

    private const SUCCESS = 2500;
    private const BILL_NOT_FOUND = 1703;
    private const BILL_EXISTS = 1704;
    /** The provider answered that nothing was done. */
    private const REJECTIONS = array(1304, 1322, 1700, 1701, 1702, 1705, 1706, 1707, 1708);
    private const CURRENCIES = array('USD' => 1, 'SYP' => 2);
    private const STATUSES = array(
        1 => 'pending',
        2 => 'cancelled', // fully refunded: nothing was kept
        3 => 'expired',
        4 => 'paid',
        5 => 'paid', // partly refunded
    );
    private const SKEW = 30;

    private array $config;
    private string $key;
    /** @var callable(string,string):(array{status:int,body:string}|null) */
    private $transport;

    /**
     * @param array{environment:string,base_url:string,agent_key:string,secret_key:string,syp_divisor:int} $config
     * @param callable|null $transport POSTs a JSON body; null when no reply arrived.
     */
    public function __construct(array $config, ?callable $transport = null)
    {
        $this->config = $config;
        $this->key = Lexi_ShamCash_Crypto::key($config['secret_key']);
        $this->transport = $transport ?? array(__CLASS__, 'http');
    }

    public function is_ready(): bool
    {
        return '' !== $this->key;
    }

    public function supported_currencies(): array
    {
        // Syrian pounds only once the unit the provider expects is stated.
        return $this->divisor('SYP') > 0 ? array('USD', 'SYP') : array('USD');
    }

    public function create_bill(array $bill)
    {
        $currency = (string) $bill['currency'];
        $amount = $this->to_provider((string) $bill['amount'], $currency);
        if (null === $amount) {
            return new WP_Error('shamcash_rejected', 'The amount cannot be billed in this currency.');
        }

        $data = $this->call('createBill', array(
            'billNo' => (string) $bill['merchant_bill_number'],
            'amount' => $amount,
            'currencyId' => self::CURRENCIES[$currency],
            'callbackUrl' => (string) $bill['callback_url'],
            'redirectUrl' => (string) $bill['redirect_url'],
            'note' => 'Lexi Mega Store ' . $bill['merchant_bill_number'],
        ));

        // An earlier reply was lost: take the bill, but only if it matches.
        if (is_wp_error($data) && 'shamcash_bill_exists' === $data->get_error_code()) {
            $data = $this->call('getBillInfo', array('billNo' => (string) $bill['merchant_bill_number']));
            if (
                !is_wp_error($data)
                && (1 !== (int) ($data['statusId'] ?? 0) || (float) ($data['amount'] ?? 0) !== (float) $amount
                    || self::CURRENCIES[$currency] !== (int) ($data['currencyId'] ?? 0))
            ) {
                return new WP_Error('shamcash_bill_conflict', 'This bill number is already used.');
            }
        }
        if (is_wp_error($data)) {
            return $data;
        }
        if (0 !== stripos((string) ($data['paymentUrl'] ?? ''), 'https://')) {
            return new WP_Error('shamcash_bad_response', 'No payment page was returned.');
        }

        return array(
            'provider_ref' => (string) ($data['tranId'] ?? ''),
            'payment_url' => (string) $data['paymentUrl'],
            'expires_at' => time() + self::BILL_LIFETIME,
        );
    }

    public function get_bill(string $merchant_bill_number)
    {
        $data = $this->call('getBillInfo', array('billNo' => $merchant_bill_number));
        if (is_wp_error($data)) {
            // Asked only after the bill's lifetime: it was never created.
            if ('shamcash_bill_not_found' === $data->get_error_code()) {
                return array(
                    'merchant_bill_number' => $merchant_bill_number,
                    'environment' => $this->config['environment'],
                    'status' => 'failed',
                    'amount' => '0',
                    'currency' => '',
                    'provider_txn_id' => '',
                );
            }
            return $data;
        }

        return $this->bill($data, self::STATUSES[(int) ($data['statusId'] ?? 0)] ?? 'unknown');
    }

    public function list_payments(string $from_date, int $after_id)
    {
        $data = $this->call('getTransactions', array('fromDate' => $from_date, 'afterTranId' => $after_id, 'limit' => 500));
        if (is_wp_error($data)) {
            return $data;
        }
        $payments = array();
        foreach ((array) ($data['list'] ?? array()) as $row) {
            // 1 is a payment, 2 a refund.
            if (1 === (int) ($row['tranTypeId'] ?? 0)) {
                $payments[] = $this->bill((array) $row, 'paid');
            }
        }

        return array(
            'payments' => $payments,
            'has_more' => true === ($data['hasMore'] ?? null),
            'last_id' => (int) ($data['lastReturnedTranId'] ?? 0),
        );
    }

    /** A bill or transaction of the API, with the amount in store units. */
    private function bill(array $data, string $status): array
    {
        $currency = (string) array_search((int) ($data['currencyId'] ?? 0), self::CURRENCIES, true);
        $divisor = $this->divisor($currency);

        return array(
            'merchant_bill_number' => (string) ($data['billNo'] ?? ''),
            // The reply names none: the configured base URL decides it.
            'environment' => $this->config['environment'],
            'status' => $status,
            'amount' => number_format((float) ($data['amount'] ?? 0) * max(1, $divisor), 4, '.', ''),
            'currency' => $currency,
            'provider_txn_id' => (string) ($data['tranId'] ?? ''),
        );
    }

    public function parse_webhook(string $raw_body, array $headers)
    {
        $envelope = json_decode($raw_body, true);
        $token = is_array($envelope) ? (string) ($envelope['encData'] ?? '') : '';
        $plain = '' === $token ? null : Lexi_ShamCash_Crypto::decrypt($token, $this->key);
        $event = null === $plain ? null : json_decode($plain, true);
        $bill = is_array($event) ? (string) ($event['billNo'] ?? '') : '';
        if ('' === $bill) {
            return new WP_Error('shamcash_bad_webhook', 'The webhook could not be read.');
        }
        $now = time();
        if ((int) ($event['iat'] ?? 0) > $now + self::SKEW || $now > (int) ($event['exp'] ?? 0) + self::SKEW) {
            return new WP_Error('shamcash_bad_webhook', 'The webhook has expired.');
        }

        return array(
            'event_uid' => $bill . ':' . (int) ($event['statusId'] ?? 0) . ':' . (int) ($event['tranId'] ?? 0),
            'merchant_bill_number' => $bill,
        );
    }

    public function refund(array $refund)
    {
        $amount = $this->to_provider((string) $refund['amount'], (string) $refund['currency']);
        if (null === $amount) {
            return array('status' => 'failed', 'provider_ref' => '');
        }
        $data = $this->call('refundBill', array(
            'billNo' => (string) $refund['merchant_bill_number'],
            'amount' => $amount,
            'idempotencyKey' => (string) $refund['idempotency_key'],
        ));
        if (is_wp_error($data)) {
            return in_array($data->get_error_code(), array('shamcash_rejected', 'shamcash_bill_not_found'), true)
                ? array('status' => 'failed', 'provider_ref' => '')
                : $data;
        }

        return array('status' => 'succeeded', 'provider_ref' => (string) ($data['tranId'] ?? ''));
    }

    private function divisor(string $currency): int
    {
        if ('USD' === $currency) {
            return 1;
        }
        return 'SYP' === $currency ? (int) $this->config['syp_divisor'] : 0;
    }

    /** Store amount to the provider's unit, or null when it would not be exact. */
    private function to_provider(string $amount, string $currency): ?string
    {
        $divisor = $this->divisor($currency);
        if ($divisor <= 0) {
            return null;
        }
        $converted = (float) $amount / $divisor;
        $rounded = round($converted, 2);
        if ($rounded < 0.01 || abs($rounded - $converted) > 0.000001) {
            return null;
        }

        return number_format($rounded, 2, '.', '');
    }

    /** @return array<string,mixed>|WP_Error The response data object. */
    private function call(string $action, array $payload)
    {
        $payload['iat'] = time();
        $payload['exp'] = $payload['iat'] + 300;
        $json = (string) wp_json_encode($payload, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE);
        // The amount travels as a JSON number with exactly two decimals.
        $json = preg_replace('/"amount":"(\d+\.\d{2})"/', '"amount":$1', $json);

        $response = ($this->transport)(
            rtrim($this->config['base_url'], '/') . '/api/ElectronicPayment/' . $action,
            (string) wp_json_encode(array(
                'encData' => Lexi_ShamCash_Crypto::encrypt($json, $this->key),
                'agentKey' => $this->config['agent_key'],
            ), JSON_UNESCAPED_SLASHES)
        );

        $status = null === $response ? 0 : (int) $response['status'];
        $body = 200 === $status ? json_decode((string) $response['body'], true) : null;
        $result = is_array($body) ? (int) ($body['result'] ?? 0) : 0;
        $this->log($action, (string) ($payload['billNo'] ?? ''), $status, $result);

        if (!is_array($body)) {
            return new WP_Error('shamcash_no_answer', 'ShamCash did not answer.');
        }
        if (self::SUCCESS === $result && true === ($body['succeeded'] ?? null) && is_array($body['data'] ?? null)) {
            return $body['data'];
        }

        $code = 'shamcash_error';
        if (self::BILL_NOT_FOUND === $result) {
            $code = 'shamcash_bill_not_found';
        } elseif (self::BILL_EXISTS === $result) {
            $code = 'shamcash_bill_exists';
        } elseif (in_array($result, self::REJECTIONS, true)) {
            $code = 'shamcash_rejected';
        }

        return new WP_Error($code, 'ShamCash result ' . $result);
    }

    /** Kept with the payment records: the contract requires five years. */
    private function log(string $action, string $bill, int $status, int $result): void
    {
        if (class_exists('Lexi_Payment_Repository')) {
            Lexi_Payment_Repository::insert('api_log', array(
                'operation' => $action,
                'environment' => $this->config['environment'],
                'merchant_bill_number' => $bill,
                'http_status' => $status,
                'result_code' => $result,
                'created_at' => time(),
            ));
        }
    }

    /** @return array{status:int,body:string}|null */
    public static function http(string $url, string $body): ?array
    {
        $response = wp_remote_post($url, array(
            'timeout' => 30,
            'redirection' => 0,
            'sslverify' => true,
            'headers' => array('Content-Type' => 'application/json', 'Accept' => 'application/json'),
            'body' => $body,
        ));
        if (is_wp_error($response)) {
            return null;
        }

        return array(
            'status' => (int) wp_remote_retrieve_response_code($response),
            'body' => (string) wp_remote_retrieve_body($response),
        );
    }
}
