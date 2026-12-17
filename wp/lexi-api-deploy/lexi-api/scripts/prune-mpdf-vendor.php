<?php
/**
 * Remove heavy mPDF bundled fonts that Lexi does not use.
 *
 * Lexi registers its own Arabic fonts from assets/fonts. Keeping mPDF's
 * bundled ttfonts directory adds roughly 85MB to the plugin package.
 */

$base = dirname(__DIR__);
$targets = array(
    $base . '/vendor/mpdf/mpdf/ttfonts',
    $base . '/vendor/mpdf/mpdf/.github',
    $base . '/vendor/mpdf/mpdf/tmp',
);

foreach ($targets as $target) {
    if (!is_dir($target)) {
        continue;
    }

    $items = new RecursiveIteratorIterator(
        new RecursiveDirectoryIterator($target, FilesystemIterator::SKIP_DOTS),
        RecursiveIteratorIterator::CHILD_FIRST
    );

    foreach ($items as $item) {
        if ($item->isDir()) {
            @rmdir($item->getPathname());
        } else {
            @unlink($item->getPathname());
        }
    }

    @rmdir($target);
}
