# Uploads changed Lexi API plugin files to the VPS and installs them.
# Run it yourself from PowerShell; SSH will ask for the server password,
# which is never stored in this script.
#
#   powershell -ExecutionPolicy Bypass -File scripts\deploy-lexi-api-plugin.ps1
#
# Safe by design: it backs up every file it replaces, checks PHP syntax of the
# PHP files and restores the backup automatically if the check fails.
# Paths are relative to the plugin folder (wp\lexi-api-deploy\lexi-api).

param(
    [string]$Server = 'root@179.198.194.108',
    [string[]]$Files = @(
        'lexi-api.php',
        'includes/class-push.php',
        'includes/class-share-links.php',
        'assets/js/admin-dashboard.js'
    )
)

$ErrorActionPreference = 'Stop'
# `powershell -File` passes -Files a,b as ONE string; split it.
$Files = @($Files | ForEach-Object { $_ -split ',' } | Where-Object { $_.Trim() } | ForEach-Object { $_.Trim() })
$root = Split-Path -Parent $PSScriptRoot
$pluginRoot = Join-Path $root 'wp\lexi-api-deploy\lexi-api'

foreach ($f in $Files) {
    if (-not (Test-Path (Join-Path $pluginRoot $f))) { throw "Missing $f in $pluginRoot" }
}

Write-Host '1/3 Uploading files to /tmp (enter the server password when asked)...'
foreach ($f in $Files) {
    $flat = $f -replace '[\\/]', '__'
    scp (Join-Path $pluginRoot $f) "${Server}:/tmp/lexi-$flat"
    if ($LASTEXITCODE -ne 0) { throw "Upload of $f failed" }
}

$list = ($Files | ForEach-Object { "'" + ($_ -replace '\\', '/') + "'" }) -join ' '

$remote = @'
set -e
FILES=(__LIST__)
roots=$(find /home /var/www -type f -path '*/wp-content/plugins/lexi-api/lexi-api.php' 2>/dev/null | xargs -r -n1 dirname)
if [ -z "$roots" ]; then echo "Plugin folder not found"; exit 1; fi
echo "Found:"; echo "$roots"
for r in $roots; do
  stamp=$(date +%Y%m%d-%H%M%S)
  owner=$(stat -c '%U:%G' "$r/lexi-api.php")
  bk="$r/.backup-$stamp"
  mkdir -p "$bk"
  for f in "${FILES[@]}"; do
    flat=$(echo "$f" | sed 's#/#__#g')
    mkdir -p "$bk/$(dirname "$f")"
    if [ -f "$r/$f" ]; then cp -a "$r/$f" "$bk/$f"; fi
    cp "/tmp/lexi-$flat" "$r/$f"
    chown "$owner" "$r/$f"
  done
  ok=1
  for f in "${FILES[@]}"; do
    case "$f" in *.php) php -l "$r/$f" >/dev/null 2>&1 || ok=0 ;; esac
  done
  if [ "$ok" = 1 ]; then
    echo "Installed in $r (backup: $bk)"
  else
    echo "PHP syntax check FAILED, restoring backup"
    for f in "${FILES[@]}"; do
      if [ -f "$bk/$f" ]; then cp -a "$bk/$f" "$r/$f"; fi
    done
    exit 1
  fi
done
for f in "${FILES[@]}"; do rm -f "/tmp/lexi-$(echo "$f" | sed 's#/#__#g')"; done
'@
$remote = $remote.Replace('__LIST__', $list)

Write-Host '2/3 Installing on the server (enter the password again)...'
$tmp = Join-Path $env:TEMP 'lexi-install.sh'
[System.IO.File]::WriteAllText($tmp, ($remote -replace "`r", ''), (New-Object System.Text.UTF8Encoding($false)))
scp $tmp "${Server}:/tmp/lexi-install.sh"
if ($LASTEXITCODE -ne 0) { throw 'Upload of install script failed' }
ssh $Server 'bash /tmp/lexi-install.sh; rc=$?; rm -f /tmp/lexi-install.sh; exit $rc'
if ($LASTEXITCODE -ne 0) { throw 'Remote install failed; backup restored if syntax check failed.' }

Write-Host '3/3 Done. Reload the Lexi Dashboard (Ctrl+F5) and open the Notifications tab.'
