# Ejecuta los mismos pasos que pediste (requiere Flutter en PATH).
$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
  Write-Host "ERROR: Flutter no esta en el PATH. Instala Flutter y reinicia la terminal." -ForegroundColor Red
  exit 1
}

flutter pub get
flutter create . --platforms=android
flutter build apk --release

Write-Host ""
Write-Host "APK: build\app\outputs\flutter-apk\app-release.apk" -ForegroundColor Green
