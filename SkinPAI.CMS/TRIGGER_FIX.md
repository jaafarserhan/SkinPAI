# Database Trigger Fix

## Issue
When logging in, EF Core was trying to save changes to the `Users` table, but the database has triggers (`TR_Users_UpdateTimestamp`) that conflict with EF Core's use of the OUTPUT clause.

## Error
```
Microsoft.EntityFrameworkCore.DbUpdateException: 'Could not save changes because the target table has database triggers. Please configure your table accordingly...'
```

## Solution
Changed the `LastLogin` update to use raw SQL instead of EF Core's `SaveChangesAsync()`. This bypasses the OUTPUT clause and works with database triggers.

### Before:
```csharp
user.LastLogin = DateTime.UtcNow;
_context.Update(user);
await _context.SaveChangesAsync();
```

### After:
```csharp
// Update last login using raw SQL to avoid trigger conflicts
await _context.Database.ExecuteSqlRawAsync(
    "UPDATE [Users] SET [last_login] = {0} WHERE [user_id] = {1}",
    DateTime.UtcNow, user.UserId);
```

## Why This Works
- Raw SQL doesn't use OUTPUT clause
- Parameters are properly escaped (prevents SQL injection)
- Direct database update bypasses EF Core's change tracking for this specific operation
- The trigger can still execute normally

## Note
If you encounter similar issues with other User updates, you can use the same approach - use `ExecuteSqlRawAsync` for simple field updates when triggers are involved.

