# Quick Start Guide

## ⚠️ Important: PHP Version Requirement

This project requires **PHP 8.2 or higher**. 

**Current Status:**
- ✅ Dependencies installed
- ✅ `.env` file created with PostgreSQL configuration
- ✅ Data seeder command created (`app:load-fixtures`)
- ⚠️ PHP 8.0.30 detected (8.2+ required)
- ⚠️ PostgreSQL connection needs verification

## Steps to Complete Setup

### 1. Install PHP 8.2 or Higher

**Option A: Download PHP 8.2+ ZIP Package (Recommended)**

Go to: https://windows.php.net/download/

**What to download:**
- ✅ **ZIP package** (NOT source code)
- ✅ **VS16 x64** (or VS15 x64 if VS16 not available)
- ✅ **NTS** (Non Thread Safe) - This is fine for CLI/Symfony
- ✅ **PHP 8.2** or **PHP 8.3** (latest stable)

**Example filename to look for:**
- `php-8.2.x-Win32-vs16-x64.zip` (NTS version)
- Or `php-8.3.x-Win32-vs16-x64.zip` (NTS version)

**Installation steps:**
1. Download the ZIP file
2. Extract to `C:\php82` (or `C:\php83` for PHP 8.3)
3. Copy `php.ini-development` to `php.ini`
4. Edit `php.ini` and uncomment these lines (remove the `;`):
   ```ini
   extension=pdo_pgsql
   extension=pgsql
   extension=mbstring
   extension=curl
   extension=openssl
   ```
5. Add PHP to PATH:
   - Open System Properties → Environment Variables
   - Add `C:\php82` (or your PHP path) to the PATH variable

**Option B: Use XAMPP with PHP 8.2+**
- Download XAMPP with PHP 8.2+ from: https://www.apachefriends.org/
- Note: XAMPP may not have PHP 8.2+ yet, so Option A is more reliable

### 2. Start PostgreSQL Service

Make sure PostgreSQL is running:

```powershell
# Check if PostgreSQL service is running
Get-Service -Name "*postgres*"

# If not running, start it (replace with your actual service name)
Start-Service postgresql-x64-18  # Adjust version number
```

### 3. Create Database

**Using psql (if available):**
```powershell
# Set password (replace with your actual PostgreSQL password)
$env:PGPASSWORD='postgres'

# Create database (adjust port if different - check with Get-NetTCPConnection)
& "C:\Program Files\PostgreSQL\18\bin\psql.exe" -U postgres -h localhost -p 5430 -c "CREATE DATABASE sf7_db;"
```

**Note:** If you get authentication errors, you may need to:
1. Reset the PostgreSQL password
2. Or use Windows authentication: `psql -U postgres -h localhost -p 5430` (without password)
3. Or check your PostgreSQL installation for the default password

**Or using pgAdmin:**
- Open pgAdmin
- Connect to your PostgreSQL server
- Right-click "Databases" → "Create" → "Database"
- Name: `sf7_db`
- Click "Save"

### 4. Update .env File (if needed)

Edit `.env` and update the `DATABASE_URL` if your PostgreSQL credentials differ:

```env
DATABASE_URL="postgresql://postgres:postgres@127.0.0.1:5430/sf7_db?serverVersion=15&charset=utf8"
```

Change:
- `postgres:postgres` → your username:password
- `127.0.0.1:5430` → your host:port (if different) - **Note:** Your PostgreSQL may use port 5430 instead of 5432
- `sf7_db` → your database name (if different)

**To find your PostgreSQL port:**
```powershell
Get-NetTCPConnection | Where-Object { $_.OwningProcess -in (Get-Process -Name "postgres" -ErrorAction SilentlyContinue).Id } | Select-Object LocalPort
```

### 5. Run Setup Commands

Once you have PHP 8.2+ installed, run these commands:

```powershell
# Navigate to project directory
cd C:\Users\ayoub\Desktop\sf7

# Run migrations (replace php with your PHP 8.2+ path if not in PATH)
php bin/console doctrine:migrations:migrate

# Load sample data
php bin/console app:load-fixtures
```

### 6. Start the Server

**Option 1: Using Symfony CLI**
```bash
symfony server:start
```

**Option 2: Using PHP built-in server**
```bash
php -S localhost:8000 -t public
```

**Option 3: Using your PHP 8.2+ path**
```powershell
C:\php82\php.exe -S localhost:8000 -t public
```

### 7. Access the Application

Open your browser and go to: **http://localhost:8000**

## Automated Setup Script

I've created a PowerShell script (`setup.ps1`) that will help automate the setup process. Run it with:

```powershell
.\setup.ps1
```

The script will:
- Check PHP version
- Verify extensions
- Create database (if possible)
- Run migrations
- Load fixtures

## Troubleshooting

### "Composer detected issues in your platform"
- **Solution:** Install PHP 8.2 or higher

### "Connection refused" when connecting to PostgreSQL
- **Solution:** 
  1. Check if PostgreSQL service is running
  2. Verify the port in `.env` matches your PostgreSQL port
  3. Check PostgreSQL is configured to accept connections (check `pg_hba.conf`)

### "pdo_pgsql extension not found"
- **Solution:** Enable it in `php.ini`:
  ```ini
  extension=pdo_pgsql
  extension=pgsql
  ```

### Database already exists
- **Solution:** Either:
  - Use a different database name in `.env`
  - Or drop the existing database:
    ```sql
    DROP DATABASE sf7_db;
    CREATE DATABASE sf7_db;
    ```

## What's Already Done

✅ `.env` file created with PostgreSQL configuration  
✅ Composer dependencies installed  
✅ Data seeder command created (`src/Command/LoadFixturesCommand.php`)  
✅ Setup documentation created  

## Next Steps After Setup

1. Verify the application loads at http://localhost:8000
2. Test creating articles and categories
3. Test the search functionality
4. Review the code structure in `src/`

## Need Help?

- Symfony Documentation: https://symfony.com/doc/7.0/
- PostgreSQL Documentation: https://www.postgresql.org/docs/

