<?php
/**
 * Request-scoped content language and translated display values.
 *
 * Arabic lives in the normal WooCommerce fields. English is optional metadata
 * and every value falls back to Arabic on its own. Only display text is ever
 * translated: ids, slugs, SKUs, prices and stock are untouched.
 *
 * @package Lexi_API
 */

defined('ABSPATH') || exit;

class Lexi_Localization
{
    public const DEFAULT_LANGUAGE = 'ar';
    public const SUPPORTED = array('ar', 'en');
    public const OPTION_ENABLED = 'lexi_bilingual_content_enabled';
    /** taxonomy => English label of a global attribute. */
    public const OPTION_ATTRIBUTE_LABELS = 'lexi_attribute_labels_en';

    public const META_NAME = '_lexi_name_en';
    public const META_DESCRIPTION = '_lexi_description_en';
    public const META_SHORT_DESCRIPTION = '_lexi_short_description_en';
    public const META_ATTRIBUTES = '_lexi_attributes_en';
    public const META_IMAGE_ALT = '_lexi_image_alt_en';
    public const META_UPDATED_AT = '_lexi_translation_updated_at';

    private static string $current = self::DEFAULT_LANGUAGE;

    public static function register(): void
    {
        add_filter('rest_request_before_callbacks', array(__CLASS__, 'begin_request'), 5, 3);
        add_filter('rest_request_after_callbacks', array(__CLASS__, 'end_request'), 99, 3);
    }

    public static function is_enabled(): bool
    {
        return 'yes' === (string) get_option(self::OPTION_ENABLED, 'no');
    }

    public static function current(): string
    {
        return self::$current;
    }

    /** For code that renders outside a REST request (emails, notifications). */
    public static function set_current(string $language): string
    {
        $previous = self::$current;
        self::$current = self::is_enabled() ? self::normalize($language) : self::DEFAULT_LANGUAGE;
        return $previous;
    }

    public static function normalize(string $language): string
    {
        $primary = strtolower(substr(trim($language), 0, 2));
        return in_array($primary, self::SUPPORTED, true) ? $primary : self::DEFAULT_LANGUAGE;
    }

    /** Explicit `lang`, then Accept-Language, then Arabic. */
    public static function resolve(WP_REST_Request $request): string
    {
        $explicit = strtolower(trim((string) $request->get_param('lang')));
        if (in_array($explicit, self::SUPPORTED, true)) {
            return $explicit;
        }

        foreach (explode(',', (string) $request->get_header('accept_language')) as $entry) {
            $primary = strtolower(substr(trim($entry), 0, 2));
            if (in_array($primary, self::SUPPORTED, true)) {
                return $primary;
            }
        }

        return self::DEFAULT_LANGUAGE;
    }

    public static function begin_request($response, $handler, $request)
    {
        if (!$request instanceof WP_REST_Request) {
            return $response;
        }
        $route = (string) $request->get_route();
        // Admin screens edit what they read, so they always get the Arabic source.
        if (0 === strpos($route, '/' . LEXI_API_NAMESPACE . '/') && false === strpos($route, '/admin/')) {
            self::set_current(self::resolve($request));
        }
        return $response;
    }

    public static function end_request($response, $handler, $request)
    {
        self::$current = self::DEFAULT_LANGUAGE;
        // The language can come from Accept-Language, so shared caches must
        // keep the languages apart. An explicit `lang` is the canonical form.
        if ($response instanceof WP_REST_Response && $request instanceof WP_REST_Request
            && 0 === strpos((string) $request->get_route(), '/' . LEXI_API_NAMESPACE . '/')
            && method_exists($response, 'header')) {
            $response->header('Vary', 'Accept-Language', false);
        }
        return $response;
    }

    /** Suffix that keeps cached payloads of different languages apart. */
    public static function cache_suffix(): string
    {
        // Both languages are explicit; Arabic is no longer the empty suffix.
        // With a persistent object cache (Redis) transients no longer live in
        // wp_options, so they cannot be found and deleted by name prefix.
        // The epoch is part of the key instead: bumping it retires every
        // cached payload at once. Without such a cache nothing changes.
        return '_' . self::$current . self::epoch_suffix();
    }

    public static function uses_object_cache(): bool
    {
        return function_exists('wp_using_ext_object_cache') && wp_using_ext_object_cache();
    }

    private static function epoch_suffix(): string
    {
        return self::uses_object_cache() ? '_e' . (int) get_option('lexi_cache_epoch', 1) : '';
    }

    /** Retire all epoch-keyed payloads. A no-op unless an object cache is in use. */
    public static function bump_cache_epoch(): void
    {
        if (self::uses_object_cache()) {
            update_option('lexi_cache_epoch', (int) get_option('lexi_cache_epoch', 1) + 1, true);
        }
    }

    /** Delete one cached payload in every language, and its older unsuffixed form. */
    public static function delete_transient_all(string $base): void
    {
        delete_transient($base);
        foreach (self::SUPPORTED as $language) {
            delete_transient($base . '_' . $language);
        }
        self::bump_cache_epoch();
    }

    public static function pick(string $arabic, $english): string
    {
        $english = is_string($english) ? trim($english) : '';
        return 'en' === self::$current && '' !== $english ? $english : $arabic;
    }

    /* ── Products ─────────────────────────────────────────── */

    public static function product_name(WC_Product $product): string
    {
        return self::pick((string) $product->get_name(), self::product_meta($product, self::META_NAME));
    }

    public static function product_description(WC_Product $product): string
    {
        return self::pick((string) $product->get_description(), self::product_meta($product, self::META_DESCRIPTION));
    }

    public static function product_short_description(WC_Product $product): string
    {
        return self::pick(
            (string) $product->get_short_description(),
            self::product_meta($product, self::META_SHORT_DESCRIPTION)
        );
    }

    /** complete | partial | none, counting only fields that exist in Arabic. */
    public static function translation_status(WC_Product $product): string
    {
        $pairs = array(
            array((string) $product->get_name(), self::META_NAME),
            array((string) $product->get_short_description(), self::META_SHORT_DESCRIPTION),
            array((string) $product->get_description(), self::META_DESCRIPTION),
        );

        $needed = 0;
        $done = 0;
        foreach ($pairs as $pair) {
            if ('' === trim($pair[0])) {
                continue;
            }
            $needed++;
            if ('' !== trim((string) self::product_meta($product, $pair[1]))) {
                $done++;
            }
        }

        if (0 === $done) {
            return 'none';
        }
        return $done === $needed ? 'complete' : 'partial';
    }

    private static function product_meta(WC_Product $product, string $key): string
    {
        $value = (string) $product->get_meta($key);
        if ('' === $value && $product->is_type('variation')) {
            $parent = wc_get_product($product->get_parent_id());
            $value = $parent ? (string) $parent->get_meta($key) : '';
        }
        return $value;
    }

    /* ── Attributes ───────────────────────────────────────── */

    /** Stable key of an attribute or of a local option; never translated text. */
    public static function attribute_key(string $value): string
    {
        return sanitize_title($value);
    }

    public static function attribute_label(WC_Product $product, string $name, string $arabic): string
    {
        $labels = (array) get_option(self::OPTION_ATTRIBUTE_LABELS, array());
        $map = self::attribute_map($product);
        $key = self::attribute_key($name);

        return self::pick($arabic, $map[$key]['label'] ?? ($labels[$name] ?? ''));
    }

    /** Label of a value of a product-local (non taxonomy) attribute. */
    public static function local_option_label(WC_Product $product, string $name, string $value): string
    {
        $map = self::attribute_map($product);
        return self::pick($value, $map[self::attribute_key($name)]['options'][self::attribute_key($value)] ?? '');
    }

    /**
     * @return array<string,array{label?:string,options?:array<string,string>}>
     */
    public static function attribute_map(WC_Product $product): array
    {
        $map = $product->get_meta(self::META_ATTRIBUTES);
        return is_array($map) ? $map : array();
    }

    /* ── Terms (categories, brands, attribute values) ─────── */

    /**
     * English override for a few store-wide home/shipping texts kept in the
     * option `lexi_home_texts_en` (key => English text). Arabic is returned
     * when the language is not English or no English text was saved.
     */
    public static function home_text(string $key, string $arabic): string
    {
        if ('en' !== self::$current) {
            return $arabic;
        }
        $texts = get_option('lexi_home_texts_en', array());
        return self::pick($arabic, is_array($texts) ? ($texts[$key] ?? '') : '');
    }

    public static function term_name(WP_Term $term): string
    {
        return self::pick((string) $term->name, get_term_meta($term->term_id, self::META_NAME, true));
    }

    public static function term_description(WP_Term $term): string
    {
        return self::pick((string) $term->description, get_term_meta($term->term_id, self::META_DESCRIPTION, true));
    }
}
