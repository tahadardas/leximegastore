<?php

declare(strict_types=1);

require __DIR__ . '/support/wp_stubs.php';
require __DIR__ . '/support/wc_stubs.php';

function sanitize_title(string $value): string
{
    return rawurlencode(strtolower(str_replace(' ', '-', trim($value))));
}
class WP_Term
{
    public function __construct(public int $term_id, public string $name, public string $description = '')
    {
    }
}
function get_term_meta(int $id, string $key, bool $single = false)
{
    return 5 === $id && '_lexi_name_en' === $key ? 'Pens' : '';
}

$includes = __DIR__ . '/../lexi-api-deploy/lexi-api/includes/';
require $includes . 'class-localization.php';
require $includes . 'class-translation-admin.php';

$request = static function (array $params, string $header = ''): string {
    $r = new WP_REST_Request($params);
    $r->set_header('accept_language', $header);
    return Lexi_Localization::resolve($r);
};
lexi_check('ar' === $request(array()), 'Arabic by default');
lexi_check('en' === $request(array('lang' => 'en')), 'explicit parameter');
lexi_check('en' === $request(array(), 'fr-FR, en-US;q=0.9'), 'Accept-Language');
lexi_check('ar' === $request(array('lang' => 'ar'), 'en'), 'parameter wins');
lexi_check('ar' === $request(array('lang' => 'de')), 'unsupported value');

lexi_add_product(array(
    'id' => 1,
    'name' => 'قلم',
    'description' => 'وصف',
    'meta' => array(
        '_lexi_name_en' => 'Pen',
        '_lexi_attributes_en' => array(
            Lexi_Localization::attribute_key('اللون') => array(
                'label' => 'Colour',
                'options' => array(Lexi_Localization::attribute_key('أحمر') => 'Red'),
            ),
        ),
    ),
));
lexi_add_product(array('id' => 2, 'type' => 'variation', 'parent_id' => 1, 'name' => 'قلم - أحمر'));
$pen = wc_get_product(1);

Lexi_Localization::set_current('en');
lexi_check('قلم' === Lexi_Localization::product_name($pen), 'flag off keeps Arabic');

update_option('lexi_bilingual_content_enabled', 'yes');
Lexi_Localization::set_current('en');
lexi_check('Pen' === Lexi_Localization::product_name($pen), 'English name');
lexi_check('وصف' === Lexi_Localization::product_description($pen), 'missing field falls back');
lexi_check('partial' === Lexi_Localization::translation_status($pen), 'partial status');
lexi_check('Pen' === Lexi_Localization::product_name(wc_get_product(2)), 'variation uses parent translation');
lexi_check('Colour' === Lexi_Localization::attribute_label($pen, 'اللون', 'اللون'), 'attribute label');
lexi_check('Red' === Lexi_Localization::local_option_label($pen, 'اللون', 'أحمر'), 'option label');
lexi_check('أزرق' === Lexi_Localization::local_option_label($pen, 'اللون', 'أزرق'), 'option fallback');
lexi_check('Pens' === Lexi_Localization::term_name(new WP_Term(5, 'أقلام')), 'term name');
lexi_check('دفاتر' === Lexi_Localization::term_name(new WP_Term(6, 'دفاتر')), 'term fallback');
lexi_check('_en' === Lexi_Localization::cache_suffix(), 'cache suffix');
Lexi_Localization::set_current('ar');
lexi_check('_ar' === Lexi_Localization::cache_suffix(), 'Arabic has its own explicit cache namespace');
lexi_check('قلم' === Lexi_Localization::product_name($pen), 'Arabic unchanged');

// Without an object cache the keys are unchanged.
lexi_check(false === Lexi_Localization::uses_object_cache(), 'no object cache in the test environment');
Lexi_Localization::bump_cache_epoch();
lexi_check('_ar' === Lexi_Localization::cache_suffix(), 'bump is a no-op without an object cache');

$clean = Lexi_Translation_Admin::sanitize_attributes(array(
    'color' => array('label' => '<b>Colour</b>', 'options' => array('red' => 'Red', 'blue' => '')),
    'size' => array('label' => ''),
));
lexi_check(array('color' => array('label' => 'Colour', 'options' => array('red' => 'Red'))) === $clean, 'sanitized map');

echo "localization_test: OK ({$GLOBALS['lexi_test_checks']} checks)\n";
