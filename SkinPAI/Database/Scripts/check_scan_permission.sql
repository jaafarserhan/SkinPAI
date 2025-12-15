-- ============================================================================
-- SkinPAI Database - Check Scan Permission
-- Stored procedure to check if user can perform a scan
-- ============================================================================

CREATE OR ALTER PROCEDURE [dbo].[sp_CheckScanPermission]
    @user_id UNIQUEIDENTIFIER,
    @can_scan BIT OUTPUT,
    @remaining_scans INT OUTPUT,
    @message NVARCHAR(200) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @user_role NVARCHAR(20);
    DECLARE @today DATE = CAST(GETUTCDATE() AS DATE);
    DECLARE @scan_limit INT;
    DECLARE @current_count INT;
    
    -- Get user role and subscription plan
    SELECT 
        @user_role = u.[role],
        @scan_limit = CASE 
            WHEN sp.[daily_scan_limit] IS NULL THEN 999999 -- Unlimited for Pro
            ELSE sp.[daily_scan_limit]
        END
    FROM [dbo].[Users] u
    LEFT JOIN [dbo].[UserSubscriptions] us 
        ON u.[user_id] = us.[user_id] 
        AND us.[status] = 'active'
        AND (us.[end_date] IS NULL OR us.[end_date] > GETUTCDATE())
    LEFT JOIN [dbo].[SubscriptionPlans] sp 
        ON us.[plan_id] = sp.[plan_id]
    WHERE u.[user_id] = @user_id
        AND u.[is_active] = 1;
    
    -- If user not found or inactive
    IF @user_role IS NULL
    BEGIN
        SET @can_scan = 0;
        SET @remaining_scans = 0;
        SET @message = 'User not found or inactive';
        RETURN;
    END
    
    -- Get current scan count for today
    SELECT @current_count = ISNULL([scan_count], 0)
    FROM [dbo].[DailyScanLimits]
    WHERE [user_id] = @user_id 
        AND [scan_date] = @today;
    
    -- Check if scan is allowed
    IF @current_count < @scan_limit
    BEGIN
        SET @can_scan = 1;
        SET @remaining_scans = @scan_limit - @current_count;
        SET @message = 'Scan allowed';
    END
    ELSE
    BEGIN
        SET @can_scan = 0;
        SET @remaining_scans = 0;
        SET @message = CASE 
            WHEN @scan_limit = 1 THEN 'Daily scan limit reached. Upgrade to Member for more scans.'
            WHEN @scan_limit = 5 THEN 'Daily scan limit reached. Upgrade to Pro for unlimited scans.'
            ELSE 'Daily scan limit reached.'
        END;
    END
END;
GO

-- Usage example:
-- DECLARE @can_scan BIT;
-- DECLARE @remaining INT;
-- DECLARE @msg NVARCHAR(200);
-- EXEC [dbo].[sp_CheckScanPermission] 
--     @user_id = '...', 
--     @can_scan = @can_scan OUTPUT,
--     @remaining_scans = @remaining OUTPUT,
--     @message = @msg OUTPUT;
-- SELECT @can_scan, @remaining, @msg;

