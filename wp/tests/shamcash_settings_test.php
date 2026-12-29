<?php
/**
 * Keys saved on the WordPress screen: encrypted, chosen by mode, never echoed.
 */

require __DIR__ . '/support/wp_stubs.php';

function rest_url(string $path): string
{
    return 'https://shop.example/wp-json/' . $path;
}

$includes = __DIR__ . '/../lexi-api-deploy/lexi-api/includes/';
foreach (array('shamcash-crypto', 'shamcash-client', 'shamcash-payments', 'shamcash-settings') as $class) {
    require $includes . "class-{$class}.php";
}

$secret = base64_encode(str_repeat('s', 32));
$form = array(
    'mode' => 'staging', 'syp_divisor' => '1', 'enabled' => 'yes',
    'staging_base_url' => 'https://dev.example/services/', 'staging_agent_key' => " agent-1\n",
    'staging_secret_key' => $secret,
);
lexi_check(array() === Lexi_ShamCash_Settings::save($form), 'saved');
$raw = serialize(get_option(Lexi_ShamCash_Settings::OPTION));
lexi_check(false === strpos($raw, $secret) && false === strpos($raw, 'agent-1'), 'keys are not stored in clear');
lexi_check($secret === Lexi_ShamCash_Payments::config('SECRET_KEY'), 'engine reads the secret');
lexi_check('agent-1' === Lexi_ShamCash_Payments::config('AGENT_KEY'), 'copied whitespace removed');
lexi_check('https://dev.example/services' === Lexi_ShamCash_Payments::config('BASE_URL'), 'base URL');
lexi_check(false !== strpos(Lexi_ShamCash_Payments::config('CALLBACK_URL'), '/electronic/webhook'), 'callback is automatic');
lexi_check(!Lexi_ShamCash_Payments::is_available('SYP'), 'staging keys never serve customers');

// Empty fields keep what is saved; a bad secret is refused.
$errors = Lexi_ShamCash_Settings::save(array_merge($form, array('staging_agent_key' => '', 'staging_secret_key' => 'abc')));
lexi_check(1 === count($errors) && $secret === Lexi_ShamCash_Payments::config('SECRET_KEY'), 'old secret kept');
lexi_check('agent-1' === Lexi_ShamCash_Payments::config('AGENT_KEY'), 'old agent key kept');

// Production has its own keys and needs the approval box.
$live = base64_encode(str_repeat('p', 32));
$production = array(
    'mode' => 'production', 'syp_divisor' => '1', 'enabled' => 'yes',
    'staging_base_url' => 'https://dev.example/services', 'production_base_url' => 'https://pay.example/services',
    'production_agent_key' => 'agent-live', 'production_secret_key' => $live,
);
Lexi_ShamCash_Settings::save($production);
lexi_check($live === Lexi_ShamCash_Payments::config('SECRET_KEY'), 'mode picks the keys');
lexi_check(!Lexi_ShamCash_Payments::is_available('SYP'), 'no production without approval');
Lexi_ShamCash_Settings::save(array_merge($production, array('approved' => 'yes')));
lexi_check(Lexi_ShamCash_Payments::is_available('SYP'), 'production approved and complete');

Lexi_ShamCash_Settings::save(array_merge($production, array('approved' => 'yes', 'production_base_url' => 'https://dev.example/services')));
lexi_check(!Lexi_ShamCash_Payments::is_available('SYP'), 'a test server is never production');

echo 'shamcash_settings_test: OK (' . $GLOBALS['lexi_test_checks'] . " checks)\n";
