<?php
/**
 * Durable webhook inbox and recovery of payments whose outcome is not final.
 *
 * Runs whether or not new electronic payments are enabled.
 *
 * @package Lexi_API
 */

defined('ABSPATH') || exit;

class Lexi_Payment_Reconciliation
{
    public const HOOK = 'lexi_payment_reconcile';
    public const EVENT_HOOK = 'lexi_payment_process_event';
    /** How long an unpaid order waits for a retry before its stock is freed. */
    private const RETRY_WINDOW = 3600;

    public static function register(): void
    {
        add_action(self::HOOK, array(__CLASS__, 'run'));
        add_action(self::EVENT_HOOK, array(__CLASS__, 'process_event'));
        add_action('init', array(__CLASS__, 'schedule'));
    }

    public static function schedule(): void
    {
        if (function_exists('as_has_scheduled_action')) {
            if (!as_has_scheduled_action(self::HOOK)) {
                as_schedule_recurring_action(time() + 300, 300, self::HOOK, array(), 'lexi');
            }
        } elseif (function_exists('wp_next_scheduled') && !wp_next_scheduled(self::HOOK)) {
            wp_schedule_event(time() + 300, 'hourly', self::HOOK);
        }
    }

    /**
     * Store an authenticated event once.
     *
     * @param array{event_uid:string,merchant_bill_number:string} $event
     * @return bool True when the event is safely recorded (new or repeated).
     */
    public static function record(array $event): bool
    {
        $uid = (string) $event['event_uid'];
        $environment = Lexi_ShamCash_Payments::environment();
        $id = Lexi_Payment_Repository::insert('events', array(
            'provider' => Lexi_ShamCash_Payments::PROVIDER,
            'environment' => $environment,
            'event_uid' => $uid,
            'merchant_bill_number' => (string) $event['merchant_bill_number'],
            'received_at' => time(),
        ));

        if ($id <= 0) {
            $existing = Lexi_Payment_Repository::find('events', 'event_uid', $uid);
            return null !== $existing && $existing['environment'] === $environment;
        }

        if (function_exists('as_enqueue_async_action')) {
            as_enqueue_async_action(self::EVENT_HOOK, array($id), 'lexi');
        } else {
            self::process_event($id);
        }

        return true;
    }

    public static function process_event($event_id): void
    {
        $event = Lexi_Payment_Repository::find('events', 'id', (int) $event_id);
        if (null === $event || 'received' !== $event['status']) {
            return;
        }

        $attempt = Lexi_Payment_Repository::find('attempts', 'merchant_bill_number', (string) $event['merchant_bill_number']);
        if (null === $attempt || $attempt['environment'] !== $event['environment']) {
            self::close_event((int) $event['id'], 'rejected', 'unknown_bill');
            return;
        }

        // ShamCash asks to act on the webhook itself and keeps getBillInfo for
        // missed ones. It names no amount: the bill's amount cannot change.
        $parts = explode(':', (string) $event['event_uid']);
        $status = (int) ($parts[1] ?? 0);
        $txn = (int) ($parts[2] ?? 0);
        if (3 === $status || (4 === $status && $txn > 0)) {
            Lexi_ShamCash_Payments::apply_bill($attempt, array(
                'merchant_bill_number' => (string) $attempt['merchant_bill_number'],
                'environment' => (string) $event['environment'],
                'status' => 4 === $status ? 'paid' : 'expired',
                'amount' => (string) $attempt['amount'],
                'currency' => (string) $attempt['currency'],
                'provider_txn_id' => $txn > 0 ? (string) $txn : '',
            ));
            self::close_event((int) $event['id'], 'processed', '');
            return;
        }

        $attempt = Lexi_ShamCash_Payments::refresh($attempt);
        $code = (string) $attempt['error_code'];
        if (in_array($code, array('bill_mismatch', 'amount_mismatch'), true)) {
            self::close_event((int) $event['id'], 'rejected', $code);
            return;
        }
        // Left as received when the provider could not be asked, to be retried.
        if ('' === $code || 'paid' === $attempt['state']) {
            self::close_event((int) $event['id'], 'processed', '');
        }
    }

    public static function run(): void
    {
        global $wpdb;

        Lexi_Payment_Repository::ensure_tables();
        foreach (Lexi_Payment_Repository::all('events', 'status', 'received') as $event) {
            self::process_event((int) $event['id']);
        }
        foreach (Lexi_Payment_Repository::due_attempts(time() - Lexi_ShamCash_Client::BILL_LIFETIME) as $attempt) {
            Lexi_ShamCash_Payments::refresh($attempt);
        }

        self::daily_check();

        $table = Lexi_Payment_Repository::table('attempts');
        $stale = (array) $wpdb->get_results(
            $wpdb->prepare(
                "SELECT order_id FROM {$table}
                 WHERE state IN ('failed','expired','cancelled') AND updated_at <= %d
                 ORDER BY updated_at DESC LIMIT 50",
                time() - self::RETRY_WINDOW
            ),
            ARRAY_A
        );
        foreach ($stale as $row) {
            self::release((int) $row['order_id']);
        }
    }

    /**
     * Compare ShamCash's list of received money with the attempts, once a day,
     * so that a payment whose webhook and lookup both failed is still found.
     */
    public static function daily_check(): void
    {
        if (time() - (int) get_option('lexi_shamcash_last_listing', 0) < 86400
            || !Lexi_ShamCash_Payments::provider()->is_ready()) {
            return;
        }
        $after = 0;
        for ($page = 0; $page < 20; $page++) {
            $result = Lexi_ShamCash_Payments::provider()->list_payments(gmdate('Y-m-d', time() - 3 * 86400), $after);
            if (is_wp_error($result)) {
                return;
            }
            foreach ($result['payments'] as $payment) {
                $attempt = Lexi_Payment_Repository::find('attempts', 'merchant_bill_number', $payment['merchant_bill_number']);
                if (null !== $attempt && 'paid' !== $attempt['state']
                    && $attempt['environment'] === $payment['environment']) {
                    Lexi_ShamCash_Payments::apply_bill($attempt, $payment);
                }
            }
            if (!$result['has_more'] || $result['last_id'] <= $after) {
                break;
            }
            $after = $result['last_id'];
        }
        update_option('lexi_shamcash_last_listing', time());
    }

    /** Cancel an order whose every attempt ended without money. */
    private static function release(int $order_id): void
    {
        $order = wc_get_order($order_id);
        if (!$order instanceof WC_Order || 'pending' !== $order->get_status() || Lexi_Payment_Guard::is_verified($order)) {
            return;
        }
        foreach (Lexi_Payment_Repository::all('attempts', 'order_id', $order_id) as $attempt) {
            if (!in_array($attempt['state'], array('failed', 'expired', 'cancelled'), true)
                || (int) $attempt['updated_at'] > time() - self::RETRY_WINDOW) {
                return;
            }
        }
        $order->update_status('cancelled', 'Electronic payment was not completed.');
    }

    private static function close_event(int $id, string $status, string $code): void
    {
        Lexi_Payment_Repository::update('events', $id, array(
            'status' => $status,
            'error_code' => $code,
            'processed_at' => time(),
        ), array('received'));
    }
}
