param(
    [ValidateSet("All", "Backend", "Web", "Mobile")]
    [string]$Target = "All",
    [System.Security.SecureString]$DbPassword,
    [string]$DbUser = "postgres",
    [ValidateRange(1, 65535)]
    [int]$ApiPort = 8080,
    [switch]$Setup,
    [switch]$NoBrowser
)

$ErrorActionPreference = "Stop"
$Root = $PSScriptRoot

function ConvertFrom-SecureDbPassword([System.Security.SecureString]$Password) {
    $bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($Password)
    try {
        return [Runtime.InteropServices.Marshal]::PtrToStringBSTR($bstr)
    } finally {
        [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
    }
}

function Get-SecureDbPassword([System.Security.SecureString]$ExistingPassword) {
    if ($ExistingPassword -and $ExistingPassword.Length -gt 0) {
        return ConvertFrom-SecureDbPassword $ExistingPassword
    }
    if ($env:DB_PASSWORD) { return $env:DB_PASSWORD }

    $secure = Read-Host "Mot de passe PostgreSQL (Entrée si aucun mot de passe)" -AsSecureString
    return ConvertFrom-SecureDbPassword $secure
}

function Start-ProjectTerminal([string]$Title, [string]$WorkingDirectory, [string]$Command) {
    $script = "`$Host.UI.RawUI.WindowTitle = '$Title'; Set-Location -LiteralPath '$WorkingDirectory'; $Command"
    $encodedCommand = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($script))
    Start-Process -FilePath "powershell.exe" -ArgumentList @(
        "-NoExit",
        "-ExecutionPolicy",
        "Bypass",
        "-EncodedCommand",
        $encodedCommand
    )
}

if ($Setup) {
    & (Join-Path $Root "setup.ps1")
    if ($LASTEXITCODE -ne 0) { throw "La preparation a echoue." }
}

$startBackend = $Target -eq "All" -or $Target -eq "Backend"
$startWeb = $Target -eq "All" -or $Target -eq "Web"
$startMobile = $Target -eq "All" -or $Target -eq "Mobile"

if ($startBackend) {
    $password = Get-SecureDbPassword $DbPassword
    if ($password) {
        $env:DB_PASSWORD = $password
        $env:PGPASSWORD = $password
    }

    $postgresService = Get-Service -Name "postgresql*" -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($postgresService -and $postgresService.Status -ne "Running") {
        Write-Host "Demarrage du service PostgreSQL..." -ForegroundColor Cyan
        try {
            Start-Service $postgresService.Name
        } catch {
            Write-Warning "PostgreSQL n'a pas pu etre demarre automatiquement. Demarrez-le depuis Services Windows."
        }
    }

    $psql = Get-Command psql -ErrorAction SilentlyContinue
    if ($psql) {
        $databaseExists = & psql -U $DbUser -h localhost -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname='DevonDeck';" 2>$null
        if ($databaseExists -notmatch "1") {
            Write-Host "Creation de la base DevonDeck..." -ForegroundColor Cyan
            & psql -U $DbUser -h localhost -d postgres -c 'CREATE DATABASE "DevonDeck";'
            if ($LASTEXITCODE -ne 0) {
                Write-Warning "Impossible de creer la base automatiquement. Verifiez les identifiants PostgreSQL."
            }
        }
    }

    $firebaseFiles = @(Get-ChildItem (Join-Path $Root "mobile\Firebase") -Filter "*firebase-adminsdk*.json" -File -ErrorAction SilentlyContinue)
    if ($firebaseFiles.Count -eq 1) {
        $env:FIREBASE_CREDENTIALS_PATH = $firebaseFiles[0].FullName
    }

    $backend = Join-Path $Root "backend"
    $backendCommand = "mvn spring-boot:run '-Dspring-boot.run.arguments=--server.port=$ApiPort'"
    Start-ProjectTerminal "DevOnDeck - Backend" $backend $backendCommand
    Write-Host "API lancee dans un nouveau terminal : http://localhost:$ApiPort" -ForegroundColor Green
}

if ($startWeb) {
    $frontend = Join-Path $Root "frontend"
    if (-not (Test-Path (Join-Path $frontend "node_modules"))) {
        Write-Host "Installation des dependances frontend..." -ForegroundColor Cyan
        Push-Location $frontend
        try {
            & npm ci
            if ($LASTEXITCODE -ne 0) { throw "npm ci a echoue." }
        } finally {
            Pop-Location
        }
    }

    $frontendPort = "5173"
    $env:VITE_API_BASE_URL = "http://localhost:$ApiPort"
    Start-ProjectTerminal "DevOnDeck - Frontend" $frontend "npm run dev -- --host"
    Write-Host "Frontend lance dans un nouveau terminal : http://localhost:$frontendPort" -ForegroundColor Green

    if (-not $NoBrowser) {
        Start-Sleep -Seconds 2
        Start-Process "http://localhost:$frontendPort"
    }
}

if ($startMobile) {
    $mobile = Join-Path $Root "mobile"
    if (-not (Test-Path (Join-Path $mobile "android"))) {
        throw "Android n'est pas prepare. Executez : .\start.ps1 -Setup"
    }

    Push-Location $mobile
    try {
        & flutter pub get
        if ($LASTEXITCODE -ne 0) { throw "flutter pub get a echoue." }
    } finally {
        Pop-Location
    }

    $mobileCommand = "flutter run --dart-define=API_BASE_URL=http://10.0.2.2:$ApiPort"
    Start-ProjectTerminal "DevOnDeck - Mobile" $mobile $mobileCommand
    Write-Host "Application mobile lancee dans un nouveau terminal." -ForegroundColor Green
}
