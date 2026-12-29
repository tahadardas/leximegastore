<?php
require_once('wp-load.php');
if (!class_exists('Lexi_Merch')) {
    echo "Lexi_Merch does not exist\n";
    exit;
}
$payload = Lexi_Merch::get_public_categories_strip_payload();
header('Content-Type: application/json');
echo json_encode($payload, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE);
