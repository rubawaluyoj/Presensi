$ErrorActionPreference = 'Stop'
$ProjectRoot = Split-Path -Parent $PSScriptRoot
$AndroidDir = Join-Path $ProjectRoot 'android'

if ((Test-Path (Join-Path $AndroidDir 'app/build.gradle.kts')) -and (Test-Path (Join-Path $AndroidDir 'app/src/main/AndroidManifest.xml'))) {
    Write-Host 'Android scaffold already exists.'
    exit 0
}

$TempRoot = Join-Path ([System.IO.Path]::GetTempPath()) ([System.Guid]::NewGuid().ToString())
$ScaffoldPath = Join-Path $TempRoot 'tendikmodern'
New-Item -ItemType Directory -Path $TempRoot | Out-Null
try {
    flutter create --platforms=android --org=id.uad --project-name=tendikmodern $ScaffoldPath
    Copy-Item -Recurse (Join-Path $ScaffoldPath 'android') $AndroidDir
    python (Join-Path $ProjectRoot 'scripts/patch_android.py')
    Write-Host 'Android scaffold generated and configured.'
}
finally {
    Remove-Item -Recurse -Force $TempRoot -ErrorAction SilentlyContinue
}
