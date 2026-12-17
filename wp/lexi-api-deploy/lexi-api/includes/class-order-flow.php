<?php
/**
 * Shared order/payment/status helpers for operational flows.
 *
 * @package Lexi_API
 */

defined('ABSPATH') || exit;

class Lexi_Order_Flow
{
    public const PAYMENT_METHOD_COD = 'cod';
    public const PAYMENT_METHOD_SHAMCASH = 'sham_cash';
    public const PAYMENT_METHOD_SHAMCASH_LEGACY = 'shamcash';
    /** Provider-verified ShamCash; never enters the proof-based workflow. */
    public const PAYMENT_METHOD_SHAMCASH_ELECTRONIC = 'sham_cash_electronic';

    public const STATUS_PENDING_VERIFICATION = 'pending-verification';
    public const STATUS_PENDING_VERIFICATION_LEGACY = 'pending-verificat';
    public const STATUS_OUT_FOR_DELIVERY = 'out-for-delivery';
    public const STATUS_DELIVERED_UNPAID = 'delivered-unpaid';

    /**
     * @return array<int,string>
     */
    public static function shamcash_payment_ids(): array
    {
        return array(
            self::PAYMENT_METHOD_SHAMCASH,
            self::PAYMENT_METHOD_SHAMCASH_LEGACY,
        );
    }

    public static function canonical_shamcash_payment_id(): string
    {
        return self::PAYMENT_METHOD_SHAMCASH;
    }

    public static function normalize_payment_method(string $raw): string
    {
        $value = strtolower(trim($raw));
        $value = str_replace('-', '_', $value);

        if ($value === self::PAYMENT_METHOD_COD) {
            return self::PAYMENT_METHOD_COD;
        }

        if (in_array($value, self::shamcash_payment_ids(), true)) {
            return self::PAYMENT_METHOD_SHAMCASH;
        }

        return $value;
    }

    public static function is_shamcash_method(string $raw): bool
    {
        return in_array(
            self::normalize_payment_method($raw),
            self::shamcash_payment_ids(),
            true
        ) || self::normalize_payment_method($raw) === self::PAYMENT_METHOD_SHAMCASH;
    }

    public static function resolve_order_payment_method(WC_Order $order): string
    {
        // WooCommerce's payment_method field is the canonical source. Older
        // app builds also wrote a custom meta value which can become stale
        // after an order is edited or migrated. Prefer a recognized native
        // value so a COD order can never be mistaken for ShamCash.
        $native = self::normalize_payment_method((string) $order->get_payment_method());
        if (in_array($native, array(self::PAYMENT_METHOD_COD, self::PAYMENT_METHOD_SHAMCASH, self::PAYMENT_METHOD_SHAMCASH_ELECTRONIC), true)) {
            return $native;
        }

        $meta = self::normalize_payment_method((string) $order->get_meta('_lexi_payment_method'));
        if (in_array($meta, array(self::PAYMENT_METHOD_COD, self::PAYMENT_METHOD_SHAMCASH), true)) {
            return $meta;
        }

        return '' !== $native ? $native : $meta;
    }

    public static function is_shamcash_order(WC_Order $order): bool
    {
        return self::resolve_order_payment_method($order) === self::PAYMENT_METHOD_SHAMCASH;
    }

    public static function is_electronic_order(WC_Order $order): bool
    {
        return self::resolve_order_payment_method($order) === self::PAYMENT_METHOD_SHAMCASH_ELECTRONIC;
    }

    public static function is_cod_order(WC_Order $order): bool
    {
        return self::resolve_order_payment_method($order) === self::PAYMENT_METHOD_COD;
    }

    /**
     * Resolve a ShamCash proof URL across current and legacy metadata.
     *
     * Some historical uploads stored the attachment id successfully but the
     * derived URL meta was left empty. Treating those orders as proof-less
     * causes a false 422 response in the admin approval flow.
     */
    public static function resolve_shamcash_proof_url(WC_Order $order): string
    {
        foreach (array('_lexi_shamcash_proof_url', '_lexi_payment_proof_url') as $meta_key) {
            $url = trim((string) $order->get_meta($meta_key));
            if ('' !== $url) {
                return function_exists('esc_url_raw') ? esc_url_raw($url) : $url;
            }
        }

        if (!function_exists('wp_get_attachment_url')) {
            return '';
        }

        foreach (array('_lexi_shamcash_proof_attachment_id', '_lexi_payment_proof_id') as $meta_key) {
            $attachment_id = (int) $order->get_meta($meta_key);
            if ($attachment_id <= 0) {
                continue;
            }

            $url = wp_get_attachment_url($attachment_id);
            if (is_string($url) && '' !== trim($url)) {
                $url = trim($url);
                return function_exists('esc_url_raw') ? esc_url_raw($url) : $url;
            }
        }

        return '';
    }

    public static function normalize_public_status(string $raw): string
    {
        $status = strtolower(trim($raw));
        if (strpos($status, 'wc-') === 0) {
            $status = substr($status, 3);
        }
        $status = str_replace('_', '-', $status);

        if (in_array(
            $status,
            self::pending_verification_statuses(),
            true
        )) {
            return self::STATUS_PENDING_VERIFICATION;
        }

        return $status;
    }

    /**
     * DB-safe status used when persisting ShamCash "pending verification".
     *
     * WordPress `post_status` is limited to 20 chars. The full key
     * `wc-pending-verification` can be truncated by storage layers, so we store
     * the safe slug and normalize to `pending-verification` in API responses.
     */
    public static function pending_verification_storage_status(): string
    {
        return self::STATUS_PENDING_VERIFICATION_LEGACY;
    }

    /**
     * @return array<int,string>
     */
    public static function pending_verification_statuses(): array
    {
        return array(
            self::STATUS_PENDING_VERIFICATION,
            self::STATUS_PENDING_VERIFICATION_LEGACY,
            'on-hold',
        );
    }

    /**
     * Format the item name to include its variation attributes.
     * Often used to ensure color/size selected by the customer is visible
     * in the app or emails.
     */
    public static function format_order_item_name(WC_Order_Item $item): string
    {
        $name = (string) $item->get_name();

        if (is_callable(array($item, 'get_formatted_meta_data'))) {
            $formatted_meta = $item->get_formatted_meta_data('');
            if (!empty($formatted_meta)) {
                $meta_strings = array();
                foreach ($formatted_meta as $meta) {
                    $meta_strings[] = wp_strip_all_tags(trim((string) $meta->display_key)) . ': ' . wp_strip_all_tags(trim((string) $meta->display_value));
                }
                if (!empty($meta_strings)) {
                    $name .= ' - ' . implode(', ', $meta_strings);
                }
            }
        }

        return $name;
    }
}
