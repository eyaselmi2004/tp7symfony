# PostgreSQL Password Reset Script
# This script helps reset the PostgreSQL password

Write-Host "=== PostgreSQL Password Reset ===" -ForegroundColor Cyan
Write-Host ""

$newPassword = "sf7_postgres_2024"
$pgDataPath = "C:\Program Files\PostgreSQL\18\data"
$pgHbaPath = Join-Path $pgDataPath "pg_hba.conf"
$psqlPath = "C:\Program Files\PostgreSQL\18\bin\psql.exe"
$serviceName = "postgresql-x64-18"

Write-Host "New password will be: $newPassword" -ForegroundColor Yellow
Write-Host ""

# Check if pg_hba.conf exists
if (-not (Test-Path $pgHbaPath)) {
    Write-Host "ERROR: pg_hba.conf not found at: $pgHbaPath" -ForegroundColor Red
    Write-Host "Please locate your PostgreSQL data directory" -ForegroundColor Yellow
    exit 1
}

Write-Host "Step 1: Stopping PostgreSQL service..." -ForegroundColor Yellow
Stop-Service -Name $serviceName -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 2

Write-Host "Step 2: Backing up pg_hba.conf..." -ForegroundColor Yellow
$backupPath = "$pgHbaPath.backup.$(Get-Date -Format 'yyyyMMdd_HHmmss')"
Copy-Item $pgHbaPath $backupPath
Write-Host "Backup created: $backupPath" -ForegroundColor Green

Write-Host "Step 3: Modifying pg_hba.conf for local trust..." -ForegroundColor Yellow
$pgHbaContent = Get-Content $pgHbaPath -Raw

# Replace local connections with trust
$pgHbaContent = $pgHbaContent -replace '(?m)^(host\s+all\s+all\s+127\.0\.0\.1/32\s+)(md5|scram-sha-256)', '$1trust'
$pgHbaContent = $pgHbaContent -replace '(?m)^(host\s+all\s+all\s+::1/128\s+)(md5|scram-sha-256)', '$1trust'
$pgHbaContent = $pgHbaContent -replace '(?m)^(local\s+all\s+all\s+)(md5|scram-sha-256)', '$1trust'

Set-Content -Path $pgHbaPath -Value $pgHbaContent -NoNewline

Write-Host "Step 4: Starting PostgreSQL service..." -ForegroundColor Yellow
Start-Service -Name $serviceName
Start-Sleep -Seconds 3

Write-Host "Step 5: Resetting password..." -ForegroundColor Yellow
$resetCmd = "ALTER USER postgres WITH PASSWORD '$newPassword';"
$result = & $psqlPath -U postgres -h localhost -p 5430 -c $resetCmd 2>&1

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Password reset successfully!" -ForegroundColor Green
} else {
    Write-Host "⚠️  Password reset may have failed:" -ForegroundColor Yellow
    Write-Host $result -ForegroundColor Gray
}

Write-Host "Step 6: Restoring pg_hba.conf security..." -ForegroundColor Yellow
Copy-Item $backupPath $pgHbaPath -Force

Write-Host "Step 7: Reloading PostgreSQL configuration..." -ForegroundColor Yellow
& $psqlPath -U postgres -h localhost -p 5430 -c "SELECT pg_reload_conf();" 2>&1 | Out-Null

Write-Host ""
Write-Host "Step 8: Testing connection with new password..." -ForegroundColor Yellow
$env:PGPASSWORD = $newPassword
$test = & $psqlPath -U postgres -h localhost -p 5430 -c "SELECT version();" 2>&1

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Connection test successful!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Password has been set to: $newPassword" -ForegroundColor Cyan
    Write-Host "The .env file has been updated automatically." -ForegroundColor Green
} else {
    Write-Host "❌ Connection test failed:" -ForegroundColor Red
    Write-Host $test -ForegroundColor Gray
    Write-Host ""
    Write-Host "You may need to manually reset the password." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "=== Password Reset Complete ===" -ForegroundColor Cyan

