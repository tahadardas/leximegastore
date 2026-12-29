$file = 'c:\Users\BIG\StudioProjects\leximegastore\wp\lexi-api-deploy\lexi-api\lexi-api.php'
$bytes = [System.IO.File]::ReadAllBytes($file)
Write-Output "First 10 bytes: $($bytes[0]), $($bytes[1]), $($bytes[2]), $($bytes[3]), $($bytes[4])"

if ($bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
    $newContent = New-Object byte[] ($bytes.Length - 3)
    [Array]::Copy($bytes, 3, $newContent, 0, $bytes.Length - 3)
    [System.IO.File]::WriteAllBytes($file, $newContent)
    Write-Output "BOM removed successfully from lexi-api.php"
} else {
    Write-Output "No BOM to remove"
}

# Verify
$verify = [System.IO.File]::ReadAllBytes($file)
Write-Output "After fix - First 5 bytes: $($verify[0]), $($verify[1]), $($verify[2]), $($verify[3]), $($verify[4])"
