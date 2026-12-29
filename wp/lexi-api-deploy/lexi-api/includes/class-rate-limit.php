<?php
/**
 * Fixed-window attempt counters for public endpoints.
 *
 * Counters are transients, so they are approximate under heavy concurrency;
 * they exist to stop bulk guessing, not to meter exact quotas.
 *
 * @package Lexi_API
 */

defined('ABSPATH') || exit;

class Lexi_Rate_Limit
{
    /**
     * The visitor's address as the web server reports it. Forwarding headers
     * are whatever the visitor typed, so they are read only when the request
     * came from a local reverse proxy, and then only the entry it appended.
     */
    public static function client_ip(): string
    {
        $remote = trim((string) ($_SERVER['REMOTE_ADDR'] ?? ''));
        $is_public = false !== filter_var($remote, FILTER_VALIDATE_IP, FILTER_FLAG_NO_PRIV_RANGE | FILTER_FLAG_NO_RES_RANGE);
        if (!$is_public) {
            $chain = explode(',', (string) ($_SERVER['HTTP_X_FORWARDED_FOR'] ?? ''));
            $last = trim((string) end($chain));
            if (false !== filter_var($last, FILTER_VALIDATE_IP)) {
                return $last;
            }
        }
        return '' !== $remote ? $remote : 'unknown';
    }

    /** Seconds to wait if the counter is full, otherwise 0. */
    public static function retry_after(string $bucket, string $id, int $limit, int $window): int
    {
        $data = self::read($bucket, $id, $window);
        return $data['count'] >= $limit ? max(1, $data['start'] + $window - time()) : 0;
    }

    public static function add(string $bucket, string $id, int $window): void
    {
        $data = self::read($bucket, $id, $window);
        $data['count']++;
        self::write($bucket, $id, $window, $data);
    }

    /** Counts one attempt unless the counter is full; returns the wait. */
    public static function hit(string $bucket, string $id, int $limit, int $window): int
    {
        $retry = self::retry_after($bucket, $id, $limit, $window);
        if (0 === $retry) {
            self::add($bucket, $id, $window);
        }
        return $retry;
    }

    /** Limits how many different values are asked for; repeats are free. */
    public static function distinct(string $bucket, string $id, string $value, int $limit, int $window): int
    {
        $data = self::read($bucket, $id, $window);
        $hash = md5($value);
        if (in_array($hash, $data['values'], true)) {
            return 0;
        }
        if (count($data['values']) >= $limit) {
            return max(1, $data['start'] + $window - time());
        }
        $data['values'][] = $hash;
        self::write($bucket, $id, $window, $data);
        return 0;
    }

    public static function clear(string $bucket, string $id): void
    {
        delete_transient(self::key($bucket, $id));
    }

    public static function too_many(int $retry_after, string $message = 'تم تجاوز عدد المحاولات. حاول لاحقاً.'): WP_REST_Response
    {
        $response = Lexi_Security::error('rate_limited', $message, 429);
        $response->header('Retry-After', (string) $retry_after);
        return $response;
    }

    private static function key(string $bucket, string $id): string
    {
        return 'lexi_rl_' . md5($bucket . '|' . $id);
    }

    private static function read(string $bucket, string $id, int $window): array
    {
        $data = get_transient(self::key($bucket, $id));
        if (!is_array($data) || time() >= (int) ($data['start'] ?? 0) + $window) {
            return array('start' => time(), 'count' => 0, 'values' => array());
        }
        return $data;
    }

    private static function write(string $bucket, string $id, int $window, array $data): void
    {
        set_transient(self::key($bucket, $id), $data, max(1, $data['start'] + $window - time()));
    }
}
