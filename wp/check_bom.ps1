$files = Get-ChildItem -Path 'c:\Users\BIG\StudioProjects\leximegastore\wp\lexi-api-deploy\lexi-api' -Recurse -Filter '*.php'
$found = $false
foreach ($f in $files) {
    $bytes = [System.IO.File]::ReadAllBytes($f.FullName)
    if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
        Write-Output "BOM FOUND: $($f.FullName)"
        $found = $true
    }
}
if (-not $found) {
    Write-Output "No BOM found in any PHP file."
}
