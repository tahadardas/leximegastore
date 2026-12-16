<?php
/**
 * Electronic ShamCash payment engine: availability, bills, state changes and
 * refunds. Money is only marked received after the provider's own bill status
 * matches the attempt's bill number, environment, amount and currency.
 *
 * @package Lexi_API
 */

defined('ABSPATH') || exit;

// The provider interface and its fallback share one file with the client.
require_once __DIR__ . '/class-shamcash-client.php';

class Lexi_ShamCash_Payments
{
    public const PROVIDER = 'shamcash';
    public const OPTION_ENABLED = 'lexi_shamcash_electronic_enabled';
    public const META_ATTEMPT = '_lexi_payment_attempt_id';
    /** Disclosed commission, recorded apart from the customer amount. */
    public const COMMISSION_RATE = 0.005;

    private const OPEN = array('created', 'pending', 'unknown');
    private const UNPAID = array('created', 'pending', 'unknown', 'failed', 'expired', 'cancelled');

    private static ?Lexi_ShamCash_Provider $provider = null;

    public static function provider(): Lexi_ShamCash_Provider
    {
        if (null === self::$provider) {
            self::$provider = empty(self::config_problems())
                ? new Lexi_ShamCash_Client(array(
                    'environment' => self::environment(),
                    'base_url' => self::config('BASE_URL'),
                    'agent_key' => self::config('AGENT_KEY'),
                    'secret_key' => self::config('SECRET_KEY'),
                    'syp_divisor' => (int) self::config('SYP_DIVISOR'),
                ))
                : new Lexi_ShamCash_Unavailable_Client();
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
        if (false !== $value) {
            return trim($value);
        }
        // What an administrator saved on the plugin's ShamCash screen.
        return class_exists('Lexi_ShamCash_Settings') ? Lexi_ShamCash_Settings::value($name) : '';
    }

    public static function environment(): string
    {
        $env = strtolower(self::config('ENV'));
        return in_array($env, array('staging', 'production'), true) ? $env : '';
    }

    /** @return string[] What stops the site from talking to ShamCash. */
    private static function config_problems(): array
    {
        $problems = array();
        if ('' === self::environment()) {
            $problems[] = 'اختر الوضع: تجريبي أو إنتاج، واحفظ';
        }
        foreach (array('BASE_URL', 'CALLBACK_URL', 'REDIRECT_URL') as $name) {
            if (0 !== stripos(self::config($name), 'https://')) {
                $problems[] = "الرابط {$name} يجب أن يبدأ بـ https";
            }
        }
        if ('' === self::config('AGENT_KEY')) {
            $problems[] = 'مفتاح الوكيل (Agent Key) غير محفوظ';
        }
        if ('' === Lexi_ShamCash_Crypto::key(self::config('SECRET_KEY'))) {
            $problems[] = 'المفتاح السري (Secret Key) غير محفوظ أو غير صحيح';
        }
        return $problems;
    }

    /** @return string[] Names of the problems, safe to show to an administrator. */
    public static function problems(): array
    {
        $problems = self::config_problems();
        // Old and new pounds differ by 100: never guess which one is expected.
        if (!in_array(self::config('SYP_DIVISOR'), array('1', '100'), true)) {
            $problems[] = 'حدد عملة أسعار المتجر: ليرة جديدة أو قديمة';
        }
        // Staging money is not real: orders paid with it must never ship.
        if ('staging' === self::environment() && 'yes' !== self::config('TEST_SITE')) {
            $problems[] = 'المتجر الحي لا يقبل المفاتيح التجريبية (أموالها غير حقيقية)';
        }
        if ('production' === self::environment() && 'yes' !== self::config('PRODUCTION_APPROVED')) {
            $problems[] = 'أكد موافقة شام كاش على تشغيل الإنتاج';
        }
        // The label alone is not proof: ShamCash's test servers are dev. hosts.
        if ('production' === self::environment() && false !== stripos(self::config('BASE_URL'), '//dev.')) {
            $problems[] = 'رابط الإنتاج هو رابط التجربة (dev): ضع رابط ومفاتيح الإنتاج';
        }
        if (empty($problems) && !self::provider()->is_ready()) {
            $problems[] = 'تعذر تجهيز الاتصال بشام كاش';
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

        $order_units = self::units($order->get_total());
        if ($order_units <= 0) {
            return new WP_Error('invalid_amount', 'The order total cannot be paid electronically.');
        }
        $amount = self::money_from_units($order_units);

        // The unique bill number lets only one concurrent request create it.
        $bill_number = sprintf('LX%d-%d', (int) $order->get_id(), count($attempts) + 1);
        $now = time();
        $id = Lexi_Payment_Repository::insert('attempts', array(
            'order_id' => (int) $order->get_id(),
            'merchant_bill_number' => $bill_number,
            'provider' => self::PROVIDER,
            'environment' => self::environment(),
            'amount' => $amount,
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
            'amount' => $amount,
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
                'expires_at' => (int) $result['expires_at'],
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

    /** How long a worker may hold a settlement or refund before another can take over. */
    private const LEASE = 120;

    /**
     * Record the money and complete the order exactly once. Safe to repeat,
     * safe to run from two workers at the same time, safe to crash in.
     *
     * One worker wins a time-limited lease with a single conditional UPDATE.
     * Every step below is idempotent on its own (unique ledger key, order
     * markers, "already paid" checks), so a worker that dies halfway is
     * simply replaced once its lease runs out, and nothing is repeated.
     * No database transaction is held and no remote call is made inside.
     */
    private static function settle(array $attempt): void
    {
        $id = (int) $attempt['id'];
        $owner = Lexi_Payment_Repository::new_owner();
        if (!Lexi_Payment_Repository::claim('attempts', $id, $owner, self::LEASE, "state = 'paid' AND order_synced = 0")) {
            return;
        }

        // Read again under the lease: another worker may have just finished.
        $attempt = (array) Lexi_Payment_Repository::find('attempts', 'id', $id);
        $order = wc_get_order((int) ($attempt['order_id'] ?? 0));
        if (!$order instanceof WC_Order || (int) $attempt['order_synced'] === 1) {
            Lexi_Payment_Repository::release('attempts', $id, $owner);
            return;
        }

        $units = self::units($attempt['amount']);
        $reference = (string) $attempt['merchant_bill_number'];
        self::ledger($attempt, 'payment', $reference, self::money_from_units($units));
        self::ledger($attempt, 'fee_estimate', $reference, self::money_from_units(self::fee_units($units)));

        $note_key = '_lexi_settle_note_' . $id;
        if (Lexi_Payment_Guard::is_verified($order) && (int) $order->get_meta(self::META_ATTEMPT) !== $id) {
            if ('' === (string) $order->get_meta($note_key)) {
                $order->update_meta_data($note_key, '1');
                $order->save();
                $order->add_order_note('Second payment received for bill ' . $reference . '. Refund it.');
            }
        } else {
            $closed = in_array($order->get_status(), array('cancelled', 'trash'), true);
            $order->update_meta_data(self::META_ATTEMPT, $id);
            $order->update_meta_data(Lexi_Payment_Guard::META_VERIFIED, 'yes');
            $order->update_meta_data(Lexi_Payment_Guard::META_STATE, 'paid');
            $first_note = $closed && '' === (string) $order->get_meta($note_key);
            if ($first_note) {
                $order->update_meta_data($note_key, '1');
            }
            $order->save();
            if ($closed) {
                if ($first_note) {
                    $order->add_order_note('Payment arrived after the order was closed. Review it and refund or reopen.');
                }
            } elseif (!$order->get_date_paid()) {
                $order->payment_complete((string) ($attempt['provider_txn_id'] ?: $reference));
            }
        }

        // Only the lease holder can mark it done. If the lease was lost, the
        // new holder repeats the same idempotent steps and marks it itself.
        Lexi_Payment_Repository::release('attempts', $id, $owner, array('order_synced' => 1, 'updated_at' => time()));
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
        $retry = false;
        if (null !== $existing) {
            $same = (int) $existing['attempt_id'] === (int) $attempt['id'] && self::units($existing['amount']) === $units;
            if (!$same) {
                return new WP_Error('idempotency_conflict', 'This key was used for another refund.');
            }
            if ('succeeded' === $existing['state']) {
                // Answered before: only make sure it reached the attempt and
                // the order (a crash or a failed WooCommerce write can leave it behind).
                self::finish_refund((int) $existing['id']);
                return (array) Lexi_Payment_Repository::find('refunds', 'id', (int) $existing['id']);
            }
            // The same key goes to ShamCash again only for a refund whose
            // answer was lost, and only by the worker that wins the lease
            // below. ShamCash returns the first result for a repeated key.
            $retry = 'unknown' === $existing['state'] && 'refund_pending' === $attempt['state'];
            if (!$retry) {
                return $existing;
            }
        }

        if (!self::provider()->is_ready()) {
            return new WP_Error('payment_not_available', 'Refunds are not available.');
        }
        $id = (int) $attempt['id'];
        $order = wc_get_order((int) $attempt['order_id']);
        if (!$order instanceof WC_Order) {
            return new WP_Error('refund_not_allowed', 'The order no longer exists.');
        }

        $owner = Lexi_Payment_Repository::new_owner();
        if ($retry) {
            $refund_id = (int) $existing['id'];
            if (!Lexi_Payment_Repository::claim('refunds', $refund_id, $owner, self::LEASE, "state = 'unknown'")) {
                return new WP_Error('refund_in_progress', 'This refund is already being processed.');
            }
        } else {
            $previous = (string) $attempt['state'];
            if (
                !in_array($previous, array('paid', 'partially_refunded'), true)
                || self::units($attempt['refunded_amount']) + $units > self::units($attempt['amount'])
            ) {
                return new WP_Error('refund_not_allowed', 'This amount cannot be refunded.');
            }
            // Claiming the attempt stops a second refund running beside this one.
            if (1 !== Lexi_Payment_Repository::update('attempts', $id, array('state' => 'refund_pending', 'updated_at' => time()), array($previous))) {
                return new WP_Error('refund_in_progress', 'Another refund is in progress.');
            }
            $refund_id = Lexi_Payment_Repository::insert('refunds', array(
                'attempt_id' => $id,
                'idempotency_key' => $key,
                'amount' => self::money_from_units($units),
                'reason' => substr($reason, 0, 255),
                'requested_by' => $user_id,
                'state' => 'pending',
                'claim_owner' => $owner,
                'claim_until' => time() + self::LEASE,
                'created_at' => time(),
                'updated_at' => time(),
            ));
            if ($refund_id <= 0) {
                Lexi_Payment_Repository::update('attempts', $id, array('state' => $previous), array('refund_pending'));
                return new WP_Error('refund_not_allowed', 'The refund could not be recorded.');
            }
        }
        $order->update_meta_data(Lexi_Payment_Guard::META_STATE, 'refund_pending');
        $order->save();

        $result = self::provider()->refund(array(
            'merchant_bill_number' => (string) $attempt['merchant_bill_number'],
            'provider_txn_id' => (string) $attempt['provider_txn_id'],
            'amount' => self::money_from_units($units),
            'currency' => (string) $attempt['currency'],
            'idempotency_key' => $key,
        ));
        $outcome = is_wp_error($result) ? 'unknown' : (string) $result['status'];
        $provider_ref = is_wp_error($result) ? '' : (string) ($result['provider_ref'] ?? '');

        if ('succeeded' === $outcome) {
            // Exactly one caller flips the refund to succeeded; it then
            // carries the result into the attempt and the order, and anyone
            // who repeats those steps later finds them already done.
            Lexi_Payment_Repository::update('refunds', $refund_id, array(
                'state' => 'succeeded',
                'provider_ref' => $provider_ref,
                'updated_at' => time(),
            ), array('pending', 'unknown'));
            Lexi_Payment_Repository::release('refunds', $refund_id, $owner);
            self::finish_refund($refund_id);
        } elseif ('failed' === $outcome) {
            Lexi_Payment_Repository::update('refunds', $refund_id, array('state' => 'failed', 'updated_at' => time()), array('pending', 'unknown'));
            Lexi_Payment_Repository::release('refunds', $refund_id, $owner);
            $back = self::units($attempt['refunded_amount']) > 0 ? 'partially_refunded' : 'paid';
            Lexi_Payment_Repository::update('attempts', $id, array('state' => $back), array('refund_pending'));
            $order->update_meta_data(Lexi_Payment_Guard::META_STATE, $back);
            $order->save();
        } else {
            // The money may have left: stay locked until it is resolved.
            Lexi_Payment_Repository::update('refunds', $refund_id, array(
                'state' => 'unknown',
                'updated_at' => time(),
            ), array('pending', 'unknown'));
            Lexi_Payment_Repository::release('refunds', $refund_id, $owner);
            if (!$retry) {
                $order->add_order_note('Refund result unknown for bill ' . $attempt['merchant_bill_number'] . '. It will be re-checked with the same key; do not refund again by hand.');
            }
        }

        return (array) Lexi_Payment_Repository::find('refunds', 'id', $refund_id);
    }

    /**
     * Carry an answered refund into the attempt and the WooCommerce order.
     * Idempotent: the totals are rebuilt from the succeeded refunds, the
     * ledger key is unique, and the order refund is created once per
     * provider refund, recorded on the refund row itself.
     */
    public static function finish_refund(int $refund_id): bool
    {
        $refund = Lexi_Payment_Repository::find('refunds', 'id', $refund_id);
        if (null === $refund || 'succeeded' !== $refund['state']) {
            return false;
        }
        $attempt = Lexi_Payment_Repository::find('attempts', 'id', (int) $refund['attempt_id']);
        if (null === $attempt) {
            return false;
        }
        $owner = Lexi_Payment_Repository::new_owner();
        if (!Lexi_Payment_Repository::claim('refunds', $refund_id, $owner, self::LEASE, "state = 'succeeded'")) {
            return false;
        }

        $total = 0;
        foreach (Lexi_Payment_Repository::all('refunds', 'attempt_id', (int) $attempt['id']) as $row) {
            if ('succeeded' === $row['state']) {
                $total += self::units($row['amount']);
            }
        }
        $state = $total >= self::units($attempt['amount']) ? 'refunded' : 'partially_refunded';
        Lexi_Payment_Repository::update('attempts', (int) $attempt['id'], array(
            'refunded_amount' => self::money_from_units($total),
            'updated_at' => time(),
        ));
        // The attempt leaves refund_pending only when no refund is still open.
        $open = 0;
        foreach (Lexi_Payment_Repository::all('refunds', 'attempt_id', (int) $attempt['id']) as $row) {
            if (in_array($row['state'], array('pending', 'unknown'), true)) {
                $open++;
            }
        }
        if (0 === $open) {
            Lexi_Payment_Repository::update('attempts', (int) $attempt['id'], array('state' => $state), array('refund_pending'));
        }
        self::ledger($attempt, 'refund', (string) $refund['idempotency_key'], (string) $refund['amount']);

        $order = wc_get_order((int) $attempt['order_id']);
        $synced = true;
        if ($order instanceof WC_Order && 0 === (int) $refund['wc_refund_id']) {
            $made = function_exists('wc_create_refund')
                ? wc_create_refund(array(
                    'order_id' => (int) $order->get_id(),
                    'amount' => (string) $refund['amount'],
                    'reason' => (string) $refund['reason'],
                    'refund_payment' => false,
                ))
                : null;
            if (is_object($made) && !is_wp_error($made) && method_exists($made, 'get_id') && (int) $made->get_id() > 0) {
                Lexi_Payment_Repository::update('refunds', $refund_id, array('wc_refund_id' => (int) $made->get_id(), 'wc_synced' => 1));
                // The customer is told once, as the terms require.
                $order->add_order_note(sprintf(
                    'تم استرداد مبلغ %s %s من دفعتك عبر شام كاش.',
                    number_format(self::units($refund['amount']) / 10000, 2),
                    (string) $attempt['currency']
                ), 1);
                $order->update_meta_data(Lexi_Payment_Guard::META_STATE, 0 === $open ? $state : 'refund_pending');
                $order->save();
            } else {
                // Left unsynced and visible: the recovery job retries it.
                $synced = false;
            }
        } elseif (!$order instanceof WC_Order) {
            Lexi_Payment_Repository::update('refunds', $refund_id, array('wc_synced' => 1));
        } else {
            Lexi_Payment_Repository::update('refunds', $refund_id, array('wc_synced' => 1));
        }

        Lexi_Payment_Repository::release('refunds', $refund_id, $owner);
        return $synced;
    }

    /** One pass over refunds that are unanswered or not yet carried over. */
    public static function recover_refunds(): void
    {
        foreach (Lexi_Payment_Repository::due_refunds() as $refund) {
            $attempt = Lexi_Payment_Repository::find('attempts', 'id', (int) $refund['attempt_id']);
            if (null === $attempt) {
                continue;
            }
            if ('succeeded' === $refund['state']) {
                self::finish_refund((int) $refund['id']);
            } elseif ('unknown' === $refund['state'] && 'refund_pending' === $attempt['state']) {
                // Same key, same amount: the provider answers with the first result.
                self::refund($attempt, (string) $refund['amount'], (string) $refund['reason'], (string) $refund['idempotency_key'], (int) $refund['requested_by']);
            }
        }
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

    /** Fixed-point text for an integer number of ten-thousandths. */
    public static function money_from_units(int $units): string
    {
        $sign = $units < 0 ? '-' : '';
        $units = abs($units);

        return sprintf('%s%d.%04d', $sign, intdiv($units, 10000), $units % 10000);
    }

    /** The disclosed commission (0.5 %), rounded half up, in integer units. */
    public static function fee_units(int $units): int
    {
        return intdiv($units * 5 + 500, 1000);
    }

    /**
     * Integer ten-thousandths, so amounts compare exactly. Text is parsed
     * digit by digit; no floating point is involved. Anything that is not a
     * plain non-negative decimal, or carries more than four meaningful
     * decimals, is rejected as -1.
     */
    public static function units($value): int
    {
        if (is_int($value)) {
            return $value >= 0 ? $value * 10000 : -1;
        }
        if (is_float($value)) {
            $value = number_format($value, 4, '.', '');
        }
        $text = trim((string) $value);
        if (!preg_match('/^(\d{1,14})(?:\.(\d+))?$/', $text, $m)) {
            return -1;
        }
        $fraction = $m[2] ?? '';
        if (strlen($fraction) > 4) {
            if ('' !== trim(substr($fraction, 4), '0')) {
                return -1;
            }
            $fraction = substr($fraction, 0, 4);
        }

        return (int) $m[1] * 10000 + (int) str_pad($fraction, 4, '0');
    }
}
