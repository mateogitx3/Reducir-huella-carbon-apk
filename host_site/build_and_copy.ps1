param(
  [ValidateSet('auto','html','canvaskit')]
  [string]$Renderer = 'html',
  [string]$BaseHref = '/app/'
)

$ErrorActionPreference = 'Stop'

# Este script detecta si tu proyecto Flutter está en APP/ o en la raíz.
# 1) Compila Flutter Web.
# 2) Copia el build a host_site/app/ para incrustarlo en index.html.

function Resolve-FlutterProjectDir {
  param([string]$repoRoot)
  $appPubspec = Join-Path $repoRoot 'APP\pubspec.yaml'
  $rootPubspec = Join-Path $repoRoot 'pubspec.yaml'
  if (Test-Path $appPubspec) { return (Join-Path $repoRoot 'APP') }
  if (Test-Path $rootPubspec) { return $repoRoot }
  throw 'No se encontró pubspec.yaml en APP/ ni en la raíz.'
}

$repoRoot = Split-Path -Parent $PSScriptRoot   # host_site/ -> repo root
$flutterDir = Resolve-FlutterProjectDir -repoRoot $repoRoot
Write-Host "Proyecto Flutter: $flutterDir" -ForegroundColor Cyan

Push-Location $flutterDir
try {
  # Asegura dependencias
  & flutter pub get
  # Compila
  # En Flutter recientes, --web-renderer puede no existir. Usamos la var de entorno estándar.
  if ($Renderer) { $env:FLUTTER_WEB_RENDERER = $Renderer }
  & flutter build web --release --base-href $BaseHref
}
finally {
  Pop-Location
}

$buildWeb = Join-Path $flutterDir 'build\web'
if (-not (Test-Path $buildWeb)) { throw "No se encontró $buildWeb. La compilación pudo haber fallado." }

$dest = Join-Path $repoRoot 'host_site\app'
if (-not (Test-Path $dest)) { New-Item -ItemType Directory -Path $dest | Out-Null }

# Copia usando robocopy para mejor rendimiento (ignora códigos 1-7 como éxito)
$robolog = New-TemporaryFile
$robocode = (Start-Process -FilePath robocopy -ArgumentList @("$buildWeb", "$dest", "/MIR", "/NFL", "/NDL", "/NP", "/NJH", "/NJS") -Wait -PassThru -NoNewWindow).ExitCode
if ($robocode -gt 7) {
  throw "Robocopy falló con código $robocode."
}

Write-Host "Listo. Copiado build web a: $dest" -ForegroundColor Green
Write-Host "Para probar localmente:" -ForegroundColor Yellow
Write-Host "  py -m http.server 8080 -d 'host_site'" -ForegroundColor Yellow
