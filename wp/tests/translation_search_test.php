<?php

declare(strict_types=1);

require __DIR__ . '/support/wp_stubs.php';

$includes = __DIR__ . '/../lexi-api-deploy/lexi-api/includes/';
require $includes . 'class-localization.php';
require $includes . 'class-translation-search.php';

class Lexi_Search_WPDB extends Lexi_Test_WPDB
{
    public string $posts = 'wp_posts';
    public string $postmeta = 'wp_postmeta';
    public string $terms = 'wp_terms';
    public string $termmeta = 'wp_termmeta';
    public string $term_taxonomy = 'wp_term_taxonomy';
    public string $term_relationships = 'wp_term_relationships';
    public function esc_like(string $v): string
    {
        return addcslashes($v, '_%\\');
    }
    public function get_col(string $sql): array
    {
        // SQLite needs the escape character spelled out.
        $sql = preg_replace("/LIKE ('(?:[^']|'')*')/", "LIKE $1 ESCAPE '\\\\'", $sql);
        return $this->pdo->query($sql)->fetchAll(PDO::FETCH_COLUMN);
    }
}
function esc_sql(string $v): string
{
    return str_replace("'", "''", $v);
}
function wp_get_post_parent_id(int $id): int
{
    return 3 === $id ? 2 : 0;
}

$GLOBALS['wpdb'] = $db = new Lexi_Search_WPDB();
foreach (array(
    'CREATE TABLE wp_posts (ID int, post_type text, post_status text)',
    'CREATE TABLE wp_postmeta (post_id int, meta_key text, meta_value text)',
    'CREATE TABLE wp_terms (term_id int, name text)',
    'CREATE TABLE wp_termmeta (term_id int, meta_key text, meta_value text)',
    'CREATE TABLE wp_term_taxonomy (term_taxonomy_id int, term_id int, taxonomy text)',
    'CREATE TABLE wp_term_relationships (object_id int, term_taxonomy_id int)',
    "INSERT INTO wp_posts VALUES (1,'product','publish'),(2,'product','publish'),(3,'product_variation','publish'),(4,'product','draft')",
    "INSERT INTO wp_postmeta VALUES (1,'_lexi_name_en','Blue pen'),(2,'_lexi_name_en','Penholder'),(4,'_lexi_name_en','Pen draft'),(3,'_sku','PEN-9')",
    "INSERT INTO wp_terms VALUES (7,'دفاتر')",
    "INSERT INTO wp_termmeta VALUES (7,'_lexi_name_en','Notebooks')",
    "INSERT INTO wp_term_taxonomy VALUES (70,7,'product_cat')",
    'INSERT INTO wp_term_relationships VALUES (1,70)',
) as $sql) {
    $db->pdo->exec($sql);
}

lexi_check(array() === Lexi_Translation_Search::candidate_ids('pen', 10), 'flag off adds nothing');
update_option('lexi_bilingual_content_enabled', 'yes');

lexi_check(array(2, 1) === Lexi_Translation_Search::candidate_ids('pen', 10), 'prefix first, drafts excluded');
lexi_check(array(1) === Lexi_Translation_Search::candidate_ids('notebook', 10), 'translated category');
lexi_check(array(1) === Lexi_Translation_Search::candidate_ids('دفاتر', 10), 'Arabic category');
lexi_check(array(2) === Lexi_Translation_Search::candidate_ids('pen', 1), 'limit respected');
lexi_check(array() === Lexi_Translation_Search::candidate_ids('%', 10), 'wildcards are literal');
lexi_check(array(2) === Lexi_Translation_Search::exact_sku_ids('PEN-9'), 'variation SKU maps to parent');

echo "translation_search_test: OK ({$GLOBALS['lexi_test_checks']} checks)\n";
