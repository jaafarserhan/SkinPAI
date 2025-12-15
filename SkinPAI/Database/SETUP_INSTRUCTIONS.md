# SkinPAI Database Setup Instructions

## Prerequisites

- SQL Server 2016 or later (or SQL Server Express)
- SQL Server Management Studio (SSMS) or sqlcmd
- Administrator access to SQL Server

## Quick Setup (Recommended)

### Option 1: Using SQL Server Management Studio (SSMS)

1. **Open SQL Server Management Studio**
2. **Connect to your SQL Server instance**
3. **Open the schema file**:
   - File → Open → File
   - Navigate to `Database/Schema/skinpai_schema.sql`
   - Click Open
4. **Execute the script**:
   - Click Execute (F5) or press Ctrl+E
   - Wait for completion (may take a few minutes)
5. **Run seed data** (optional):
   - Open `Database/Seed/seed_data.sql`
   - Execute the script

### Option 2: Using sqlcmd (Command Line)

```bash
# Navigate to the project directory
cd C:\Users\User\source\repos\SkinPAI\SkinPAI

# Create database and run schema
sqlcmd -S localhost -i "Database\create_database.sql"
sqlcmd -S localhost -d SkinPAI -i "Database\Schema\skinpai_schema.sql"
sqlcmd -S localhost -d SkinPAI -i "Database\Seed\seed_data.sql"
```

### Option 3: Using PowerShell

```powershell
# Set variables
$server = "localhost"
$database = "SkinPAI"
$schemaPath = "Database\Schema\skinpai_schema.sql"
$seedPath = "Database\Seed\seed_data.sql"

# Create database (if needed)
Invoke-Sqlcmd -ServerInstance $server -InputFile "Database\create_database.sql"

# Run schema
Invoke-Sqlcmd -ServerInstance $server -Database $database -InputFile $schemaPath

# Run seed data
Invoke-Sqlcmd -ServerInstance $server -Database $database -InputFile $seedPath
```

## Step-by-Step Manual Setup

### Step 1: Create the Database

1. Open SSMS and connect to your SQL Server
2. Right-click on "Databases" → "New Database"
3. Name it `SkinPAI`
4. Click OK

Or run:
```sql
CREATE DATABASE [SkinPAI];
GO
```

### Step 2: Execute Schema Script

1. In SSMS, select the `SkinPAI` database
2. Open `Database/Schema/skinpai_schema.sql`
3. Execute the script (F5)
4. Verify all tables were created:
   ```sql
   SELECT COUNT(*) AS TableCount 
   FROM INFORMATION_SCHEMA.TABLES 
   WHERE TABLE_TYPE = 'BASE TABLE';
   ```
   Should return ~35 tables

### Step 3: Load Seed Data (Optional)

1. Open `Database/Seed/seed_data.sql`
2. Execute the script
3. Verify data was loaded:
   ```sql
   SELECT COUNT(*) FROM [dbo].[SubscriptionPlans]; -- Should be 3
   SELECT COUNT(*) FROM [dbo].[Categories]; -- Should be 8
   SELECT COUNT(*) FROM [dbo].[Modules]; -- Should be 10
   ```

### Step 4: Create Admin User

```sql
USE [SkinPAI];
GO

-- Create admin user (replace with your admin email and hashed password)
DECLARE @adminEmail NVARCHAR(255) = 'admin@skinpai.com';
DECLARE @passwordHash NVARCHAR(512) = 'YOUR_HASHED_PASSWORD_HERE'; -- Use bcrypt/Argon2 hash

INSERT INTO [dbo].[Users] ([email], [password_hash], [role], [display_name], [is_active], [email_verified])
VALUES (@adminEmail, @passwordHash, 'admin', 'Admin User', 1, 1);

-- Create profile for admin
DECLARE @adminUserId UNIQUEIDENTIFIER = (SELECT [user_id] FROM [dbo].[Users] WHERE [email] = @adminEmail);

INSERT INTO [dbo].[UserProfiles] ([user_id])
VALUES (@adminUserId);
```

## Verify Installation

Run these queries to verify everything is set up correctly:

```sql
USE [SkinPAI];
GO

-- Check tables
SELECT 
    TABLE_SCHEMA,
    TABLE_NAME,
    TABLE_TYPE
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;

-- Check indexes
SELECT 
    OBJECT_NAME(object_id) AS TableName,
    name AS IndexName,
    type_desc AS IndexType
FROM sys.indexes
WHERE object_id IN (SELECT object_id FROM sys.tables)
ORDER BY TableName, IndexName;

-- Check foreign keys
SELECT 
    OBJECT_NAME(parent_object_id) AS TableName,
    name AS ForeignKeyName
FROM sys.foreign_keys
ORDER BY TableName;

-- Check stored procedures
SELECT 
    name AS ProcedureName,
    create_date,
    modify_date
FROM sys.procedures
ORDER BY name;

-- Check triggers
SELECT 
    OBJECT_NAME(parent_id) AS TableName,
    name AS TriggerName,
    type_desc AS TriggerType
FROM sys.triggers
WHERE parent_class = 1
ORDER BY TableName;
```

## Connection String

For your ASP.NET Core application, use this connection string format:

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=localhost;Database=SkinPAI;Integrated Security=true;TrustServerCertificate=true;"
  }
}
```

Or with SQL Server Authentication:
```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=localhost;Database=SkinPAI;User Id=your_user;Password=your_password;TrustServerCertificate=true;"
  }
}
```

## JWT Authentication Setup

The database includes full JWT authentication support:

- **RefreshTokens**: Store refresh tokens for token rotation
- **UserDevices**: Track user devices and sessions
- **PasswordResetTokens**: Handle password reset flows
- **EmailVerificationTokens**: Handle email verification
- **JwtTokenBlacklist**: Blacklist revoked tokens (optional)

See `Database/Scripts/jwt_authentication_queries.sql` for example queries.

## Troubleshooting

### Error: "Cannot create database because it already exists"

**Solution**: Either drop the existing database or modify `create_database.sql` to skip creation if exists.

```sql
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'SkinPAI')
BEGIN
    CREATE DATABASE [SkinPAI];
END
GO
```

### Error: "Foreign key constraint failed"

**Solution**: Make sure tables are created in the correct order. The schema file handles this, but if you're creating tables manually, ensure parent tables exist before child tables.

### Error: "Invalid object name"

**Solution**: Make sure you're connected to the correct database:
```sql
USE [SkinPAI];
GO
```

### Performance Issues

If the database is slow:
1. Check that indexes were created: `SELECT COUNT(*) FROM sys.indexes`
2. Update statistics: `EXEC sp_updatestats`
3. Rebuild indexes if needed: `ALTER INDEX ALL ON [dbo].[TableName] REBUILD`

## Maintenance

### Regular Cleanup Tasks

Run these periodically (weekly/monthly):

```sql
-- Clean expired refresh tokens
DELETE FROM [dbo].[RefreshTokens]
WHERE [expires_at] < DATEADD(DAY, -7, GETUTCDATE())
    AND [is_revoked] = 1;

-- Clean expired password reset tokens
DELETE FROM [dbo].[PasswordResetTokens]
WHERE [expires_at] < DATEADD(DAY, -1, GETUTCDATE());

-- Clean expired email verification tokens
DELETE FROM [dbo].[EmailVerificationTokens]
WHERE [expires_at] < DATEADD(DAY, -1, GETUTCDATE());

-- Clean expired blacklist entries
DELETE FROM [dbo].[JwtTokenBlacklist]
WHERE [expires_at] < GETUTCDATE();

-- Clean inactive devices
DELETE FROM [dbo].[UserDevices]
WHERE [is_active] = 0
    AND [last_active_at] < DATEADD(MONTH, -6, GETUTCDATE());
```

### Backup

Create regular backups:

```sql
BACKUP DATABASE [SkinPAI]
TO DISK = 'C:\Backups\SkinPAI.bak'
WITH FORMAT, COMPRESSION;
```

## Next Steps

1. **Configure Entity Framework** (if using EF Core):
   - Install `Microsoft.EntityFrameworkCore.SqlServer`
   - Create DbContext
   - Generate models from database or create migrations

2. **Set up JWT Authentication**:
   - Configure JWT settings in `appsettings.json`
   - Implement authentication service
   - Use the JWT authentication queries

3. **Test the Database**:
   - Run example queries from `Database/Queries/example_queries.sql`
   - Test stored procedures
   - Verify all relationships work correctly

## Support

For issues or questions:
- Check the `README.md` in the Database folder
- Review the ERD relationships document
- Check example queries for usage patterns

---

**Database Version**: 1.0  
**Last Updated**: 2024  
**SQL Server Version**: 2016+

