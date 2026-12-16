<?php
/**
 * Shipping settings and free-shipping rule evaluation.
 *
 * @package Lexi_API
 */

defined('ABSPATH') || exit;

class Lexi_Shipping_Settings
{
    private const OPTION_NAME = 'lexi_shipping_settings';
    private const TRANSIENT_SETTINGS = 'lexi_shipping_settings_v1';

    public static function defaults(): array
    {
        return array(
            'free_shipping_enabled' => true,
            'free_shipping_threshold' => 2500.0,
            'free_shipping_basis' => 'subtotal_after_discount',
            'banner_title_ar' => 'الشحن المجاني',
            'banner_missing_template_ar' => 'أضف {amount} لتحصل على شحن مجاني.',
            'banner_success_message_ar' => 'رائع! طلبك أصبح مؤهلاً للشحن المجاني.',
            'updated_at' => time(),
        );
    }

    public static function get(): array
    {
        $cached = get_transient(self::TRANSIENT_SETTINGS);
        if (is_array($cached)) {
            return $cached;
        }

        $stored = get_option(self::OPTION_NAME, array());
        $settings = self::sanitize(is_array($stored) ? $stored : array(), false);
        set_transient(self::TRANSIENT_SETTINGS, $settings, HOUR_IN_SECONDS);

        return $settings;
    }

    public static function save(array $input)
    {
        $settings = self::sanitize($input, true);
        if (is_wp_error($settings)) {
            return $settings;
        }

        $settings['updated_at'] = time();
        update_option(self::OPTION_NAME, $settings, false);
        update_option('lexi_shipping_settings_v', (string) $settings['updated_at'], false);
        self::invalidate_cache();

        return $settings;
    }

    public static function invalidate_cache(): void
    {
        delete_transient(self::TRANSIENT_SETTINGS);
        if (class_exists('Lexi_Merch') && method_exists('Lexi_Merch', 'invalidate_shipping_cache')) {
            Lexi_Merch::invalidate_shipping_cache();
        }
    }

    public static function evaluate(float $original_rate, float $subtotal_before_discount, float $subtotal_after_discount): array
    {
        $settings = self::get();
        $threshold = max(0.0, (float) ($settings['free_shipping_threshold'] ?? 0.0));
        $enabled = (bool) ($settings['free_shipping_enabled'] ?? false);
        $basis = (string) ($settings['free_shipping_basis'] ?? 'subtotal_after_discount');
        $eligible_subtotal = 'subtotal_before_discount' === $basis
            ? $subtotal_before_discount
            : $subtotal_after_discount;
        $eligible_subtotal = max(0.0, $eligible_subtotal);
        $applied = $enabled && $threshold > 0 && $eligible_subtotal >= $threshold;

        return array(
            'original_rate' => max(0.0, $original_rate),
            'rate' => $applied ? 0.0 : max(0.0, $original_rate),
            'free_shipping_applied' => $applied,
            'free_shipping_threshold' => $threshold,
            'missing_for_free_shipping' => $enabled && $threshold > 0
                ? max(0.0, $threshold - $eligible_subtotal)
                : 0.0,
            'eligible_subtotal' => $eligible_subtotal,
            'settings' => $settings,
        );
    }

    private static function sanitize(array $input, bool $strict)
    {
        $defaults = self::defaults();
        $merged = array_merge($defaults, $input);

        $threshold = (float) ($merged['free_shipping_threshold'] ?? $defaults['free_shipping_threshold']);
        if ($threshold < 0) {
            if ($strict) {
                return new WP_Error('invalid_free_shipping_threshold', 'حد الشحن المجاني يجب ألا يقل عن صفر.');
            }
            $threshold = $defaults['free_shipping_threshold'];
        }

        $basis = sanitize_key((string) ($merged['free_shipping_basis'] ?? $defaults['free_shipping_basis']));
        if (!in_array($basis, array('subtotal_before_discount', 'subtotal_after_discount'), true)) {
            if ($strict) {
                return new WP_Error('invalid_free_shipping_basis', 'أساس احتساب الشحن المجاني غير صالح.');
            }
            $basis = $defaults['free_shipping_basis'];
        }

        return array(
            'free_shipping_enabled' => self::bool_value($merged['free_shipping_enabled'] ?? true),
            'free_shipping_threshold' => $threshold,
            'free_shipping_basis' => $basis,
            'banner_title_ar' => sanitize_text_field((string) ($merged['banner_title_ar'] ?? $defaults['banner_title_ar'])),
            'banner_missing_template_ar' => sanitize_text_field((string) ($merged['banner_missing_template_ar'] ?? $defaults['banner_missing_template_ar'])),
            'banner_success_message_ar' => sanitize_text_field((string) ($merged['banner_success_message_ar'] ?? $defaults['banner_success_message_ar'])),
            'updated_at' => absint($merged['updated_at'] ?? $defaults['updated_at']),
        );
    }

    private static function bool_value($value): bool
    {
        return filter_var($value, FILTER_VALIDATE_BOOLEAN, FILTER_NULL_ON_FAILURE) ?? ((int) $value === 1);
    }
}
