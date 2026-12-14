<?php
/**
 * Storage for electronic payment attempts, provider events, refunds and ledger.
 *
 * Additive tables only. Amounts are fixed precision decimals.
 *
 * @package Lexi_API
 */

defined('ABSPATH') || exit;

class Lexi_Payment_Repository
{
    public static function table(string $name): string
    {
        global $wpdb;
        return $wpdb->prefix . 'lexi_payment_' . $name;
    }

    /** File-copy deploys run no activation hook, so create on first use. */
    public static function ensure_tables(): void
    {
        if ('2' !== (string) get_option('lexi_payment_tables_version', '')) {
            self::create_tables();
            update_option('lexi_payment_tables_version', '2');
        }
    }

    public static function create_tables(): void
    {
        global $wpdb;
        require_once ABSPATH . 'wp-admin/includes/upgrade.php';
        $charset = $wpdb->get_charset_collate();

        $attempts = self::table('attempts');
        dbDelta("CREATE TABLE {$attempts} (
            id bigint(20) unsigned NOT NULL AUTO_INCREMENT,
            order_id bigint(20) unsigned NOT NULL,
            merchant_bill_number varchar(64) NOT NULL,
            provider varchar(20) NOT NULL,
            environment varchar(12) NOT NULL,
            provider_txn_id varchar(100) DEFAULT NULL,
            provider_ref varchar(100) NOT NULL DEFAULT '',
            payment_url text,
            amount decimal(20,4) NOT NULL,
            currency varchar(8) NOT NULL,
            state varchar(24) NOT NULL,
            idempotency_key varchar(80) NOT NULL,
            refunded_amount decimal(20,4) NOT NULL DEFAULT 0,
            settlement_ref varchar(100) NOT NULL DEFAULT '',
            order_synced tinyint(1) NOT NULL DEFAULT 0,
            error_code varchar(64) NOT NULL DEFAULT '',
            expires_at bigint(20) NOT NULL DEFAULT 0,
            created_at bigint(20) NOT NULL,
            updated_at bigint(20) NOT NULL,
            PRIMARY KEY  (id),
            UNIQUE KEY bill (merchant_bill_number),
            UNIQUE KEY txn (provider, environment, provider_txn_id),
            UNIQUE KEY idem (idempotency_key),
            KEY order_id (order_id),
            KEY state_updated (state, updated_at)
        ) {$charset};");

        $events = self::table('events');
        dbDelta("CREATE TABLE {$events} (
            id bigint(20) unsigned NOT NULL AUTO_INCREMENT,
            provider varchar(20) NOT NULL,
            environment varchar(12) NOT NULL,
            event_uid varchar(100) NOT NULL,
            merchant_bill_number varchar(64) NOT NULL,
            status varchar(16) NOT NULL DEFAULT 'received',
            error_code varchar(64) NOT NULL DEFAULT '',
            received_at bigint(20) NOT NULL,
            processed_at bigint(20) NOT NULL DEFAULT 0,
            PRIMARY KEY  (id),
            UNIQUE KEY event (provider, environment, event_uid),
            KEY status (status)
        ) {$charset};");

        $refunds = self::table('refunds');
        dbDelta("CREATE TABLE {$refunds} (
            id bigint(20) unsigned NOT NULL AUTO_INCREMENT,
            attempt_id bigint(20) unsigned NOT NULL,
            idempotency_key varchar(80) NOT NULL,
            amount decimal(20,4) NOT NULL,
            reason varchar(255) NOT NULL,
            requested_by bigint(20) unsigned NOT NULL,
            state varchar(16) NOT NULL,
            provider_ref varchar(100) NOT NULL DEFAULT '',
            created_at bigint(20) NOT NULL,
            updated_at bigint(20) NOT NULL,
            PRIMARY KEY  (id),
            UNIQUE KEY idem (idempotency_key),
            KEY attempt_id (attempt_id)
        ) {$charset};");

        $api_log = self::table('api_log');
        dbDelta("CREATE TABLE {$api_log} (
            id bigint(20) unsigned NOT NULL AUTO_INCREMENT,
            operation varchar(32) NOT NULL,
            environment varchar(12) NOT NULL,
            merchant_bill_number varchar(64) NOT NULL DEFAULT '',
            http_status int(11) NOT NULL DEFAULT 0,
            result_code int(11) NOT NULL DEFAULT 0,
            created_at bigint(20) NOT NULL,
            PRIMARY KEY  (id),
            KEY bill (merchant_bill_number)
        ) {$charset};");

        $ledger = self::table('ledger');
        dbDelta("CREATE TABLE {$ledger} (
            id bigint(20) unsigned NOT NULL AUTO_INCREMENT,
            attempt_id bigint(20) unsigned NOT NULL,
            order_id bigint(20) unsigned NOT NULL,
            entry_type varchar(16) NOT NULL,
            reference varchar(80) NOT NULL,
            amount decimal(20,4) NOT NULL,
            currency varchar(8) NOT NULL,
            created_at bigint(20) NOT NULL,
            PRIMARY KEY  (id),
            UNIQUE KEY entry (attempt_id, entry_type, reference),
            KEY order_id (order_id)
        ) {$charset};");
    }

    /**
     * Insert a row; false when a unique constraint rejects it.
     *
     * @param array<string,mixed> $data Trusted column names, escaped values.
     */
    public static function insert(string $name, array $data): int
    {
        global $wpdb;
        $marks = array();
        $values = array();
        foreach ($data as $value) {
            if (is_int($value)) {
                $marks[] = '%d';
            } else {
                $marks[] = '%s';
            }
            $values[] = $value;
        }
        $table = self::table($name);
        $columns = implode(', ', array_keys($data));
        $sql = $wpdb->prepare("INSERT INTO {$table} ({$columns}) VALUES (" . implode(', ', $marks) . ')', $values);

        return $wpdb->query($sql) ? (int) $wpdb->insert_id : 0;
    }

    /**
     * Update one row, optionally only while it is in one of the given states.
     * The affected row count makes this usable as an atomic claim.
     */
    public static function update(string $name, int $id, array $data, array $from_states = array()): int
    {
        global $wpdb;
        $sets = array();
        $values = array();
        foreach ($data as $column => $value) {
            $sets[] = $column . (is_int($value) ? ' = %d' : ' = %s');
            $values[] = $value;
        }
        $sql = 'UPDATE ' . self::table($name) . ' SET ' . implode(', ', $sets) . ' WHERE id = %d';
        $values[] = $id;
        if (!empty($from_states)) {
            $column = 'events' === $name ? 'status' : 'state';
            $sql .= " AND {$column} IN (" . implode(', ', array_fill(0, count($from_states), '%s')) . ')';
            $values = array_merge($values, $from_states);
        }

        return (int) $wpdb->query($wpdb->prepare($sql, $values));
    }

    /** @return array<string,mixed>|null */
    public static function find(string $name, string $column, $value): ?array
    {
        global $wpdb;
        $mark = is_int($value) ? '%d' : '%s';
        $table = self::table($name);
        $row = $wpdb->get_row(
            $wpdb->prepare("SELECT * FROM {$table} WHERE {$column} = {$mark} ORDER BY id DESC LIMIT 1", $value),
            ARRAY_A
        );

        return is_array($row) ? $row : null;
    }

    /** @return array<int,array<string,mixed>> */
    public static function all(string $name, string $column, $value): array
    {
        global $wpdb;
        $mark = is_int($value) ? '%d' : '%s';
        $table = self::table($name);

        return (array) $wpdb->get_results(
            $wpdb->prepare("SELECT * FROM {$table} WHERE {$column} = {$mark} ORDER BY id ASC LIMIT 200", $value),
            ARRAY_A
        );
    }

    /** Attempts that still need an answer from the provider or the order. */
    public static function due_attempts(int $older_than, int $limit = 20): array
    {
        global $wpdb;
        $table = self::table('attempts');

        return (array) $wpdb->get_results(
            $wpdb->prepare(
                "SELECT * FROM {$table}
                 WHERE (state IN ('created','pending','unknown') AND updated_at <= %d)
                    OR (state = 'paid' AND order_synced = 0)
                 ORDER BY updated_at ASC LIMIT %d",
                $older_than,
                $limit
            ),
            ARRAY_A
        );
    }
}
