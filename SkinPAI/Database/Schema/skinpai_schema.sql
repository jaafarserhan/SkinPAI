-- ============================================================================
-- SkinPAI Mobile Application - Comprehensive Database Schema
-- Version: 1.0
-- Description: Scalable and comprehensive database design for AI-powered skincare app
-- ============================================================================

-- Enable UUID extension (PostgreSQL) or use NEWID() for SQL Server
-- For SQL Server, we'll use UNIQUEIDENTIFIER with NEWID() default

-- ============================================================================
-- 1. USER MANAGEMENT & AUTHENTICATION SYSTEM
-- ============================================================================

-- Users Table: Primary entity for user accounts with role-based access control
CREATE TABLE [dbo].[Users] (
    [user_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [email] NVARCHAR(255) NOT NULL UNIQUE,
    [password_hash] NVARCHAR(512) NULL, -- NULL for guest users
    [role] NVARCHAR(20) NOT NULL DEFAULT 'guest' CHECK ([role] IN ('guest', 'member', 'pro', 'admin')),
    [display_name] NVARCHAR(100) NULL,
    [avatar_url] NVARCHAR(500) NULL,
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [last_login] DATETIME2 NULL,
    [is_active] BIT NOT NULL DEFAULT 1,
    [email_verified] BIT NOT NULL DEFAULT 0,
    [phone_number] NVARCHAR(20) NULL,
    [timezone] NVARCHAR(50) NULL DEFAULT 'UTC'
);

-- User Profiles Table: Extended user information for personalized experiences
CREATE TABLE [dbo].[UserProfiles] (
    [profile_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [user_id] UNIQUEIDENTIFIER NOT NULL UNIQUE,
    [age_range] NVARCHAR(10) NULL CHECK ([age_range] IN ('18-24', '25-34', '35-44', '45-54', '55+')),
    [skin_type] NVARCHAR(20) NULL CHECK ([skin_type] IN ('oily', 'dry', 'combination', 'sensitive', 'normal')),
    [primary_concerns] NVARCHAR(MAX) NULL, -- JSON Array: ['acne', 'wrinkles', 'dark_spots', 'redness', 'pores', 'hydration']
    [allergies] NVARCHAR(MAX) NULL,
    [current_products] NVARCHAR(MAX) NULL, -- JSON Array of product names
    [skincare_goals] NVARCHAR(MAX) NULL,
    [preferred_brands] NVARCHAR(MAX) NULL, -- JSON Array
    [budget_range] NVARCHAR(20) NULL CHECK ([budget_range] IN ('budget', 'mid-range', 'luxury', 'all')),
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT [FK_UserProfiles_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE CASCADE
);

-- Subscription Plans Table: Membership tiers and features
CREATE TABLE [dbo].[SubscriptionPlans] (
    [plan_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [plan_name] NVARCHAR(50) NOT NULL UNIQUE, -- 'Guest', 'Member', 'Pro'
    [plan_code] NVARCHAR(20) NOT NULL UNIQUE, -- 'guest', 'member', 'pro'
    [daily_scan_limit] INT NULL, -- NULL = unlimited, 1 for guest, 5 for member
    [price_monthly] DECIMAL(10,2) NULL, -- NULL for free plans
    [price_yearly] DECIMAL(10,2) NULL,
    [features] NVARCHAR(MAX) NULL, -- JSON: {'advanced_tracking': true, 'priority_support': true}
    [description] NVARCHAR(500) NULL,
    [is_active] BIT NOT NULL DEFAULT 1,
    [display_order] INT NOT NULL DEFAULT 0,
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE()
);

-- User Subscriptions Table: Track active subscriptions
CREATE TABLE [dbo].[UserSubscriptions] (
    [subscription_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [user_id] UNIQUEIDENTIFIER NOT NULL,
    [plan_id] UNIQUEIDENTIFIER NOT NULL,
    [start_date] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [end_date] DATETIME2 NULL, -- NULL for active subscriptions
    [status] NVARCHAR(20) NOT NULL DEFAULT 'active' CHECK ([status] IN ('active', 'expired', 'cancelled', 'suspended')),
    [auto_renew] BIT NOT NULL DEFAULT 1,
    [payment_method] NVARCHAR(50) NULL,
    [last_payment_date] DATETIME2 NULL,
    [next_billing_date] DATETIME2 NULL,
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT [FK_UserSubscriptions_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE CASCADE,
    CONSTRAINT [FK_UserSubscriptions_Plans] FOREIGN KEY ([plan_id]) REFERENCES [dbo].[SubscriptionPlans]([plan_id])
);

-- ============================================================================
-- JWT AUTHENTICATION SYSTEM
-- ============================================================================

-- User Devices/Sessions Table: Track user devices and active sessions
CREATE TABLE [dbo].[UserDevices] (
    [device_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [user_id] UNIQUEIDENTIFIER NOT NULL,
    [device_name] NVARCHAR(200) NULL, -- User-friendly device name (e.g., "iPhone 14 Pro")
    [device_type] NVARCHAR(50) NULL, -- 'mobile', 'tablet', 'web', 'desktop'
    [device_identifier] NVARCHAR(200) NULL, -- Unique device identifier (UDID, etc.)
    [platform] NVARCHAR(50) NULL, -- 'iOS', 'Android', 'Web', 'Windows', 'macOS'
    [platform_version] NVARCHAR(50) NULL,
    [app_version] NVARCHAR(50) NULL, -- Application version
    [fcm_token] NVARCHAR(500) NULL, -- Firebase Cloud Messaging token for push notifications
    [last_active_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [is_active] BIT NOT NULL DEFAULT 1,
    [is_trusted] BIT NOT NULL DEFAULT 0, -- Trusted device (skip 2FA, etc.)
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT [FK_UserDevices_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE CASCADE
);

-- Refresh Tokens Table: Store refresh tokens for JWT token rotation
CREATE TABLE [dbo].[RefreshTokens] (
    [token_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [user_id] UNIQUEIDENTIFIER NOT NULL,
    [token] NVARCHAR(500) NOT NULL UNIQUE, -- Hashed refresh token
    [jwt_id] NVARCHAR(100) NULL, -- JWT ID (jti claim) for token tracking
    [device_id] UNIQUEIDENTIFIER NULL, -- Link to device/session
    [expires_at] DATETIME2 NOT NULL,
    [is_revoked] BIT NOT NULL DEFAULT 0,
    [revoked_at] DATETIME2 NULL,
    [replaced_by_token] NVARCHAR(500) NULL, -- Token that replaced this one (for rotation)
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [created_by_ip] NVARCHAR(50) NULL,
    CONSTRAINT [FK_RefreshTokens_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE CASCADE,
    CONSTRAINT [FK_RefreshTokens_Devices] FOREIGN KEY ([device_id]) REFERENCES [dbo].[UserDevices]([device_id]) ON DELETE NO ACTION
);

-- Password Reset Tokens Table: Store password reset tokens
CREATE TABLE [dbo].[PasswordResetTokens] (
    [token_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [user_id] UNIQUEIDENTIFIER NOT NULL,
    [token] NVARCHAR(200) NOT NULL UNIQUE, -- Hashed reset token
    [expires_at] DATETIME2 NOT NULL,
    [is_used] BIT NOT NULL DEFAULT 0,
    [used_at] DATETIME2 NULL,
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [created_by_ip] NVARCHAR(50) NULL,
    CONSTRAINT [FK_PasswordResetTokens_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE CASCADE
);

-- Email Verification Tokens Table: Store email verification tokens
CREATE TABLE [dbo].[EmailVerificationTokens] (
    [token_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [user_id] UNIQUEIDENTIFIER NOT NULL,
    [token] NVARCHAR(200) NOT NULL UNIQUE, -- Hashed verification token
    [email] NVARCHAR(255) NOT NULL, -- Email being verified (in case user changes email)
    [expires_at] DATETIME2 NOT NULL,
    [is_used] BIT NOT NULL DEFAULT 0,
    [used_at] DATETIME2 NULL,
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT [FK_EmailVerificationTokens_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE CASCADE
);

-- JWT Token Blacklist Table: Store revoked/blacklisted JWT tokens (optional, for immediate logout)
CREATE TABLE [dbo].[JwtTokenBlacklist] (
    [blacklist_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [jwt_id] NVARCHAR(100) NOT NULL, -- JWT ID (jti claim)
    [user_id] UNIQUEIDENTIFIER NOT NULL,
    [expires_at] DATETIME2 NOT NULL, -- Token expiration (for cleanup)
    [revoked_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [revoked_reason] NVARCHAR(100) NULL, -- 'logout', 'security_breach', 'password_change', etc.
    [revoked_by_ip] NVARCHAR(50) NULL,
    CONSTRAINT [FK_JwtTokenBlacklist_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE CASCADE
);

-- Update RefreshTokens foreign key to reference UserDevices (moved after UserDevices creation)
-- This will be handled in the correct order during table creation

-- ============================================================================
-- PRO MEMBER PERMISSIONS SYSTEM
-- ============================================================================

-- Modules Table: Define available modules/features in the application
CREATE TABLE [dbo].[Modules] (
    [module_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [module_name] NVARCHAR(100) NOT NULL UNIQUE, -- 'advanced_analytics', 'export_data', 'ai_insights', etc.
    [module_code] NVARCHAR(50) NOT NULL UNIQUE, -- 'ADV_ANALYTICS', 'EXPORT_DATA', 'AI_INSIGHTS'
    [module_description] NVARCHAR(500) NULL,
    [is_active] BIT NOT NULL DEFAULT 1,
    [display_order] INT NOT NULL DEFAULT 0,
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE()
);

-- Pro Member Permissions Table: Assign module access to Pro users
CREATE TABLE [dbo].[ProMemberPermissions] (
    [permission_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [user_id] UNIQUEIDENTIFIER NOT NULL,
    [module_id] UNIQUEIDENTIFIER NOT NULL,
    [is_granted] BIT NOT NULL DEFAULT 1,
    [granted_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [granted_by] UNIQUEIDENTIFIER NULL, -- Admin user who granted permission
    [expires_at] DATETIME2 NULL, -- NULL = permanent access
    [notes] NVARCHAR(500) NULL,
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT [FK_ProMemberPermissions_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE CASCADE,
    CONSTRAINT [FK_ProMemberPermissions_Modules] FOREIGN KEY ([module_id]) REFERENCES [dbo].[Modules]([module_id]) ON DELETE CASCADE,
    CONSTRAINT [FK_ProMemberPermissions_GrantedBy] FOREIGN KEY ([granted_by]) REFERENCES [dbo].[Users]([user_id]),
    CONSTRAINT [UQ_ProMemberPermissions_UserModule] UNIQUE ([user_id], [module_id])
);

-- ============================================================================
-- 2. SKIN SCANNING & ANALYSIS SYSTEM
-- ============================================================================

-- Scans Table: Core scanning functionality with daily limits
CREATE TABLE [dbo].[Scans] (
    [scan_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [user_id] UNIQUEIDENTIFIER NOT NULL,
    [scan_date] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [image_url] NVARCHAR(500) NOT NULL, -- Stored reference to camera capture
    [image_thumbnail_url] NVARCHAR(500) NULL,
    [scan_status] NVARCHAR(20) NOT NULL DEFAULT 'processing' CHECK ([scan_status] IN ('processing', 'completed', 'failed', 'cancelled')),
    [processing_time_ms] INT NULL,
    [overall_skin_score] INT NULL CHECK ([overall_skin_score] >= 0 AND [overall_skin_score] <= 100),
    [ai_model_version] NVARCHAR(50) NULL, -- Track which AI model version was used
    [device_info] NVARCHAR(200) NULL, -- Device type, OS version
    [scan_quality] NVARCHAR(20) NULL CHECK ([scan_quality] IN ('low', 'medium', 'high')),
    [is_trackable] BIT NOT NULL DEFAULT 0, -- Flag for Pro members to track progress
    [tracking_notes] NVARCHAR(MAX) NULL, -- User notes for this scan
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT [FK_Scans_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE CASCADE
);

-- Trackable Skin Scans Table: Enhanced tracking for Pro members with essential info
CREATE TABLE [dbo].[TrackableSkinScans] (
    [tracking_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [scan_id] UNIQUEIDENTIFIER NOT NULL UNIQUE,
    [user_id] UNIQUEIDENTIFIER NOT NULL,
    [tracking_name] NVARCHAR(200) NULL, -- User-defined name for this tracking session
    [tracking_goal] NVARCHAR(500) NULL, -- What the user wants to track/improve
    [baseline_scan_id] UNIQUEIDENTIFIER NULL, -- Reference to the first scan in this tracking series
    [is_baseline] BIT NOT NULL DEFAULT 0, -- Is this the baseline scan?
    [tracking_period_days] INT NULL, -- Expected tracking period (e.g., 30, 60, 90 days)
    [target_parameters] NVARCHAR(MAX) NULL, -- JSON Array of parameters to focus on
    [current_streak_days] INT NOT NULL DEFAULT 0, -- Consecutive days with scans
    [total_scans_in_tracking] INT NOT NULL DEFAULT 1,
    [progress_percentage] DECIMAL(5,2) NULL, -- Overall progress percentage
    [milestones] NVARCHAR(MAX) NULL, -- JSON Array of achieved milestones
    [reminder_enabled] BIT NOT NULL DEFAULT 1,
    [reminder_frequency] NVARCHAR(20) NULL CHECK ([reminder_frequency] IN ('daily', 'weekly', 'bi-weekly')),
    [is_active] BIT NOT NULL DEFAULT 1,
    [completed_at] DATETIME2 NULL,
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT [FK_TrackableSkinScans_Scans] FOREIGN KEY ([scan_id]) REFERENCES [dbo].[Scans]([scan_id]) ON DELETE CASCADE,
    CONSTRAINT [FK_TrackableSkinScans_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE NO ACTION,
    CONSTRAINT [FK_TrackableSkinScans_Baseline] FOREIGN KEY ([baseline_scan_id]) REFERENCES [dbo].[Scans]([scan_id]) ON DELETE NO ACTION
);

-- Scan Parameters Table: 15+ AI-analyzed facial skin metrics
CREATE TABLE [dbo].[ScanParameters] (
    [parameter_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [scan_id] UNIQUEIDENTIFIER NOT NULL,
    [parameter_name] NVARCHAR(50) NOT NULL CHECK ([parameter_name] IN (
        'wrinkles', 'fine_lines', 'pores', 'dark_spots', 'redness', 'acne', 
        'hydration', 'elasticity', 'texture', 'eye_bags', 'dark_circles', 
        'firmness', 'radiance', 'uneven_tone', 'oiliness', 'pigmentation', 
        'sensitivity', 'collagen_level', 'moisture_level', 'sebum_level'
    )),
    [parameter_value] DECIMAL(5,2) NOT NULL CHECK ([parameter_value] >= 0 AND [parameter_value] <= 100), -- Normalized score
    [severity_level] NVARCHAR(20) NOT NULL CHECK ([severity_level] IN ('none', 'mild', 'moderate', 'severe')),
    [affected_regions] NVARCHAR(MAX) NULL, -- JSON Array: ['forehead', 'cheeks', 'nose', 'chin', 'eye_area']
    [confidence_score] DECIMAL(3,2) NULL CHECK ([confidence_score] >= 0 AND [confidence_score] <= 1), -- AI confidence
    [recommendations_text] NVARCHAR(MAX) NULL, -- Parameter-specific advice
    [trend_direction] NVARCHAR(20) NULL CHECK ([trend_direction] IN ('improving', 'stable', 'declining', 'new')),
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT [FK_ScanParameters_Scans] FOREIGN KEY ([scan_id]) REFERENCES [dbo].[Scans]([scan_id]) ON DELETE CASCADE
);

-- Daily Scan Limits Tracking Table: Enforce scan quotas efficiently
CREATE TABLE [dbo].[DailyScanLimits] (
    [tracking_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [user_id] UNIQUEIDENTIFIER NOT NULL,
    [scan_date] DATE NOT NULL, -- Date only, not timestamp
    [scan_count] INT NOT NULL DEFAULT 0,
    [last_scan_at] DATETIME2 NULL,
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT [FK_DailyScanLimits_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE CASCADE,
    CONSTRAINT [UQ_DailyScanLimits_UserDate] UNIQUE ([user_id], [scan_date])
);

-- Scan History Comparisons Table: Track progress over time (Member/Pro feature)
CREATE TABLE [dbo].[ScanHistoryComparisons] (
    [comparison_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [user_id] UNIQUEIDENTIFIER NOT NULL,
    [earlier_scan_id] UNIQUEIDENTIFIER NOT NULL,
    [later_scan_id] UNIQUEIDENTIFIER NOT NULL,
    [parameter_name] NVARCHAR(50) NOT NULL,
    [change_percentage] DECIMAL(5,2) NOT NULL, -- Can be negative
    [change_value] DECIMAL(5,2) NOT NULL, -- Absolute change
    [trend] NVARCHAR(20) NOT NULL CHECK ([trend] IN ('improving', 'stable', 'declining')),
    [days_between_scans] INT NULL,
    [significance_level] NVARCHAR(20) NULL CHECK ([significance_level] IN ('minimal', 'moderate', 'significant', 'major')),
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT [FK_ScanHistoryComparisons_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE CASCADE,
    CONSTRAINT [FK_ScanHistoryComparisons_Earlier] FOREIGN KEY ([earlier_scan_id]) REFERENCES [dbo].[Scans]([scan_id]),
    CONSTRAINT [FK_ScanHistoryComparisons_Later] FOREIGN KEY ([later_scan_id]) REFERENCES [dbo].[Scans]([scan_id])
);

-- ============================================================================
-- 3. PRODUCT CATALOG & SHOPPING SYSTEM
-- ============================================================================

-- Categories Table: 8 product categories
CREATE TABLE [dbo].[Categories] (
    [category_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [category_name] NVARCHAR(100) NOT NULL UNIQUE, -- 'Cleansers', 'Moisturizers', 'Serums', etc.
    [category_slug] NVARCHAR(100) NOT NULL UNIQUE, -- URL-friendly
    [icon_name] NVARCHAR(50) NULL, -- For UI
    [display_order] INT NOT NULL DEFAULT 0,
    [description] NVARCHAR(500) NULL,
    [is_active] BIT NOT NULL DEFAULT 1,
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE()
);

-- Brands Table: Product brands and manufacturer information
CREATE TABLE [dbo].[Brands] (
    [brand_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [brand_name] NVARCHAR(100) NOT NULL UNIQUE,
    [brand_logo_url] NVARCHAR(500) NULL,
    [description] NVARCHAR(MAX) NULL,
    [website_url] NVARCHAR(500) NULL,
    [is_verified] BIT NOT NULL DEFAULT 0, -- For brand accounts
    [social_handle] NVARCHAR(100) NULL,
    [country_of_origin] NVARCHAR(100) NULL,
    [founded_year] INT NULL,
    [is_active] BIT NOT NULL DEFAULT 1,
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE()
);

-- Products Table: 35+ skincare products with comprehensive details
CREATE TABLE [dbo].[Products] (
    [product_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [product_name] NVARCHAR(200) NOT NULL,
    [brand_id] UNIQUEIDENTIFIER NOT NULL,
    [category_id] UNIQUEIDENTIFIER NOT NULL,
    [description] NVARCHAR(MAX) NULL,
    [short_description] NVARCHAR(150) NULL,
    [price] DECIMAL(10,2) NOT NULL,
    [currency] NVARCHAR(3) NOT NULL DEFAULT 'USD',
    [image_url] NVARCHAR(500) NULL,
    [image_urls] NVARCHAR(MAX) NULL, -- JSON Array for multiple images
    [external_shop_url] NVARCHAR(500) NULL, -- Affiliate/direct link
    [rating_average] DECIMAL(3,2) NULL CHECK ([rating_average] >= 0 AND [rating_average] <= 5),
    [rating_count] INT NOT NULL DEFAULT 0,
    [is_featured] BIT NOT NULL DEFAULT 0,
    [is_active] BIT NOT NULL DEFAULT 1, -- Soft delete
    [stock_status] NVARCHAR(20) NOT NULL DEFAULT 'in_stock' CHECK ([stock_status] IN ('in_stock', 'low_stock', 'out_of_stock', 'discontinued')),
    [sku] NVARCHAR(100) NULL,
    [size] NVARCHAR(50) NULL, -- e.g., '50ml', '1.7oz'
    [ingredients] NVARCHAR(MAX) NULL, -- Full ingredients list
    [key_ingredients] NVARCHAR(MAX) NULL, -- JSON Array of key ingredients
    [how_to_use] NVARCHAR(MAX) NULL,
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT [FK_Products_Brands] FOREIGN KEY ([brand_id]) REFERENCES [dbo].[Brands]([brand_id]),
    CONSTRAINT [FK_Products_Categories] FOREIGN KEY ([category_id]) REFERENCES [dbo].[Categories]([category_id])
);

-- Product Attributes Table: Multi-valued attributes for filtering
CREATE TABLE [dbo].[ProductAttributes] (
    [attribute_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [product_id] UNIQUEIDENTIFIER NOT NULL,
    [attribute_type] NVARCHAR(50) NOT NULL CHECK ([attribute_type] IN ('skin_type', 'skin_concern', 'ingredient', 'tag', 'age_range')),
    [attribute_value] NVARCHAR(100) NOT NULL,
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT [FK_ProductAttributes_Products] FOREIGN KEY ([product_id]) REFERENCES [dbo].[Products]([product_id]) ON DELETE CASCADE,
    CONSTRAINT [UQ_ProductAttributes_ProductTypeValue] UNIQUE ([product_id], [attribute_type], [attribute_value])
);

-- Product Reviews Table: User-generated product ratings
CREATE TABLE [dbo].[ProductReviews] (
    [review_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [product_id] UNIQUEIDENTIFIER NOT NULL,
    [user_id] UNIQUEIDENTIFIER NOT NULL,
    [rating] INT NOT NULL CHECK ([rating] >= 1 AND [rating] <= 5),
    [review_text] NVARCHAR(MAX) NULL,
    [skin_type] NVARCHAR(20) NULL, -- From user profile at time of review
    [verified_purchase] BIT NOT NULL DEFAULT 0,
    [helpful_count] INT NOT NULL DEFAULT 0,
    [images] NVARCHAR(MAX) NULL, -- JSON Array of review images
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [is_moderated] BIT NOT NULL DEFAULT 0,
    [moderation_status] NVARCHAR(20) NOT NULL DEFAULT 'pending' CHECK ([moderation_status] IN ('pending', 'approved', 'rejected', 'flagged')),
    CONSTRAINT [FK_ProductReviews_Products] FOREIGN KEY ([product_id]) REFERENCES [dbo].[Products]([product_id]) ON DELETE CASCADE,
    CONSTRAINT [FK_ProductReviews_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE CASCADE,
    CONSTRAINT [UQ_ProductReviews_UserProduct] UNIQUE ([user_id], [product_id])
);

-- ============================================================================
-- 4. BRAND BUNDLES SYSTEM
-- ============================================================================

-- Bundles Table: 8 customized brand bundles (curated sets)
CREATE TABLE [dbo].[Bundles] (
    [bundle_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [bundle_name] NVARCHAR(200) NOT NULL,
    [description] NVARCHAR(MAX) NULL,
    [brand_id] UNIQUEIDENTIFIER NULL, -- Optional for multi-brand bundles
    [bundle_type] NVARCHAR(20) NOT NULL CHECK ([bundle_type] IN ('single_brand', 'multi_brand', 'routine_based', 'concern_based')),
    [image_url] NVARCHAR(500) NULL,
    [original_price] DECIMAL(10,2) NOT NULL, -- Sum of individual products
    [bundle_price] DECIMAL(10,2) NOT NULL, -- Discounted price
    [discount_percentage] INT NOT NULL,
    [external_purchase_url] NVARCHAR(500) NULL,
    [is_active] BIT NOT NULL DEFAULT 1,
    [display_order] INT NOT NULL DEFAULT 0,
    [target_concerns] NVARCHAR(MAX) NULL, -- JSON Array of concerns this bundle addresses
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT [FK_Bundles_Brands] FOREIGN KEY ([brand_id]) REFERENCES [dbo].[Brands]([brand_id])
);

-- Bundle Products Table: Many-to-many relationship between bundles and products
CREATE TABLE [dbo].[BundleProducts] (
    [bundle_product_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [bundle_id] UNIQUEIDENTIFIER NOT NULL,
    [product_id] UNIQUEIDENTIFIER NOT NULL,
    [quantity] INT NOT NULL DEFAULT 1,
    [display_order] INT NOT NULL DEFAULT 0, -- Order within bundle
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT [FK_BundleProducts_Bundles] FOREIGN KEY ([bundle_id]) REFERENCES [dbo].[Bundles]([bundle_id]) ON DELETE CASCADE,
    CONSTRAINT [FK_BundleProducts_Products] FOREIGN KEY ([product_id]) REFERENCES [dbo].[Products]([product_id]) ON DELETE CASCADE,
    CONSTRAINT [UQ_BundleProducts_BundleProduct] UNIQUE ([bundle_id], [product_id])
);

-- ============================================================================
-- 5. SOCIAL COMMUNITY & INFLUENCER PLATFORM
-- ============================================================================

-- Influencers Table: Verified influencer/brand accounts
CREATE TABLE [dbo].[Influencers] (
    [influencer_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [user_id] UNIQUEIDENTIFIER NULL, -- Optional if brand account
    [brand_id] UNIQUEIDENTIFIER NULL, -- Optional
    [account_type] NVARCHAR(20) NOT NULL CHECK ([account_type] IN ('influencer', 'brand', 'expert', 'dermatologist')),
    [display_name] NVARCHAR(100) NOT NULL,
    [bio] NVARCHAR(500) NULL,
    [profile_image_url] NVARCHAR(500) NULL,
    [follower_count] INT NOT NULL DEFAULT 0,
    [verification_badge] BIT NOT NULL DEFAULT 0,
    [social_links] NVARCHAR(MAX) NULL, -- JSON: {'instagram': '@handle', 'youtube': 'url'}
    [specialty] NVARCHAR(100) NULL, -- 'Skincare Expert', 'Dermatologist', 'Beauty Creator'
    [is_active] BIT NOT NULL DEFAULT 1,
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT [FK_Influencers_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE SET NULL,
    CONSTRAINT [FK_Influencers_Brands] FOREIGN KEY ([brand_id]) REFERENCES [dbo].[Brands]([brand_id]) ON DELETE SET NULL
);

-- Community Posts Table: User and influencer content
CREATE TABLE [dbo].[CommunityPosts] (
    [post_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [author_id] UNIQUEIDENTIFIER NOT NULL, -- Can be user_id or influencer_id
    [author_type] NVARCHAR(20) NOT NULL CHECK ([author_type] IN ('user', 'influencer', 'brand')),
    [post_type] NVARCHAR(30) NOT NULL CHECK ([post_type] IN ('routine_share', 'product_review', 'before_after', 'tip', 'question', 'achievement')),
    [content_text] NVARCHAR(MAX) NULL,
    [media_urls] NVARCHAR(MAX) NULL, -- JSON Array of image/video URLs
    [related_products] NVARCHAR(MAX) NULL, -- JSON Array of product_ids
    [related_scan_id] UNIQUEIDENTIFIER NULL, -- For before/after posts
    [like_count] INT NOT NULL DEFAULT 0,
    [comment_count] INT NOT NULL DEFAULT 0,
    [share_count] INT NOT NULL DEFAULT 0,
    [view_count] INT NOT NULL DEFAULT 0,
    [is_pinned] BIT NOT NULL DEFAULT 0, -- For featured content
    [is_featured] BIT NOT NULL DEFAULT 0,
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [moderation_status] NVARCHAR(20) NOT NULL DEFAULT 'pending' CHECK ([moderation_status] IN ('pending', 'approved', 'rejected', 'flagged', 'hidden')),
    CONSTRAINT [FK_CommunityPosts_Scans] FOREIGN KEY ([related_scan_id]) REFERENCES [dbo].[Scans]([scan_id]) ON DELETE SET NULL
);

-- Post Comments Table: Nested comment system
CREATE TABLE [dbo].[PostComments] (
    [comment_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [post_id] UNIQUEIDENTIFIER NOT NULL,
    [user_id] UNIQUEIDENTIFIER NOT NULL,
    [parent_comment_id] UNIQUEIDENTIFIER NULL, -- For nested comments
    [comment_text] NVARCHAR(MAX) NOT NULL,
    [like_count] INT NOT NULL DEFAULT 0,
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [is_deleted] BIT NOT NULL DEFAULT 0, -- Soft delete
    [moderation_status] NVARCHAR(20) NOT NULL DEFAULT 'pending' CHECK ([moderation_status] IN ('pending', 'approved', 'rejected', 'flagged')),
    CONSTRAINT [FK_PostComments_Posts] FOREIGN KEY ([post_id]) REFERENCES [dbo].[CommunityPosts]([post_id]) ON DELETE CASCADE,
    CONSTRAINT [FK_PostComments_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE CASCADE,
    CONSTRAINT [FK_PostComments_Parent] FOREIGN KEY ([parent_comment_id]) REFERENCES [dbo].[PostComments]([comment_id])
);

-- Post Likes Table: Track user likes on posts
CREATE TABLE [dbo].[PostLikes] (
    [like_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [post_id] UNIQUEIDENTIFIER NOT NULL,
    [user_id] UNIQUEIDENTIFIER NOT NULL,
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT [FK_PostLikes_Posts] FOREIGN KEY ([post_id]) REFERENCES [dbo].[CommunityPosts]([post_id]) ON DELETE CASCADE,
    CONSTRAINT [FK_PostLikes_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE CASCADE,
    CONSTRAINT [UQ_PostLikes_PostUser] UNIQUE ([post_id], [user_id])
);

-- Comment Likes Table: Track user likes on comments
CREATE TABLE [dbo].[CommentLikes] (
    [like_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [comment_id] UNIQUEIDENTIFIER NOT NULL,
    [user_id] UNIQUEIDENTIFIER NOT NULL,
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT [FK_CommentLikes_Comments] FOREIGN KEY ([comment_id]) REFERENCES [dbo].[PostComments]([comment_id]) ON DELETE CASCADE,
    CONSTRAINT [FK_CommentLikes_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE CASCADE,
    CONSTRAINT [UQ_CommentLikes_CommentUser] UNIQUE ([comment_id], [user_id])
);

-- Follows Table: User follows influencers/brands/users
CREATE TABLE [dbo].[Follows] (
    [follow_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [follower_user_id] UNIQUEIDENTIFIER NOT NULL,
    [following_id] UNIQUEIDENTIFIER NOT NULL, -- Can be user_id or influencer_id
    [following_type] NVARCHAR(20) NOT NULL CHECK ([following_type] IN ('influencer', 'brand', 'user')),
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT [FK_Follows_Follower] FOREIGN KEY ([follower_user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE CASCADE,
    CONSTRAINT [UQ_Follows_FollowerFollowing] UNIQUE ([follower_user_id], [following_id], [following_type])
);

-- ============================================================================
-- 6. ROUTINE TRACKING SYSTEM
-- ============================================================================

-- Routines Table: User skincare routines (Morning/Evening)
CREATE TABLE [dbo].[Routines] (
    [routine_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [user_id] UNIQUEIDENTIFIER NOT NULL,
    [routine_name] NVARCHAR(100) NOT NULL, -- 'Morning Routine', 'Evening Routine'
    [routine_time] NVARCHAR(20) NOT NULL CHECK ([routine_time] IN ('morning', 'evening', 'custom')),
    [is_active] BIT NOT NULL DEFAULT 1,
    [is_default] BIT NOT NULL DEFAULT 0, -- Default routine for this time
    [estimated_duration_minutes] INT NULL,
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT [FK_Routines_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE CASCADE
);

-- Routine Steps Table: Ordered steps within a routine
CREATE TABLE [dbo].[RoutineSteps] (
    [step_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [routine_id] UNIQUEIDENTIFIER NOT NULL,
    [step_order] INT NOT NULL,
    [step_name] NVARCHAR(100) NOT NULL, -- 'Cleanse', 'Tone', 'Treat', 'Moisturize', 'Protect'
    [product_id] UNIQUEIDENTIFIER NULL,
    [custom_product_name] NVARCHAR(200) NULL, -- If not in catalog
    [notes] NVARCHAR(MAX) NULL,
    [duration_seconds] INT NULL,
    [is_optional] BIT NOT NULL DEFAULT 0,
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT [FK_RoutineSteps_Routines] FOREIGN KEY ([routine_id]) REFERENCES [dbo].[Routines]([routine_id]) ON DELETE CASCADE,
    CONSTRAINT [FK_RoutineSteps_Products] FOREIGN KEY ([product_id]) REFERENCES [dbo].[Products]([product_id]) ON DELETE SET NULL
);

-- Routine Completions Table: Track adherence and consistency (Member/Pro feature)
CREATE TABLE [dbo].[RoutineCompletions] (
    [completion_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [routine_id] UNIQUEIDENTIFIER NOT NULL,
    [user_id] UNIQUEIDENTIFIER NOT NULL,
    [completed_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [completion_date] DATE NOT NULL, -- For streaks calculation
    [skipped_steps] NVARCHAR(MAX) NULL, -- JSON Array of step_ids
    [actual_duration_minutes] INT NULL,
    [notes] NVARCHAR(MAX) NULL,
    [mood_rating] INT NULL CHECK ([mood_rating] >= 1 AND [mood_rating] <= 5), -- How user felt after routine
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT [FK_RoutineCompletions_Routines] FOREIGN KEY ([routine_id]) REFERENCES [dbo].[Routines]([routine_id]) ON DELETE CASCADE,
    CONSTRAINT [FK_RoutineCompletions_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE CASCADE,
    CONSTRAINT [UQ_RoutineCompletions_RoutineUserDate] UNIQUE ([routine_id], [user_id], [completion_date])
);

-- Routine Streaks Table: Track consecutive completion streaks
CREATE TABLE [dbo].[RoutineStreaks] (
    [streak_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [user_id] UNIQUEIDENTIFIER NOT NULL,
    [routine_id] UNIQUEIDENTIFIER NOT NULL,
    [current_streak_days] INT NOT NULL DEFAULT 0,
    [longest_streak_days] INT NOT NULL DEFAULT 0,
    [last_completion_date] DATE NULL,
    [streak_start_date] DATE NULL,
    [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT [FK_RoutineStreaks_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE CASCADE,
    CONSTRAINT [FK_RoutineStreaks_Routines] FOREIGN KEY ([routine_id]) REFERENCES [dbo].[Routines]([routine_id]) ON DELETE CASCADE,
    CONSTRAINT [UQ_RoutineStreaks_UserRoutine] UNIQUE ([user_id], [routine_id])
);

-- ============================================================================
-- 7. NOTIFICATIONS SYSTEM
-- ============================================================================

-- Notifications Table: Push notifications and in-app alerts
CREATE TABLE [dbo].[Notifications] (
    [notification_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [user_id] UNIQUEIDENTIFIER NOT NULL,
    [notification_type] NVARCHAR(50) NOT NULL CHECK ([notification_type] IN (
        'routine_reminder', 'scan_reminder', 'community_activity', 'product_recommendation', 
        'system_alert', 'tracking_milestone', 'streak_achievement', 'new_follower', 
        'comment_reply', 'post_like', 'subscription_expiring'
    )),
    [title] NVARCHAR(200) NOT NULL,
    [message] NVARCHAR(MAX) NOT NULL,
    [action_url] NVARCHAR(500) NULL, -- Deep link within app
    [is_read] BIT NOT NULL DEFAULT 0,
    [sent_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [read_at] DATETIME2 NULL,
    [priority] NVARCHAR(20) NOT NULL DEFAULT 'medium' CHECK ([priority] IN ('low', 'medium', 'high', 'urgent')),
    [metadata] NVARCHAR(MAX) NULL, -- JSON for additional data
    CONSTRAINT [FK_Notifications_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE CASCADE
);

-- Notification Preferences Table: User notification settings
CREATE TABLE [dbo].[NotificationPreferences] (
    [preference_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [user_id] UNIQUEIDENTIFIER NOT NULL UNIQUE,
    [routine_reminders_enabled] BIT NOT NULL DEFAULT 1,
    [routine_reminder_times] NVARCHAR(MAX) NULL, -- JSON Array: ['08:00', '22:00']
    [scan_reminders_enabled] BIT NOT NULL DEFAULT 1,
    [community_notifications] BIT NOT NULL DEFAULT 1,
    [product_recommendations] BIT NOT NULL DEFAULT 1,
    [email_notifications] BIT NOT NULL DEFAULT 0,
    [push_notifications] BIT NOT NULL DEFAULT 1,
    [tracking_milestones] BIT NOT NULL DEFAULT 1,
    [streak_reminders] BIT NOT NULL DEFAULT 1,
    [marketing_emails] BIT NOT NULL DEFAULT 0,
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT [FK_NotificationPreferences_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE CASCADE
);

-- Scheduled Reminders Table: Recurring reminder schedules
CREATE TABLE [dbo].[ScheduledReminders] (
    [reminder_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [user_id] UNIQUEIDENTIFIER NOT NULL,
    [reminder_type] NVARCHAR(30) NOT NULL CHECK ([reminder_type] IN (
        'morning_routine', 'evening_routine', 'weekly_scan', 'tracking_scan', 
        'product_application', 'custom'
    )),
    [scheduled_time] TIME NOT NULL, -- e.g., '08:00:00'
    [days_of_week] NVARCHAR(MAX) NULL, -- JSON Array: [1,2,3,4,5] for Mon-Fri
    [is_active] BIT NOT NULL DEFAULT 1,
    [timezone] NVARCHAR(50) NOT NULL DEFAULT 'UTC',
    [last_sent_at] DATETIME2 NULL,
    [next_send_at] DATETIME2 NULL,
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT [FK_ScheduledReminders_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE CASCADE
);

-- ============================================================================
-- 8. RECOMMENDATIONS ENGINE
-- ============================================================================

-- Product Recommendations Table: AI-generated personalized recommendations
CREATE TABLE [dbo].[ProductRecommendations] (
    [recommendation_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [user_id] UNIQUEIDENTIFIER NOT NULL,
    [scan_id] UNIQUEIDENTIFIER NULL, -- Optional trigger
    [product_id] UNIQUEIDENTIFIER NOT NULL,
    [recommendation_reason] NVARCHAR(500) NULL, -- 'Targets your dark spots concern'
    [match_score] DECIMAL(5,2) NOT NULL CHECK ([match_score] >= 0 AND [match_score] <= 100),
    [priority] INT NOT NULL DEFAULT 0, -- Ranking
    [recommendation_type] NVARCHAR(30) NULL CHECK ([recommendation_type] IN (
        'scan_based', 'profile_based', 'trending', 'similar_users', 'bundle_suggestion'
    )),
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [expires_at] DATETIME2 NULL,
    [clicked] BIT NOT NULL DEFAULT 0,
    [clicked_at] DATETIME2 NULL,
    [purchased] BIT NOT NULL DEFAULT 0, -- If trackable
    [purchased_at] DATETIME2 NULL,
    CONSTRAINT [FK_ProductRecommendations_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE CASCADE,
    CONSTRAINT [FK_ProductRecommendations_Scans] FOREIGN KEY ([scan_id]) REFERENCES [dbo].[Scans]([scan_id]) ON DELETE SET NULL,
    CONSTRAINT [FK_ProductRecommendations_Products] FOREIGN KEY ([product_id]) REFERENCES [dbo].[Products]([product_id]) ON DELETE CASCADE
);

-- Recommendation Rules Table: Mapping concerns to product attributes
CREATE TABLE [dbo].[RecommendationRules] (
    [rule_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [concern_type] NVARCHAR(50) NOT NULL, -- 'wrinkles', 'acne', 'dark_spots', etc.
    [severity_threshold] DECIMAL(5,2) NULL, -- Trigger at score > X
    [recommended_category_id] UNIQUEIDENTIFIER NULL,
    [recommended_ingredients] NVARCHAR(MAX) NULL, -- JSON Array: ['retinol', 'vitamin_c']
    [avoid_ingredients] NVARCHAR(MAX) NULL, -- JSON Array of ingredients to avoid
    [priority_weight] INT NOT NULL DEFAULT 1,
    [is_active] BIT NOT NULL DEFAULT 1,
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT [FK_RecommendationRules_Categories] FOREIGN KEY ([recommended_category_id]) REFERENCES [dbo].[Categories]([category_id])
);

-- ============================================================================
-- 9. ADMIN & MODERATION SYSTEM
-- ============================================================================

-- Admin Logs Table: Audit trail for admin actions
CREATE TABLE [dbo].[AdminLogs] (
    [log_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [admin_user_id] UNIQUEIDENTIFIER NOT NULL,
    [action_type] NVARCHAR(50) NOT NULL CHECK ([action_type] IN (
        'content_approved', 'content_rejected', 'user_banned', 'user_unbanned',
        'product_edited', 'product_deleted', 'bundle_created', 'influencer_verified',
        'permission_granted', 'permission_revoked', 'subscription_modified'
    )),
    [target_entity_type] NVARCHAR(50) NOT NULL, -- 'post', 'comment', 'review', 'user', 'product'
    [target_entity_id] UNIQUEIDENTIFIER NULL,
    [action_details] NVARCHAR(MAX) NULL, -- JSON
    [ip_address] NVARCHAR(50) NULL,
    [user_agent] NVARCHAR(500) NULL,
    [timestamp] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT [FK_AdminLogs_Users] FOREIGN KEY ([admin_user_id]) REFERENCES [dbo].[Users]([user_id])
);

-- Reported Content Table: User-flagged content moderation queue
CREATE TABLE [dbo].[ReportedContent] (
    [report_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [reporter_user_id] UNIQUEIDENTIFIER NOT NULL,
    [reported_entity_type] NVARCHAR(30) NOT NULL CHECK ([reported_entity_type] IN ('post', 'comment', 'review', 'user', 'influencer')),
    [reported_entity_id] UNIQUEIDENTIFIER NOT NULL,
    [report_reason] NVARCHAR(30) NOT NULL CHECK ([report_reason] IN (
        'spam', 'inappropriate', 'harassment', 'misinformation', 'copyright', 
        'fake_review', 'other'
    )),
    [report_details] NVARCHAR(MAX) NULL,
    [status] NVARCHAR(20) NOT NULL DEFAULT 'pending' CHECK ([status] IN ('pending', 'reviewing', 'resolved', 'dismissed')),
    [assigned_admin_id] UNIQUEIDENTIFIER NULL,
    [resolution_notes] NVARCHAR(MAX) NULL,
    [resolved_at] DATETIME2 NULL,
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT [FK_ReportedContent_Reporter] FOREIGN KEY ([reporter_user_id]) REFERENCES [dbo].[Users]([user_id]),
    CONSTRAINT [FK_ReportedContent_Admin] FOREIGN KEY ([assigned_admin_id]) REFERENCES [dbo].[Users]([user_id])
);

-- Content Moderation Queue Table: Auto-flagged content for review
CREATE TABLE [dbo].[ContentModerationQueue] (
    [queue_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
    [content_type] NVARCHAR(30) NOT NULL CHECK ([content_type] IN ('post', 'comment', 'review')),
    [content_id] UNIQUEIDENTIFIER NOT NULL,
    [flagged_reason] NVARCHAR(200) NOT NULL, -- 'Profanity detected', 'External link found'
    [confidence_score] DECIMAL(3,2) NULL CHECK ([confidence_score] >= 0 AND [confidence_score] <= 1), -- From AI moderation
    [status] NVARCHAR(20) NOT NULL DEFAULT 'pending' CHECK ([status] IN ('pending', 'approved', 'rejected', 'escalated')),
    [reviewed_by] UNIQUEIDENTIFIER NULL,
    [reviewed_at] DATETIME2 NULL,
    [review_notes] NVARCHAR(MAX) NULL,
    [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
    CONSTRAINT [FK_ContentModerationQueue_Admin] FOREIGN KEY ([reviewed_by]) REFERENCES [dbo].[Users]([user_id])
);

-- ============================================================================
-- INDEXES FOR PERFORMANCE
-- ============================================================================

-- Users indexes
CREATE INDEX [IX_Users_Email] ON [dbo].[Users]([email]);
CREATE INDEX [IX_Users_Role] ON [dbo].[Users]([role]);
CREATE INDEX [IX_Users_IsActive] ON [dbo].[Users]([is_active]);

-- Scans indexes
CREATE INDEX [IX_Scans_UserId] ON [dbo].[Scans]([user_id]);
CREATE INDEX [IX_Scans_ScanDate] ON [dbo].[Scans]([scan_date]);
CREATE INDEX [IX_Scans_Status] ON [dbo].[Scans]([scan_status]);
CREATE INDEX [IX_Scans_IsTrackable] ON [dbo].[Scans]([is_trackable]);

-- Trackable Skin Scans indexes
CREATE INDEX [IX_TrackableSkinScans_UserId] ON [dbo].[TrackableSkinScans]([user_id]);
CREATE INDEX [IX_TrackableSkinScans_Baseline] ON [dbo].[TrackableSkinScans]([baseline_scan_id]);
CREATE INDEX [IX_TrackableSkinScans_IsActive] ON [dbo].[TrackableSkinScans]([is_active]);

-- Scan Parameters indexes
CREATE INDEX [IX_ScanParameters_ScanId] ON [dbo].[ScanParameters]([scan_id]);
CREATE INDEX [IX_ScanParameters_ParameterName] ON [dbo].[ScanParameters]([parameter_name]);

-- Daily Scan Limits indexes
CREATE INDEX [IX_DailyScanLimits_UserDate] ON [dbo].[DailyScanLimits]([user_id], [scan_date]);

-- Products indexes
CREATE INDEX [IX_Products_BrandId] ON [dbo].[Products]([brand_id]);
CREATE INDEX [IX_Products_CategoryId] ON [dbo].[Products]([category_id]);
CREATE INDEX [IX_Products_IsActive] ON [dbo].[Products]([is_active]);
CREATE INDEX [IX_Products_IsFeatured] ON [dbo].[Products]([is_featured]);
CREATE INDEX [IX_Products_Rating] ON [dbo].[Products]([rating_average]);

-- Product Attributes indexes
CREATE INDEX [IX_ProductAttributes_ProductId] ON [dbo].[ProductAttributes]([product_id]);
CREATE INDEX [IX_ProductAttributes_TypeValue] ON [dbo].[ProductAttributes]([attribute_type], [attribute_value]);

-- Community Posts indexes
CREATE INDEX [IX_CommunityPosts_AuthorId] ON [dbo].[CommunityPosts]([author_id]);
CREATE INDEX [IX_CommunityPosts_AuthorType] ON [dbo].[CommunityPosts]([author_type]);
CREATE INDEX [IX_CommunityPosts_Status] ON [dbo].[CommunityPosts]([moderation_status]);
CREATE INDEX [IX_CommunityPosts_CreatedAt] ON [dbo].[CommunityPosts]([created_at] DESC);

-- Post Comments indexes
CREATE INDEX [IX_PostComments_PostId] ON [dbo].[PostComments]([post_id]);
CREATE INDEX [IX_PostComments_UserId] ON [dbo].[PostComments]([user_id]);
CREATE INDEX [IX_PostComments_ParentId] ON [dbo].[PostComments]([parent_comment_id]);

-- Routines indexes
CREATE INDEX [IX_Routines_UserId] ON [dbo].[Routines]([user_id]);
CREATE INDEX [IX_Routines_IsActive] ON [dbo].[Routines]([is_active]);

-- Routine Completions indexes
CREATE INDEX [IX_RoutineCompletions_UserId] ON [dbo].[RoutineCompletions]([user_id]);
CREATE INDEX [IX_RoutineCompletions_RoutineId] ON [dbo].[RoutineCompletions]([routine_id]);
CREATE INDEX [IX_RoutineCompletions_Date] ON [dbo].[RoutineCompletions]([completion_date]);

-- Notifications indexes
CREATE INDEX [IX_Notifications_UserId] ON [dbo].[Notifications]([user_id]);
CREATE INDEX [IX_Notifications_IsRead] ON [dbo].[Notifications]([is_read]);
CREATE INDEX [IX_Notifications_SentAt] ON [dbo].[Notifications]([sent_at] DESC);

-- Recommendations indexes
CREATE INDEX [IX_ProductRecommendations_UserId] ON [dbo].[ProductRecommendations]([user_id]);
CREATE INDEX [IX_ProductRecommendations_ScanId] ON [dbo].[ProductRecommendations]([scan_id]);
CREATE INDEX [IX_ProductRecommendations_Priority] ON [dbo].[ProductRecommendations]([priority] DESC);

-- Pro Member Permissions indexes
CREATE INDEX [IX_ProMemberPermissions_UserId] ON [dbo].[ProMemberPermissions]([user_id]);
CREATE INDEX [IX_ProMemberPermissions_ModuleId] ON [dbo].[ProMemberPermissions]([module_id]);
CREATE INDEX [IX_ProMemberPermissions_IsGranted] ON [dbo].[ProMemberPermissions]([is_granted]);

-- JWT Authentication indexes
CREATE INDEX [IX_RefreshTokens_UserId] ON [dbo].[RefreshTokens]([user_id]);
CREATE INDEX [IX_RefreshTokens_Token] ON [dbo].[RefreshTokens]([token]);
CREATE INDEX [IX_RefreshTokens_JwtId] ON [dbo].[RefreshTokens]([jwt_id]);
CREATE INDEX [IX_RefreshTokens_DeviceId] ON [dbo].[RefreshTokens]([device_id]);
CREATE INDEX [IX_RefreshTokens_ExpiresAt] ON [dbo].[RefreshTokens]([expires_at]);
CREATE INDEX [IX_RefreshTokens_IsRevoked] ON [dbo].[RefreshTokens]([is_revoked]);

CREATE INDEX [IX_UserDevices_UserId] ON [dbo].[UserDevices]([user_id]);
CREATE INDEX [IX_UserDevices_DeviceIdentifier] ON [dbo].[UserDevices]([device_identifier]);
CREATE INDEX [IX_UserDevices_IsActive] ON [dbo].[UserDevices]([is_active]);
CREATE INDEX [IX_UserDevices_LastActiveAt] ON [dbo].[UserDevices]([last_active_at] DESC);

CREATE INDEX [IX_PasswordResetTokens_UserId] ON [dbo].[PasswordResetTokens]([user_id]);
CREATE INDEX [IX_PasswordResetTokens_Token] ON [dbo].[PasswordResetTokens]([token]);
CREATE INDEX [IX_PasswordResetTokens_ExpiresAt] ON [dbo].[PasswordResetTokens]([expires_at]);
CREATE INDEX [IX_PasswordResetTokens_IsUsed] ON [dbo].[PasswordResetTokens]([is_used]);

CREATE INDEX [IX_EmailVerificationTokens_UserId] ON [dbo].[EmailVerificationTokens]([user_id]);
CREATE INDEX [IX_EmailVerificationTokens_Token] ON [dbo].[EmailVerificationTokens]([token]);
CREATE INDEX [IX_EmailVerificationTokens_ExpiresAt] ON [dbo].[EmailVerificationTokens]([expires_at]);
CREATE INDEX [IX_EmailVerificationTokens_IsUsed] ON [dbo].[EmailVerificationTokens]([is_used]);

CREATE INDEX [IX_JwtTokenBlacklist_JwtId] ON [dbo].[JwtTokenBlacklist]([jwt_id]);
CREATE INDEX [IX_JwtTokenBlacklist_UserId] ON [dbo].[JwtTokenBlacklist]([user_id]);
CREATE INDEX [IX_JwtTokenBlacklist_ExpiresAt] ON [dbo].[JwtTokenBlacklist]([expires_at]);

-- Admin Logs indexes
CREATE INDEX [IX_AdminLogs_AdminId] ON [dbo].[AdminLogs]([admin_user_id]);
CREATE INDEX [IX_AdminLogs_Timestamp] ON [dbo].[AdminLogs]([timestamp] DESC);
CREATE INDEX [IX_AdminLogs_ActionType] ON [dbo].[AdminLogs]([action_type]);

-- Reported Content indexes
CREATE INDEX [IX_ReportedContent_Status] ON [dbo].[ReportedContent]([status]);
CREATE INDEX [IX_ReportedContent_Entity] ON [dbo].[ReportedContent]([reported_entity_type], [reported_entity_id]);

-- ============================================================================
-- TRIGGERS FOR AUTOMATIC UPDATES
-- ============================================================================

-- Trigger to update updated_at timestamp on Users
GO
CREATE TRIGGER [TR_Users_UpdateTimestamp]
ON [dbo].[Users]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE [dbo].[Users]
    SET [updated_at] = GETUTCDATE()
    FROM [dbo].[Users] u
    INNER JOIN inserted i ON u.[user_id] = i.[user_id];
END;
GO

-- Trigger to update updated_at timestamp on Products
GO
CREATE TRIGGER [TR_Products_UpdateTimestamp]
ON [dbo].[Products]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE [dbo].[Products]
    SET [updated_at] = GETUTCDATE()
    FROM [dbo].[Products] p
    INNER JOIN inserted i ON p.[product_id] = i.[product_id];
END;
GO

-- Trigger to update comment count on CommunityPosts
GO
CREATE TRIGGER [TR_CommunityPosts_UpdateCommentCount]
ON [dbo].[PostComments]
AFTER INSERT, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Handle inserts
    IF EXISTS (SELECT 1 FROM inserted)
    BEGIN
        UPDATE cp
        SET [comment_count] = (
            SELECT COUNT(*) 
            FROM [dbo].[PostComments] pc 
            WHERE pc.[post_id] = cp.[post_id] 
            AND pc.[is_deleted] = 0
        )
        FROM [dbo].[CommunityPosts] cp
        INNER JOIN inserted i ON cp.[post_id] = i.[post_id];
    END
    
    -- Handle deletes
    IF EXISTS (SELECT 1 FROM deleted)
    BEGIN
        UPDATE cp
        SET [comment_count] = (
            SELECT COUNT(*) 
            FROM [dbo].[PostComments] pc 
            WHERE pc.[post_id] = cp.[post_id] 
            AND pc.[is_deleted] = 0
        )
        FROM [dbo].[CommunityPosts] cp
        INNER JOIN deleted d ON cp.[post_id] = d.[post_id];
    END
END;
GO

-- Trigger to update like count on CommunityPosts
GO
CREATE TRIGGER [TR_CommunityPosts_UpdateLikeCount]
ON [dbo].[PostLikes]
AFTER INSERT, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Handle inserts
    IF EXISTS (SELECT 1 FROM inserted)
    BEGIN
        UPDATE cp
        SET [like_count] = (
            SELECT COUNT(*) 
            FROM [dbo].[PostLikes] pl 
            WHERE pl.[post_id] = cp.[post_id]
        )
        FROM [dbo].[CommunityPosts] cp
        INNER JOIN inserted i ON cp.[post_id] = i.[post_id];
    END
    
    -- Handle deletes
    IF EXISTS (SELECT 1 FROM deleted)
    BEGIN
        UPDATE cp
        SET [like_count] = (
            SELECT COUNT(*) 
            FROM [dbo].[PostLikes] pl 
            WHERE pl.[post_id] = cp.[post_id]
        )
        FROM [dbo].[CommunityPosts] cp
        INNER JOIN deleted d ON cp.[post_id] = d.[post_id];
    END
END;
GO

-- ============================================================================
-- END OF SCHEMA
-- ============================================================================

