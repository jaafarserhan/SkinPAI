-- =============================================
-- SkinPAI Database - Sample Data (Fixed)
-- =============================================
-- This script populates the database with sample data for testing and development
-- Run this after creating the database schema
-- =============================================

USE [SkinPAI];
GO

-- Declare all variables at the start
DECLARE @CategoryId1 UNIQUEIDENTIFIER;
DECLARE @CategoryId2 UNIQUEIDENTIFIER;
DECLARE @CategoryId3 UNIQUEIDENTIFIER;
DECLARE @CategoryId4 UNIQUEIDENTIFIER;
DECLARE @CategoryId5 UNIQUEIDENTIFIER;
DECLARE @CategoryId6 UNIQUEIDENTIFIER;
DECLARE @CategoryId7 UNIQUEIDENTIFIER;
DECLARE @CategoryId8 UNIQUEIDENTIFIER;
DECLARE @BrandId1 UNIQUEIDENTIFIER;
DECLARE @BrandId2 UNIQUEIDENTIFIER;
DECLARE @BrandId3 UNIQUEIDENTIFIER;
DECLARE @BrandId4 UNIQUEIDENTIFIER;
DECLARE @BrandId5 UNIQUEIDENTIFIER;
DECLARE @BrandId6 UNIQUEIDENTIFIER;
DECLARE @UserId1 UNIQUEIDENTIFIER;
DECLARE @UserId2 UNIQUEIDENTIFIER;
DECLARE @UserId3 UNIQUEIDENTIFIER;
DECLARE @UserId4 UNIQUEIDENTIFIER;
DECLARE @UserId5 UNIQUEIDENTIFIER;
DECLARE @GuestPlanId UNIQUEIDENTIFIER;
DECLARE @MemberPlanId UNIQUEIDENTIFIER;
DECLARE @ProPlanId UNIQUEIDENTIFIER;
DECLARE @CleanserCatId UNIQUEIDENTIFIER;
DECLARE @MoisturizerCatId UNIQUEIDENTIFIER;
DECLARE @SerumCatId UNIQUEIDENTIFIER;
DECLARE @SunscreenCatId UNIQUEIDENTIFIER;
DECLARE @EyeCareCatId UNIQUEIDENTIFIER;
DECLARE @TreatmentCatId UNIQUEIDENTIFIER;
DECLARE @ProductId1 UNIQUEIDENTIFIER;
DECLARE @ProductId2 UNIQUEIDENTIFIER;
DECLARE @ProductId3 UNIQUEIDENTIFIER;
DECLARE @ProductId4 UNIQUEIDENTIFIER;
DECLARE @ProductId5 UNIQUEIDENTIFIER;
DECLARE @ProductId6 UNIQUEIDENTIFIER;
DECLARE @ProductId7 UNIQUEIDENTIFIER;
DECLARE @ProductId8 UNIQUEIDENTIFIER;
DECLARE @ProductId9 UNIQUEIDENTIFIER;
DECLARE @ProductId10 UNIQUEIDENTIFIER;
DECLARE @ScanId1 UNIQUEIDENTIFIER;
DECLARE @ScanId2 UNIQUEIDENTIFIER;
DECLARE @ScanId3 UNIQUEIDENTIFIER;
DECLARE @ScanId4 UNIQUEIDENTIFIER;
DECLARE @ScanId5 UNIQUEIDENTIFIER;
DECLARE @PostId1 UNIQUEIDENTIFIER;
DECLARE @PostId2 UNIQUEIDENTIFIER;
DECLARE @PostId3 UNIQUEIDENTIFIER;
DECLARE @RoutineId1 UNIQUEIDENTIFIER;
DECLARE @RoutineId2 UNIQUEIDENTIFIER;
DECLARE @AdminUserId UNIQUEIDENTIFIER;

-- Initialize IDs
SET @CategoryId1 = NEWID();
SET @CategoryId2 = NEWID();
SET @CategoryId3 = NEWID();
SET @CategoryId4 = NEWID();
SET @CategoryId5 = NEWID();
SET @CategoryId6 = NEWID();
SET @CategoryId7 = NEWID();
SET @CategoryId8 = NEWID();
SET @BrandId1 = NEWID();
SET @BrandId2 = NEWID();
SET @BrandId3 = NEWID();
SET @BrandId4 = NEWID();
SET @BrandId5 = NEWID();
SET @BrandId6 = NEWID();
SET @UserId1 = NEWID();
SET @UserId2 = NEWID();
SET @UserId3 = NEWID();
SET @UserId4 = NEWID();
SET @UserId5 = NEWID();
SET @ProductId1 = NEWID();
SET @ProductId2 = NEWID();
SET @ProductId3 = NEWID();
SET @ProductId4 = NEWID();
SET @ProductId5 = NEWID();
SET @ProductId6 = NEWID();
SET @ProductId7 = NEWID();
SET @ProductId8 = NEWID();
SET @ProductId9 = NEWID();
SET @ProductId10 = NEWID();
SET @ScanId1 = NEWID();
SET @ScanId2 = NEWID();
SET @ScanId3 = NEWID();
SET @ScanId4 = NEWID();
SET @ScanId5 = NEWID();
SET @PostId1 = NEWID();
SET @PostId2 = NEWID();
SET @PostId3 = NEWID();
SET @RoutineId1 = NEWID();
SET @RoutineId2 = NEWID();

-- Get existing IDs
SELECT TOP 1 @GuestPlanId = [plan_id] FROM [dbo].[SubscriptionPlans] WHERE [plan_code] = 'GUEST';
SELECT TOP 1 @MemberPlanId = [plan_id] FROM [dbo].[SubscriptionPlans] WHERE [plan_code] = 'MEMBER';
SELECT TOP 1 @ProPlanId = [plan_id] FROM [dbo].[SubscriptionPlans] WHERE [plan_code] = 'PRO';
SELECT TOP 1 @CleanserCatId = [category_id] FROM [dbo].[Categories] WHERE [category_slug] = 'cleansers';
SELECT TOP 1 @MoisturizerCatId = [category_id] FROM [dbo].[Categories] WHERE [category_slug] = 'moisturizers';
SELECT TOP 1 @SerumCatId = [category_id] FROM [dbo].[Categories] WHERE [category_slug] = 'serums';
SELECT TOP 1 @SunscreenCatId = [category_id] FROM [dbo].[Categories] WHERE [category_slug] = 'sunscreens';
SELECT TOP 1 @EyeCareCatId = [category_id] FROM [dbo].[Categories] WHERE [category_slug] = 'eye-care';
SELECT TOP 1 @TreatmentCatId = [category_id] FROM [dbo].[Categories] WHERE [category_slug] = 'treatments';
SELECT TOP 1 @AdminUserId = [user_id] FROM [dbo].[Users] WHERE [email] = 'admin@skinpai.com';
GO

-- =============================================
-- 1. SUBSCRIPTION PLANS
-- =============================================
IF NOT EXISTS (SELECT 1 FROM [dbo].[SubscriptionPlans] WHERE [plan_name] = 'Guest')
BEGIN
    INSERT INTO [dbo].[SubscriptionPlans] ([plan_id], [plan_name], [plan_code], [daily_scan_limit], [price_monthly], [price_yearly], [description], [features], [is_active], [display_order])
    VALUES 
        (NEWID(), 'Guest', 'GUEST', 1, 0.00, 0.00, 'Free tier with basic features', '{"basic_scan": true, "community_access": false}', 1, 1),
        (NEWID(), 'Member', 'MEMBER', 5, 9.99, 99.99, 'Standard membership with enhanced features', '{"basic_scan": true, "community_access": true, "routine_tracking": true}', 1, 2),
        (NEWID(), 'Pro', 'PRO', 999999, 19.99, 199.99, 'Premium membership with all features', '{"basic_scan": true, "community_access": true, "routine_tracking": true, "advanced_tracking": true, "priority_support": true}', 1, 3);
END
GO

-- =============================================
-- 2. CATEGORIES (if not already exist)
-- =============================================
IF NOT EXISTS (SELECT 1 FROM [dbo].[Categories] WHERE [category_name] = 'Cleansers')
BEGIN
    INSERT INTO [dbo].[Categories] ([category_id], [category_name], [category_slug], [icon_name], [display_order], [description], [is_active])
    VALUES 
        (NEWID(), 'Cleansers', 'cleansers', 'fas fa-soap', 1, 'Face cleansers and washing products', 1),
        (NEWID(), 'Moisturizers', 'moisturizers', 'fas fa-tint', 2, 'Hydrating creams and lotions', 1),
        (NEWID(), 'Serums', 'serums', 'fas fa-flask', 3, 'Concentrated treatment serums', 1),
        (NEWID(), 'Sunscreens', 'sunscreens', 'fas fa-sun', 4, 'UV protection products', 1),
        (NEWID(), 'Treatments', 'treatments', 'fas fa-pills', 5, 'Acne and spot treatments', 1),
        (NEWID(), 'Masks', 'masks', 'fas fa-mask', 6, 'Face masks and treatments', 1),
        (NEWID(), 'Eye Care', 'eye-care', 'fas fa-eye', 7, 'Eye creams and treatments', 1),
        (NEWID(), 'Toners', 'toners', 'fas fa-spray-can', 8, 'Toning and balancing products', 1);
END
GO

-- =============================================
-- 3. BRANDS
-- =============================================
DECLARE @BrandId1 UNIQUEIDENTIFIER = NEWID();
DECLARE @BrandId2 UNIQUEIDENTIFIER = NEWID();
DECLARE @BrandId3 UNIQUEIDENTIFIER = NEWID();
DECLARE @BrandId4 UNIQUEIDENTIFIER = NEWID();
DECLARE @BrandId5 UNIQUEIDENTIFIER = NEWID();
DECLARE @BrandId6 UNIQUEIDENTIFIER = NEWID();

IF NOT EXISTS (SELECT 1 FROM [dbo].[Brands] WHERE [brand_name] = 'CeraVe')
BEGIN
    INSERT INTO [dbo].[Brands] ([brand_id], [brand_name], [brand_logo_url], [description], [website_url], [is_verified], [social_handle], [country_of_origin], [founded_year], [is_active], [created_at], [updated_at])
    VALUES 
        (@BrandId1, 'CeraVe', 'https://via.placeholder.com/150', 'Developed with dermatologists, CeraVe products contain essential ceramides to restore and maintain the skin''s natural barrier.', 'https://www.cerave.com', 1, '@cerave', 'USA', 2005, 1, GETUTCDATE(), GETUTCDATE()),
        (@BrandId2, 'La Roche-Posay', 'https://via.placeholder.com/150', 'French pharmacy brand focused on sensitive skin care with thermal spring water.', 'https://www.laroche-posay.com', 1, '@larocheposay', 'France', 1975, 1, GETUTCDATE(), GETUTCDATE()),
        (@BrandId3, 'The Ordinary', 'https://via.placeholder.com/150', 'Clinical formulations with integrity. Simple, effective, and affordable skincare.', 'https://theordinary.com', 1, '@theordinary', 'Canada', 2013, 1, GETUTCDATE(), GETUTCDATE()),
        (@BrandId4, 'Paula''s Choice', 'https://via.placeholder.com/150', 'Science-backed skincare products that deliver visible results.', 'https://www.paulaschoice.com', 1, '@paulaschoice', 'USA', 1995, 1, GETUTCDATE(), GETUTCDATE()),
        (@BrandId5, 'Neutrogena', 'https://via.placeholder.com/150', 'Dermatologist recommended skincare for over 70 years.', 'https://www.neutrogena.com', 1, '@neutrogena', 'USA', 1930, 1, GETUTCDATE(), GETUTCDATE()),
        (@BrandId6, 'Kiehl''s', 'https://via.placeholder.com/150', 'Since 1851, Kiehl''s has been creating innovative formulas using natural ingredients.', 'https://www.kiehls.com', 1, '@kiehls', 'USA', 1851, 1, GETUTCDATE(), GETUTCDATE());
END
GO

-- =============================================
-- 4. USERS (Sample Users)
-- =============================================
DECLARE @UserId1 UNIQUEIDENTIFIER = NEWID();
DECLARE @UserId2 UNIQUEIDENTIFIER = NEWID();
DECLARE @UserId3 UNIQUEIDENTIFIER = NEWID();
DECLARE @UserId4 UNIQUEIDENTIFIER = NEWID();
DECLARE @UserId5 UNIQUEIDENTIFIER = NEWID();
DECLARE @GuestPlanId UNIQUEIDENTIFIER;
DECLARE @MemberPlanId UNIQUEIDENTIFIER;
DECLARE @ProPlanId UNIQUEIDENTIFIER;
DECLARE @CleanserCatId UNIQUEIDENTIFIER;
DECLARE @MoisturizerCatId UNIQUEIDENTIFIER;
DECLARE @SerumCatId UNIQUEIDENTIFIER;
DECLARE @SunscreenCatId UNIQUEIDENTIFIER;
DECLARE @EyeCareCatId UNIQUEIDENTIFIER;
DECLARE @TreatmentCatId UNIQUEIDENTIFIER;

SELECT TOP 1 @GuestPlanId = [plan_id] FROM [dbo].[SubscriptionPlans] WHERE [plan_code] = 'GUEST';
SELECT TOP 1 @MemberPlanId = [plan_id] FROM [dbo].[SubscriptionPlans] WHERE [plan_code] = 'MEMBER';
SELECT TOP 1 @ProPlanId = [plan_id] FROM [dbo].[SubscriptionPlans] WHERE [plan_code] = 'PRO';
SELECT TOP 1 @CleanserCatId = [category_id] FROM [dbo].[Categories] WHERE [category_slug] = 'cleansers';
SELECT TOP 1 @MoisturizerCatId = [category_id] FROM [dbo].[Categories] WHERE [category_slug] = 'moisturizers';
SELECT TOP 1 @SerumCatId = [category_id] FROM [dbo].[Categories] WHERE [category_slug] = 'serums';
SELECT TOP 1 @SunscreenCatId = [category_id] FROM [dbo].[Categories] WHERE [category_slug] = 'sunscreens';
SELECT TOP 1 @EyeCareCatId = [category_id] FROM [dbo].[Categories] WHERE [category_slug] = 'eye-care';
SELECT TOP 1 @TreatmentCatId = [category_id] FROM [dbo].[Categories] WHERE [category_slug] = 'treatments';

IF NOT EXISTS (SELECT 1 FROM [dbo].[Users] WHERE [email] = 'member1@example.com')
BEGIN
    INSERT INTO [dbo].[Users] ([user_id], [email], [password_hash], [role], [display_name], [avatar_url], [is_active], [email_verified], [phone_number], [timezone], [created_at], [updated_at])
    VALUES 
        (@UserId1, 'member1@example.com', 'JAvlGPq9JyTdtvBO6x2llnRI1+gxwIyPqCKAn3THIKk=', 'member', 'Sarah Johnson', 'https://via.placeholder.com/150', 1, 1, '+1234567890', 'America/New_York', DATEADD(day, -60, GETUTCDATE()), GETUTCDATE()),
        (@UserId2, 'member2@example.com', 'JAvlGPq9JyTdtvBO6x2llnRI1+gxwIyPqCKAn3THIKk=', 'member', 'Michael Chen', 'https://via.placeholder.com/150', 1, 1, '+1234567891', 'America/Los_Angeles', DATEADD(day, -45, GETUTCDATE()), GETUTCDATE()),
        (@UserId3, 'pro1@example.com', 'JAvlGPq9JyTdtvBO6x2llnRI1+gxwIyPqCKAn3THIKk=', 'pro', 'Emily Davis', 'https://via.placeholder.com/150', 1, 1, '+1234567892', 'America/Chicago', DATEADD(day, -30, GETUTCDATE()), GETUTCDATE()),
        (@UserId4, 'guest1@example.com', NULL, 'guest', 'Guest User', NULL, 1, 0, NULL, 'UTC', DATEADD(day, -15, GETUTCDATE()), GETUTCDATE()),
        (@UserId5, 'member3@example.com', 'JAvlGPq9JyTdtvBO6x2llnRI1+gxwIyPqCKAn3THIKk=', 'member', 'David Wilson', 'https://via.placeholder.com/150', 1, 1, '+1234567893', 'Europe/London', DATEADD(day, -20, GETUTCDATE()), GETUTCDATE());
END
GO

-- =============================================
-- 5. USER PROFILES
-- =============================================
DECLARE @UserId1 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'member1@example.com');
DECLARE @UserId2 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'member2@example.com');
DECLARE @UserId3 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'pro1@example.com');
DECLARE @UserId5 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'member3@example.com');

IF NOT EXISTS (SELECT 1 FROM [dbo].[UserProfiles] WHERE [user_id] = @UserId1)
BEGIN
    INSERT INTO [dbo].[UserProfiles] ([profile_id], [user_id], [age_range], [skin_type], [primary_concerns], [allergies], [current_products], [skincare_goals], [preferred_brands], [budget_range], [created_at], [updated_at])
    VALUES 
        (NEWID(), @UserId1, '25-34', 'combination', '["acne", "hydration", "pores"]', 'Fragrance', '["CeraVe Foaming Cleanser", "La Roche-Posay Moisturizer"]', 'Clear skin and reduce pores', '["CeraVe", "La Roche-Posay"]', 'mid-range', GETUTCDATE(), GETUTCDATE()),
        (NEWID(), @UserId2, '18-24', 'oily', '["acne", "oiliness"]', NULL, '["The Ordinary Niacinamide"]', 'Control oil production', '["The Ordinary"]', 'budget', GETUTCDATE(), GETUTCDATE()),
        (NEWID(), @UserId3, '35-44', 'dry', '["wrinkles", "hydration", "dark_spots"]', NULL, '["Paula''s Choice Retinol", "Kiehl''s Eye Cream"]', 'Anti-aging and hydration', '["Paula''s Choice", "Kiehl''s"]', 'luxury', GETUTCDATE(), GETUTCDATE()),
        (NEWID(), @UserId5, '25-34', 'sensitive', '["redness", "hydration"]', 'Parabens, Alcohol', '["CeraVe Hydrating Cleanser"]', 'Calm sensitive skin', '["CeraVe"]', 'mid-range', GETUTCDATE(), GETUTCDATE());
END
GO

-- =============================================
-- 6. USER SUBSCRIPTIONS
-- =============================================
DECLARE @UserId1 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'member1@example.com');
DECLARE @UserId2 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'member2@example.com');
DECLARE @UserId3 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'pro1@example.com');
DECLARE @UserId5 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'member3@example.com');
DECLARE @MemberPlanId UNIQUEIDENTIFIER = (SELECT TOP 1 [plan_id] FROM [dbo].[SubscriptionPlans] WHERE [plan_code] = 'MEMBER');
DECLARE @ProPlanId UNIQUEIDENTIFIER = (SELECT TOP 1 [plan_id] FROM [dbo].[SubscriptionPlans] WHERE [plan_code] = 'PRO');

IF NOT EXISTS (SELECT 1 FROM [dbo].[UserSubscriptions] WHERE [user_id] = @UserId1)
BEGIN
    INSERT INTO [dbo].[UserSubscriptions] ([subscription_id], [user_id], [plan_id], [start_date], [end_date], [status], [auto_renew], [payment_method], [last_payment_date], [next_billing_date], [created_at], [updated_at])
    VALUES 
        (NEWID(), @UserId1, @MemberPlanId, DATEADD(day, -60, GETUTCDATE()), DATEADD(month, 1, GETUTCDATE()), 'active', 1, 'credit_card', DATEADD(day, -30, GETUTCDATE()), DATEADD(day, 1, GETUTCDATE()), GETUTCDATE(), GETUTCDATE()),
        (NEWID(), @UserId2, @MemberPlanId, DATEADD(day, -45, GETUTCDATE()), DATEADD(month, 1, GETUTCDATE()), 'active', 1, 'paypal', DATEADD(day, -15, GETUTCDATE()), DATEADD(day, 15, GETUTCDATE()), GETUTCDATE(), GETUTCDATE()),
        (NEWID(), @UserId3, @ProPlanId, DATEADD(day, -30, GETUTCDATE()), DATEADD(year, 1, GETUTCDATE()), 'active', 1, 'credit_card', DATEADD(day, -30, GETUTCDATE()), DATEADD(year, 1, GETUTCDATE()), GETUTCDATE(), GETUTCDATE()),
        (NEWID(), @UserId5, @MemberPlanId, DATEADD(day, -20, GETUTCDATE()), DATEADD(month, 1, GETUTCDATE()), 'active', 1, 'credit_card', DATEADD(day, -20, GETUTCDATE()), DATEADD(day, 10, GETUTCDATE()), GETUTCDATE(), GETUTCDATE());
END
GO

-- =============================================
-- 7. PRODUCTS
-- =============================================
DECLARE @BrandId1 UNIQUEIDENTIFIER = (SELECT TOP 1 [brand_id] FROM [dbo].[Brands] WHERE [brand_name] = 'CeraVe');
DECLARE @BrandId2 UNIQUEIDENTIFIER = (SELECT TOP 1 [brand_id] FROM [dbo].[Brands] WHERE [brand_name] = 'La Roche-Posay');
DECLARE @BrandId3 UNIQUEIDENTIFIER = (SELECT TOP 1 [brand_id] FROM [dbo].[Brands] WHERE [brand_name] = 'The Ordinary');
DECLARE @BrandId4 UNIQUEIDENTIFIER = (SELECT TOP 1 [brand_id] FROM [dbo].[Brands] WHERE [brand_name] = 'Paula''s Choice');
DECLARE @BrandId5 UNIQUEIDENTIFIER = (SELECT TOP 1 [brand_id] FROM [dbo].[Brands] WHERE [brand_name] = 'Neutrogena');
DECLARE @BrandId6 UNIQUEIDENTIFIER = (SELECT TOP 1 [brand_id] FROM [dbo].[Brands] WHERE [brand_name] = 'Kiehl''s');
DECLARE @CleanserCatId UNIQUEIDENTIFIER = (SELECT TOP 1 [category_id] FROM [dbo].[Categories] WHERE [category_slug] = 'cleansers');
DECLARE @MoisturizerCatId UNIQUEIDENTIFIER = (SELECT TOP 1 [category_id] FROM [dbo].[Categories] WHERE [category_slug] = 'moisturizers');
DECLARE @SerumCatId UNIQUEIDENTIFIER = (SELECT TOP 1 [category_id] FROM [dbo].[Categories] WHERE [category_slug] = 'serums');
DECLARE @SunscreenCatId UNIQUEIDENTIFIER = (SELECT TOP 1 [category_id] FROM [dbo].[Categories] WHERE [category_slug] = 'sunscreens');
DECLARE @EyeCareCatId UNIQUEIDENTIFIER = (SELECT TOP 1 [category_id] FROM [dbo].[Categories] WHERE [category_slug] = 'eye-care');
DECLARE @TreatmentCatId UNIQUEIDENTIFIER = (SELECT TOP 1 [category_id] FROM [dbo].[Categories] WHERE [category_slug] = 'treatments');
DECLARE @ProductId1 UNIQUEIDENTIFIER = NEWID();
DECLARE @ProductId2 UNIQUEIDENTIFIER = NEWID();
DECLARE @ProductId3 UNIQUEIDENTIFIER = NEWID();
DECLARE @ProductId4 UNIQUEIDENTIFIER = NEWID();
DECLARE @ProductId5 UNIQUEIDENTIFIER = NEWID();
DECLARE @ProductId6 UNIQUEIDENTIFIER = NEWID();
DECLARE @ProductId7 UNIQUEIDENTIFIER = NEWID();
DECLARE @ProductId8 UNIQUEIDENTIFIER = NEWID();
DECLARE @ProductId9 UNIQUEIDENTIFIER = NEWID();
DECLARE @ProductId10 UNIQUEIDENTIFIER = NEWID();

IF NOT EXISTS (SELECT 1 FROM [dbo].[Products] WHERE [product_name] = 'CeraVe Foaming Facial Cleanser')
BEGIN
    INSERT INTO [dbo].[Products] ([product_id], [product_name], [brand_id], [category_id], [description], [short_description], [price], [currency], [image_url], [external_shop_url], [rating_average], [rating_count], [is_featured], [is_active], [stock_status], [sku], [size], [ingredients], [key_ingredients], [how_to_use], [created_at], [updated_at])
    VALUES 
        (@ProductId1, 'CeraVe Foaming Facial Cleanser', @BrandId1, @CleanserCatId, 
         'A foaming gel cleanser that removes excess oil, dirt, and makeup without disrupting the skin barrier. Formulated with ceramides and niacinamide.', 
         'Foaming gel cleanser with ceramides', 14.99, 'USD', 'https://via.placeholder.com/300', 'https://www.cerave.com/foaming-cleanser', 4.5, 1250, 1, 1, 'in_stock', 'CER-FC-001', '12 fl oz', 
         'Water, Cocamidopropyl Hydroxysultaine, Glycerin, Sodium Lauroamphoacetate, Sodium Trideceth Sulfate, Ceramide NP, Ceramide AP, Ceramide EOP, Niacinamide, Hyaluronic Acid', 
         '["ceramides", "niacinamide", "hyaluronic_acid"]', 
         'Wet face with lukewarm water. Apply cleanser and massage gently. Rinse thoroughly.', GETUTCDATE(), GETUTCDATE()),
        
        (@ProductId2, 'La Roche-Posay Toleriane Double Repair Moisturizer', @BrandId2, @MoisturizerCatId,
         'A daily face moisturizer that helps restore healthy-looking skin with a prebiotic thermal water, ceramide-3, niacinamide, and glycerin.',
         'Daily moisturizer for sensitive skin', 19.99, 'USD', 'https://via.placeholder.com/300', 'https://www.laroche-posay.com/toleriane', 4.6, 890, 1, 1, 'in_stock', 'LRP-TDR-001', '3.38 fl oz',
         'Water, Glycerin, Dimethicone, Niacinamide, Ceramide NP, Thermal Spring Water',
         '["ceramides", "niacinamide", "thermal_water"]',
         'Apply to clean face morning and evening. Gently massage until absorbed.', GETUTCDATE(), GETUTCDATE()),
        
        (@ProductId3, 'The Ordinary Niacinamide 10% + Zinc 1%', @BrandId3, @SerumCatId,
         'A water-based serum that reduces the appearance of skin blemishes and congestion. Supports skin barrier function.',
         'Niacinamide serum for blemish control', 5.90, 'USD', 'https://via.placeholder.com/300', 'https://theordinary.com/niacinamide', 4.4, 2100, 1, 1, 'in_stock', 'TO-NIA-001', '30ml',
         'Aqua, Niacinamide, Pentylene Glycol, Zinc PCA, Dimethyl Isosorbide, Tamarindus Indica Seed Gum, Isoceteth-20, Ethoxydiglycol, Phenoxyethanol, Chlorphenesin',
         '["niacinamide", "zinc"]',
         'Apply a few drops to clean face in the morning and/or evening. Follow with moisturizer.', GETUTCDATE(), GETUTCDATE()),
        
        (@ProductId4, 'Paula''s Choice 1% Retinol Treatment', @BrandId4, @SerumCatId,
         'A potent retinol serum that reduces the appearance of fine lines, wrinkles, and dark spots. Suitable for all skin types.',
         'Retinol treatment for anti-aging', 36.00, 'USD', 'https://via.placeholder.com/300', 'https://www.paulaschoice.com/retinol', 4.7, 650, 1, 1, 'in_stock', 'PC-RET-001', '30ml',
         'Water, Retinol, Glycerin, Dimethicone, Ceramides, Peptides',
         '["retinol", "ceramides", "peptides"]',
         'Start with 2-3 times per week. Apply to clean skin in the evening. Use sunscreen during the day.', GETUTCDATE(), GETUTCDATE()),
        
        (@ProductId5, 'Neutrogena Ultra Sheer Dry-Touch Sunscreen SPF 55', @BrandId5, @SunscreenCatId,
         'Lightweight, non-greasy sunscreen that provides superior sun protection. Won''t clog pores.',
         'Broad spectrum SPF 55 sunscreen', 11.97, 'USD', 'https://via.placeholder.com/300', 'https://www.neutrogena.com/sunscreen', 4.3, 3200, 1, 1, 'in_stock', 'NEU-SPF-001', '3 fl oz',
         'Avobenzone, Homosalate, Octisalate, Octocrylene, Oxybenzone',
         '["avobenzone", "spf55"]',
         'Apply 15 minutes before sun exposure. Reapply every 2 hours or after swimming/sweating.', GETUTCDATE(), GETUTCDATE()),
        
        (@ProductId6, 'Kiehl''s Creamy Eye Treatment with Avocado', @BrandId6, @EyeCareCatId,
         'Rich, creamy eye cream that hydrates and helps reduce the appearance of fine lines around the eyes.',
         'Hydrating avocado eye cream', 35.00, 'USD', 'https://via.placeholder.com/300', 'https://www.kiehls.com/eye-cream', 4.5, 1200, 1, 1, 'in_stock', 'KIE-AVC-001', '0.5 oz',
         'Avocado Oil, Shea Butter, Beta-Carotene, Vitamin E',
         '["avocado_oil", "shea_butter", "vitamin_e"]',
         'Apply a small amount around the eye area morning and evening. Gently pat until absorbed.', GETUTCDATE(), GETUTCDATE()),
        
        (@ProductId7, 'CeraVe Hydrating Facial Cleanser', @BrandId1, @CleanserCatId,
         'A gentle, non-foaming cleanser that removes dirt and makeup without stripping the skin. Ideal for normal to dry skin.',
         'Hydrating cleanser for dry skin', 14.99, 'USD', 'https://via.placeholder.com/300', 'https://www.cerave.com/hydrating-cleanser', 4.6, 1800, 0, 1, 'in_stock', 'CER-HC-001', '12 fl oz',
         'Water, Glycerin, Behentrimonium Methosulfate, Ceramide NP, Ceramide AP, Ceramide EOP, Hyaluronic Acid',
         '["ceramides", "hyaluronic_acid"]',
         'Apply to wet or dry face. Massage gently and rinse thoroughly.', GETUTCDATE(), GETUTCDATE()),
        
        (@ProductId8, 'The Ordinary Hyaluronic Acid 2% + B5', @BrandId3, @SerumCatId,
         'A hydrating serum that supports multiple levels of the skin to maintain optimal hydration.',
         'Hyaluronic acid hydration serum', 6.80, 'USD', 'https://via.placeholder.com/300', 'https://theordinary.com/hyaluronic-acid', 4.5, 2800, 1, 1, 'in_stock', 'TO-HA-001', '30ml',
         'Aqua, Sodium Hyaluronate, Panthenol, Glycerin, Propanediol',
         '["hyaluronic_acid", "vitamin_b5"]',
         'Apply to clean face. Can be used morning and evening. Follow with moisturizer.', GETUTCDATE(), GETUTCDATE()),
        
        (@ProductId9, 'La Roche-Posay Anthelios Mineral Sunscreen SPF 50', @BrandId2, @SunscreenCatId,
         'Mineral-based sunscreen that provides broad spectrum protection. Suitable for sensitive skin.',
         'Mineral SPF 50 sunscreen', 19.99, 'USD', 'https://via.placeholder.com/300', 'https://www.laroche-posay.com/anthelios', 4.4, 950, 0, 1, 'in_stock', 'LRP-ANT-001', '1.7 fl oz',
         'Zinc Oxide, Titanium Dioxide, Thermal Spring Water',
         '["zinc_oxide", "titanium_dioxide"]',
         'Apply 15 minutes before sun exposure. Reapply every 2 hours.', GETUTCDATE(), GETUTCDATE()),
        
        (@ProductId10, 'Paula''s Choice 2% BHA Liquid Exfoliant', @BrandId4, @TreatmentCatId,
         'Gentle exfoliating treatment that unclogs pores, smooths wrinkles, and evens skin tone.',
         'BHA exfoliant for pores and texture', 32.00, 'USD', 'https://via.placeholder.com/300', 'https://www.paulaschoice.com/bha', 4.8, 1500, 1, 1, 'in_stock', 'PC-BHA-001', '4 fl oz',
         'Water, Salicylic Acid, Methylpropanediol, Butylene Glycol, Polysorbate 20',
         '["salicylic_acid", "bha"]',
         'Apply to clean skin with a cotton pad. Start with 2-3 times per week. Use sunscreen during the day.', GETUTCDATE(), GETUTCDATE());
END
GO

-- =============================================
-- 8. PRODUCT ATTRIBUTES
-- =============================================
DECLARE @ProductId1 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'CeraVe Foaming Facial Cleanser');
DECLARE @ProductId2 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'La Roche-Posay Toleriane Double Repair Moisturizer');
DECLARE @ProductId3 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'The Ordinary Niacinamide 10% + Zinc 1%');
DECLARE @ProductId4 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'Paula''s Choice 1% Retinol Treatment');

IF NOT EXISTS (SELECT 1 FROM [dbo].[ProductAttributes] WHERE [product_id] = @ProductId1)
BEGIN
    INSERT INTO [dbo].[ProductAttributes] ([attribute_id], [product_id], [attribute_type], [attribute_value])
    VALUES 
        (NEWID(), @ProductId1, 'skin_type', 'oily'),
        (NEWID(), @ProductId1, 'skin_type', 'combination'),
        (NEWID(), @ProductId1, 'skin_concern', 'acne'),
        (NEWID(), @ProductId1, 'skin_concern', 'pores'),
        (NEWID(), @ProductId1, 'ingredient', 'ceramides'),
        (NEWID(), @ProductId1, 'ingredient', 'niacinamide'),
        (NEWID(), @ProductId1, 'tag', 'fragrance_free'),
        (NEWID(), @ProductId1, 'tag', 'non_comedogenic'),
        
        (NEWID(), @ProductId2, 'skin_type', 'sensitive'),
        (NEWID(), @ProductId2, 'skin_type', 'dry'),
        (NEWID(), @ProductId2, 'skin_concern', 'hydration'),
        (NEWID(), @ProductId2, 'skin_concern', 'redness'),
        (NEWID(), @ProductId2, 'ingredient', 'ceramides'),
        (NEWID(), @ProductId2, 'ingredient', 'niacinamide'),
        (NEWID(), @ProductId2, 'tag', 'fragrance_free'),
        
        (NEWID(), @ProductId3, 'skin_type', 'oily'),
        (NEWID(), @ProductId3, 'skin_type', 'combination'),
        (NEWID(), @ProductId3, 'skin_concern', 'acne'),
        (NEWID(), @ProductId3, 'skin_concern', 'pores'),
        (NEWID(), @ProductId3, 'ingredient', 'niacinamide'),
        (NEWID(), @ProductId3, 'ingredient', 'zinc'),
        (NEWID(), @ProductId3, 'tag', 'vegan'),
        (NEWID(), @ProductId3, 'tag', 'cruelty_free'),
        
        (NEWID(), @ProductId4, 'skin_type', 'all'),
        (NEWID(), @ProductId4, 'skin_concern', 'wrinkles'),
        (NEWID(), @ProductId4, 'skin_concern', 'dark_spots'),
        (NEWID(), @ProductId4, 'skin_concern', 'fine_lines'),
        (NEWID(), @ProductId4, 'ingredient', 'retinol'),
        (NEWID(), @ProductId4, 'tag', 'anti_aging');
END
GO

-- =============================================
-- 9. SCANS
-- =============================================
DECLARE @UserId1 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'member1@example.com');
DECLARE @UserId2 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'member2@example.com');
DECLARE @UserId3 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'pro1@example.com');
DECLARE @UserId5 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'member3@example.com');
DECLARE @ScanId1 UNIQUEIDENTIFIER = NEWID();
DECLARE @ScanId2 UNIQUEIDENTIFIER = NEWID();
DECLARE @ScanId3 UNIQUEIDENTIFIER = NEWID();
DECLARE @ScanId4 UNIQUEIDENTIFIER = NEWID();
DECLARE @ScanId5 UNIQUEIDENTIFIER = NEWID();

IF NOT EXISTS (SELECT 1 FROM [dbo].[Scans] WHERE [user_id] = @UserId1 AND [scan_date] > DATEADD(day, -10, GETUTCDATE()))
BEGIN
    INSERT INTO [dbo].[Scans] ([scan_id], [user_id], [scan_date], [image_url], [image_thumbnail_url], [scan_status], [processing_time_ms], [overall_skin_score], [ai_model_version], [device_info], [scan_quality], [is_trackable], [created_at])
    VALUES 
        (@ScanId1, @UserId1, DATEADD(day, -5, GETUTCDATE()), 'https://via.placeholder.com/800', 'https://via.placeholder.com/200', 'completed', 2500, 72, 'v2.1', 'iPhone 13 Pro', 'high', 1, DATEADD(day, -5, GETUTCDATE())),
        (@ScanId2, @UserId1, DATEADD(day, -2, GETUTCDATE()), 'https://via.placeholder.com/800', 'https://via.placeholder.com/200', 'completed', 2300, 75, 'v2.1', 'iPhone 13 Pro', 'high', 1, DATEADD(day, -2, GETUTCDATE())),
        (@ScanId3, @UserId2, DATEADD(day, -3, GETUTCDATE()), 'https://via.placeholder.com/800', 'https://via.placeholder.com/200', 'completed', 2800, 68, 'v2.0', 'Samsung Galaxy S21', 'medium', 0, DATEADD(day, -3, GETUTCDATE())),
        (@ScanId4, @UserId3, DATEADD(day, -1, GETUTCDATE()), 'https://via.placeholder.com/800', 'https://via.placeholder.com/200', 'completed', 2100, 80, 'v2.1', 'iPhone 14', 'high', 1, DATEADD(day, -1, GETUTCDATE())),
        (@ScanId5, @UserId5, GETUTCDATE(), 'https://via.placeholder.com/800', 'https://via.placeholder.com/200', 'processing', NULL, NULL, 'v2.1', 'Google Pixel 6', 'high', 0, GETUTCDATE());
END
GO

-- =============================================
-- 10. SCAN PARAMETERS
-- =============================================
DECLARE @ScanId1 UNIQUEIDENTIFIER = (SELECT TOP 1 [scan_id] FROM [dbo].[Scans] WHERE [overall_skin_score] = 72 ORDER BY [created_at] DESC);
DECLARE @ScanId2 UNIQUEIDENTIFIER = (SELECT TOP 1 [scan_id] FROM [dbo].[Scans] WHERE [overall_skin_score] = 75 ORDER BY [created_at] DESC);
DECLARE @ScanId3 UNIQUEIDENTIFIER = (SELECT TOP 1 [scan_id] FROM [dbo].[Scans] WHERE [overall_skin_score] = 68 ORDER BY [created_at] DESC);
DECLARE @ScanId4 UNIQUEIDENTIFIER = (SELECT TOP 1 [scan_id] FROM [dbo].[Scans] WHERE [overall_skin_score] = 80 ORDER BY [created_at] DESC);

IF @ScanId1 IS NOT NULL AND NOT EXISTS (SELECT 1 FROM [dbo].[ScanParameters] WHERE [scan_id] = @ScanId1)
BEGIN
    INSERT INTO [dbo].[ScanParameters] ([parameter_id], [scan_id], [parameter_name], [parameter_value], [severity_level], [affected_regions], [confidence_score], [recommendations_text], [trend_direction])
    VALUES 
        (NEWID(), @ScanId1, 'wrinkles', 25.5, 'mild', '["forehead", "eye_area"]', 0.92, 'Use retinol-based products to reduce fine lines', 'stable'),
        (NEWID(), @ScanId1, 'pores', 45.2, 'moderate', '["nose", "cheeks"]', 0.88, 'Consider using BHA exfoliants to minimize pores', 'improving'),
        (NEWID(), @ScanId1, 'acne', 30.0, 'mild', '["cheeks", "chin"]', 0.85, 'Use salicylic acid or niacinamide treatments', 'stable'),
        (NEWID(), @ScanId1, 'hydration', 65.0, 'none', '["all"]', 0.90, 'Maintain current hydration routine', 'stable'),
        (NEWID(), @ScanId1, 'dark_spots', 20.0, 'mild', '["cheeks"]', 0.87, 'Consider vitamin C serums for brightening', 'stable'),
        
        (NEWID(), @ScanId2, 'wrinkles', 24.0, 'mild', '["forehead"]', 0.93, 'Continue with retinol routine', 'improving'),
        (NEWID(), @ScanId2, 'pores', 42.0, 'moderate', '["nose"]', 0.89, 'Pores showing improvement', 'improving'),
        (NEWID(), @ScanId2, 'acne', 28.0, 'mild', '["chin"]', 0.86, 'Acne improving with current treatment', 'improving'),
        (NEWID(), @ScanId2, 'hydration', 68.0, 'none', '["all"]', 0.91, 'Excellent hydration levels', 'improving'),
        (NEWID(), @ScanId2, 'dark_spots', 18.0, 'mild', '["cheeks"]', 0.88, 'Dark spots fading', 'improving'),
        
        (NEWID(), @ScanId3, 'acne', 55.0, 'severe', '["forehead", "cheeks", "chin"]', 0.90, 'Consider stronger acne treatment', 'stable'),
        (NEWID(), @ScanId3, 'oiliness', 70.0, 'severe', '["t_zone"]', 0.87, 'Use oil-control products', 'stable'),
        (NEWID(), @ScanId3, 'pores', 60.0, 'severe', '["nose", "cheeks"]', 0.85, 'Large pores detected, use BHA treatments', 'stable'),
        
        (NEWID(), @ScanId4, 'wrinkles', 15.0, 'none', '["forehead"]', 0.94, 'Excellent skin condition', 'stable'),
        (NEWID(), @ScanId4, 'hydration', 75.0, 'none', '["all"]', 0.92, 'Well-hydrated skin', 'stable'),
        (NEWID(), @ScanId4, 'radiance', 80.0, 'none', '["all"]', 0.91, 'Skin looks radiant and healthy', 'stable');
END
GO

-- =============================================
-- 11. PRODUCT REVIEWS
-- =============================================
DECLARE @ProductId1 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'CeraVe Foaming Facial Cleanser');
DECLARE @ProductId2 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'La Roche-Posay Toleriane Double Repair Moisturizer');
DECLARE @ProductId3 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'The Ordinary Niacinamide 10% + Zinc 1%');
DECLARE @ProductId4 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'Paula''s Choice 1% Retinol Treatment');
DECLARE @ProductId5 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'Neutrogena Ultra Sheer Dry-Touch Sunscreen SPF 55');
DECLARE @UserId1 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'member1@example.com');
DECLARE @UserId2 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'member2@example.com');
DECLARE @UserId3 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'pro1@example.com');

IF @ProductId1 IS NOT NULL AND NOT EXISTS (SELECT 1 FROM [dbo].[ProductReviews] WHERE [product_id] = @ProductId1)
BEGIN
    INSERT INTO [dbo].[ProductReviews] ([review_id], [product_id], [user_id], [rating], [review_text], [skin_type], [verified_purchase], [helpful_count], [images], [is_moderated], [moderation_status], [created_at])
    VALUES 
        (NEWID(), @ProductId1, @UserId1, 5, 'This cleanser is amazing! My skin feels clean but not stripped. Great for combination skin.', 'combination', 1, 45, NULL, 1, 'approved', DATEADD(day, -10, GETUTCDATE())),
        (NEWID(), @ProductId1, @UserId2, 4, 'Works well for oily skin. Foams nicely and removes makeup effectively.', 'oily', 1, 32, NULL, 1, 'approved', DATEADD(day, -8, GETUTCDATE())),
        (NEWID(), @ProductId2, @UserId1, 5, 'Perfect for my sensitive skin! No irritation and great hydration.', 'sensitive', 1, 28, NULL, 1, 'approved', DATEADD(day, -12, GETUTCDATE())),
        (NEWID(), @ProductId3, @UserId2, 5, 'This serum has really helped control my breakouts. Highly recommend!', 'oily', 1, 67, NULL, 1, 'approved', DATEADD(day, -15, GETUTCDATE())),
        (NEWID(), @ProductId4, @UserId3, 5, 'Best retinol I''ve tried. Saw results in just a few weeks!', 'dry', 1, 89, NULL, 1, 'approved', DATEADD(day, -20, GETUTCDATE())),
        (NEWID(), @ProductId5, @UserId1, 4, 'Good sunscreen, doesn''t leave a white cast. Lightweight formula.', 'combination', 1, 23, NULL, 1, 'approved', DATEADD(day, -5, GETUTCDATE()));
END
GO

-- =============================================
-- 12. COMMUNITY POSTS
-- =============================================
DECLARE @UserId1 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'member1@example.com');
DECLARE @UserId2 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'member2@example.com');
DECLARE @UserId3 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'pro1@example.com');
DECLARE @ScanId2 UNIQUEIDENTIFIER = (SELECT TOP 1 [scan_id] FROM [dbo].[Scans] WHERE [overall_skin_score] = 75 ORDER BY [created_at] DESC);
DECLARE @ScanId4 UNIQUEIDENTIFIER = (SELECT TOP 1 [scan_id] FROM [dbo].[Scans] WHERE [overall_skin_score] = 80 ORDER BY [created_at] DESC);
DECLARE @ProductId1 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'CeraVe Foaming Facial Cleanser');
DECLARE @ProductId3 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'The Ordinary Niacinamide 10% + Zinc 1%');
DECLARE @ProductId2 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'La Roche-Posay Toleriane Double Repair Moisturizer');
DECLARE @ProductId4 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'Paula''s Choice 1% Retinol Treatment');
DECLARE @PostId1 UNIQUEIDENTIFIER = NEWID();
DECLARE @PostId2 UNIQUEIDENTIFIER = NEWID();
DECLARE @PostId3 UNIQUEIDENTIFIER = NEWID();

IF @UserId1 IS NOT NULL AND NOT EXISTS (SELECT 1 FROM [dbo].[CommunityPosts] WHERE [author_id] = @UserId1 AND [post_type] = 'routine_share')
BEGIN
    INSERT INTO [dbo].[CommunityPosts] ([post_id], [author_id], [author_type], [post_type], [content_text], [media_urls], [related_products], [related_scan_id], [like_count], [comment_count], [share_count], [is_pinned], [moderation_status], [created_at], [updated_at])
    VALUES 
        (@PostId1, @UserId1, 'user', 'routine_share', 'My morning skincare routine! Starting with CeraVe cleanser, then The Ordinary niacinamide, and finishing with La Roche-Posay moisturizer. My skin has never looked better! 🌟', 
         '["https://via.placeholder.com/400"]', 
         CONVERT(NVARCHAR(MAX), (SELECT @ProductId1 AS product_id, @ProductId3 AS product_id2, @ProductId2 AS product_id3 FOR JSON PATH)), 
         @ScanId2, 45, 12, 8, 0, 'approved', DATEADD(day, -3, GETUTCDATE()), GETUTCDATE()),
        
        (@PostId2, @UserId3, 'user', 'before_after', '3 months of using retinol and my skin texture has improved so much! Consistency is key 💪', 
         '["https://via.placeholder.com/400", "https://via.placeholder.com/400"]', 
         CONVERT(NVARCHAR(MAX), (SELECT @ProductId4 AS product_id FOR JSON PATH)), 
         @ScanId4, 120, 25, 15, 1, 'approved', DATEADD(day, -7, GETUTCDATE()), GETUTCDATE()),
        
        (@PostId3, @UserId2, 'user', 'tip', 'Tip: Always patch test new products! I learned this the hard way. Start with a small area and wait 24-48 hours before full application.', 
         NULL, NULL, NULL, 67, 8, 12, 0, 'approved', DATEADD(day, -1, GETUTCDATE()), GETUTCDATE());
END
GO

-- =============================================
-- 13. POST COMMENTS
-- =============================================
DECLARE @PostId1 UNIQUEIDENTIFIER = (SELECT TOP 1 [post_id] FROM [dbo].[CommunityPosts] WHERE [post_type] = 'routine_share' ORDER BY [created_at] DESC);
DECLARE @PostId2 UNIQUEIDENTIFIER = (SELECT TOP 1 [post_id] FROM [dbo].[CommunityPosts] WHERE [post_type] = 'before_after' ORDER BY [created_at] DESC);
DECLARE @UserId2 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'member2@example.com');
DECLARE @UserId3 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'pro1@example.com');
DECLARE @UserId1 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'member1@example.com');
DECLARE @UserId5 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'member3@example.com');

IF @PostId1 IS NOT NULL AND NOT EXISTS (SELECT 1 FROM [dbo].[PostComments] WHERE [post_id] = @PostId1)
BEGIN
    INSERT INTO [dbo].[PostComments] ([comment_id], [post_id], [user_id], [parent_comment_id], [comment_text], [like_count], [is_deleted], [moderation_status], [created_at])
    VALUES 
        (NEWID(), @PostId1, @UserId2, NULL, 'Love this routine! I use the same cleanser and it works great for me too.', 8, 0, 'approved', DATEADD(day, -2, GETUTCDATE())),
        (NEWID(), @PostId1, @UserId3, NULL, 'How long have you been using this routine?', 2, 0, 'approved', DATEADD(day, -1, GETUTCDATE())),
        (NEWID(), @PostId2, @UserId1, NULL, 'Amazing transformation! What retinol product did you use?', 15, 0, 'approved', DATEADD(day, -6, GETUTCDATE())),
        (NEWID(), @PostId2, @UserId5, NULL, 'This gives me so much hope! Starting my retinol journey next week.', 5, 0, 'approved', DATEADD(day, -5, GETUTCDATE()));
END
GO

-- =============================================
-- 14. ROUTINES
-- =============================================
DECLARE @UserId1 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'member1@example.com');
DECLARE @RoutineId1 UNIQUEIDENTIFIER = NEWID();
DECLARE @RoutineId2 UNIQUEIDENTIFIER = NEWID();

IF @UserId1 IS NOT NULL AND NOT EXISTS (SELECT 1 FROM [dbo].[Routines] WHERE [user_id] = @UserId1)
BEGIN
    INSERT INTO [dbo].[Routines] ([routine_id], [user_id], [routine_name], [routine_time], [is_active], [created_at], [updated_at])
    VALUES 
        (@RoutineId1, @UserId1, 'Morning Routine', 'morning', 1, DATEADD(day, -30, GETUTCDATE()), GETUTCDATE()),
        (@RoutineId2, @UserId1, 'Evening Routine', 'evening', 1, DATEADD(day, -30, GETUTCDATE()), GETUTCDATE());
END
GO

-- =============================================
-- 15. ROUTINE STEPS
-- =============================================
DECLARE @RoutineId1 UNIQUEIDENTIFIER = (SELECT TOP 1 [routine_id] FROM [dbo].[Routines] WHERE [routine_name] = 'Morning Routine' ORDER BY [created_at] DESC);
DECLARE @RoutineId2 UNIQUEIDENTIFIER = (SELECT TOP 1 [routine_id] FROM [dbo].[Routines] WHERE [routine_name] = 'Evening Routine' ORDER BY [created_at] DESC);
DECLARE @ProductId1 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'CeraVe Foaming Facial Cleanser');
DECLARE @ProductId3 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'The Ordinary Niacinamide 10% + Zinc 1%');
DECLARE @ProductId2 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'La Roche-Posay Toleriane Double Repair Moisturizer');
DECLARE @ProductId4 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'Paula''s Choice 1% Retinol Treatment');
DECLARE @ProductId5 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'Neutrogena Ultra Sheer Dry-Touch Sunscreen SPF 55');

IF @RoutineId1 IS NOT NULL AND NOT EXISTS (SELECT 1 FROM [dbo].[RoutineSteps] WHERE [routine_id] = @RoutineId1)
BEGIN
    INSERT INTO [dbo].[RoutineSteps] ([step_id], [routine_id], [step_order], [step_name], [product_id], [custom_product_name], [notes], [duration_seconds])
    VALUES 
        (NEWID(), @RoutineId1, 1, 'Cleanse', @ProductId1, NULL, 'Use lukewarm water', 60),
        (NEWID(), @RoutineId1, 2, 'Treat', @ProductId3, NULL, 'Apply to damp skin', 30),
        (NEWID(), @RoutineId1, 3, 'Moisturize', @ProductId2, NULL, 'Massage gently', 45),
        (NEWID(), @RoutineId1, 4, 'Protect', @ProductId5, NULL, 'Wait 15 minutes before makeup', 30),
        
        (NEWID(), @RoutineId2, 1, 'Cleanse', @ProductId1, NULL, 'Remove makeup first', 90),
        (NEWID(), @RoutineId2, 2, 'Treat', @ProductId4, NULL, 'Apply retinol 2-3 times per week', 30),
        (NEWID(), @RoutineId2, 3, 'Moisturize', @ProductId2, NULL, 'Extra hydration at night', 45);
END
GO

-- =============================================
-- 16. ROUTINE COMPLETIONS
-- =============================================
DECLARE @RoutineId1 UNIQUEIDENTIFIER = (SELECT TOP 1 [routine_id] FROM [dbo].[Routines] WHERE [routine_name] = 'Morning Routine' ORDER BY [created_at] DESC);
DECLARE @RoutineId2 UNIQUEIDENTIFIER = (SELECT TOP 1 [routine_id] FROM [dbo].[Routines] WHERE [routine_name] = 'Evening Routine' ORDER BY [created_at] DESC);
DECLARE @UserId1 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'member1@example.com');

IF @RoutineId1 IS NOT NULL AND NOT EXISTS (SELECT 1 FROM [dbo].[RoutineCompletions] WHERE [routine_id] = @RoutineId1)
BEGIN
    INSERT INTO [dbo].[RoutineCompletions] ([completion_id], [routine_id], [user_id], [completed_at], [completion_date], [skipped_steps], [notes])
    VALUES 
        (NEWID(), @RoutineId1, @UserId1, DATEADD(day, -1, GETUTCDATE()), CAST(DATEADD(day, -1, GETUTCDATE()) AS DATE), NULL, 'Great routine today'),
        (NEWID(), @RoutineId1, @UserId1, DATEADD(day, -2, GETUTCDATE()), CAST(DATEADD(day, -2, GETUTCDATE()) AS DATE), NULL, NULL),
        (NEWID(), @RoutineId2, @UserId1, DATEADD(day, -1, GETUTCDATE()), CAST(DATEADD(day, -1, GETUTCDATE()) AS DATE), NULL, 'Applied retinol'),
        (NEWID(), @RoutineId2, @UserId1, DATEADD(day, -3, GETUTCDATE()), CAST(DATEADD(day, -3, GETUTCDATE()) AS DATE), NULL, NULL);
END
GO

-- =============================================
-- 17. NOTIFICATIONS
-- =============================================
DECLARE @UserId1 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'member1@example.com');
DECLARE @UserId2 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'member2@example.com');
DECLARE @ProductId3 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'The Ordinary Niacinamide 10% + Zinc 1%');

IF @UserId1 IS NOT NULL AND NOT EXISTS (SELECT 1 FROM [dbo].[Notifications] WHERE [user_id] = @UserId1)
BEGIN
    INSERT INTO [dbo].[Notifications] ([notification_id], [user_id], [notification_type], [title], [message], [action_url], [is_read], [sent_at], [read_at], [priority])
    VALUES 
        (NEWID(), @UserId1, 'routine_reminder', 'Time for your morning routine!', 'Don''t forget your skincare routine', '/routines', 0, DATEADD(hour, -2, GETUTCDATE()), NULL, 'medium'),
        (NEWID(), @UserId1, 'product_recommendation', 'New product recommendation', 'Based on your skin scan, we recommend trying niacinamide serum', '/products/' + CAST(@ProductId3 AS NVARCHAR(36)), 1, DATEADD(day, -1, GETUTCDATE()), DATEADD(day, -1, GETUTCDATE()), 'low'),
        (NEWID(), @UserId2, 'scan_reminder', 'Weekly scan reminder', 'Track your skin progress with a new scan', '/scans', 0, DATEADD(hour, -5, GETUTCDATE()), NULL, 'medium');
END
GO

-- =============================================
-- 18. PRODUCT RECOMMENDATIONS
-- =============================================
DECLARE @UserId1 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'member1@example.com');
DECLARE @UserId2 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'member2@example.com');
DECLARE @UserId3 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'pro1@example.com');
DECLARE @ScanId2 UNIQUEIDENTIFIER = (SELECT TOP 1 [scan_id] FROM [dbo].[Scans] WHERE [overall_skin_score] = 75 ORDER BY [created_at] DESC);
DECLARE @ScanId3 UNIQUEIDENTIFIER = (SELECT TOP 1 [scan_id] FROM [dbo].[Scans] WHERE [overall_skin_score] = 68 ORDER BY [created_at] DESC);
DECLARE @ScanId4 UNIQUEIDENTIFIER = (SELECT TOP 1 [scan_id] FROM [dbo].[Scans] WHERE [overall_skin_score] = 80 ORDER BY [created_at] DESC);
DECLARE @ProductId3 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'The Ordinary Niacinamide 10% + Zinc 1%');
DECLARE @ProductId10 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'Paula''s Choice 2% BHA Liquid Exfoliant');
DECLARE @ProductId4 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'Paula''s Choice 1% Retinol Treatment');

IF @UserId1 IS NOT NULL AND NOT EXISTS (SELECT 1 FROM [dbo].[ProductRecommendations] WHERE [user_id] = @UserId1)
BEGIN
    INSERT INTO [dbo].[ProductRecommendations] ([recommendation_id], [user_id], [scan_id], [product_id], [recommendation_reason], [match_score], [priority], [recommendation_type], [clicked], [purchased], [created_at], [expires_at])
    VALUES 
        (NEWID(), @UserId1, @ScanId2, @ProductId3, 'Targets your acne and pore concerns', 85.5, 1, 'scan_based', 1, 0, DATEADD(day, -2, GETUTCDATE()), DATEADD(day, 28, GETUTCDATE())),
        (NEWID(), @UserId1, @ScanId2, @ProductId10, 'Helps minimize pores and improve texture', 78.0, 2, 'scan_based', 0, 0, DATEADD(day, -2, GETUTCDATE()), DATEADD(day, 28, GETUTCDATE())),
        (NEWID(), @UserId2, @ScanId3, @ProductId3, 'Perfect for oily skin and acne control', 90.0, 1, 'scan_based', 0, 0, DATEADD(day, -3, GETUTCDATE()), DATEADD(day, 27, GETUTCDATE())),
        (NEWID(), @UserId3, @ScanId4, @ProductId4, 'Anti-aging benefits for mature skin', 82.5, 1, 'scan_based', 1, 1, DATEADD(day, -1, GETUTCDATE()), DATEADD(day, 29, GETUTCDATE()));
END
GO

-- =============================================
-- 19. REPORTED CONTENT
-- =============================================
DECLARE @UserId2 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'member2@example.com');
DECLARE @UserId5 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'member3@example.com');
DECLARE @PostId1 UNIQUEIDENTIFIER = (SELECT TOP 1 [post_id] FROM [dbo].[CommunityPosts] WHERE [post_type] = 'routine_share' ORDER BY [created_at] DESC);
DECLARE @CommentId UNIQUEIDENTIFIER = (SELECT TOP 1 [comment_id] FROM [dbo].[PostComments] ORDER BY [created_at] DESC);

IF @PostId1 IS NOT NULL AND NOT EXISTS (SELECT 1 FROM [dbo].[ReportedContent] WHERE [reported_entity_type] = 'post' AND [reported_entity_id] = @PostId1)
BEGIN
    INSERT INTO [dbo].[ReportedContent] ([report_id], [reporter_user_id], [reported_entity_type], [reported_entity_id], [report_reason], [report_details], [status], [assigned_admin_id], [resolution_notes], [created_at], [resolved_at])
    VALUES 
        (NEWID(), @UserId2, 'post', @PostId1, 'spam', 'This looks like promotional content', 'pending', NULL, NULL, DATEADD(day, -1, GETUTCDATE()), NULL),
        (NEWID(), @UserId5, 'comment', @CommentId, 'inappropriate', 'Inappropriate language used', 'resolved', NULL, 'Content reviewed and approved', DATEADD(day, -5, GETUTCDATE()), DATEADD(day, -4, GETUTCDATE()));
END
GO

-- =============================================
-- 20. CONTENT MODERATION QUEUE
-- =============================================
DECLARE @PostId3 UNIQUEIDENTIFIER = (SELECT TOP 1 [post_id] FROM [dbo].[CommunityPosts] WHERE [post_type] = 'tip' ORDER BY [created_at] DESC);
DECLARE @CommentId UNIQUEIDENTIFIER = (SELECT TOP 1 [comment_id] FROM [dbo].[PostComments] ORDER BY [created_at] DESC);

IF @PostId3 IS NOT NULL AND NOT EXISTS (SELECT 1 FROM [dbo].[ContentModerationQueue] WHERE [content_type] = 'post' AND [content_id] = @PostId3)
BEGIN
    INSERT INTO [dbo].[ContentModerationQueue] ([queue_id], [content_type], [content_id], [flagged_reason], [confidence_score], [status], [reviewed_by], [reviewed_at], [created_at])
    VALUES 
        (NEWID(), 'post', @PostId3, 'External link detected', 0.65, 'pending', NULL, NULL, DATEADD(hour, -2, GETUTCDATE())),
        (NEWID(), 'comment', @CommentId, 'Potential spam', 0.45, 'approved', NULL, NULL, DATEADD(day, -1, GETUTCDATE()));
END
GO

-- =============================================
-- 21. ADMIN LOGS
-- =============================================
DECLARE @AdminUserId UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'admin@skinpai.com');
DECLARE @PostId1 UNIQUEIDENTIFIER = (SELECT TOP 1 [post_id] FROM [dbo].[CommunityPosts] WHERE [post_type] = 'routine_share' ORDER BY [created_at] DESC);
DECLARE @PostId2 UNIQUEIDENTIFIER = (SELECT TOP 1 [post_id] FROM [dbo].[CommunityPosts] WHERE [post_type] = 'before_after' ORDER BY [created_at] DESC);
DECLARE @CommentId UNIQUEIDENTIFIER = (SELECT TOP 1 [comment_id] FROM [dbo].[PostComments] ORDER BY [created_at] DESC);
DECLARE @ProductId1 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'CeraVe Foaming Facial Cleanser');

IF @AdminUserId IS NOT NULL AND NOT EXISTS (SELECT 1 FROM [dbo].[AdminLogs] WHERE [admin_user_id] = @AdminUserId)
BEGIN
    INSERT INTO [dbo].[AdminLogs] ([log_id], [admin_user_id], [action_type], [target_entity_type], [target_entity_id], [action_details], [timestamp])
    VALUES 
        (NEWID(), @AdminUserId, 'content_approved', 'post', @PostId1, '{"reason": "Content meets guidelines"}', DATEADD(day, -3, GETUTCDATE())),
        (NEWID(), @AdminUserId, 'content_approved', 'post', @PostId2, '{"reason": "Before/after post approved"}', DATEADD(day, -7, GETUTCDATE())),
        (NEWID(), @AdminUserId, 'content_rejected', 'comment', @CommentId, '{"reason": "Spam detected"}', DATEADD(day, -10, GETUTCDATE())),
        (NEWID(), @AdminUserId, 'product_edited', 'product', @ProductId1, '{"field": "price", "old_value": 15.99, "new_value": 14.99}', DATEADD(day, -5, GETUTCDATE()));
END
GO

PRINT 'Sample data inserted successfully!';
PRINT 'Users: 5 sample users (excluding admin)';
PRINT 'Products: 10 sample products';
PRINT 'Scans: 5 sample scans';
PRINT 'Reviews: 6 product reviews';
PRINT 'Posts: 3 community posts';
PRINT 'And more...';
GO

