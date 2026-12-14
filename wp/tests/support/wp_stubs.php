<?php
/**
 * Minimal WordPress stubs with a SQLite-backed $wpdb, for plugin tests that
 * run without a WordPress install. Unique indexes and atomic updates are real.
 */

declare(strict_types=1);

define('ABSPATH', __DIR__ . '/abspath/');
define('MINUTE_IN_SECONDS', 60);
define('HOUR_IN_SECONDS', 3600);
define('DAY_IN_SECONDS', 86400);
define('ARRAY_A', 'ARRAY_A');
define('LEXI_API_NAMESPACE', 'lexi/v1');

$GLOBALS['lexi_test_options'] = array();
$GLOBALS['lexi_test_transients'] = array();
$GLOBALS['lexi_test_user_id'] = 0;

class Lexi_Test_WPDB
{
    public string $prefix = 'wp_';
    public int $insert_id = 0;
    public PDO $pdo;

    public function __construct()
    {
        $this->pdo = new PDO('sqlite::memory:');
        $this->pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    }

    public function get_charset_collate(): string
    {
        return '';
    }

    public function prepare(string $sql, ...$args): string
    {
        if (1 === count($args) && is_array($args[0])) {
            $args = $args[0];
        }
        $i = 0;
        return preg_replace_callback('/%[sdf]/', function ($m) use (&$i, $args) {
            $value = $args[$i++];
            if ('%d' === $m[0]) {
                return (string) (int) $value;
            }
            if ('%f' === $m[0]) {
                return (string) (float) $value;
            }
            return $this->pdo->quote((string) $value);
        }, $sql);
    }

    /** @return int|false */
    public function query(string $sql)
    {
        $sql = str_replace('INSERT IGNORE INTO', 'INSERT OR IGNORE INTO', $sql);
        try {
            $count = $this->pdo->exec($sql);
        } catch (PDOException $e) {
            return false;
        }
        $this->insert_id = (int) $this->pdo->lastInsertId();
        return $count;
    }

    public function get_row(string $sql, $output = null)
    {
        $row = $this->pdo->query($sql)->fetch(PDO::FETCH_ASSOC);
        return false === $row ? null : $row;
    }

    public function get_var(string $sql)
    {
        $value = $this->pdo->query($sql)->fetchColumn();
        return false === $value ? null : $value;
    }

    public function get_results(string $sql, $output = null): array
    {
        return $this->pdo->query($sql)->fetchAll(PDO::FETCH_ASSOC);
    }
}

/** Translates the subset of MySQL DDL the plugin uses. */
function dbDelta(string $sql): void
{
    global $wpdb;
    preg_match('/CREATE TABLE (\S+) \((.*)\)[^)]*;?\s*$/s', trim($sql), $m);
    $columns = array();
    foreach (preg_split('/,\s*\n/', trim($m[2])) as $line) {
        $line = str_ireplace(" unsigned", "", trim($line));
        if (0 === strpos($line, 'PRIMARY KEY') || 0 === strpos($line, 'KEY ')) {
            continue;
        }
        if (preg_match('/^UNIQUE KEY \S+ (\(.*\))$/', $line, $u)) {
            $line = 'UNIQUE ' . $u[1];
        } elseif (false !== stripos($line, 'AUTO_INCREMENT')) {
            $line = strtok($line, ' ') . ' INTEGER PRIMARY KEY AUTOINCREMENT';
        }
        $columns[] = $line;
    }
    $wpdb->pdo->exec("CREATE TABLE IF NOT EXISTS {$m[1]} (" . implode(', ', $columns) . ')');
}

$GLOBALS['wpdb'] = new Lexi_Test_WPDB();

class WP_REST_Server
{
    public const READABLE = 'GET';
    public const CREATABLE = 'POST';
}

class WP_REST_Request
{
    private array $body;
    private array $headers = array();

    public function __construct(array $body = array())
    {
        $this->body = $body;
    }

    public function get_json_params(): array
    {
        return $this->body;
    }

    public function get_param(string $key)
    {
        return $this->body[$key] ?? null;
    }

    public function get_header(string $key)
    {
        return $this->headers[strtolower($key)] ?? null;
    }

    public function set_header(string $key, string $value): void
    {
        $this->headers[strtolower($key)] = $value;
    }
}

class WP_REST_Response
{
    public array $headers = array();

    public function __construct(private $data = null, private int $status = 200)
    {
    }

    public function get_data()
    {
        return $this->data;
    }

    public function get_status(): int
    {
        return $this->status;
    }

    public function header(string $name, string $value): void
    {
        $this->headers[$name] = $value;
    }
}

function get_option(string $key, $default = false)
{
    return $GLOBALS['lexi_test_options'][$key] ?? $default;
}
function update_option(string $key, $value): bool
{
    $GLOBALS['lexi_test_options'][$key] = $value;
    return true;
}
function get_transient(string $key)
{
    return $GLOBALS['lexi_test_transients'][$key] ?? false;
}
function set_transient(string $key, $value, int $ttl = 0): bool
{
    $GLOBALS['lexi_test_transients'][$key] = $value;
    return true;
}
function delete_transient(string $key): bool
{
    unset($GLOBALS['lexi_test_transients'][$key]);
    return true;
}
function absint($value): int
{
    return abs((int) $value);
}
function sanitize_text_field(string $value): string
{
    return trim(strip_tags($value));
}
function sanitize_textarea_field(string $value): string
{
    return trim(strip_tags($value));
}
function sanitize_email(string $value): string
{
    return trim($value);
}
function sanitize_key(string $value): string
{
    return preg_replace('/[^a-z0-9_\-]/', '', strtolower($value));
}
function wp_unslash($value)
{
    return $value;
}
function esc_url_raw(string $url): string
{
    return trim($url);
}
function is_user_logged_in(): bool
{
    return $GLOBALS['lexi_test_user_id'] > 0;
}
function get_current_user_id(): int
{
    return $GLOBALS['lexi_test_user_id'];
}
function current_time(string $type)
{
    return 'timestamp' === $type ? time() : gmdate('Y-m-d H:i:s');
}
function wp_generate_password(int $length = 12, bool $special = true, bool $extra = false): string
{
    return substr(bin2hex(random_bytes($length)), 0, $length);
}
function wp_salt(string $scheme = 'auth'): string
{
    return 'test-salt-' . $scheme;
}
function register_rest_route(...$args): void
{
}
function add_action(...$args): void
{
}
function add_filter(...$args): void
{
}
function is_wp_error($thing): bool
{
    return $thing instanceof WP_Error;
}

class WC_Logger
{
    public array $lines = array();

    public function __call($level, $args): void
    {
        $this->lines[] = $level . ': ' . ($args[0] ?? '');
    }
}
function wc_get_logger(): WC_Logger
{
    static $logger;
    return $logger ??= new WC_Logger();
}

function lexi_check(bool $condition, string $message): void
{
    if (!$condition) {
        fwrite(STDERR, "FAIL: {$message}\n");
        exit(1);
    }
    $GLOBALS['lexi_test_checks'] = ($GLOBALS['lexi_test_checks'] ?? 0) + 1;
}

function get_post($id)
{
    return null;
}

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

if (!function_exists('wp_json_encode')) {
    function wp_json_encode($data, int $options = 0)
    {
        return json_encode($data, $options);
    }
}
