$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$distDirectory = Join-Path $projectRoot 'dist'
$apkSource = Join-Path $projectRoot 'build\app\outputs\flutter-apk\app-release.apk'
$apkDestination = Join-Path $distDirectory 'leximegastore-2.0.0+4-release.apk'
$aabSource = Join-Path $projectRoot 'build\app\outputs\bundle\release\app-release.aab'
$aabDestination = Join-Path $distDirectory 'leximegastore-2.0.0+4-release.aab'
$pluginSource = Join-Path $projectRoot 'wp\lexi-api-deploy\lexi-api'
$pluginDestination = Join-Path $distDirectory 'lexi-api-1.3.26-server.zip'

New-Item -ItemType Directory -Path $distDirectory -Force | Out-Null

Push-Location $projectRoot
try {
    flutter test --no-pub
    if ($LASTEXITCODE -ne 0) {
        throw "Flutter tests failed with exit code $LASTEXITCODE."
    }

    flutter build apk --release --no-pub
    if ($LASTEXITCODE -ne 0) {
        throw "Flutter APK build failed with exit code $LASTEXITCODE."
    }

    flutter build appbundle --release --no-pub
    if ($LASTEXITCODE -ne 0) {
        throw "Flutter app bundle build failed with exit code $LASTEXITCODE."
    }

    Copy-Item -LiteralPath $apkSource -Destination $apkDestination -Force
    Copy-Item -LiteralPath $aabSource -Destination $aabDestination -Force
    Compress-Archive -Path $pluginSource -DestinationPath $pluginDestination -CompressionLevel Optimal -Force

    Get-FileHash -Algorithm SHA256 -LiteralPath $apkDestination, $aabDestination, $pluginDestination |
        Select-Object Path, Hash
}
finally {
    Pop-Location
}
