<?php
/** A stand-in provider; the real contract is not available. */

class Fake_ShamCash implements Lexi_ShamCash_Provider
{
    public array $bills = array();
    public $create_error = null;
    public string $refund_status = 'succeeded';
    public int $refund_calls = 0;

    public function is_ready(): bool
    {
        return true;
    }
    public function supported_currencies(): array
    {
        return array('SYP');
    }
    public function create_bill(array $bill)
    {
        if ($this->create_error) {
            return new WP_Error($this->create_error, 'x');
        }
        $this->bills[$bill['merchant_bill_number']] = array(
            'merchant_bill_number' => $bill['merchant_bill_number'],
            'environment' => 'staging',
            'status' => 'pending',
            'amount' => $bill['amount'],
            'currency' => $bill['currency'],
            'provider_txn_id' => '',
        );
        return array('provider_ref' => 'r', 'payment_url' => 'https://pay.example/1', 'expires_at' => time() + 600);
    }
    public function get_bill(string $number)
    {
        return $this->bills[$number] ?? new WP_Error('missing', 'x');
    }
    public function parse_webhook(string $raw, array $headers)
    {
        return new WP_Error('bad_signature', 'x');
    }
    public function list_payments(string $from_date, int $after_id)
    {
        $payments = array_values(array_filter($this->bills, fn ($b) => 'paid' === $b['status']));
        return array('payments' => $payments, 'has_more' => false, 'last_id' => 0);
    }
    public function refund(array $refund)
    {
        $this->refund_calls++;
        return array('status' => $this->refund_status, 'provider_ref' => 'rf');
    }
}

foreach (array(
    'ENV' => 'staging', 'BASE_URL' => 'https://p.example', 'CALLBACK_URL' => 'https://s.example/w',
    'REDIRECT_URL' => 'https://s.example/r', 'AGENT_KEY' => 'test-agent', 'SECRET_KEY' => base64_encode(str_repeat('k', 32)), 'SYP_DIVISOR' => '1', 'TEST_SITE' => 'yes',
) as $name => $value) {
    putenv("SHAMCASH_{$name}={$value}");
}

