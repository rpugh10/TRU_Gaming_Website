# TRU Gaming Club Portal

A COMP 3540 project for managing club members, events, and event registrations. Members can create accounts, search for events by name or game title, and register with their linked profiles. Administrators can manage members and events from the dashboard.

The app uses PHP, MySQL or MariaDB, Bootstrap, and jQuery. Event search uses the browser's `fetch()` API. Database transactions protect account creation and event capacity, and a unique database key prevents duplicate registrations.

## Run locally with XAMPP

You need PHP 8 or newer with `pdo_mysql` and `mbstring`, plus a running MySQL or MariaDB server. Bootstrap and jQuery load from CDNs. The event search form can also submit through PHP if jQuery is unavailable.

### 1. Create the database

Start **MySQL** in XAMPP. Start **Apache** if you want to use XAMPP's phpMyAdmin. Open [phpMyAdmin](http://localhost/phpmyadmin), create an empty database named `tru_gaming`, select it, and import [database/database.sql](database/database.sql).

The schema creates `users`, `members`, `events`, and `registrations` with their foreign keys and unique constraints. It starts with no accounts or sample records. For a pre-existing database, use your existing tables. The [registration migration](database/migrations/004_unique_event_registration.sql) is only for installations missing the unique `(member_id, event_id)` key.

### 2. Configure the connection

Create `app/core/database.local.php` with the settings for your local database. Use the MySQL port shown in the XAMPP Control Panel.

```php
<?php
return [
    'DB_HOST' => '127.0.0.1',
    'DB_PORT' => '3306',
    'DB_NAME' => 'tru_gaming',
    'DB_USER' => 'your_database_user',
    'DB_PASSWORD' => 'your_database_password',
];
```

For a default local XAMPP account with a blank database password, set `DB_USER` to `root` and `DB_PASSWORD` to `''`. Git ignores this file. The same setting names work as environment variables and override values from the local file. The app defaults to port 3306 if the port is omitted.

### 3. Start the PHP server

Open PowerShell **from the repository root**. Update the PHP executable path to match your XAMPP installation.

```powershell
Set-Location app/public
$sessionPath = Join-Path $env:TEMP 'tru-gaming-php-sessions'
New-Item -ItemType Directory -Path $sessionPath -Force | Out-Null
& 'C:\xampp\php\php.exe' -d "session.save_path=$sessionPath" -S 127.0.0.1:8000
```

Keep PowerShell open and visit the [login page](http://127.0.0.1:8000/index.php?url=login). PHP's development server serves the application, and MySQL must stay running for sign-in and other database operations.

### 4. Create the first admin

On the login page, choose **Create a member account** and create a local test account. The app hashes the password and saves the linked profile. In phpMyAdmin, select your application's database and run the following on the SQL tab. Replace `clubadmin` with the exact username you created.

```sql
UPDATE users
SET role = 'admin'
WHERE username = 'clubadmin' AND role = 'member';
```

Sign in again to load the updated role. **Manage members** should appear on the dashboard. Create a separate regular member account to test access as a member.

## Try the main features

- **Member management** uses **Manage members** to list, create, edit, or delete test profiles. Admins can also create a login and its linked profile in one submission.
- **Event management** uses **Events** to add a test event, edit its details, and delete an event with no registrations.
- **Registration** uses an event with a player limit of one. Register as a member, repeat the request to check the duplicate message, and try with a second member to confirm the event is full. Existing registrations protect the linked event and member from deletion.
- **Live search** filters the event list while you type a name or game title. Try an unmatched term, then clear the field to restore the list.

## Hosting

Use a PHP host with MySQL or MariaDB and HTTPS. Serve `app/public` as the document root, with database configuration and other private PHP files outside the public path. On hosts with a fixed document root, explicitly deny direct HTTP access to private files and verify that protection before adding credentials. Import the schema into a fresh hosted database, use the provider's database credentials, and create a fresh admin. Use fictional data for a public demo and keep the admin password private.

## Project files

- `app/public/` contains the front controller and browser-facing JavaScript.
- `app/controllers/`, `app/models/`, and `app/views/` handle requests, data access, and page rendering.
- `database/` contains the fresh-install schema and the migration for older databases.
- `docs/` contains the [event CRUD](docs/event-crud.txt), [registration](docs/event-registration.txt), [live search](docs/event-search.txt), and [jQuery](docs/jquery-event-search.txt) implementation notes.
