<#
  Prépare le projet Flutter pour Android (à lancer une seule fois) :
    1. génère le dossier android/ (flutter create)
    2. autorise l'accès réseau dans AndroidManifest.xml (permission INTERNET + HTTP en développement)
    3. installe les dépendances (flutter pub get)

  À lancer DEPUIS UN TERMINAL (PowerShell ou terminal d'Android Studio), dans le dossier mobile.
  Ne pas double-cliquer : la fenêtre se fermerait à la fin.

  Exemples :
    powershell -ExecutionPolicy Bypass -File .\setup_android.ps1
    powershell -ExecutionPolicy Bypass -File .\setup_android.ps1 -Flutter "C:\flutter-3-47-6\flutter\bin\flutter.bat"
#>
param(
  [string]$Flutter = 'flutter'
)

$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

Write-Host '1/3 Génération du dossier android...'
& $Flutter create --platforms=android --org com.devondeck --project-name devondeck_mobile .
if ($LASTEXITCODE -ne 0) { throw 'flutter create a échoué.' }

# Exemple de test fourni par Flutter : inutile ici (il ne correspond pas à cette application).
$sample = Join-Path $PSScriptRoot 'test\widget_test.dart'
if (Test-Path $sample) { Remove-Item $sample }

Write-Host '2/3 Autorisation du réseau dans AndroidManifest.xml...'
$manifest = Join-Path $PSScriptRoot 'android\app\src\main\AndroidManifest.xml'
$xml = [System.IO.File]::ReadAllText($manifest)
if ($xml -notmatch 'android.permission.INTERNET') {
  $permission = '<uses-permission android:name="android.permission.INTERNET"/>'
  $xml = $xml -replace '<application', ($permission + [Environment]::NewLine + '    <application')
}
if ($xml -notmatch 'usesCleartextTraffic') {
  $xml = $xml -replace '<application', '<application android:usesCleartextTraffic="true"'
}
[System.IO.File]::WriteAllText($manifest, $xml, (New-Object System.Text.UTF8Encoding $false))

Write-Host '3/3 Installation des dépendances...'
& $Flutter pub get
if ($LASTEXITCODE -ne 0) { throw 'flutter pub get a échoué.' }

Write-Host ''
Write-Host 'Terminé. Démarrez un émulateur et le backend, puis lancez : flutter run'
