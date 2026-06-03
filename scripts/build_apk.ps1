$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot\..

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
  Write-Host "Flutter no esta en el PATH. Instala Flutter y vuelve a ejecutar este script." -ForegroundColor Red
  exit 1
}

flutter pub get

if (-not (Test-Path "android\app\src\main\AndroidManifest.xml")) {
  Write-Host "Generando carpeta android..." -ForegroundColor Cyan
  flutter create . --platforms=android
}

flutter build apk --release

Write-Host ""
Write-Host "Listo. APK: build\app\outputs\flutter-apk\app-release.apk" -ForegroundColor Green
