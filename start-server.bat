@echo off
REM Start Symfony Development Server

echo Starting Symfony development server...
echo.
echo Server will be available at: http://localhost:8000
echo Press Ctrl+C to stop the server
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

php -S localhost:8000 -t public

