param(
    [string]$Flutter = "flutter"
)

$ErrorActionPreference = "Stop"
$Root = $PSScriptRoot

function Write-Step([string]$Message) {
    Write-Host ""
    Write-Host "==> $Message" -ForegroundColor Cyan
}

Write-Host "Preparation automatique de DevOnDeck" -ForegroundColor Green

Write-Step "Verification des outils"
$required = @("java", "mvn", "node", "npm", "psql", $Flutter)
foreach ($tool in $required) {
    $command = Get-Command $tool -ErrorAction SilentlyContinue
    if (-not $command) {
        if ($tool -eq $Flutter) {
            throw "Flutter est introuvable. Passez le chemin avec -Flutter `"C:\...\flutter.bat`"."
        }
        throw "Commande introuvable : $tool"
    }
}

Write-Step "Preparation du backend"
Push-Location (Join-Path $Root "backend")
try {
    & mvn -q -DskipTests package
    if ($LASTEXITCODE -ne 0) { throw "La compilation du backend a echoue." }
} finally {
    Pop-Location
}

Write-Step "Preparation du frontend"
Push-Location (Join-Path $Root "frontend")
try {
    if (Test-Path (Join-Path $Root "frontend\package-lock.json")) {
        & npm ci
    } else {
        & npm install
    }
    if ($LASTEXITCODE -ne 0) { throw "L'installation du frontend a echoue." }
} finally {
    Pop-Location
}

Write-Step "Preparation de l'application mobile"
Push-Location (Join-Path $Root "mobile")
try {
    & $Flutter pub get
    if ($LASTEXITCODE -ne 0) { throw "L'installation des dependances Flutter a echoue." }

    $manifest = Join-Path $Root "mobile\android\app\src\main\AndroidManifest.xml"
    if (-not (Test-Path $manifest)) {
        & $Flutter create --platforms=android --org com.devondeck --project-name devondeck_mobile .
        if ($LASTEXITCODE -ne 0) { throw "La generation Android a echoue." }
    }

    $sample = Join-Path $Root "mobile\test\widget_test.dart"
    if (Test-Path $sample) { Remove-Item $sample }

    if (Test-Path $manifest) {
        $xml = [System.IO.File]::ReadAllText($manifest)
        if ($xml -notmatch "android.permission.INTERNET") {
            $permission = '<uses-permission android:name="android.permission.INTERNET"/>'
            $xml = $xml -replace "<application", ($permission + [Environment]::NewLine + "    <application")
        }
        if ($xml -notmatch "usesCleartextTraffic") {
            $xml = $xml -replace "<application", '<application android:usesCleartextTraffic="true"'
        }
        [System.IO.File]::WriteAllText($manifest, $xml, (New-Object System.Text.UTF8Encoding $false))
    }
} finally {
    Pop-Location
}

Write-Host ""
Write-Host "Preparation terminee." -ForegroundColor Green
Write-Host "Executez ensuite : .\start.ps1" -ForegroundColor Yellow
