-- ============================================================================
-- SkinPAI Database - Update Daily Scan Count
-- Stored procedure to increment daily scan count when a scan is created
-- ============================================================================

CREATE OR ALTER PROCEDURE [dbo].[sp_UpdateDailyScanCount]
    @user_id UNIQUEIDENTIFIER,
    @scan_date DATETIME2
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @today DATE = CAST(@scan_date AS DATE);
    
    -- Insert or update daily scan limit tracking
    MERGE [dbo].[DailyScanLimits] AS target
    USING (SELECT @user_id AS [user_id], @today AS [scan_date]) AS source
    ON target.[user_id] = source.[user_id] 
        AND target.[scan_date] = source.[scan_date]
    WHEN MATCHED THEN
        UPDATE SET 
            [scan_count] = [scan_count] + 1,
            [last_scan_at] = @scan_date,
            [updated_at] = GETUTCDATE()
    WHEN NOT MATCHED THEN
        INSERT ([user_id], [scan_date], [scan_count], [last_scan_at])
        VALUES (source.[user_id], source.[scan_date], 1, @scan_date);
END;
GO

-- Usage example:
-- EXEC [dbo].[sp_UpdateDailyScanCount] @user_id = '...', @scan_date = GETUTCDATE();

