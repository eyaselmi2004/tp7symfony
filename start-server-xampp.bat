@echo off
REM Start Symfony Server using XAMPP PHP 8.5

echo Starting Symfony development server with XAMPP PHP 8.5...
echo.
echo Server will be available at: http://localhost:8000
echo Press Ctrl+C to stop the server
echo.

C:\xampp\php\php.exe -S localhost:8000 -t public

