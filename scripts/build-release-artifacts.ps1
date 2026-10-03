$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$distDirectory = Join-Path $projectRoot 'dist'
$apkSource = Join-Path $projectRoot 'build\app\outputs\flutter-apk\app-release.apk'
$apkDestination = Join-Path $distDirectory 'leximegastore-2.0.0+3-release.apk'
$pluginSource = Join-Path $projectRoot 'wp\lexi-api-deploy\lexi-api'
$pluginDestination = Join-Path $distDirectory 'lexi-api-1.3.25-server.zip'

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

    Copy-Item -LiteralPath $apkSource -Destination $apkDestination -Force
    Compress-Archive -Path $pluginSource -DestinationPath $pluginDestination -CompressionLevel Optimal -Force

    Get-FileHash -Algorithm SHA256 -LiteralPath $apkDestination, $pluginDestination |
        Select-Object Path, Hash
}
finally {
    Pop-Location
}
