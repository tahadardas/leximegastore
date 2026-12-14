<?php
/**
 * Extra search candidates from translated and taxonomy text.
 *
 * Every query is bounded by the caller's limit; nothing loads the catalogue.
 *
 * @package Lexi_API
 */

defined('ABSPATH') || exit;

class Lexi_Translation_Search
{
    private const PRODUCT_META_KEYS = array(
        Lexi_Localization::META_NAME,
        Lexi_Localization::META_SHORT_DESCRIPTION,
        Lexi_Localization::META_ATTRIBUTES,
    );

    /** @return array<int,int> Published products whose SKU is exactly the query. */
    public static function exact_sku_ids(string $query): array
    {
        global $wpdb;

        return self::ids($wpdb->prepare(
            "SELECT p.ID
             FROM {$wpdb->postmeta} pm
             INNER JOIN {$wpdb->posts} p ON p.ID = pm.post_id
             WHERE pm.meta_key = '_sku' AND pm.meta_value = %s
               AND p.post_type IN ('product', 'product_variation') AND p.post_status = 'publish'
             ORDER BY p.ID DESC
             LIMIT 10",
            $query
        ), true);
    }

    /**
     * English product text plus category, brand and attribute names in either
     * language. Name prefixes rank first; ties break on id.
     *
     * @return array<int,int>
     */
    public static function candidate_ids(string $query, int $limit): array
    {
        if (!Lexi_Localization::is_enabled() || '' === trim($query)) {
            return array();
        }

        global $wpdb;
        $like = '%' . $wpdb->esc_like(trim($query)) . '%';
        $prefix = $wpdb->esc_like(trim($query)) . '%';
        $keys = "'" . implode("','", array_map('esc_sql', self::PRODUCT_META_KEYS)) . "'";

        $by_meta = self::ids($wpdb->prepare(
            "SELECT p.ID
             FROM {$wpdb->postmeta} pm
             INNER JOIN {$wpdb->posts} p ON p.ID = pm.post_id
             WHERE pm.meta_key IN ({$keys}) AND pm.meta_value LIKE %s
               AND p.post_type = 'product' AND p.post_status = 'publish'
             GROUP BY p.ID
             ORDER BY MAX(CASE WHEN pm.meta_value LIKE %s THEN 1 ELSE 0 END) DESC, p.ID DESC
             LIMIT %d",
            $like,
            $prefix,
            $limit
        ));

        $by_term = self::ids($wpdb->prepare(
            "SELECT DISTINCT p.ID
             FROM {$wpdb->term_taxonomy} tt
             INNER JOIN {$wpdb->terms} t ON t.term_id = tt.term_id
             LEFT JOIN {$wpdb->termmeta} tm ON tm.term_id = t.term_id AND tm.meta_key = %s
             INNER JOIN {$wpdb->term_relationships} tr ON tr.term_taxonomy_id = tt.term_taxonomy_id
             INNER JOIN {$wpdb->posts} p ON p.ID = tr.object_id
             WHERE (tt.taxonomy IN ('product_cat', 'product_brand', 'pwb-brand', 'yith_product_brand', 'brand')
                    OR tt.taxonomy LIKE %s)
               AND (t.name LIKE %s OR tm.meta_value LIKE %s)
               AND p.post_type = 'product' AND p.post_status = 'publish'
             ORDER BY p.ID DESC
             LIMIT %d",
            Lexi_Localization::META_NAME,
            $wpdb->esc_like('pa_') . '%',
            $like,
            $like,
            $limit
        ));

        return array_slice(array_values(array_unique(array_merge($by_meta, $by_term))), 0, $limit);
    }

    /** @return array<int,int> */
    private static function ids(string $sql, bool $map_variations = false): array
    {
        global $wpdb;
        $ids = array_map('intval', (array) $wpdb->get_col($sql));
        if ($map_variations) {
            $ids = array_map(static function (int $id): int {
                return (int) (wp_get_post_parent_id($id) ?: $id);
            }, $ids);
        }
        return array_values(array_unique($ids));
    }
}
