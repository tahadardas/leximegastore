<?php
/**
 * Every Lexi_Class::method() call in the plugin must name a method that exists.
 * A missing one is only found when that hook runs, and then it kills the page.
 *
 * Run: php wp/tests/static_calls_test.php
 */

$root = __DIR__ . '/../lexi-api-deploy/lexi-api';
$sources = array();
$iterator = new RecursiveIteratorIterator(new RecursiveDirectoryIterator($root, FilesystemIterator::SKIP_DOTS));
foreach ($iterator as $file) {
    if ('php' === $file->getExtension()) {
        // Tokens without comments, so commented-out code is not reported.
        $code = '';
        foreach (token_get_all(file_get_contents($file->getPathname())) as $token) {
            if (is_array($token)) {
                $code .= in_array($token[0], array(T_COMMENT, T_DOC_COMMENT), true) ? ' ' : $token[1];
            } else {
                $code .= $token;
            }
        }
        $sources[$file->getFilename()] = $code;
    }
}

$methods = array();
foreach ($sources as $code) {
    if (preg_match('/^\s*(?:final\s+|abstract\s+)?class\s+(Lexi_\w+)/m', $code, $class)) {
        preg_match_all('/function\s+(\w+)\s*\(/', $code, $found);
        $methods[$class[1]] = array_map('strtolower', $found[1]);
    }
}

$missing = array();
foreach ($sources as $name => $code) {
    preg_match_all('/\b(Lexi_\w+)::(\w+)\s*\(/', $code, $calls, PREG_SET_ORDER);
    foreach ($calls as $call) {
        if (isset($methods[$call[1]]) && !in_array(strtolower($call[2]), $methods[$call[1]], true)) {
            $missing[] = "$name: {$call[1]}::{$call[2]}()";
        }
    }
}

if ($missing) {
    fwrite(STDERR, "FAIL: undefined methods\n" . implode("\n", array_unique($missing)) . "\n");
    exit(1);
}
echo 'static_calls_test: OK (' . count($methods) . " classes)\n";
