@echo off
REM Symfony 7 Setup Batch File
REM Run this after installing PHP 8.2+

echo ========================================
echo Symfony 7 Project Setup
echo ========================================
echo.

REM Check if PHP is available
where php >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo ERROR: PHP not found in PATH!
    echo Please install PHP 8.2+ and add it to your PATH
    echo Or edit this file to use the full path to PHP
    pause
    exit /b 1
)

echo [1/3] Running database migrations...
php bin\console doctrine:migrations:migrate --no-interaction
if %ERRORLEVEL% NEQ 0 (
    echo.
    echo WARNING: Migrations may have failed. Please check the output above.
    pause
)

echo.
echo [2/3] Loading sample data...
php bin\console app:load-fixtures
if %ERRORLEVEL% NEQ 0 (
    echo.
    echo WARNING: Fixtures may have failed. Please check the output above.
    pause
)

echo.
echo [3/3] Clearing cache...
php bin\console cache:clear

echo.
echo ========================================
echo Setup Complete!
echo ========================================
echo.
echo To start the server, run:
echo   php -S localhost:8000 -t public
echo.
echo Then open: http://localhost:8000
echo.
pause

