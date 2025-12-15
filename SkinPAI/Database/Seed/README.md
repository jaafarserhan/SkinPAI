# Sample Data Seed Script

## Overview
This script populates the SkinPAI database with comprehensive sample data for testing and development purposes.

## What Gets Inserted

### 1. Subscription Plans (3)
- Guest (Free)
- Member ($9.99/month)
- Pro ($19.99/month)

### 2. Categories (8)
- Cleansers, Moisturizers, Serums, Sunscreens, Treatments, Masks, Eye Care, Toners

### 3. Brands (6)
- CeraVe, La Roche-Posay, The Ordinary, Paula's Choice, Neutrogena, Kiehl's

### 4. Users (5 sample users)
- member1@example.com (Member)
- member2@example.com (Member)
- pro1@example.com (Pro)
- guest1@example.com (Guest)
- member3@example.com (Member)
- **Password for all:** `admin123` (same hash as admin)

### 5. User Profiles (4)
- Age ranges, skin types, concerns, allergies, goals

### 6. User Subscriptions (4)
- Active subscriptions for member and pro users

### 7. Products (10)
- CeraVe Foaming Facial Cleanser
- La Roche-Posay Toleriane Double Repair Moisturizer
- The Ordinary Niacinamide 10% + Zinc 1%
- Paula's Choice 1% Retinol Treatment
- Neutrogena Ultra Sheer Dry-Touch Sunscreen SPF 55
- Kiehl's Creamy Eye Treatment with Avocado
- CeraVe Hydrating Facial Cleanser
- The Ordinary Hyaluronic Acid 2% + B5
- La Roche-Posay Anthelios Mineral Sunscreen SPF 50
- Paula's Choice 2% BHA Liquid Exfoliant

### 8. Product Attributes (29)
- Skin types, concerns, ingredients, tags for products

### 9. Scans (5)
- Completed scans with various scores and statuses
- Trackable and non-trackable scans

### 10. Scan Parameters (16)
- Detailed skin analysis parameters for scans

### 11. Product Reviews (6)
- User reviews with ratings and moderation status

### 12. Community Posts (3)
- Routine shares, before/after posts, tips

### 13. Post Comments (4)
- Comments on community posts

### 14. Routines (2)
- Morning and evening routines for a user

### 15. Routine Steps (7)
- Steps in routines with product associations

### 16. Routine Completions (4)
- Tracked routine completions

### 17. Notifications (3)
- Routine reminders, product recommendations, scan reminders

### 18. Product Recommendations (4)
- AI-generated product recommendations based on scans

### 19. Reported Content (2)
- User-reported content for moderation

### 20. Content Moderation Queue (2)
- Auto-flagged content for review

### 21. Admin Logs (4)
- Admin activity logs

## Running the Script

### Option 1: Using sqlcmd
```powershell
sqlcmd -S localhost -E -d SkinPAI -i "SkinPAI\Database\Seed\sample_data_fixed.sql"
```

### Option 2: Using SQL Server Management Studio
1. Open SSMS
2. Connect to your SQL Server instance
3. Open the file `sample_data_fixed.sql`
4. Execute the script

## Notes

- The script uses `IF NOT EXISTS` checks to prevent duplicate inserts
- All sample users have the password: `admin123` (same hash as admin account)
- The script respects foreign key relationships
- Data is inserted in the correct order to maintain referential integrity
- Categories and Brands may already exist (from schema creation), so the script checks before inserting

## Verification

After running the script, verify data with:
```sql
SELECT COUNT(*) FROM Users;        -- Should be 6 (1 admin + 5 sample)
SELECT COUNT(*) FROM Products;     -- Should be 10
SELECT COUNT(*) FROM Scans;         -- Should be 5
SELECT COUNT(*) FROM Categories;    -- Should be 8
SELECT COUNT(*) FROM Brands;        -- Should be 6 or more
```

## Test Accounts

You can use these accounts to test the CMS:
- **Admin:** admin@skinpai.com / admin123
- **Member:** member1@example.com / admin123
- **Pro:** pro1@example.com / admin123

