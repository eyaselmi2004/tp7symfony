# Symfony 7 Project Setup Guide

This guide will help you set up and run this Symfony 7 project with PostgreSQL.

## Prerequisites

Before starting, ensure you have the following installed:

1. **PHP 8.2 or higher** with the following extensions:
   - `pdo_pgsql` (PostgreSQL driver)
   - `ctype`
   - `iconv`
   - `mbstring`
   - `xml`
   - `curl`

2. **Composer** - PHP dependency manager
   - Download from: https://getcomposer.org/

3. **PostgreSQL** - Database server
   - Download from: https://www.postgresql.org/download/
   - Default installation includes:
     - User: `postgres`
     - Password: `postgres` (or your custom password)
     - Port: `5432`

4. **Symfony CLI** (optional but recommended)
   - Download from: https://symfony.com/download

## Installation Steps

### Step 1: Install PHP Dependencies

Open a terminal in the project directory and run:

```bash
composer install
```

This will install all required Symfony packages and dependencies.

### Step 2: Configure Database Connection

The `.env` file has been created with default PostgreSQL settings. If needed, edit `.env` and update the `DATABASE_URL`:

```env
DATABASE_URL="postgresql://postgres:postgres@127.0.0.1:5432/sf7_db?serverVersion=15&charset=utf8"
```

**Important:** Update the following values to match your PostgreSQL setup:
- `postgres:postgres` - Replace with your PostgreSQL username:password
- `127.0.0.1:5432` - Replace if your PostgreSQL is on a different host/port
- `sf7_db` - Replace with your desired database name

### Step 3: Create PostgreSQL Database

You have two options:

**Option A: Using psql command line:**
```bash
psql -U postgres
CREATE DATABASE sf7_db;
\q
```

**Option B: Using pgAdmin or another PostgreSQL client:**
- Connect to your PostgreSQL server
- Create a new database named `sf7_db` (or your chosen name)

### Step 4: Run Database Migrations

Create the database schema by running migrations:

```bash
php bin/console doctrine:migrations:migrate
```

When prompted, type `yes` to confirm.

### Step 5: Load Sample Data (Fixtures)

Seed the database with sample categories and articles:

```bash
php bin/console app:load-fixtures
```

This will create:
- 4 sample categories (Électronique, Vêtements, Maison & Jardin, Sport)
- 16 sample articles distributed across these categories

## Running the Application

### Option 1: Using Symfony CLI (Recommended)

If you have Symfony CLI installed:

```bash
symfony server:start
```

The application will be available at: `http://localhost:8000`

### Option 2: Using PHP Built-in Server

```bash
php -S localhost:8000 -t public
```

The application will be available at: `http://localhost:8000`

### Option 3: Using a Web Server (Apache/Nginx)

Configure your web server to point to the `public/` directory as the document root.

## Verification

1. Open your browser and navigate to: `http://localhost:8000`
2. You should see the homepage with articles listed
3. You can:
   - View articles by category
   - Search articles by price range
   - Create new articles and categories

## Troubleshooting

### PHP Extensions Missing

If you get errors about missing PHP extensions:

**Windows:**
- Edit `php.ini` file
- Uncomment the extension lines (remove the `;` at the beginning):
  ```ini
  extension=pdo_pgsql
  extension=mbstring
  extension=xml
  extension=curl
  ```
- Restart your web server or PHP-FPM

**Linux (Ubuntu/Debian):**
```bash
sudo apt-get install php-pgsql php-mbstring php-xml php-curl
```

**macOS (using Homebrew):**
```bash
brew install php-pgsql
```

### Database Connection Issues

1. Verify PostgreSQL is running:
   ```bash
   # Windows
   Get-Service postgresql*
   
   # Linux
   sudo systemctl status postgresql
   ```

2. Test connection:
   ```bash
   psql -U postgres -h 127.0.0.1 -d sf7_db
   ```

3. Check firewall settings if connecting to a remote database

### Clear Cache

If you encounter cache-related issues:

```bash
php bin/console cache:clear
```

### Reset Database (if needed)

To drop and recreate the database:

```bash
php bin/console doctrine:database:drop --force
php bin/console doctrine:database:create
php bin/console doctrine:migrations:migrate
php bin/console app:load-fixtures
```

## Project Structure

- `src/` - Application source code
  - `Controller/` - HTTP controllers
  - `Entity/` - Doctrine entities (database models)
  - `Form/` - Symfony forms
  - `Repository/` - Database repositories
  - `Command/` - Console commands (including the fixtures loader)
- `config/` - Configuration files
- `migrations/` - Database migration files
- `public/` - Web-accessible directory (document root)
- `templates/` - Twig templates
- `var/` - Cache and logs (auto-generated)

## Available Console Commands

```bash
# List all available commands
php bin/console list

# Database commands
php bin/console doctrine:migrations:migrate
php bin/console doctrine:migrations:status
php bin/console doctrine:database:create
php bin/console doctrine:database:drop --force

# Load sample data
php bin/console app:load-fixtures

# Cache commands
php bin/console cache:clear
php bin/console cache:warmup
```

## Next Steps

- Customize the `.env` file with your production settings
- Review and adjust the database schema in `src/Entity/`
- Add more features to the application
- Set up proper error handling and logging for production

## Support

For Symfony documentation, visit: https://symfony.com/doc/7.0/index.html

