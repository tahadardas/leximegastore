<?php
/**
 * Electronic ShamCash payment engine: availability, bills, state changes and
 * refunds. Money is only marked received after the provider's own bill status
 * matches the attempt's bill number, environment, amount and currency.
 *
 * @package Lexi_API
 */

defined('ABSPATH') || exit;

class Lexi_ShamCash_Payments
{
    public const PROVIDER = 'shamcash';
    public const OPTION_ENABLED = 'lexi_shamcash_electronic_enabled';
    public const META_ATTEMPT = '_lexi_payment_attempt_id';
    /** Disclosed commission, recorded apart from the customer amount. */
    public const COMMISSION_RATE = 0.005;

    private const OPEN = array('created', 'pending', 'unknown');
    private const UNPAID = array('created', 'pending', 'unknown', 'failed', 'expired', 'cancelled');
    private const FALLBACK_EXPIRY = 1800;

    private static ?Lexi_ShamCash_Provider $provider = null;

    public static function provider(): Lexi_ShamCash_Provider
    {
        if (null === self::$provider) {
            self::$provider = new Lexi_ShamCash_Unavailable_Client();
        }
        return self::$provider;
    }

    public static function set_provider(?Lexi_ShamCash_Provider $provider): void
    {
        self::$provider = $provider;
    }

    /** From wp-config.php constants or the server environment; never stored in the database. */
    public static function config(string $name): string
    {
        $key = 'SHAMCASH_' . $name;
        if (defined($key)) {
            return trim((string) constant($key));
        }
        $value = getenv($key);
        return false === $value ? '' : trim($value);
    }

    public static function environment(): string
    {
        $env = strtolower(self::config('ENV'));
        return in_array($env, array('staging', 'production'), true) ? $env : '';
    }

    /** @return string[] Names of the problems, safe to show to an administrator. */
    public static function problems(): array
    {
        $problems = array();
        if ('' === self::environment()) {
            $problems[] = 'SHAMCASH_ENV must be staging or production';
        }
        foreach (array('BASE_URL', 'CALLBACK_URL', 'REDIRECT_URL') as $name) {
            if (0 !== stripos(self::config($name), 'https://')) {
                $problems[] = "SHAMCASH_{$name} must be an https URL";
            }
        }
        foreach (array('AGENT_KEY', 'SECRET_KEY') as $name) {
            if ('' === self::config($name)) {
                $problems[] = "SHAMCASH_{$name} is missing";
            }
        }
        if (!self::provider()->is_contract_verified()) {
            $problems[] = 'The provider client is not implemented (official contract not reviewed)';
        }
        return $problems;
    }

    /** Whether a new payment may be offered. Existing payments are handled regardless. */
    public static function is_available(string $currency): bool
    {
        return 'yes' === (string) get_option(self::OPTION_ENABLED, 'no')
            && empty(self::problems())
            && in_array(strtoupper($currency), self::provider()->supported_currencies(), true);
    }

    /**
     * Open a bill for an unpaid order, or return the one still in progress.
     *
     * @return array<string,mixed>|WP_Error Attempt row.
     */
    public static function start_attempt(WC_Order $order)
    {
        if (Lexi_Payment_Guard::is_verified($order)) {
            return new WP_Error('payment_already_completed', 'This order is already paid.');
        }
        Lexi_Payment_Repository::ensure_tables();
        $attempts = Lexi_Payment_Repository::all('attempts', 'order_id', (int) $order->get_id());
        foreach ($attempts as $attempt) {
            if (in_array($attempt['state'], self::OPEN, true)) {
                return $attempt;
            }
        }
        if (!self::is_available((string) $order->get_currency())) {
            return new WP_Error('payment_not_available', 'Electronic payment is not available.');
        }
        if (in_array($order->get_status(), array('cancelled', 'refunded', 'trash'), true)) {
            return new WP_Error('order_closed', 'This order is closed.');
        }

        // The unique bill number lets only one concurrent request create it.
        $bill_number = sprintf('LX%d-%d', (int) $order->get_id(), count($attempts) + 1);
        $now = time();
        $id = Lexi_Payment_Repository::insert('attempts', array(
            'order_id' => (int) $order->get_id(),
            'merchant_bill_number' => $bill_number,
            'provider' => self::PROVIDER,
            'environment' => self::environment(),
            'amount' => self::money((float) $order->get_total()),
            'currency' => strtoupper((string) $order->get_currency()),
            'state' => 'created',
            'idempotency_key' => 'bill:' . $bill_number,
            'created_at' => $now,
            'updated_at' => $now,
        ));
        if ($id <= 0) {
            return new WP_Error('payment_in_progress', 'A payment is already being prepared.');
        }
        $order->update_meta_data(self::META_ATTEMPT, $id);
        $order->update_meta_data(Lexi_Payment_Guard::META_STATE, 'created');
        $order->save();

        $result = self::provider()->create_bill(array(
            'merchant_bill_number' => $bill_number,
            'amount' => self::money((float) $order->get_total()),
            'currency' => strtoupper((string) $order->get_currency()),
            'redirect_url' => self::config('REDIRECT_URL'),
            'callback_url' => self::config('CALLBACK_URL'),
        ));

        if (is_wp_error($result)) {
            // Only an explicit rejection proves that no bill exists.
            $state = 'shamcash_rejected' === $result->get_error_code() ? 'failed' : 'unknown';
            self::move($id, $order, $state, array('created'), array('error_code' => (string) $result->get_error_code()));
        } else {
            self::move($id, $order, 'pending', array('created'), array(
                'provider_ref' => (string) $result['provider_ref'],
                'payment_url' => (string) $result['payment_url'],
                'expires_at' => (int) ($result['expires_at'] ?: $now + self::FALLBACK_EXPIRY),
            ));
        }

        return (array) Lexi_Payment_Repository::find('attempts', 'id', $id);
    }

    /** Ask the provider about an attempt and apply the answer. */
    public static function refresh(array $attempt): array
    {
        if ('paid' === $attempt['state']) {
            self::settle($attempt);
        } elseif (in_array($attempt['state'], self::UNPAID, true)) {
            $bill = self::provider()->get_bill((string) $attempt['merchant_bill_number']);
            if (is_wp_error($bill)) {
                Lexi_Payment_Repository::update('attempts', (int) $attempt['id'], array(
                    'error_code' => (string) $bill->get_error_code(),
                    'updated_at' => time(),
                ));
            } else {
                Lexi_Payment_Repository::update('attempts', (int) $attempt['id'], array('error_code' => ''));
                self::apply_bill($attempt, $bill);
            }
        }

        return (array) Lexi_Payment_Repository::find('attempts', 'id', (int) $attempt['id']);
    }

    /** @param array<string,string> $bill Provider status, as returned by get_bill(). */
    public static function apply_bill(array $attempt, array $bill): void
    {
        $id = (int) $attempt['id'];
        $order = wc_get_order((int) $attempt['order_id']);
        if (!$order instanceof WC_Order) {
            return;
        }

        if (
            (string) ($bill['merchant_bill_number'] ?? '') !== $attempt['merchant_bill_number']
            || (string) ($bill['environment'] ?? '') !== $attempt['environment']
        ) {
            self::reject($id, $order, 'bill_mismatch');
            return;
        }

        $status = (string) ($bill['status'] ?? 'unknown');
        if ('paid' === $status) {
            if (
                self::units($bill['amount'] ?? '') !== self::units($attempt['amount'])
                || strtoupper((string) ($bill['currency'] ?? '')) !== $attempt['currency']
            ) {
                self::reject($id, $order, 'amount_mismatch');
                return;
            }
            $extra = array();
            if ('' !== (string) ($bill['provider_txn_id'] ?? '')) {
                $extra['provider_txn_id'] = (string) $bill['provider_txn_id'];
            }
            // A late success after expiry or failure is still money received.
            self::move($id, $order, 'paid', self::UNPAID, $extra);
            $fresh = Lexi_Payment_Repository::find('attempts', 'id', $id);
            if (null !== $fresh && 'paid' === $fresh['state']) {
                self::settle($fresh);
            }
            return;
        }

        if (in_array($status, array('failed', 'expired', 'cancelled'), true)) {
            self::move($id, $order, $status, self::OPEN);
        } elseif ('pending' === $status) {
            self::move($id, $order, 'pending', self::OPEN);
        }
    }

    /** Record the money and complete the order exactly once. Safe to repeat. */
    private static function settle(array $attempt): void
    {
        $id = (int) $attempt['id'];
        $order = wc_get_order((int) $attempt['order_id']);
        if (!$order instanceof WC_Order || (int) $attempt['order_synced'] === 1) {
            return;
        }

        $amount = (float) $attempt['amount'];
        self::ledger($attempt, 'payment', (string) $attempt['merchant_bill_number'], self::money($amount));
        self::ledger($attempt, 'fee_estimate', (string) $attempt['merchant_bill_number'], self::money($amount * self::COMMISSION_RATE));

        if (Lexi_Payment_Guard::is_verified($order) && (int) $order->get_meta(self::META_ATTEMPT) !== $id) {
            $order->add_order_note('Second payment received for bill ' . $attempt['merchant_bill_number'] . '. Refund it.');
        } else {
            $closed = in_array($order->get_status(), array('cancelled', 'trash'), true);
            $order->update_meta_data(self::META_ATTEMPT, $id);
            $order->update_meta_data(Lexi_Payment_Guard::META_VERIFIED, 'yes');
            $order->update_meta_data(Lexi_Payment_Guard::META_STATE, 'paid');
            $order->save();
            if ($closed) {
                $order->add_order_note('Payment arrived after the order was closed. Review it and refund or reopen.');
            } elseif (!$order->get_date_paid()) {
                $order->payment_complete((string) ($attempt['provider_txn_id'] ?: $attempt['merchant_bill_number']));
            }
        }

        Lexi_Payment_Repository::update('attempts', $id, array('order_synced' => 1, 'updated_at' => time()));
    }

    /**
     * @return array<string,mixed>|WP_Error Refund row.
     */
    public static function refund(array $attempt, string $amount, string $reason, string $key, int $user_id)
    {
        $reason = trim($reason);
        $units = self::units($amount);
        if ('' === $reason || strlen($key) < 16 || strlen($key) > 80 || $units <= 0) {
            return new WP_Error('invalid_refund', 'An amount, a reason and an idempotency key are required.');
        }

        $existing = Lexi_Payment_Repository::find('refunds', 'idempotency_key', $key);
        if (null !== $existing) {
            $same = (int) $existing['attempt_id'] === (int) $attempt['id'] && self::units($existing['amount']) === $units;
            return $same ? $existing : new WP_Error('idempotency_conflict', 'This key was used for another refund.');
        }

        if (!self::provider()->is_contract_verified()) {
            return new WP_Error('payment_not_available', 'Refunds are not available.');
        }
        $previous = (string) $attempt['state'];
        if (
            !in_array($previous, array('paid', 'partially_refunded'), true)
            || self::units($attempt['refunded_amount']) + $units > self::units($attempt['amount'])
        ) {
            return new WP_Error('refund_not_allowed', 'This amount cannot be refunded.');
        }

        // Claiming the attempt stops a second refund running beside this one.
        $id = (int) $attempt['id'];
        if (1 !== Lexi_Payment_Repository::update('attempts', $id, array('state' => 'refund_pending', 'updated_at' => time()), array($previous))) {
            return new WP_Error('refund_in_progress', 'Another refund is in progress.');
        }
        $order = wc_get_order((int) $attempt['order_id']);
        $refund_id = Lexi_Payment_Repository::insert('refunds', array(
            'attempt_id' => $id,
            'idempotency_key' => $key,
            'amount' => self::money($units / 10000),
            'reason' => substr($reason, 0, 255),
            'requested_by' => $user_id,
            'state' => 'pending',
            'created_at' => time(),
            'updated_at' => time(),
        ));
        if ($refund_id <= 0 || !$order instanceof WC_Order) {
            Lexi_Payment_Repository::update('attempts', $id, array('state' => $previous), array('refund_pending'));
            return new WP_Error('refund_not_allowed', 'The refund could not be recorded.');
        }
        $order->update_meta_data(Lexi_Payment_Guard::META_STATE, 'refund_pending');
        $order->save();

        $result = self::provider()->refund(array(
            'merchant_bill_number' => (string) $attempt['merchant_bill_number'],
            'provider_txn_id' => (string) $attempt['provider_txn_id'],
            'amount' => self::money($units / 10000),
            'currency' => (string) $attempt['currency'],
            'idempotency_key' => $key,
        ));
        $outcome = is_wp_error($result) ? 'unknown' : (string) $result['status'];

        if ('succeeded' === $outcome) {
            $total = self::units($attempt['refunded_amount']) + $units;
            $state = $total >= self::units($attempt['amount']) ? 'refunded' : 'partially_refunded';
            Lexi_Payment_Repository::update('attempts', $id, array(
                'state' => $state,
                'refunded_amount' => self::money($total / 10000),
                'updated_at' => time(),
            ), array('refund_pending'));
            self::ledger($attempt, 'refund', $key, self::money($units / 10000));
            $order->update_meta_data(Lexi_Payment_Guard::META_STATE, $state);
            $order->save();
            if (function_exists('wc_create_refund')) {
                wc_create_refund(array(
                    'order_id' => (int) $order->get_id(),
                    'amount' => self::money($units / 10000),
                    'reason' => $reason,
                    'refund_payment' => false,
                ));
            }
        } elseif ('failed' === $outcome) {
            Lexi_Payment_Repository::update('attempts', $id, array('state' => $previous), array('refund_pending'));
            $order->update_meta_data(Lexi_Payment_Guard::META_STATE, $previous);
            $order->save();
        } else {
            // The money may have left: stay locked until someone checks.
            $outcome = 'unknown';
            $order->add_order_note('Refund result unknown for bill ' . $attempt['merchant_bill_number'] . '. Check with ShamCash before doing anything else.');
        }

        Lexi_Payment_Repository::update('refunds', $refund_id, array(
            'state' => $outcome,
            'provider_ref' => is_wp_error($result) ? '' : (string) ($result['provider_ref'] ?? ''),
            'updated_at' => time(),
        ));

        return (array) Lexi_Payment_Repository::find('refunds', 'id', $refund_id);
    }

    private static function move(int $id, WC_Order $order, string $state, array $from, array $extra = array()): void
    {
        $changed = Lexi_Payment_Repository::update(
            'attempts',
            $id,
            array_merge($extra, array('state' => $state, 'updated_at' => time())),
            $from
        );
        // The order mirrors its own current attempt, and never loses "paid".
        if ($changed && !Lexi_Payment_Guard::is_verified($order) && (int) $order->get_meta(self::META_ATTEMPT) === $id) {
            $order->update_meta_data(Lexi_Payment_Guard::META_STATE, $state);
            $order->save();
        }
    }

    private static function reject(int $id, WC_Order $order, string $code): void
    {
        self::move($id, $order, 'unknown', self::OPEN, array('error_code' => $code));
        $order->add_order_note('ShamCash response rejected: ' . $code . '. Check this payment manually.');
    }

    private static function ledger(array $attempt, string $type, string $reference, string $amount): void
    {
        // The unique key ignores a repeat of the same entry.
        Lexi_Payment_Repository::insert('ledger', array(
            'attempt_id' => (int) $attempt['id'],
            'order_id' => (int) $attempt['order_id'],
            'entry_type' => $type,
            'reference' => $reference,
            'amount' => $amount,
            'currency' => (string) $attempt['currency'],
            'created_at' => time(),
        ));
    }

    public static function money(float $value): string
    {
        return number_format($value, 4, '.', '');
    }

    /** Integer ten-thousandths, so amounts compare exactly. */
    public static function units($value): int
    {
        return is_numeric($value) ? (int) round((float) $value * 10000) : -1;
    }
}
