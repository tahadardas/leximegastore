<?php
/**
 * Persistent checkout idempotency registry.
 *
 * One row per (scope, key). The unique index is the concurrency guard: only the
 * request that inserts (or atomically takes over) the row may create an order.
 *
 * @package Lexi_API
 */

defined('ABSPATH') || exit;

class Lexi_Checkout_Idempotency
{
    public const STATE_PROCESSING = 'processing';
    public const STATE_COMPLETED = 'completed';

    /** Longer than any PHP request is allowed to run. */
    private const LOCK_SECONDS = 180;

    private const LEGACY_KEY_PREFIX = 'legacy-';

    public static function table(): string
    {
        global $wpdb;
        return $wpdb->prefix . 'lexi_checkout_idempotency';
    }

    public static function create_table(): void
    {
        global $wpdb;
        $table = self::table();
        $charset = $wpdb->get_charset_collate();

        require_once ABSPATH . 'wp-admin/includes/upgrade.php';
        dbDelta("CREATE TABLE {$table} (
            id bigint(20) unsigned NOT NULL AUTO_INCREMENT,
            scope_hash char(64) NOT NULL,
            key_hash char(64) NOT NULL,
            payload_hash char(64) NOT NULL,
            state varchar(20) NOT NULL DEFAULT 'processing',
            order_id bigint(20) unsigned NOT NULL DEFAULT 0,
            response_body longtext NULL,
            owner varchar(64) NOT NULL DEFAULT '',
            locked_until bigint(20) unsigned NOT NULL DEFAULT 0,
            created_at datetime NOT NULL,
            updated_at datetime NOT NULL,
            PRIMARY KEY  (id),
            UNIQUE KEY scope_key (scope_hash,key_hash),
            KEY order_id (order_id)
        ) ENGINE=InnoDB {$charset};");
    }

    public static function is_valid_key(string $key): bool
    {
        return 1 === preg_match('/^[A-Za-z0-9_\-]{16,128}$/', $key);
    }

    /**
     * The device-held checkout session survives an expired login between two
     * attempts, so it wins over the user id.
     */
    public static function scope(string $session, int $user_id, string $phone): string
    {
        if (self::is_valid_key($session)) {
            return 'session:' . $session;
        }

        return $user_id > 0 ? 'user:' . $user_id : 'phone:' . $phone;
    }

    /**
     * Hash of what the customer is buying. Volatile fields (device token, GPS
     * fix, capture time) are excluded so a genuine retry still matches.
     */
    public static function payload_hash(array $body): string
    {
        $customer = isset($body['customer']) && is_array($body['customer']) ? $body['customer'] : array();
        $address = isset($body['address']) && is_array($body['address']) ? $body['address'] : array();

        $lines = array();
        foreach ((array) ($body['items'] ?? array()) as $item) {
            if (!is_array($item)) {
                continue;
            }
            $key = (int) ($item['product_id'] ?? 0) . ':' . (int) ($item['variation_id'] ?? 0);
            $lines[$key] = ($lines[$key] ?? 0) + (int) ($item['qty'] ?? 1);
        }
        ksort($lines);

        $text = static function ($value): string {
            return trim((string) $value);
        };

        return hash('sha256', (string) json_encode(array(
            'name' => $text($customer['name'] ?? ''),
            'phone' => preg_replace('/\D+/', '', (string) ($customer['phone'] ?? '')),
            'email' => strtolower($text($customer['email'] ?? '')),
            'city_id' => (int) ($address['city_id'] ?? 0),
            'street' => $text($address['street'] ?? ''),
            'notes' => $text($address['notes'] ?? ''),
            'payment_method' => strtolower($text($body['payment_method'] ?? '')),
            'coupon' => strtolower($text($body['coupon'] ?? '')),
            'items' => $lines,
        )));
    }

    /**
     * Reserve a checkout attempt.
     *
     * An empty $key means a client that predates idempotency: identical requests
     * are serialized while one is running, and the row is dropped afterwards so
     * a later identical order is never swallowed.
     *
     * @return array{status:string,id:int,owner:string,order_id:int,response:?array,legacy:bool}
     *         status: new | resume | replay | conflict | in_progress | error
     */
    public static function begin(string $scope, string $key, string $payload_hash): array
    {
        global $wpdb;
        $table = self::table();
        $legacy = '' === $key;
        if ($legacy) {
            $key = self::LEGACY_KEY_PREFIX . $payload_hash;
        }

        $scope_hash = hash('sha256', $scope);
        $key_hash = hash('sha256', $key);
        $owner = bin2hex(random_bytes(16));
        $now = time();
        $stamp = gmdate('Y-m-d H:i:s', $now);

        $result = array(
            'status' => 'error',
            'id' => 0,
            'owner' => $owner,
            'order_id' => 0,
            'response' => null,
            'legacy' => $legacy,
        );

        // Two passes: the row may be released between the insert and the read.
        for ($pass = 0; $pass < 2; $pass++) {
            $inserted = $wpdb->query($wpdb->prepare(
                "INSERT IGNORE INTO {$table}
                    (scope_hash, key_hash, payload_hash, state, owner, locked_until, created_at, updated_at)
                 VALUES (%s, %s, %s, %s, %s, %d, %s, %s)",
                $scope_hash,
                $key_hash,
                $payload_hash,
                self::STATE_PROCESSING,
                $owner,
                $now + self::LOCK_SECONDS,
                $stamp,
                $stamp
            ));
            if (false === $inserted) {
                // Plugin files can be copied over without the dashboard upgrade
                // ever running; create the table rather than refuse checkouts.
                if (0 === $pass) {
                    self::create_table();
                    continue;
                }
                return $result;
            }
            if (1 === (int) $inserted) {
                $result['status'] = 'new';
                $result['id'] = (int) $wpdb->insert_id;
                return $result;
            }

            $row = $wpdb->get_row($wpdb->prepare(
                "SELECT * FROM {$table} WHERE scope_hash = %s AND key_hash = %s",
                $scope_hash,
                $key_hash
            ), ARRAY_A);
            if (!is_array($row)) {
                continue;
            }

            $result['id'] = (int) $row['id'];
            $result['order_id'] = (int) $row['order_id'];

            if (!hash_equals((string) $row['payload_hash'], $payload_hash)) {
                $result['status'] = 'conflict';
                return $result;
            }

            if (self::STATE_COMPLETED === $row['state']) {
                $response = json_decode((string) $row['response_body'], true);
                $result['status'] = 'replay';
                $result['response'] = is_array($response) ? $response : null;
                return $result;
            }

            // Interrupted attempt: only one caller can win the expired lock.
            $taken = $wpdb->query($wpdb->prepare(
                "UPDATE {$table} SET owner = %s, locked_until = %d, updated_at = %s
                 WHERE id = %d AND state = %s AND locked_until < %d",
                $owner,
                $now + self::LOCK_SECONDS,
                $stamp,
                (int) $row['id'],
                self::STATE_PROCESSING,
                $now
            ));
            $result['status'] = 1 === (int) $taken ? 'resume' : 'in_progress';
            return $result;
        }

        return $result;
    }

    public static function bind_order(array $attempt, int $order_id): void
    {
        global $wpdb;
        $table = self::table();
        $wpdb->query($wpdb->prepare(
            "UPDATE {$table} SET order_id = %d, updated_at = %s WHERE id = %d AND owner = %s",
            $order_id,
            gmdate('Y-m-d H:i:s'),
            (int) $attempt['id'],
            (string) $attempt['owner']
        ));
    }

    /**
     * @param array<string,mixed> $response Response data without one-time secrets.
     */
    public static function complete(array $attempt, int $order_id, array $response): void
    {
        if (!empty($attempt['legacy'])) {
            self::release($attempt);
            return;
        }

        global $wpdb;
        $table = self::table();
        $wpdb->query($wpdb->prepare(
            "UPDATE {$table} SET state = %s, order_id = %d, response_body = %s, locked_until = 0, updated_at = %s
             WHERE id = %d AND owner = %s",
            self::STATE_COMPLETED,
            $order_id,
            (string) json_encode($response),
            gmdate('Y-m-d H:i:s'),
            (int) $attempt['id'],
            (string) $attempt['owner']
        ));
    }

    /** Drop an attempt that created no order, so the same key can be retried. */
    public static function release(array $attempt): void
    {
        global $wpdb;
        $table = self::table();
        $wpdb->query($wpdb->prepare(
            "DELETE FROM {$table} WHERE id = %d AND owner = %s AND state = %s",
            (int) $attempt['id'],
            (string) $attempt['owner'],
            self::STATE_PROCESSING
        ));
    }
}
