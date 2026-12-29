<?php

declare(strict_types=1);

require __DIR__ . '/support/wp_stubs.php';
require __DIR__ . '/support/wc_stubs.php';

class WP_User
{
    public array $roles = array('customer');
    public function __construct(public int $ID = 0, public string $user_login = '', public string $display_name = '')
    {
    }
}
function get_user_by(string $field, $value)
{
    return in_array($value, array('victim@example.test', 'victim'), true) ? new WP_User(7, 'victim', 'V') : false;
}
function get_users(array $args = array()): array
{
    return array();
}
function sanitize_user(string $value, bool $strict = false): string
{
    return trim($value);
}
function sanitize_file_name(string $value): string
{
    return $value;
}
function wp_authenticate(string $login, string $password)
{
    $GLOBALS['lexi_test_auth_calls']++;
    return new WP_Error('incorrect_password', 'x');
}
function is_email($value): bool
{
    return false !== strpos((string) $value, '@');
}
function wp_rand(int $min = 0, int $max = 0): int
{
    return random_int($min, $max);
}
function get_bloginfo(string $key = ''): string
{
    return 'Lexi';
}
function wp_mail(...$args): bool
{
    $GLOBALS['lexi_test_mails']++;
    return true;
}
$GLOBALS['lexi_test_auth_calls'] = 0;
$GLOBALS['lexi_test_mails'] = 0;

$includes = __DIR__ . '/../lexi-api-deploy/lexi-api/includes/';
require $includes . 'class-security.php';
require $includes . 'class-rate-limit.php';
require $includes . 'class-routes-auth.php';
require $includes . 'class-routes-orders.php';

function from_ip(string $remote, ?string $forwarded = null): void
{
    $_SERVER['REMOTE_ADDR'] = $remote;
    unset($_SERVER['HTTP_X_FORWARDED_FOR'], $_SERVER['HTTP_CF_CONNECTING_IP']);
    if (null !== $forwarded) {
        $_SERVER['HTTP_X_FORWARDED_FOR'] = $forwarded;
    }
}

function reset_limits(): void
{
    $GLOBALS['lexi_test_transients'] = array();
}

/* ── Client address ───────────────────────────────────── */
from_ip('203.0.113.5', '1.1.1.1');
$_SERVER['HTTP_CF_CONNECTING_IP'] = '2.2.2.2';
lexi_check('203.0.113.5' === Lexi_Rate_Limit::client_ip(), 'headers a visitor sends are ignored');
from_ip('127.0.0.1', '6.6.6.6, 203.0.113.9');
lexi_check('203.0.113.9' === Lexi_Rate_Limit::client_ip(), 'behind a local proxy, the address the proxy appended is used');

/* ── Order tracking ───────────────────────────────────── */
$track = new ReflectionMethod('Lexi_Routes_Orders', 'enforce_track_rate_limit');
$try_track = function (string $lookup, string $device) use ($track): bool {
    $request = new WP_REST_Request();
    $request->set_header('device-id', $device);
    return !($track->invoke(null, $request, $lookup) instanceof WP_REST_Response);
};

reset_limits();
from_ip('203.0.113.5');
for ($i = 1; $i <= 10; $i++) {
    lexi_check($try_track((string) $i, "device-{$i}"), "order {$i} of 10 is allowed");
}
lexi_check(!$try_track('11', 'brand-new-device'), 'a new Device-Id does not open an eleventh order');

reset_limits();
for ($i = 1; $i <= 40; $i++) {
    lexi_check($try_track('500', 'phone'), 'the status page may keep polling one order');
}

/* ── Login ────────────────────────────────────────────── */
$login = fn (string $user = 'victim@example.test') => Lexi_Routes_Auth::login_customer(
    new WP_REST_Request(array('username' => $user, 'password' => 'wrong'))
)->get_status();

reset_limits();
from_ip('203.0.113.5');
for ($i = 1; $i <= 5; $i++) {
    lexi_check(401 === $login(), "wrong password {$i} is answered");
}
$calls = $GLOBALS['lexi_test_auth_calls'];
lexi_check(429 === $login(), 'sixth wrong password from one address is throttled');
lexi_check($calls === $GLOBALS['lexi_test_auth_calls'], 'a throttled attempt never reaches the password check');
from_ip('203.0.113.77');
lexi_check(401 === $login(), 'the owner elsewhere is not locked out by it');

reset_limits();
$answered = 0;
for ($i = 1; $i <= 80; $i++) {
    from_ip("198.51.100.{$i}");
    $answered += 401 === $login() ? 1 : 0;
}
lexi_check(50 === $answered, 'rotating addresses still stops at 50 guesses per account');

/* ── Password reset codes ─────────────────────────────── */
$forgot = fn (string $email) => Lexi_Routes_Auth::forgot_password(
    new WP_REST_Request(array('email' => $email))
)->get_status();
$skip_minute = function (string $email): void {
    delete_transient('lexi_pwd_rate_' . md5($email));
};

foreach (array('victim@example.test', 'nobody@example.test') as $email) {
    reset_limits();
    from_ip('203.0.113.5');
    for ($i = 1; $i <= 5; $i++) {
        lexi_check(200 === $forgot($email), "code request {$i} is accepted for {$email}");
        $skip_minute($email);
        from_ip("203.0.113.{$i}");
    }
    lexi_check(429 === $forgot($email), "sixth code of the day is refused for {$email}");
}

/* ── Guest invoice phone guessing ─────────────────────── */
$order = wc_create_order();
$order->meta['_lexi_phone'] = '0933123456';
$invoice = fn (string $phone) => Lexi_Routes_Orders::get_invoice(
    new WP_REST_Request(array('id' => $order->get_id(), 'phone' => $phone, 'type' => 'provisional'))
);
function current_user_can(string $capability): bool
{
    return false;
}

reset_limits();
from_ip('203.0.113.5');
for ($i = 0; $i < 10; $i++) {
    lexi_check(403 === $invoice("09440000{$i}0")->get_status(), 'a wrong phone is answered');
}
lexi_check(429 === $invoice('0944999999')->get_status(), 'the eleventh guess from one address is throttled');

reset_limits();
$answered = 0;
for ($i = 1; $i <= 40; $i++) {
    from_ip("198.51.100.{$i}");
    $answered += 403 === $invoice('0944111111')->get_status() ? 1 : 0;
}
lexi_check(20 === $answered, 'one order takes at most 20 wrong phones an hour');

echo "rate limit: {$GLOBALS['lexi_test_checks']} checks passed\n";
