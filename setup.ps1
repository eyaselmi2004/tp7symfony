# Symfony 7 Project Setup Script
# This script helps set up the Symfony project with PostgreSQL

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Symfony 7 Project Setup" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Check PHP
Write-Host "Checking PHP..." -ForegroundColor Yellow
$phpPath = $null

# Try to find PHP
$phpPaths = @(
    "C:\xampp\php\php.exe",
    "C:\wamp\bin\php\php.exe",
    "C:\php\php.exe",
    (Get-Command php -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source)
)

foreach ($path in $phpPaths) {
    if ($path -and (Test-Path $path)) {
        $phpPath = $path
        break
    }
}

if (-not $phpPath) {
    Write-Host "ERROR: PHP not found!" -ForegroundColor Red
    Write-Host "Please install PHP 8.2 or higher and add it to your PATH" -ForegroundColor Red
    exit 1
}

$phpVersion = & $phpPath -r "echo PHP_VERSION;"
Write-Host "Found PHP: $phpPath (Version: $phpVersion)" -ForegroundColor Green

# Check PHP version
$versionParts = $phpVersion -split '\.'
$majorVersion = [int]$versionParts[0]
$minorVersion = [int]$versionParts[1]

if ($majorVersion -lt 8 -or ($majorVersion -eq 8 -and $minorVersion -lt 2)) {
    Write-Host "WARNING: PHP 8.2+ required, but found $phpVersion" -ForegroundColor Yellow
    Write-Host "The project may not work correctly with this version." -ForegroundColor Yellow
    $continue = Read-Host "Continue anyway? (y/n)"
    if ($continue -ne 'y') {
        exit 1
    }
}

# Check pdo_pgsql extension
Write-Host "Checking PostgreSQL extension..." -ForegroundColor Yellow
$hasPgsql = & $phpPath -m | Select-String "pdo_pgsql"
if (-not $hasPgsql) {
    Write-Host "WARNING: pdo_pgsql extension not found!" -ForegroundColor Yellow
    Write-Host "You may need to enable it in php.ini" -ForegroundColor Yellow
}

# Check Composer
Write-Host "Checking Composer..." -ForegroundColor Yellow
$composerPath = Get-Command composer -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source
if (-not $composerPath) {
    Write-Host "WARNING: Composer not found in PATH!" -ForegroundColor Yellow
    Write-Host "Dependencies may already be installed. Checking..." -ForegroundColor Yellow
    if (-not (Test-Path "vendor\autoload.php")) {
        Write-Host "ERROR: Dependencies not installed and Composer not found!" -ForegroundColor Red
        Write-Host "Please install Composer from https://getcomposer.org/" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "Found Composer: $composerPath" -ForegroundColor Green
}

# Check PostgreSQL
Write-Host "Checking PostgreSQL..." -ForegroundColor Yellow
$psqlPath = Get-ChildItem -Path "C:\Program Files\PostgreSQL" -Recurse -Filter "psql.exe" -ErrorAction SilentlyContinue | Select-Object -First 1 -ExpandProperty FullName

if (-not $psqlPath) {
    Write-Host "WARNING: PostgreSQL client (psql) not found!" -ForegroundColor Yellow
    Write-Host "You may need to install PostgreSQL or add it to PATH" -ForegroundColor Yellow
} else {
    Write-Host "Found PostgreSQL client: $psqlPath" -ForegroundColor Green
}

# Check if .env exists
Write-Host "Checking configuration..." -ForegroundColor Yellow
if (-not (Test-Path ".env")) {
    Write-Host "ERROR: .env file not found!" -ForegroundColor Red
    Write-Host "Please create .env file with database configuration" -ForegroundColor Red
    exit 1
}
Write-Host "Found .env file" -ForegroundColor Green

# Read database configuration
$envContent = Get-Content ".env" -Raw
if ($envContent -match 'DATABASE_URL="postgresql://([^:]+):([^@]+)@([^:]+):(\d+)/([^?"]+)') {
    $dbUser = $matches[1]
    $dbPass = $matches[2]
    $dbHost = $matches[3]
    $dbPort = $matches[4]
    $dbName = $matches[5]
    
    Write-Host "Database configuration found:" -ForegroundColor Green
    Write-Host "  Host: $dbHost" -ForegroundColor Gray
    Write-Host "  Port: $dbPort" -ForegroundColor Gray
    Write-Host "  Database: $dbName" -ForegroundColor Gray
    Write-Host "  User: $dbUser" -ForegroundColor Gray
} else {
    Write-Host "WARNING: Could not parse DATABASE_URL from .env" -ForegroundColor Yellow
    $dbHost = "127.0.0.1"
    $dbPort = "5432"
    $dbName = "sf7_db"
    $dbUser = "postgres"
    $dbPass = "postgres"
}

# Try to create database
Write-Host ""
Write-Host "Attempting to create database..." -ForegroundColor Yellow
if ($psqlPath) {
    $env:PGPASSWORD = $dbPass
    $createDbCmd = "CREATE DATABASE $dbName;"
    $result = & $psqlPath -U $dbUser -h $dbHost -p $dbPort -c $createDbCmd 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Database created successfully!" -ForegroundColor Green
    } elseif ($result -match "already exists") {
        Write-Host "Database already exists, skipping creation" -ForegroundColor Yellow
    } else {
        Write-Host "Could not create database automatically: $result" -ForegroundColor Yellow
        Write-Host "You may need to create it manually:" -ForegroundColor Yellow
        Write-Host "  psql -U $dbUser -h $dbHost -p $dbPort -c `"CREATE DATABASE $dbName;`"" -ForegroundColor Gray
    }
} else {
    Write-Host "PostgreSQL client not found. Please create database manually:" -ForegroundColor Yellow
    Write-Host "  CREATE DATABASE $dbName;" -ForegroundColor Gray
}

# Run migrations
Write-Host ""
Write-Host "Running database migrations..." -ForegroundColor Yellow
$migrateResult = & $phpPath bin\console doctrine:migrations:migrate --no-interaction 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "Migrations completed successfully!" -ForegroundColor Green
} else {
    Write-Host "Migration output:" -ForegroundColor Yellow
    Write-Host $migrateResult
    Write-Host ""
    Write-Host "WARNING: Migrations may have failed. Please check the output above." -ForegroundColor Yellow
}

# Load fixtures
Write-Host ""
Write-Host "Loading sample data..." -ForegroundColor Yellow
$fixturesResult = & $phpPath bin\console app:load-fixtures 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host "Sample data loaded successfully!" -ForegroundColor Green
} else {
    Write-Host "Fixture loading output:" -ForegroundColor Yellow
    Write-Host $fixturesResult
    Write-Host ""
    Write-Host "WARNING: Fixtures may have failed. Please check the output above." -ForegroundColor Yellow
}

# Summary
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Setup Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "To start the server, run one of these commands:" -ForegroundColor Yellow
Write-Host ""
Write-Host "  Option 1 (Symfony CLI):" -ForegroundColor Cyan
Write-Host "    symfony server:start" -ForegroundColor Gray
Write-Host ""
Write-Host "  Option 2 (PHP built-in server):" -ForegroundColor Cyan
Write-Host "    $phpPath -S localhost:8000 -t public" -ForegroundColor Gray
Write-Host ""
Write-Host "Then open: http://localhost:8000" -ForegroundColor Green
Write-Host ""

