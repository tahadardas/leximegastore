# Uploads the four changed Lexi API plugin files to the VPS and installs them.
# Run it yourself from PowerShell; SSH will ask for the server password,
# which is never stored in this script.
#
#   powershell -ExecutionPolicy Bypass -File scripts\deploy-lexi-api-plugin.ps1
#
# Safe by design: it backs up the existing files first, checks PHP syntax and
# restores the backup automatically if the check fails.

param(
    [string]$Server = 'root@179.198.194.108'
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$src = Join-Path $root 'wp\lexi-api-deploy\lexi-api\includes'
$files = @('class-security.php', 'class-routes-orders.php', 'class-android-app-links.php', 'class-share-links.php')

foreach ($f in $files) {
    if (-not (Test-Path (Join-Path $src $f))) { throw "Missing $f in $src" }
}

Write-Host '1/3 Uploading files to /tmp (enter the server password when asked)...'
foreach ($f in $files) {
    scp (Join-Path $src $f) "${Server}:/tmp/lexi-$f"
    if ($LASTEXITCODE -ne 0) { throw "Upload of $f failed" }
}

$remote = @'
set -e
dirs=$(find /home /var/www -type d -path '*/wp-content/plugins/lexi-api/includes' 2>/dev/null)
if [ -z "$dirs" ]; then echo "Plugin folder not found"; exit 1; fi
echo "Found:"; echo "$dirs"
for d in $dirs; do
  stamp=$(date +%Y%m%d-%H%M%S)
  owner=$(stat -c '%U:%G' "$d")
  mkdir -p "$d/../.backup-$stamp"
  for f in class-security.php class-routes-orders.php class-android-app-links.php class-share-links.php; do
    cp -a "$d/$f" "$d/../.backup-$stamp/$f"
    cp "/tmp/lexi-$f" "$d/$f"
    chown "$owner" "$d/$f"
  done
  ok=1
  for f in class-security.php class-routes-orders.php class-android-app-links.php class-share-links.php; do
    php -l "$d/$f" >/dev/null 2>&1 || ok=0
  done
  if [ "$ok" = 1 ]; then
    echo "Installed in $d (backup: $d/../.backup-$stamp)"
  else
    echo "PHP syntax check FAILED, restoring backup"
    for f in class-security.php class-routes-orders.php class-android-app-links.php class-share-links.php; do
      cp -a "$d/../.backup-$stamp/$f" "$d/$f"
    done
    exit 1
  fi
done
rm -f /tmp/lexi-class-security.php /tmp/lexi-class-routes-orders.php /tmp/lexi-class-android-app-links.php /tmp/lexi-class-share-links.php
'@

Write-Host '2/3 Installing on the server (enter the password again)...'
$tmp = Join-Path $env:TEMP 'lexi-install.sh'
[System.IO.File]::WriteAllText($tmp, ($remote -replace "`r", ''), (New-Object System.Text.UTF8Encoding($false)))
scp $tmp "${Server}:/tmp/lexi-install.sh"
if ($LASTEXITCODE -ne 0) { throw 'Upload of install script failed' }
ssh $Server 'bash /tmp/lexi-install.sh; rc=$?; rm -f /tmp/lexi-install.sh; exit $rc'
if ($LASTEXITCODE -ne 0) { throw 'Remote install failed; backup restored if syntax check failed.' }

Write-Host '3/3 Done. Open My Orders in the app to test.'
