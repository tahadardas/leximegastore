<?php
/**
 * Plugin Name:       Lexi API
 * Plugin URI:        https://lexistore.sy/
 * Description:       REST API endpoints for the Lexi Mega Store Flutter mobile application. Provides guest checkout, ShamCash payments, shipping cities, invoices, and admin management.
 * Version:           1.3.32
 * Author:            Lexi Dev Team
 * Author URI:        https://lexistore.sy/
 * License:           GPL-2.0+
 * License URI:       https://www.gnu.org/licenses/gpl-2.0.html
 * Text Domain:       lexi-api
 * Requires PHP:      7.4
 * Requires at least: 5.8
 * WC requires at least: 6.0
 * WC tested up to:   8.5
 */

defined('ABSPATH') || die('TESTING_IF_THIS_IS_LIVE');

/* ── Constants ────────────────────────────────────────────── */
define('LEXI_API_VERSION', '1.3.32');
define('LEXI_API_PLUGIN_DIR', plugin_dir_path(__FILE__));
define('LEXI_API_PLUGIN_URL', plugin_dir_url(__FILE__));
define('LEXI_API_NAMESPACE', 'lexi/v1');
define('LEXI_API_DB_VERSION', '1.5.0');

/* ── Autoloader ────────────────────────────────────────────── */
spl_autoload_register(function (string $class_name): void {
	if (0 !== strpos($class_name, 'Lexi_')) {
		return;
	}

	$suffix = substr($class_name, 5); // strip 'Lexi_'
	$filename = 'class-' . strtolower(str_replace('_', '-', $suffix)) . '.php';
	$file_path = LEXI_API_PLUGIN_DIR . 'includes/' . $filename;

	if (file_exists($file_path)) {
		require_once $file_path;
	}
});


/* ── Activation / Deactivation ────────────────────────────── */
register_activation_hook(__FILE__, 'lexi_api_activate');
register_deactivation_hook(__FILE__, 'lexi_api_deactivate');

/**
 * Get the list of all files required for the plugin to function correctly.
 *
 * @return array List of relative file paths.
 */
function lexi_api_get_required_files()
{
	return array(
		'includes/class-text.php',
		'includes/class-security.php',
		'includes/class-shipping-cities.php',
		'includes/class-shipping-settings.php',
		'includes/class-support.php',
		'includes/class-merch.php',
		'includes/class-quick-offers.php',
		'includes/class-auth-tokens.php',
		'includes/class-auth-session.php',
		'includes/class-emails.php',
		'includes/class-notifications.php',
		'includes/class-push.php',
		'includes/class-notification-hooks.php',
		'includes/class-invoices.php',
		'includes/class-order-pdf-whatsapp.php',
		'includes/class-invoice-verify.php',
		'includes/class-delivery-audit.php',
		'includes/class-order-events.php',
		'includes/class-courier-locations.php',
		'includes/class-order-flow.php',
		'includes/class-payment-guard.php',
		'includes/class-proof-access.php',
		'includes/class-rate-limit.php',
		'includes/class-localization.php',
		'includes/class-notification-i18n.php',
		'includes/class-translation-admin.php',
		'includes/class-translation-search.php',
		'includes/class-checkout-idempotency.php',
		'includes/class-payment-repository.php',
		'includes/class-shamcash-crypto.php',
		'includes/class-shamcash-client.php',
		'includes/class-shamcash-payments.php',
		'includes/class-shamcash-settings.php',
		'includes/class-payment-reconciliation.php',
		'includes/class-routes-shamcash.php',
		'includes/class-share-links.php',
		'includes/class-android-app-links.php',
		'includes/class-ios-app-links.php',
		'includes/class-intel.php',
		'includes/class-ai-core.php',
		'includes/class-ai-routes.php',
		'includes/class-settings.php',
		'includes/class-plugin.php',
		'includes/class-routes-public.php',
		'includes/class-routes-auth.php',
		'includes/class-routes-checkout.php',
		'includes/class-routes-orders.php',
		'includes/class-routes-admin.php',
		'includes/class-routes-delivery.php',
		'includes/class-routes-intel.php',
		'includes/class-routes-merch.php',
		'includes/class-routes-quick-offers.php',
		'includes/class-routes-support.php',
		'includes/class-routes-notifications.php',
		'includes/class-routes-coupons.php',
		'includes/class-routes-wishlist.php',
		'assets/css/admin-dashboard.css',
		'assets/js/admin-dashboard.js',
		'includes/admin/admin-dashboard.php',
	);
}

/**
 * Plugin activation: create DB tables, seed data, store DB version, set defaults.
 */
function lexi_api_activate()
{
	// Check WooCommerce dependency.
	if (!class_exists('WooCommerce')) {
		deactivate_plugins(plugin_basename(__FILE__));
		wp_die(
			esc_html__('Lexi API requires WooCommerce to be installed and active.', 'lexi-api'),
			'Plugin Activation Error',
			array('back_link' => true)
		);
	}

	// Validate integrity of files before activation.
	$missing_files = array();
	foreach (lexi_api_get_required_files() as $file) {
		$path = LEXI_API_PLUGIN_DIR . $file;
		if (!is_readable($path)) {
			$missing_files[] = $file;
		}
	}

	if (!empty($missing_files)) {
		deactivate_plugins(plugin_basename(__FILE__));
		$message = '<strong>' . esc_html__('Lexi API: فشل التفعيل. الملفات التالية مفقودة أو غير قابلة للقراءة:', 'lexi-api') . '</strong><br><ul>';
		foreach ($missing_files as $file) {
			$message .= '<li><code>' . esc_html($file) . '</code></li>';
		}
		$message .= '</ul>' . esc_html__('يرجى التأكد من رفع جميع ملفات الإضافة بشكل صحيح وإعادة المحاولة.', 'lexi-api');
		wp_die(
			$message, // phpcs:ignore WordPress.Security.EscapeOutput.OutputNotEscaped
			'Plugin Activation Error',
			array('back_link' => true)
		);
	}

	require_once LEXI_API_PLUGIN_DIR . 'includes/class-shipping-cities.php';
	require_once LEXI_API_PLUGIN_DIR . 'includes/class-shipping-settings.php';
	require_once LEXI_API_PLUGIN_DIR . 'includes/class-support.php';
	require_once LEXI_API_PLUGIN_DIR . 'includes/class-text.php';
	require_once LEXI_API_PLUGIN_DIR . 'includes/class-merch.php';
	require_once LEXI_API_PLUGIN_DIR . 'includes/class-quick-offers.php';
	require_once LEXI_API_PLUGIN_DIR . 'includes/class-emails.php';
	require_once LEXI_API_PLUGIN_DIR . 'includes/class-notifications.php';
	require_once LEXI_API_PLUGIN_DIR . 'includes/class-push.php';
	require_once LEXI_API_PLUGIN_DIR . 'includes/class-intel.php';
	require_once LEXI_API_PLUGIN_DIR . 'includes/class-ai-core.php';
	require_once LEXI_API_PLUGIN_DIR . 'includes/class-auth-tokens.php';
	require_once LEXI_API_PLUGIN_DIR . 'includes/class-delivery-audit.php';
	require_once LEXI_API_PLUGIN_DIR . 'includes/class-order-events.php';
	require_once LEXI_API_PLUGIN_DIR . 'includes/class-courier-locations.php';
	require_once LEXI_API_PLUGIN_DIR . 'includes/class-order-flow.php';
	require_once LEXI_API_PLUGIN_DIR . 'includes/class-share-links.php';
	require_once LEXI_API_PLUGIN_DIR . 'includes/class-android-app-links.php';
	require_once LEXI_API_PLUGIN_DIR . 'includes/class-ios-app-links.php';
	require_once LEXI_API_PLUGIN_DIR . 'includes/class-plugin.php';
	Lexi_Shipping_Cities::create_table();
	Lexi_Shipping_Cities::seed();
	Lexi_Support::create_tables();
	Lexi_Merch::create_tables();
	Lexi_Merch::ensure_discovery_tabs_section_exists();
	Lexi_Quick_Offers::create_table();
	Lexi_Notifications::create_table();
	Lexi_Push::create_tables();
	Lexi_Intel::create_tables();
	Lexi_AI_Core::instance()->create_tables();
	Lexi_Auth_Tokens::create_table();
	Lexi_Checkout_Idempotency::create_table();
	Lexi_Payment_Repository::create_tables();
	Lexi_Delivery_Audit::create_table();
	Lexi_Order_Events::create_table();
	Lexi_Courier_Locations::create_table();
	Lexi_Plugin::instance()->register_delivery_agent_role();
	Lexi_Plugin::ensure_scheduled_events();
	Lexi_Share_Links::register_rewrite_rules();

	// Store DB version.
	update_option('lexi_api_db_version', LEXI_API_DB_VERSION);

	// Set default ShamCash options if not already set.
	if (!get_option('lexi_shamcash_account_name')) {
		update_option('lexi_shamcash_account_name', 'Lexi Mega Store');
		update_option('lexi_shamcash_qr_value', '');
		update_option('lexi_shamcash_barcode_value', '');
		update_option('lexi_shamcash_instructions_ar', 'يرجى كتابة رقم الطلب في ملاحظات التحويل ثم رفع صورة الإيصال.');
	}

	// Flush rewrite rules so REST endpoints work immediately.
	flush_rewrite_rules();

	Lexi_Plugin::run_on_activation_tasks();
}

/**
 * Plugin deactivation: clean up transients (tables are kept).
 */
function lexi_api_deactivate()
{
	flush_rewrite_rules();
	wp_clear_scheduled_hook('lexi_daily_cleanup_shamcash');
	wp_clear_scheduled_hook('lexi_assignment_ttl_cleanup');
	wp_clear_scheduled_hook('lexi_quick_offers_expire');
	wp_clear_scheduled_hook('lexi_order_pdf_cleanup');
}

/* ── HPOS Compatibility ───────────────────────────────────── */
add_action('before_woocommerce_init', function () {
	if (class_exists('\Automattic\WooCommerce\Utilities\FeaturesUtil')) {
		\Automattic\WooCommerce\Utilities\FeaturesUtil::declare_compatibility(
			'custom_order_tables',
			__FILE__,
			true
		);
	}
});

/* ── Performance Instrumentation (WP_DEBUG only) ─────────── */

/**
 * Lightweight perf checkpoint recorder. Only active when WP_DEBUG is true.
 *
 * @param string $label Checkpoint label.
 */
function lexi_api_perf_mark(string $label): void
{
	if (!defined('WP_DEBUG') || !WP_DEBUG) {
		return;
	}
	if (!isset($GLOBALS['_lexi_perf_marks'])) {
		$GLOBALS['_lexi_perf_marks'] = array();
	}
	$GLOBALS['_lexi_perf_marks'][] = array(
		'label' => $label,
		'time'  => microtime(true),
		'mem'   => memory_get_usage(false),
	);
}

/**
 * Log performance summary if total bootstrap time exceeds threshold.
 *
 * @param string $context      Human-readable context, e.g. "lexi_api_init".
 * @param int    $threshold_ms Log only if total ms exceeds this value.
 */
function lexi_api_perf_log_if_slow(string $context, int $threshold_ms = 300): void
{
	if (!defined('WP_DEBUG') || !WP_DEBUG) {
		return;
	}
	$marks = $GLOBALS['_lexi_perf_marks'] ?? array();
	if (count($marks) < 2) {
		return;
	}

	$first = $marks[0];
	$last  = $marks[count($marks) - 1];
	$total_ms = round(($last['time'] - $first['time']) * 1000, 2);

	if ($total_ms < $threshold_ms) {
		return;
	}

	$lines = array("[Lexi Perf] {$context} took {$total_ms}ms");

	$is_media = function_exists('lexi_api_is_native_media_request') && lexi_api_is_native_media_request();
	if ($is_media) {
		$lines[] = '  ⚠ MEDIA UPLOAD REQUEST';
	}

	$lines[] = '  REQUEST_URI: ' . ($_SERVER['REQUEST_URI'] ?? '(none)');
	$lines[] = '  SCRIPT_NAME: ' . ($_SERVER['SCRIPT_NAME'] ?? '(none)');

	if (function_exists('wp_doing_ajax') && wp_doing_ajax()) {
		$lines[] = '  AJAX action: ' . ($_REQUEST['action'] ?? '(none)');
	}

	$rest_route = $_GET['rest_route'] ?? '';
	if ('' !== $rest_route) {
		$lines[] = '  rest_route: ' . $rest_route;
	}

	$lines[] = '  Memory: ' . round($last['mem'] / 1024 / 1024, 2) . 'MB';

	$prev_time = $first['time'];
	foreach ($marks as $m) {
		$delta = round(($m['time'] - $prev_time) * 1000, 2);
		$lines[] = "  [{$delta}ms] {$m['label']}";
		$prev_time = $m['time'];
	}

	error_log(implode("\n", $lines));
}

/* ── Request Classification Helpers ──────────────────────── */

/**
 * Return normalized request values used by the request classifiers.
 *
 * @return array<string,string>
 */
function lexi_api_current_request_path_parts(): array
{
	global $pagenow;

	$request_uri = isset($_SERVER['REQUEST_URI']) ? (string) wp_unslash($_SERVER['REQUEST_URI']) : '';
	$request_path = '' !== $request_uri ? (string) wp_parse_url($request_uri, PHP_URL_PATH) : '';
	$script_name = isset($_SERVER['SCRIPT_NAME']) ? (string) wp_unslash($_SERVER['SCRIPT_NAME']) : '';
	$script_filename = isset($_SERVER['SCRIPT_FILENAME']) ? (string) wp_unslash($_SERVER['SCRIPT_FILENAME']) : '';
	$php_self = isset($_SERVER['PHP_SELF']) ? (string) wp_unslash($_SERVER['PHP_SELF']) : '';
	$rest_route = isset($_GET['rest_route']) ? (string) wp_unslash($_GET['rest_route']) : '';
	$ajax_action = isset($_REQUEST['action']) ? (string) wp_unslash($_REQUEST['action']) : '';

	if ('' === $rest_route && '' !== $request_uri) {
		$query = (string) wp_parse_url($request_uri, PHP_URL_QUERY);
		if ('' !== $query) {
			parse_str($query, $query_args);
			$rest_route = (string) ($query_args['rest_route'] ?? '');
		}
	}

	return array(
		'request_uri_path' => strtolower(trim($request_path)),
		'script_name' => strtolower(trim($script_name)),
		'script_name_basename' => strtolower(basename($script_name)),
		'script_filename_basename' => strtolower(basename($script_filename)),
		'php_self' => strtolower(trim($php_self)),
		'pagenow' => strtolower(trim(is_string($pagenow) ? $pagenow : '')),
		'rest_route' => strtolower(trim($rest_route)),
		'ajax_action' => strtolower(trim($ajax_action)),
	);
}

/**
 * Detect a native WordPress media request and explain the matching rule.
 *
 * @return array{detected:bool,reason:string}
 */
function lexi_api_detect_native_media_request(): array
{
	$parts = lexi_api_current_request_path_parts();

	if ('lexi_media_proxy' === $parts['ajax_action']) {
		return array('detected' => false, 'reason' => 'lexi_media_proxy');
	}

	if (
		0 === strpos($parts['rest_route'], '/lexi/v1') ||
		false !== strpos($parts['request_uri_path'], '/wp-json/lexi/v1')
	) {
		return array('detected' => false, 'reason' => 'lexi_rest_request');
	}

	$direct_paths = array('/wp-admin/async-upload.php', '/wp-admin/media-new.php', '/wp-admin/upload.php');
	foreach ($direct_paths as $direct_path) {
		if (false !== strpos($parts['request_uri_path'], $direct_path)) {
			return array('detected' => true, 'reason' => 'request_uri:' . basename($direct_path));
		}
	}

	if ('async-upload.php' === $parts['script_name_basename']) {
		return array('detected' => true, 'reason' => 'script_name:async-upload.php');
	}
	if ('async-upload.php' === $parts['script_filename_basename']) {
		return array('detected' => true, 'reason' => 'script_filename:async-upload.php');
	}
	if (false !== strpos($parts['php_self'], 'async-upload.php')) {
		return array('detected' => true, 'reason' => 'php_self:async-upload.php');
	}
	if (in_array($parts['pagenow'], array('async-upload.php', 'media-new.php', 'upload.php'), true)) {
		return array('detected' => true, 'reason' => 'pagenow:' . $parts['pagenow']);
	}

	$is_ajax = function_exists('wp_doing_ajax') && wp_doing_ajax();
	$media_actions = array(
		'upload-attachment',
		'query-attachments',
		'save-attachment',
		'get-attachment',
		'delete-attachment',
		'send-attachment-to-editor',
		'set-post-thumbnail',
		'image-editor',
		'imgedit-preview',
		'crop-image',
		'media-create-image-subsizes',
	);
	if ($is_ajax && in_array($parts['ajax_action'], $media_actions, true)) {
		return array('detected' => true, 'reason' => 'admin_ajax:' . $parts['ajax_action']);
	}
	if ($is_ajax && 'heartbeat' === $parts['ajax_action']) {
		$referer = isset($_SERVER['HTTP_REFERER']) ? strtolower((string) wp_unslash($_SERVER['HTTP_REFERER'])) : '';
		if (
			false !== strpos($referer, '/wp-admin/upload.php') ||
			false !== strpos($referer, '/wp-admin/media-new.php') ||
			isset($_REQUEST['media'])
		) {
			return array('detected' => true, 'reason' => 'admin_ajax:heartbeat_media_context');
		}
	}

	if (false !== strpos($parts['request_uri_path'], '/wp-json/wp/v2/media')) {
		return array('detected' => true, 'reason' => 'rest_uri:wp/v2/media');
	}
	if (0 === strpos($parts['rest_route'], '/wp/v2/media')) {
		return array('detected' => true, 'reason' => 'rest_route:wp/v2/media');
	}

	return array('detected' => false, 'reason' => 'no_media_signal');
}

function lexi_api_is_native_media_request(): bool
{
	$detection = lexi_api_detect_native_media_request();
	return $detection['detected'];
}

/**
 * WP_DEBUG-only request log for media detection and bootstrap timing.
 */
function lexi_api_debug_media_request(string $stage, ?array $detection = null): void
{
	if (!defined('WP_DEBUG') || !WP_DEBUG) {
		return;
	}

	$detection = $detection ?? lexi_api_detect_native_media_request();
	$parts = lexi_api_current_request_path_parts();
	$started_at = isset($GLOBALS['_lexi_request_started_at']) ? (float) $GLOBALS['_lexi_request_started_at'] : microtime(true);
	$payload = array(
		'stage' => $stage,
		'media_detected' => $detection['detected'] ? 'true' : 'false',
		'detection_reason' => $detection['reason'],
		'REQUEST_URI' => $_SERVER['REQUEST_URI'] ?? '',
		'SCRIPT_NAME' => $_SERVER['SCRIPT_NAME'] ?? '',
		'SCRIPT_FILENAME' => $_SERVER['SCRIPT_FILENAME'] ?? '',
		'PHP_SELF' => $_SERVER['PHP_SELF'] ?? '',
		'pagenow' => $parts['pagenow'],
		'DOING_AJAX' => function_exists('wp_doing_ajax') && wp_doing_ajax() ? 'true' : 'false',
		'action' => $parts['ajax_action'],
		'REST_REQUEST' => defined('REST_REQUEST') && REST_REQUEST ? 'true' : 'false',
		'rest_route' => $parts['rest_route'],
		'HTTP_X_REQUESTED_WITH' => $_SERVER['HTTP_X_REQUESTED_WITH'] ?? '',
		'current_filter' => function_exists('current_filter') ? current_filter() : '',
		'memory_get_usage' => memory_get_usage(false),
		'elapsed_ms' => round((microtime(true) - $started_at) * 1000, 3),
	);
	error_log('[Lexi Media Debug] ' . wp_json_encode($payload, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
}

function lexi_api_log_upload_timing(string $endpoint, string $operation, float $started_at): void
{
	if (!defined('WP_DEBUG') || !WP_DEBUG) {
		return;
	}
	error_log('[Lexi Upload Timing] ' . wp_json_encode(array(
		'endpoint' => $endpoint,
		'operation' => $operation,
		'elapsed_ms' => round((microtime(true) - $started_at) * 1000, 3),
		'memory_get_usage' => memory_get_usage(false),
	), JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES));
}

function lexi_api_is_admin_dashboard_request(): bool
{
	if (!is_admin() || !isset($_GET['page'])) {
		return false;
	}
	$page = sanitize_key((string) wp_unslash($_GET['page']));
	return in_array($page, array('lexi-dashboard', 'lexi-maintenance', 'lexi-api-settings'), true);
}

function lexi_api_is_product_category_admin_request(): bool
{
	if (!is_admin()) {
		return false;
	}
	$taxonomy = isset($_REQUEST['taxonomy']) ? sanitize_key((string) wp_unslash($_REQUEST['taxonomy'])) : '';
	return 'product_cat' === $taxonomy;
}

function lexi_api_is_checkout_related_request(): bool
{
	if (function_exists('is_checkout') && is_checkout()) {
		return true;
	}
	$parts = lexi_api_current_request_path_parts();
	return false !== strpos($parts['request_uri_path'], '/checkout');
}

function lexi_api_is_frontend_share_link_request(): bool
{
	$parts = lexi_api_current_request_path_parts();
	return !is_admin() && (
		(bool) preg_match('#/(?:index\.php/)?s/[^/]+/[^/]+/?$#', $parts['request_uri_path']) ||
		(bool) preg_match('#/(?:index\.php/)?product/[0-9]+/?$#', $parts['request_uri_path']) ||
		false !== strpos($parts['request_uri_path'], '/invoice/verify/') ||
		false !== strpos($parts['request_uri_path'], '/.well-known/') ||
		(bool) preg_match('#/apple-app-site-association$#', $parts['request_uri_path'])
	);
}

function lexi_api_is_cron_request(): bool
{
	return function_exists('wp_doing_cron') ? wp_doing_cron() : (defined('DOING_CRON') && DOING_CRON);
}

/**
 * Integrity checks are activation/dashboard diagnostics, not request bootstrap work.
 *
 * @return string[]
 */
function lexi_api_get_missing_required_files(bool $force = false): array
{
	$cache_key = 'lexi_required_files_missing_v2';
	if (!$force) {
		$cached = get_transient($cache_key);
		if (is_array($cached)) {
			return $cached;
		}
	}

	$missing_files = array();
	foreach (lexi_api_get_required_files() as $file) {
		if (!is_readable(LEXI_API_PLUGIN_DIR . $file)) {
			$missing_files[] = $file;
		}
	}
	set_transient($cache_key, $missing_files, HOUR_IN_SECONDS);
	return $missing_files;
}

/* ── Bootstrap ────────────────────────────────────────────── */
add_action('plugins_loaded', 'lexi_api_init', 20);

function lexi_api_init()
{
	$GLOBALS['_lexi_request_started_at'] = microtime(true);
	lexi_api_perf_mark('start');

	$media_detection = lexi_api_detect_native_media_request();
	if ($media_detection['detected']) {
		lexi_api_perf_mark('media_bypass');
		lexi_api_debug_media_request('media_bypass_start', $media_detection);
		if (defined('WP_DEBUG') && WP_DEBUG) {
			register_shutdown_function(static function () use ($media_detection): void {
				lexi_api_debug_media_request('media_bypass_end', $media_detection);
			});
		}
		lexi_api_perf_log_if_slow('lexi_api_init:media_bypass', 0);
		return;
	}

	if (!class_exists('WooCommerce')) {
		add_action('admin_notices', function () {
			echo '<div class="notice notice-error"><p>';
			esc_html_e('Lexi API requires WooCommerce to be installed and active.', 'lexi-api');
			echo '</p></div>';
		});
		return;
	}

	lexi_api_perf_mark('after_media_check');

	// File integrity is checked on the Lexi dashboard only and cached hourly.
	$missing_files = lexi_api_is_admin_dashboard_request()
		? lexi_api_get_missing_required_files()
		: array();

	if (!empty($missing_files)) {
		error_log('[Lexi API] Initialization aborted. Missing files: ' . implode(', ', $missing_files));
		add_action('admin_notices', function () use ($missing_files) {
			if (current_user_can('activate_plugins')) {
				echo '<div class="notice notice-error"><p>';
				echo '<strong>' . esc_html__('Lexi API: التثبيت غير مكتمل.', 'lexi-api') . '</strong> ';
				echo esc_html__('بعض ملفات الإضافة المطلوبة غير موجودة. يرجى إعادة رفع نسخة كاملة من الإضافة لضمان عمل الموقع بشكل سليم وبدون توقف.', 'lexi-api');
				echo '</p><ul>';
				foreach ($missing_files as $file) {
					echo '<li><code>' . esc_html($file) . '</code></li>';
				}
				echo '</ul></div>';
			}
		});
		return;
	}

	lexi_api_perf_mark('after_required_files_check');

	// ── Load includes ──
	// All class files are now dynamically lazy-loaded via spl_autoload_register
	// registered at the top of the file, avoiding memory overhead.

	lexi_api_perf_mark('after_includes');

	$is_dashboard = lexi_api_is_admin_dashboard_request();
	$is_product_category = lexi_api_is_product_category_admin_request();
	$is_lexi_rest = lexi_api_is_lexi_rest_request();
	$is_cron = lexi_api_is_cron_request();
	$is_admin_request = is_admin() && !(function_exists('wp_doing_ajax') && wp_doing_ajax());

	// ── DB upgrades (dashboard-only, guarded) ──
	// Only run in admin context (non-AJAX) to avoid blocking API/media requests.
	// Uses a transient lock to prevent repeated failures from retrying every request.
	$installed_db_version = (string) get_option('lexi_api_db_version', '');
	if ($installed_db_version !== LEXI_API_DB_VERSION) {
		$upgrade_lock  = get_transient('lexi_db_upgrade_lock');

		if ($is_dashboard && !$upgrade_lock) {
			set_transient('lexi_db_upgrade_lock', 1, 300); // 5 min lock
			try {
				Lexi_Support::create_tables();
				Lexi_Merch::create_tables();
				Lexi_Merch::ensure_discovery_tabs_section_exists();
				Lexi_Quick_Offers::create_table();
				Lexi_Intel::create_tables();
				Lexi_Notifications::create_table();
				Lexi_Push::create_tables();
				Lexi_Delivery_Audit::create_table();
				Lexi_Order_Events::create_table();
				Lexi_Courier_Locations::create_table();
				Lexi_Auth_Tokens::create_table();
				Lexi_Checkout_Idempotency::create_table();
				Lexi_Payment_Repository::create_tables();
				update_option('lexi_api_db_version', LEXI_API_DB_VERSION);
				delete_transient('lexi_db_upgrade_lock');
			} catch (Throwable $e) {
				error_log('[Lexi API] DB upgrade failed: ' . $e->getMessage());
				// Lock stays — prevents retry storm. Will retry after 5 min.
			}
		}
	}

	lexi_api_perf_mark('after_db_upgrade_check');

	// ── Scheduled events (with transient throttle) ──
	// Only check from the Lexi dashboard; cron execution itself never schedules jobs.
	$schedule_lock = get_transient('lexi_schedule_check_lock');
	if ($is_dashboard && !$schedule_lock) {
		Lexi_Plugin::ensure_scheduled_events();
		set_transient('lexi_schedule_check_lock', 1, HOUR_IN_SECONDS);
	}

	lexi_api_perf_mark('after_schedules');

	// Public image proxy for Flutter Web CORS bypass.
	add_action('wp_ajax_nopriv_lexi_media_proxy', 'lexi_api_media_proxy');
	add_action('wp_ajax_lexi_media_proxy', 'lexi_api_media_proxy');

	$plugin = Lexi_Plugin::instance();
	if (method_exists($plugin, 'init_core_order_statuses')) {
		$plugin->init_core_order_statuses();
	}
	if (method_exists($plugin, 'init_notifications_hooks')) {
		$plugin->init_notifications_hooks();
	}
	if (method_exists($plugin, 'init_intel_hooks')) {
		$plugin->init_intel_hooks();
	}

	if ($is_lexi_rest) {
		add_action('rest_api_init', 'lexi_api_cors_headers', 15);
		lexi_api_clean_quick_offer_rest_output();
		if (method_exists($plugin, 'init_rest_routes')) {
			$plugin->init_rest_routes();
		}
		Lexi_Auth_Session::init();
	}

	if ($is_admin_request) {
		if (method_exists($plugin, 'init_admin_dashboard')) {
			$plugin->init_admin_dashboard();
		}
		if (method_exists($plugin, 'init_invoice_verify')) {
			$plugin->init_invoice_verify();
		}
		Lexi_Settings::init();
		Lexi_Order_PDF_WhatsApp::init();
	}

	if ($is_product_category) {
		if (method_exists($plugin, 'init_category_fields')) {
			$plugin->init_category_fields();
		}
	}

	if (lexi_api_is_checkout_related_request()) {
		if (method_exists($plugin, 'init_checkout_hooks')) {
			$plugin->init_checkout_hooks();
		}
	}

	if (lexi_api_is_frontend_share_link_request()) {
		if (method_exists($plugin, 'init_share_links')) {
			$plugin->init_share_links();
		}
		if (method_exists($plugin, 'init_invoice_verify')) {
			$plugin->init_invoice_verify();
		}
	}

	if ($is_cron) {
		if (method_exists($plugin, 'init_cron_hooks')) {
			$plugin->init_cron_hooks();
		}
	}

	if (method_exists($plugin, 'init_ai_tracking')) {
		$plugin->init_ai_tracking();
	}

	lexi_api_perf_mark('end');
	lexi_api_perf_log_if_slow('lexi_api_init', 300);
}

function lexi_api_send_cors_headers(): void
{
	$origin = get_http_origin();

	// Fallback: get_http_origin() may return empty for admin-ajax requests.
	if (empty($origin) && !empty($_SERVER['HTTP_ORIGIN'])) {
		$origin = sanitize_text_field(wp_unslash($_SERVER['HTTP_ORIGIN']));
	}
	$origin = trim((string) $origin);

	// Allow production origins explicitly.
	$allowed = array(
		'https://leximega.store',
		'https://www.leximega.store',
	);

	$origin_no_slash = rtrim($origin, '/');

	// Allow local dev hosts (Flutter web uses random ports).
	$is_local = (bool) preg_match(
		'#^https?://(localhost|127\.0\.0\.1|\[::1\])(:\d+)?$#i',
		$origin_no_slash
	);
	$is_allowed_origin = '' !== $origin_no_slash && (
		$is_local || in_array($origin_no_slash, $allowed, true)
	);

	// Important for CDN/proxy caches so they don't reuse CORS between origins.
	header('Vary: Origin, Access-Control-Request-Method, Access-Control-Request-Headers');

	if ($is_allowed_origin) {
		header('Access-Control-Allow-Origin: ' . esc_url_raw($origin_no_slash));
		header('Access-Control-Allow-Credentials: true');
	} elseif ('' === $origin_no_slash) {
		// Non-browser tools (curl/health checks) may omit Origin.
		header('Access-Control-Allow-Origin: *');
	}

	header('Access-Control-Allow-Methods: GET, POST, PUT, PATCH, DELETE, OPTIONS');

	// Always include baseline headers + any browser-requested headers.
	$allow_headers = array(
		'authorization' => 'Authorization',
		'content-type' => 'Content-Type',
		'accept' => 'Accept',
		'x-wp-nonce' => 'X-WP-Nonce',
		'x-requested-with' => 'X-Requested-With',
		'device-id' => 'Device-Id',
		'cache-control' => 'Cache-Control',
		'pragma' => 'Pragma',
	);
	if (isset($_SERVER['HTTP_ACCESS_CONTROL_REQUEST_HEADERS'])) {
		$requested_raw = (string) wp_unslash($_SERVER['HTTP_ACCESS_CONTROL_REQUEST_HEADERS']);
		$requested_parts = explode(',', strtolower($requested_raw));
		foreach ($requested_parts as $part) {
			$clean = (string) preg_replace('/[^a-z0-9\-]/', '', trim($part));
			if ('' !== $clean && !isset($allow_headers[$clean])) {
				$allow_headers[$clean] = $clean;
			}
		}
	}
	header('Access-Control-Allow-Headers: ' . implode(', ', array_values($allow_headers)));
	header('Access-Control-Expose-Headers: X-WP-Total, X-WP-TotalPages, X-Lexi-Quick-Offers-Version, Link');

	// Flutter web dev server uses a random port on every restart.
	header('Access-Control-Max-Age: ' . ($is_local ? '0' : '600'));
	if ($is_local) {
		header('Cache-Control: no-store, no-cache, must-revalidate, max-age=0');
		header('Pragma: no-cache');
		header('Expires: 0');
	}
}

function lexi_api_cors_headers()
{
	// Only override CORS for Lexi REST routes (/lexi/v1).
	// WordPress default CORS is preserved for /wp/v2/media and other endpoints.
	add_filter('rest_pre_serve_request', function ($served, $result, $request, $server) {
		if (!$request instanceof WP_REST_Request) {
			return $served;
		}

		$route = (string) $request->get_route();
		if (0 !== strpos($route, '/' . LEXI_API_NAMESPACE)) {
			return $served; // Not a Lexi route — let WP handle CORS.
		}

		// Remove WP default CORS only for Lexi routes.
		remove_filter('rest_pre_serve_request', 'rest_send_cors_headers');
		lexi_api_send_cors_headers();
		return $served;
	}, 9, 4);
}

/**
 * Prevent accidental PHP notices/HTML emitted by third-party hooks from
 * corrupting JSON responses for admin quick-offer mutations.
 */
function lexi_api_clean_quick_offer_rest_output(): void
{
	add_action('rest_api_init', function () {
		if (!lexi_api_is_quick_offer_rest_request()) {
			return;
		}
		$GLOBALS['lexi_quick_offer_ob_level'] = ob_get_level();
		ob_start();
	}, 0);

	add_filter('rest_pre_serve_request', function ($served, $result, $request, $server) {
		if (!$request instanceof WP_REST_Request) {
			return $served;
		}

		$route = (string) $request->get_route();
		if (false === strpos($route, '/quick-offers')) {
			return $served;
		}

		$start_level = isset($GLOBALS['lexi_quick_offer_ob_level']) ? (int) $GLOBALS['lexi_quick_offer_ob_level'] : 0;
		while (ob_get_level() > $start_level) {
			$buffer = (string) ob_get_clean();
			if ('' !== trim($buffer)) {
				error_log('[Lexi QuickOffers] Cleaned non-JSON output before REST response: ' . substr(wp_strip_all_tags($buffer), 0, 500));
			}
		}

		return $served;
	}, 0, 4);
}

function lexi_api_is_quick_offer_rest_request(): bool
{
	$request_uri = isset($_SERVER['REQUEST_URI']) ? (string) wp_unslash($_SERVER['REQUEST_URI']) : '';
	if (false !== strpos($request_uri, '/quick-offers')) {
		return true;
	}

	$rest_route = isset($_GET['rest_route']) ? (string) wp_unslash($_GET['rest_route']) : '';
	return false !== strpos($rest_route, '/quick-offers');
}

/**
 * Handle preflight OPTIONS requests early.
 */
function lexi_api_is_lexi_rest_request(): bool
{
	$request_uri = isset($_SERVER['REQUEST_URI']) ? (string) wp_unslash($_SERVER['REQUEST_URI']) : '';
	$request_uri = trim($request_uri);

	if ('' !== $request_uri) {
		$path = strtolower((string) parse_url($request_uri, PHP_URL_PATH));
		if (false !== strpos($path, '/wp-json/' . LEXI_API_NAMESPACE)) {
			return true;
		}

		$query = (string) parse_url($request_uri, PHP_URL_QUERY);
		if ('' !== $query) {
			parse_str($query, $query_args);
			$rest_route = strtolower(trim((string) ($query_args['rest_route'] ?? '')));
			if ('' !== $rest_route && 0 === strpos($rest_route, '/' . LEXI_API_NAMESPACE)) {
				return true;
			}
		}
	}

	$rest_route_from_get = isset($_GET['rest_route']) ? strtolower(trim((string) wp_unslash($_GET['rest_route']))) : '';
	return '' !== $rest_route_from_get && 0 === strpos($rest_route_from_get, '/' . LEXI_API_NAMESPACE);
}

/**
 * Return the route path after /lexi/v1 for selective route loading.
 */
function lexi_api_current_lexi_rest_subpath(): string
{
	$parts = lexi_api_current_request_path_parts();
	$route = $parts['rest_route'];
	if (0 === strpos($route, '/' . LEXI_API_NAMESPACE)) {
		return '/' . ltrim(substr($route, strlen('/' . LEXI_API_NAMESPACE)), '/');
	}

	$needle = '/wp-json/' . LEXI_API_NAMESPACE;
	$position = strpos($parts['request_uri_path'], $needle);
	if (false === $position) {
		return '/';
	}

	return '/' . ltrim(substr($parts['request_uri_path'], $position + strlen($needle)), '/');
}

add_action('plugins_loaded', function () {
	// Only handle if it's an OPTIONS request
	if (isset($_SERVER['REQUEST_METHOD']) && 'OPTIONS' === $_SERVER['REQUEST_METHOD']) {
		if (!lexi_api_is_lexi_rest_request()) {
			return;
		}
		lexi_api_send_cors_headers();
		if (!headers_sent()) {
			status_header(200);
		}
		exit;
	}
}, 1);

/**
 * Proxy upload images through WordPress (admin-ajax).
 */
function lexi_api_media_proxy(): void
{
	lexi_api_send_cors_headers();

	if (isset($_SERVER['REQUEST_METHOD']) && 'OPTIONS' === $_SERVER['REQUEST_METHOD']) {
		status_header(200);
		exit;
	}

	$raw_url = isset($_GET['url']) ? wp_unslash((string) $_GET['url']) : '';
	$raw_url = trim($raw_url);
	$image_url = lexi_api_normalize_media_proxy_url($raw_url);

	if ('' === $image_url) {
		lexi_api_media_proxy_error(400, 'رابط الصورة غير صالح.');
	}

	$target = wp_parse_url($image_url);
	$home = wp_parse_url(home_url('/'));

	$target_host = strtolower((string) ($target['host'] ?? ''));
	$home_host = strtolower((string) ($home['host'] ?? ''));
	$target_path = strtolower((string) ($target['path'] ?? ''));
	$scheme = strtolower((string) ($target['scheme'] ?? ''));

	$allowed_hosts = array_unique(array_filter(array(
		$home_host,
		lexi_api_starts_with($home_host, 'www.') ? substr($home_host, 4) : ('www.' . $home_host),
	)));

	$is_allowed_host = in_array($target_host, $allowed_hosts, true);
	$is_upload_path = lexi_api_starts_with($target_path, '/wp-content/uploads/');
	$is_http = in_array($scheme, array('http', 'https'), true);

	if (!$is_http || !$is_allowed_host || !$is_upload_path) {
		lexi_api_media_proxy_error(403, 'مصدر الصورة غير مسموح.');
	}

	$response = wp_safe_remote_get($image_url, array(
		'timeout' => 20,
		'redirection' => 3,
		'sslverify' => true,
	));

	if (is_wp_error($response)) {
		lexi_api_media_proxy_error(502, 'تعذر جلب الصورة حالياً.');
	}

	$status = (int) wp_remote_retrieve_response_code($response);
	if (200 !== $status) {
		lexi_api_media_proxy_error($status > 0 ? $status : 502, 'تعذر تحميل الصورة.');
	}

	$body = wp_remote_retrieve_body($response);
	if (!is_string($body) || '' === $body) {
		lexi_api_media_proxy_error(502, 'تعذر تحميل الصورة.');
	}

	$content_type = (string) wp_remote_retrieve_header($response, 'content-type');
	if ('' === trim($content_type)) {
		$file_type = wp_check_filetype($image_url);
		$content_type = (string) ($file_type['type'] ?? 'image/jpeg');
	}

	header('Content-Type: ' . sanitize_text_field($content_type));

	$is_dev = preg_match('#^http://(localhost|127\.0\.0\.1)(:\d+)?$#', (string) get_http_origin());
	header('Cache-Control: ' . ($is_dev ? 'no-store' : 'public, max-age=86400'));
	header('X-Content-Type-Options: nosniff');
	echo $body; // phpcs:ignore WordPress.Security.EscapeOutput.OutputNotEscaped
	exit;
}

/**
 * Decode over-encoded percent bytes.
 */
function lexi_api_decode_over_encoded_url(string $url): string
{
	$current = $url;
	for ($i = 0; $i < 4; $i++) {
		$next = preg_replace_callback('/%25([0-9a-fA-F]{2})/', function ($matches) {
			return '%' . $matches[1];
		}, $current);
		if ($next === $current) break;
		$current = $next;
	}
	return $current;
}

/**
 * Normalize media proxy URL.
 */
function lexi_api_normalize_media_proxy_url(string $raw_url): string
{
	$value = trim($raw_url);
	if ('' === $value) return '';
	$value = str_replace(' ', '%20', $value);
	if (false !== strpos($value, '%25')) $value = lexi_api_decode_over_encoded_url($value);
	$sanitized = esc_url_raw($value, array('http', 'https'));
	if ('' === $sanitized) return '';
	if (false !== strpos($sanitized, '%25')) $sanitized = lexi_api_decode_over_encoded_url($sanitized);
	return $sanitized;
}

/**
 * PHP 7.4 compatible prefix check.
 */
function lexi_api_starts_with(string $haystack, string $needle): bool
{
	return $needle === '' || 0 === strpos($haystack, $needle);
}

/**
 * Return JSON error for proxy.
 */
function lexi_api_media_proxy_error(int $status, string $message): void
{
	status_header($status);
	header('Content-Type: application/json; charset=utf-8');
	echo wp_json_encode(array(
		'success' => false,
		'error' => array('code' => 'media_proxy_error', 'message' => $message),
	));
	exit;
}
