<?php
/**
 * wp-admin editing of English content: product panel, terms and attribute labels.
 *
 * @package Lexi_API
 */

defined('ABSPATH') || exit;

class Lexi_Translation_Admin
{
    private const NONCE = 'lexi_translation_nonce';
    private const ACTION = 'lexi_save_translation';

    public static function register(): void
    {
        add_filter('woocommerce_product_data_tabs', array(__CLASS__, 'product_tab'));
        add_action('woocommerce_product_data_panels', array(__CLASS__, 'product_panel'));
        add_action('woocommerce_admin_process_product_object', array(__CLASS__, 'save_product'));

        foreach (self::taxonomies() as $taxonomy) {
            add_action("{$taxonomy}_add_form_fields", array(__CLASS__, 'term_add_fields'));
            add_action("{$taxonomy}_edit_form_fields", array(__CLASS__, 'term_edit_fields'));
            add_action("created_{$taxonomy}", array(__CLASS__, 'save_term'));
            add_action("edited_{$taxonomy}", array(__CLASS__, 'save_term'));
        }

        add_action('woocommerce_after_add_attribute_fields', array(__CLASS__, 'attribute_add_field'));
        add_action('woocommerce_after_edit_attribute_fields', array(__CLASS__, 'attribute_edit_field'));
        add_action('woocommerce_attribute_added', array(__CLASS__, 'save_attribute_label'), 10, 2);
        add_action('woocommerce_attribute_updated', array(__CLASS__, 'save_attribute_label'), 10, 2);
    }

    /**
     * Categories, known brand taxonomies and every global attribute.
     *
     * @return array<int,string>
     */
    private static function taxonomies(): array
    {
        $taxonomies = array('product_cat', 'product_brand', 'pwb-brand', 'yith_product_brand', 'pa_brand', 'brand');
        if (function_exists('wc_get_attribute_taxonomy_names')) {
            $taxonomies = array_merge($taxonomies, wc_get_attribute_taxonomy_names());
        }
        return array_values(array_unique($taxonomies));
    }

    /* ── Product editor ───────────────────────────────────── */

    public static function product_tab(array $tabs): array
    {
        $tabs['lexi_translations'] = array(
            'label' => 'Lexi Translations — Arabic / English',
            'target' => 'lexi_translations_panel',
            'class' => array(),
            'priority' => 75,
        );
        return $tabs;
    }

    public static function product_panel(): void
    {
        global $post;
        $product = $post ? wc_get_product($post->ID) : null;
        if (!$product instanceof WC_Product) {
            return;
        }

        $status = array(
            'complete' => 'مكتملة — Complete',
            'partial' => 'جزئية — Partial',
            'none' => 'غير مترجم — Not translated',
        );

        echo '<div id="lexi_translations_panel" class="panel woocommerce_options_panel hidden">';
        wp_nonce_field(self::ACTION, self::NONCE);
        echo '<p><strong>Translation status:</strong> '
            . esc_html($status[Lexi_Localization::translation_status($product)]) . '</p>';

        // Arabic is edited in the standard WooCommerce fields.
        echo '<details style="padding:0 12px"><summary>العربية (current WooCommerce content)</summary>';
        echo '<p dir="rtl"><strong>' . esc_html($product->get_name()) . '</strong></p>';
        echo '<div dir="rtl">' . wp_kses_post($product->get_short_description()) . '</div>';
        echo '<div dir="rtl">' . wp_kses_post($product->get_description()) . '</div>';
        echo '</details>';

        echo '<h4 style="padding:0 12px">English</h4>';
        self::text_field('lexi_name_en', 'Product name', (string) $product->get_meta(Lexi_Localization::META_NAME));
        self::textarea_field('lexi_short_description_en', 'Short description', (string) $product->get_meta(Lexi_Localization::META_SHORT_DESCRIPTION));
        self::textarea_field('lexi_description_en', 'Description and specifications', (string) $product->get_meta(Lexi_Localization::META_DESCRIPTION), 10);
        self::text_field('lexi_image_alt_en', 'Image alt text (optional)', (string) $product->get_meta(Lexi_Localization::META_IMAGE_ALT));

        $map = Lexi_Localization::attribute_map($product);
        foreach ($product->get_attributes() as $attribute) {
            if (!$attribute instanceof WC_Product_Attribute) {
                continue;
            }
            $name = (string) $attribute->get_name();
            $key = Lexi_Localization::attribute_key($name);
            $base = 'lexi_attributes_en[' . $key . ']';

            echo '<h4 style="padding:0 12px" dir="auto">' . esc_html(wc_attribute_label($name)) . '</h4>';
            self::text_field($base . '[label]', 'Attribute label', (string) ($map[$key]['label'] ?? ''));

            if ($attribute->is_taxonomy()) {
                echo '<p>Values of this global attribute are translated on its terms screen.</p>';
                continue;
            }
            foreach ($attribute->get_options() as $option) {
                $option_key = Lexi_Localization::attribute_key((string) $option);
                self::text_field(
                    $base . '[options][' . $option_key . ']',
                    (string) $option,
                    (string) ($map[$key]['options'][$option_key] ?? '')
                );
            }
        }
        echo '</div>';
    }

    public static function save_product(WC_Product $product): void
    {
        if (!self::verified() || !current_user_can('edit_product', $product->get_id())) {
            return;
        }

        // phpcs:disable WordPress.Security.NonceVerification.Missing
        $post = wp_unslash($_POST);
        $values = array(
            Lexi_Localization::META_NAME => sanitize_text_field((string) ($post['lexi_name_en'] ?? '')),
            Lexi_Localization::META_SHORT_DESCRIPTION => wp_kses_post((string) ($post['lexi_short_description_en'] ?? '')),
            Lexi_Localization::META_DESCRIPTION => wp_kses_post((string) ($post['lexi_description_en'] ?? '')),
            Lexi_Localization::META_IMAGE_ALT => sanitize_text_field((string) ($post['lexi_image_alt_en'] ?? '')),
        );
        $values[Lexi_Localization::META_ATTRIBUTES] = self::sanitize_attributes($post['lexi_attributes_en'] ?? array());

        $changed = false;
        foreach ($values as $key => $value) {
            $old = $product->get_meta($key);
            if ((empty($value) && empty($old)) || $value === $old) {
                continue;
            }
            $changed = true;
            if (empty($value)) {
                $product->delete_meta_data($key);
            } else {
                $product->update_meta_data($key, $value);
            }
        }

        if ($changed) {
            $product->update_meta_data(Lexi_Localization::META_UPDATED_AT, gmdate('c'));
        }
    }

    /**
     * @param mixed $raw
     * @return array<string,array{label?:string,options?:array<string,string>}>
     */
    public static function sanitize_attributes($raw): array
    {
        $clean = array();
        foreach ((array) $raw as $key => $attribute) {
            $key = sanitize_title((string) $key);
            $entry = array();
            $label = sanitize_text_field((string) ($attribute['label'] ?? ''));
            if ('' !== $label) {
                $entry['label'] = $label;
            }
            foreach ((array) ($attribute['options'] ?? array()) as $option_key => $option) {
                $option = sanitize_text_field((string) $option);
                if ('' !== $option) {
                    $entry['options'][sanitize_title((string) $option_key)] = $option;
                }
            }
            if ('' !== $key && !empty($entry)) {
                $clean[$key] = $entry;
            }
        }
        return $clean;
    }

    private static function text_field(string $name, string $label, string $value): void
    {
        echo '<p class="form-field"><label>' . esc_html($label) . '</label>'
            . '<input type="text" dir="ltr" class="short" style="width:80%" name="' . esc_attr($name)
            . '" value="' . esc_attr($value) . '"></p>';
    }

    private static function textarea_field(string $name, string $label, string $value, int $rows = 4): void
    {
        echo '<p class="form-field"><label>' . esc_html($label) . '</label>'
            . '<textarea dir="ltr" style="width:80%;height:auto" rows="' . (int) $rows . '" name="'
            . esc_attr($name) . '">' . esc_textarea($value) . '</textarea></p>';
    }

    private static function verified(): bool
    {
        return isset($_POST[self::NONCE])
            && false !== wp_verify_nonce(sanitize_text_field(wp_unslash($_POST[self::NONCE])), self::ACTION);
    }

    /* ── Terms ────────────────────────────────────────────── */

    public static function term_add_fields(): void
    {
        wp_nonce_field(self::ACTION, self::NONCE);
        echo '<div class="form-field"><label for="lexi_name_en">English name</label>'
            . '<input type="text" dir="ltr" name="lexi_name_en" id="lexi_name_en"></div>';
        echo '<div class="form-field"><label for="lexi_description_en">English description</label>'
            . '<textarea dir="ltr" name="lexi_description_en" id="lexi_description_en"></textarea></div>';
    }

    public static function term_edit_fields(WP_Term $term): void
    {
        $name = (string) get_term_meta($term->term_id, Lexi_Localization::META_NAME, true);
        $description = (string) get_term_meta($term->term_id, Lexi_Localization::META_DESCRIPTION, true);

        echo '<tr class="form-field"><th><label for="lexi_name_en">English name</label></th><td>';
        wp_nonce_field(self::ACTION, self::NONCE);
        echo '<input type="text" dir="ltr" name="lexi_name_en" id="lexi_name_en" value="' . esc_attr($name) . '"></td></tr>';
        echo '<tr class="form-field"><th><label for="lexi_description_en">English description</label></th><td>'
            . '<textarea dir="ltr" name="lexi_description_en" id="lexi_description_en" rows="4">'
            . esc_textarea($description) . '</textarea></td></tr>';
    }

    public static function save_term(int $term_id): void
    {
        if (!self::verified() || !current_user_can('manage_product_terms')) {
            return;
        }

        update_term_meta(
            $term_id,
            Lexi_Localization::META_NAME,
            sanitize_text_field(wp_unslash((string) ($_POST['lexi_name_en'] ?? '')))
        );
        update_term_meta(
            $term_id,
            Lexi_Localization::META_DESCRIPTION,
            sanitize_textarea_field(wp_unslash((string) ($_POST['lexi_description_en'] ?? '')))
        );

        do_action('lexi_translations_updated', 'term', $term_id);
    }

    /* ── Global attribute labels ──────────────────────────── */

    public static function attribute_add_field(): void
    {
        wp_nonce_field(self::ACTION, self::NONCE);
        echo '<div class="form-field"><label for="lexi_attribute_label_en">English label</label>'
            . '<input type="text" dir="ltr" name="lexi_attribute_label_en" id="lexi_attribute_label_en"></div>';
    }

    public static function attribute_edit_field(): void
    {
        $id = absint($_GET['edit'] ?? 0);
        $taxonomy = $id ? wc_attribute_taxonomy_name_by_id($id) : '';
        $labels = (array) get_option(Lexi_Localization::OPTION_ATTRIBUTE_LABELS, array());

        echo '<tr class="form-field"><th><label for="lexi_attribute_label_en">English label</label></th><td>';
        wp_nonce_field(self::ACTION, self::NONCE);
        echo '<input type="text" dir="ltr" name="lexi_attribute_label_en" id="lexi_attribute_label_en" value="'
            . esc_attr((string) ($labels[$taxonomy] ?? '')) . '"></td></tr>';
    }

    public static function save_attribute_label($id, $data): void
    {
        if (!self::verified() || !current_user_can('manage_product_terms')) {
            return;
        }

        $taxonomy = wc_attribute_taxonomy_name((string) ($data['attribute_name'] ?? ''));
        $labels = (array) get_option(Lexi_Localization::OPTION_ATTRIBUTE_LABELS, array());
        $labels[$taxonomy] = sanitize_text_field(wp_unslash((string) ($_POST['lexi_attribute_label_en'] ?? '')));
        update_option(Lexi_Localization::OPTION_ATTRIBUTE_LABELS, array_filter($labels), false);

        do_action('lexi_translations_updated', 'attribute', (int) $id);
    }
}
