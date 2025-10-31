param(
  [string]$SourceAPK
)

$ErrorActionPreference = 'Stop'

# Detecta el APK release si no se especifica
function Find-ReleaseApk {
  param([string]$repoRoot)
  $candidates = @(
    (Join-Path $repoRoot 'APP\build\app\outputs\flutter-apk\app-release.apk'),
    (Join-Path $repoRoot 'APP\build\app\outputs\apk\release\app-release.apk')
  )
  foreach ($p in $candidates) {
    if (Test-Path $p) { return $p }
  }
  throw 'No se encontró app-release.apk en las rutas conocidas. Compila primero con: flutter build apk --release'
}

$repoRoot = Split-Path -Parent $PSScriptRoot
$apk = $SourceAPK
if (-not $apk -or -not (Test-Path $apk)) {
  $apk = Find-ReleaseApk -repoRoot $repoRoot
}

$destDir = Join-Path $repoRoot 'host_site\downloads'
if (-not (Test-Path $destDir)) { New-Item -ItemType Directory -Path $destDir | Out-Null }

$dest = Join-Path $destDir 'app-release.apk'
Copy-Item -Path $apk -Destination $dest -Force
Write-Host "APK copiado a: $dest" -ForegroundColor Green
