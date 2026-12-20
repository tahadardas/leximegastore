<?php

declare(strict_types=1);

require __DIR__ . '/support/wp_stubs.php';
require __DIR__ . '/../lexi-api-deploy/lexi-api/includes/class-notifications.php';

global $wpdb;
$table = (new ReflectionMethod('Lexi_Notifications', 'table_name'))->invoke(null);
$wpdb->pdo->exec("CREATE TABLE {$table} (id INTEGER PRIMARY KEY, audience TEXT, user_id INT, device_id TEXT, is_read INT DEFAULT 0)");
$wpdb->pdo->exec("INSERT INTO {$table} (id, audience, device_id) VALUES (1, 'customer', 'phone-a'), (2, 'customer', '0')");
$unread = fn (): int => (int) $wpdb->get_var("SELECT COUNT(*) FROM {$table} WHERE is_read = 0");

foreach (array(null, '') as $nobody) {
    lexi_check(0 === Lexi_Notifications::mark_read(array(1), 'customer', null, $nobody), 'no owner marks nothing');
    lexi_check(0 === Lexi_Notifications::mark_all_read('customer', null, $nobody), 'no owner marks nothing at all');
}
lexi_check(2 === $unread(), 'both are still unread');

Lexi_Notifications::mark_read(array(1), 'customer', null, '0');
lexi_check(2 === $unread(), 'device "0" cannot mark another device\'s notification');
Lexi_Notifications::mark_all_read('customer', null, '0');
lexi_check(1 === $unread(), 'device "0" only reaches its own rows');
Lexi_Notifications::mark_read(array(1), 'customer', null, 'phone-a');
lexi_check(0 === $unread(), 'the owner still can');

echo "notification owner: {$GLOBALS['lexi_test_checks']} checks passed\n";
