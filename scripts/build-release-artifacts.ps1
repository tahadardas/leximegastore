[CmdletBinding()]
param(
    [switch]$PluginOnly
)

$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$distDirectory = Join-Path $projectRoot 'dist'
# pubspec.yaml is the only place the version is written; a Flutter test keeps
# the app's crash-report version equal to it.
$pubspec = Get-Content -LiteralPath (Join-Path $projectRoot 'pubspec.yaml') -Raw
if ($pubspec -notmatch '(?m)^version:\s*(\S+)') { throw 'No version found in pubspec.yaml.' }
$version = $Matches[1]
$apkSource = Join-Path $projectRoot 'build\app\outputs\flutter-apk\app-release.apk'
$apkDestination = Join-Path $distDirectory "leximegastore-$version-release.apk"
$aabSource = Join-Path $projectRoot 'build\app\outputs\bundle\release\app-release.aab'
$aabDestination = Join-Path $distDirectory "leximegastore-$version-release.aab"
$pluginSource = Join-Path $projectRoot 'wp\lexi-api-deploy\lexi-api'
$pluginDestination = Join-Path $distDirectory 'lexi-api-1.3.32-wordpress.zip'
$pluginStageParent = Join-Path ([IO.Path]::GetTempPath()) ("lexi-plugin-package-" + [guid]::NewGuid().ToString('N'))
$pluginStage = Join-Path $pluginStageParent 'lexi-api'

New-Item -ItemType Directory -Path $distDirectory -Force | Out-Null

Push-Location $projectRoot
try {
    if (-not $PluginOnly) {
        flutter test --no-pub
        if ($LASTEXITCODE -ne 0) {
            throw "Flutter tests failed with exit code $LASTEXITCODE."
        }

        flutter build apk --release --no-pub --dart-define=APP_ENV=production
        if ($LASTEXITCODE -ne 0) {
            throw "Flutter APK build failed with exit code $LASTEXITCODE."
        }

        flutter build appbundle --release --no-pub --dart-define=APP_ENV=production
        if ($LASTEXITCODE -ne 0) {
            throw "Flutter app bundle build failed with exit code $LASTEXITCODE."
        }

        Copy-Item -LiteralPath $apkSource -Destination $apkDestination -Force
        Copy-Item -LiteralPath $aabSource -Destination $aabDestination -Force
    }

    New-Item -ItemType Directory -Path $pluginStage -Force | Out-Null
    & robocopy $pluginSource $pluginStage /E /XD secure /XF '*service-account*.json' '*-firebase-adminsdk-*.json' 'credentials*.json' 'secrets*.json' '*.pem' '*.p8' '*.p12' '*.key' /NFL /NDL /NJH /NJS /NP | Out-Null
    if ($LASTEXITCODE -ge 8) {
        throw "Plugin staging failed with robocopy exit code $LASTEXITCODE."
    }

    $credentialMarkers = Get-ChildItem -LiteralPath $pluginStage -Recurse -File |
        Select-String -SimpleMatch -Pattern '"type": "service_account"', '-----BEGIN PRIVATE KEY-----'
    if ($credentialMarkers) {
        throw 'Plugin package contains a credential marker. Packaging was stopped.'
    }

    # PowerShell Compress-Archive stores Windows backslashes in ZIP entry names.
    # Linux then treats entries such as includes\class-text.php as literal file
    # names instead of nested paths. bsdtar emits portable forward-slash paths.
    if (Test-Path -LiteralPath $pluginDestination) {
        Remove-Item -LiteralPath $pluginDestination -Force
    }
    & tar.exe -a -cf $pluginDestination -C $pluginStageParent 'lexi-api'
    if ($LASTEXITCODE -ne 0) {
        throw "Plugin archive build failed with exit code $LASTEXITCODE."
    }

    $artifacts = @($pluginDestination)
    if (-not $PluginOnly) {
        $artifacts = @($apkDestination, $aabDestination) + $artifacts
    }

    Get-FileHash -Algorithm SHA256 -LiteralPath $artifacts |
        Select-Object Path, Hash
}
finally {
    Pop-Location

    $tempRoot = [IO.Path]::GetFullPath([IO.Path]::GetTempPath())
    $resolvedStageParent = [IO.Path]::GetFullPath($pluginStageParent)
    if (
        (Test-Path -LiteralPath $resolvedStageParent) -and
        $resolvedStageParent.StartsWith($tempRoot, [StringComparison]::OrdinalIgnoreCase)
    ) {
        Remove-Item -LiteralPath $resolvedStageParent -Recurse -Force
    }
}
