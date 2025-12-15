# Column Mapping Fix

## Issue
The database uses **snake_case** column names (e.g., `is_active`, `user_id`, `created_at`) while the C# models use **PascalCase** (e.g., `IsActive`, `UserId`, `CreatedAt`). This caused SQL exceptions like "Invalid column name 'IsActive'".

## Solution
Added automatic column name mapping in `ApplicationDbContext.OnModelCreating()` that converts all PascalCase property names to snake_case column names.

### Implementation
```csharp
// Configure column name mappings (PascalCase to snake_case)
foreach (var entityType in modelBuilder.Model.GetEntityTypes())
{
    foreach (var property in entityType.GetProperties())
    {
        // Convert PascalCase to snake_case for column names
        var columnName = ConvertToSnakeCase(property.Name);
        property.SetColumnName(columnName);
    }
}
```

### Conversion Examples
- `IsActive` → `is_active`
- `UserId` → `user_id`
- `CreatedAt` → `created_at`
- `EmailVerified` → `email_verified`
- `ProductName` → `product_name`

## How to Test
1. Stop the running application
2. Rebuild: `dotnet build`
3. Run: `dotnet run`
4. Navigate to the Dashboard - it should load without SQL errors

## Note
If you have explicit `[Column]` attributes in your models, those will take precedence over the automatic mapping. The automatic mapping only applies to properties without explicit column names.

