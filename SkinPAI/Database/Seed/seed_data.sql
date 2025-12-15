-- ============================================================================
-- SkinPAI Mobile Application - Seed Data Script
-- Version: 1.0
-- Description: Initial data population for database setup
-- ============================================================================

-- ============================================================================
-- 1. SUBSCRIPTION PLANS
-- ============================================================================

INSERT INTO [dbo].[SubscriptionPlans] ([plan_id], [plan_name], [plan_code], [daily_scan_limit], [price_monthly], [price_yearly], [features], [description], [display_order])
VALUES
    (NEWID(), 'Guest', 'guest', 1, NULL, NULL, 
     '{"basic_scan": true, "product_browsing": true, "community_view": true}', 
     'Free tier with limited daily scans', 1),
    
    (NEWID(), 'Member', 'member', 5, 9.99, 99.99, 
     '{"advanced_scan": true, "scan_history": true, "routine_tracking": true, "product_recommendations": true, "community_participation": true}', 
     'Full access to all core features', 2),
    
    (NEWID(), 'Pro', 'pro', NULL, 19.99, 199.99, 
     '{"unlimited_scans": true, "advanced_analytics": true, "export_data": true, "ai_insights": true, "priority_support": true, "trackable_scans": true, "custom_modules": true}', 
     'Premium tier with unlimited scans and advanced features', 3);

-- ============================================================================
-- 2. CATEGORIES
-- ============================================================================

INSERT INTO [dbo].[Categories] ([category_id], [category_name], [category_slug], [icon_name], [display_order], [description])
VALUES
    (NEWID(), 'Cleansers', 'cleansers', 'cleanser-icon', 1, 'Face cleansers and washing products'),
    (NEWID(), 'Moisturizers', 'moisturizers', 'moisturizer-icon', 2, 'Hydrating creams and lotions'),
    (NEWID(), 'Serums', 'serums', 'serum-icon', 3, 'Concentrated treatment serums'),
    (NEWID(), 'Sunscreens', 'sunscreens', 'sunscreen-icon', 4, 'UV protection products'),
    (NEWID(), 'Treatments', 'treatments', 'treatment-icon', 5, 'Targeted treatment products'),
    (NEWID(), 'Masks', 'masks', 'mask-icon', 6, 'Face masks and treatments'),
    (NEWID(), 'Eye Care', 'eye-care', 'eye-icon', 7, 'Eye creams and treatments'),
    (NEWID(), 'Toners', 'toners', 'toner-icon', 8, 'Toning and balancing products');

-- ============================================================================
-- 3. MODULES (For Pro Member Permissions)
-- ============================================================================

INSERT INTO [dbo].[Modules] ([module_id], [module_name], [module_code], [module_description], [display_order])
VALUES
    (NEWID(), 'Advanced Analytics', 'ADV_ANALYTICS', 'Access to detailed skin analysis trends and insights', 1),
    (NEWID(), 'Export Data', 'EXPORT_DATA', 'Export scan history and data in various formats', 2),
    (NEWID(), 'AI Insights', 'AI_INSIGHTS', 'Advanced AI-powered skin health predictions and recommendations', 3),
    (NEWID(), 'Trackable Scans', 'TRACKABLE_SCANS', 'Create and manage long-term skin tracking sessions', 4),
    (NEWID(), 'Custom Routines', 'CUSTOM_ROUTINES', 'Create unlimited custom skincare routines', 5),
    (NEWID(), 'Priority Support', 'PRIORITY_SUPPORT', '24/7 priority customer support access', 6),
    (NEWID(), 'Advanced Comparisons', 'ADV_COMPARISONS', 'Compare scans across multiple time periods with detailed metrics', 7),
    (NEWID(), 'Data Visualization', 'DATA_VISUALIZATION', 'Interactive charts and graphs for skin progress', 8),
    (NEWID(), 'API Access', 'API_ACCESS', 'Programmatic access to your skin data via API', 9),
    (NEWID(), 'Bulk Operations', 'BULK_OPERATIONS', 'Perform bulk operations on scans and routines', 10);

-- ============================================================================
-- 4. SAMPLE BRANDS (Top Skincare Brands)
-- ============================================================================

INSERT INTO [dbo].[Brands] ([brand_id], [brand_name], [brand_logo_url], [description], [website_url], [is_verified], [country_of_origin])
VALUES
    (NEWID(), 'CeraVe', NULL, 'Dermatologist-developed skincare', 'https://www.cerave.com', 1, 'USA'),
    (NEWID(), 'La Roche-Posay', NULL, 'French pharmacy skincare brand', 'https://www.laroche-posay.com', 1, 'France'),
    (NEWID(), 'The Ordinary', NULL, 'Clinical formulations with integrity', 'https://theordinary.com', 1, 'Canada'),
    (NEWID(), 'Paula''s Choice', NULL, 'Research-backed skincare', 'https://www.paulaschoice.com', 1, 'USA'),
    (NEWID(), 'Neutrogena', NULL, 'Dermatologist recommended', 'https://www.neutrogena.com', 1, 'USA'),
    (NEWID(), 'Olay', NULL, 'Anti-aging skincare', 'https://www.olay.com', 1, 'USA'),
    (NEWID(), 'Clinique', NULL, 'Allergy tested, 100% fragrance free', 'https://www.clinique.com', 1, 'USA'),
    (NEWID(), 'Kiehl''s', NULL, 'Since 1851, apothecary heritage', 'https://www.kiehls.com', 1, 'USA');

-- ============================================================================
-- 5. RECOMMENDATION RULES
-- ============================================================================

-- Note: This assumes category_ids from the Categories seed data above
-- In production, you would reference actual IDs or use a lookup

INSERT INTO [dbo].[RecommendationRules] ([rule_id], [concern_type], [severity_threshold], [recommended_ingredients], [priority_weight], [is_active])
VALUES
    (NEWID(), 'wrinkles', 30.0, '["retinol", "peptides", "vitamin_c", "niacinamide"]', 10, 1),
    (NEWID(), 'acne', 25.0, '["salicylic_acid", "benzoyl_peroxide", "niacinamide", "tea_tree_oil"]', 10, 1),
    (NEWID(), 'dark_spots', 20.0, '["vitamin_c", "alpha_arbutin", "kojic_acid", "niacinamide"]', 9, 1),
    (NEWID(), 'hydration', 40.0, '["hyaluronic_acid", "glycerin", "ceramides", "squalane"]', 8, 1),
    (NEWID(), 'redness', 30.0, '["niacinamide", "centella_asiatica", "aloe_vera", "green_tea"]', 9, 1),
    (NEWID(), 'pores', 35.0, '["niacinamide", "salicylic_acid", "retinol", "clay"]', 7, 1),
    (NEWID(), 'elasticity', 25.0, '["peptides", "retinol", "vitamin_c", "collagen"]', 8, 1),
    (NEWID(), 'texture', 30.0, '["aha", "bha", "retinol", "niacinamide"]', 7, 1);

-- ============================================================================
-- NOTES FOR PRODUCTION USE
-- ============================================================================

/*
IMPORTANT NOTES:

1. The NEWID() function generates random UUIDs. In production, you may want to:
   - Use specific UUIDs for easier reference
   - Store the generated IDs in variables for foreign key relationships
   - Use a more controlled seeding approach

2. For Products, Bundles, and other complex entities:
   - These should be populated through your application's admin interface
   - Or through a dedicated data import process
   - Sample products are not included here as they require proper brand/category relationships

3. Admin User Creation:
   - Create your first admin user through the application registration
   - Then manually update the role to 'admin' in the database
   - Or create a separate admin setup script

4. Foreign Key Relationships:
   - When seeding data with foreign keys, ensure parent records exist first
   - Use transactions to maintain data integrity
   - Consider using IDENTITY columns or specific UUIDs for easier reference

5. JSON Fields:
   - SQL Server 2016+ supports JSON functions
   - Consider validation at application level
   - Use CHECK constraints where possible for JSON structure validation
*/

