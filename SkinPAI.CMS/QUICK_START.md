# SkinPAI CMS - Quick Start Guide

## Fix Applied: Column Name Mapping

The database uses **snake_case** column names while C# models use **PascalCase**. This has been automatically handled in `ApplicationDbContext`.

### Example Mappings:
- `IsActive` (C#) → `is_active` (Database)
- `UserId` (C#) → `user_id` (Database)
- `CreatedAt` (C#) → `created_at` (Database)
- `EmailVerified` (C#) → `email_verified` (Database)

## Running the Application

1. **Stop any running instance** (if the app is currently running)

2. **Rebuild the project:**
   ```bash
   cd SkinPAI.CMS
   dotnet build
   ```

3. **Run the application:**
   ```bash
   dotnet run
   ```

4. **Access the CMS:**
   - Navigate to: `http://localhost:5000` or `https://localhost:5001`
   - The default route redirects to `/Dashboard`

## Troubleshooting

### If you still get "Invalid column name" errors:

1. **Check the database connection** in `appsettings.json`
2. **Verify the database exists** and has all tables
3. **Check that column names match** the snake_case format

### To verify column mappings:

Run this SQL query to see actual column names:
```sql
SELECT COLUMN_NAME 
FROM INFORMATION_SCHEMA.COLUMNS 
WHERE TABLE_NAME = 'Users'
ORDER BY COLUMN_NAME;
```

## Features Available

- ✅ **Dashboard** (`/Dashboard`) - Statistics and overview
- ✅ **Users** (`/Users`) - User management with CRUD
- ✅ **Products** (`/Products`) - Product management with CRUD
- ✅ **Scans** (`/Scans`) - Scan management
- ✅ **Moderation** (`/Moderation`) - Content moderation queue
- ✅ **Moderation Queue** (`/Moderation/Queue`) - Auto-flagged content

All pages include:
- Search functionality
- Filtering options
- Sorting capabilities
- Responsive design

