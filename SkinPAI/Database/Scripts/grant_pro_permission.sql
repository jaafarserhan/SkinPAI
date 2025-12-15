-- ============================================================================
-- SkinPAI Database - Grant Pro Permission
-- Stored procedure to grant module permission to Pro user
-- ============================================================================

CREATE OR ALTER PROCEDURE [dbo].[sp_GrantProPermission]
    @user_id UNIQUEIDENTIFIER,
    @module_code NVARCHAR(50),
    @granted_by UNIQUEIDENTIFIER,
    @expires_at DATETIME2 = NULL,
    @notes NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    DECLARE @module_id UNIQUEIDENTIFIER;
    DECLARE @user_role NVARCHAR(20);
    
    -- Verify user is Pro member
    SELECT @user_role = [role]
    FROM [dbo].[Users]
    WHERE [user_id] = @user_id
        AND [is_active] = 1;
    
    IF @user_role != 'pro'
    BEGIN
        RAISERROR('User must be a Pro member to receive Pro permissions', 16, 1);
        RETURN;
    END
    
    -- Get module ID
    SELECT @module_id = [module_id]
    FROM [dbo].[Modules]
    WHERE [module_code] = @module_code
        AND [is_active] = 1;
    
    IF @module_id IS NULL
    BEGIN
        RAISERROR('Module not found or inactive', 16, 1);
        RETURN;
    END
    
    -- Insert or update permission
    MERGE [dbo].[ProMemberPermissions] AS target
    USING (
        SELECT 
            @user_id AS [user_id],
            @module_id AS [module_id],
            @granted_by AS [granted_by],
            @expires_at AS [expires_at],
            @notes AS [notes]
    ) AS source
    ON target.[user_id] = source.[user_id] 
        AND target.[module_id] = source.[module_id]
    WHEN MATCHED THEN
        UPDATE SET 
            [is_granted] = 1,
            [granted_by] = source.[granted_by],
            [granted_at] = GETUTCDATE(),
            [expires_at] = source.[expires_at],
            [notes] = source.[notes],
            [updated_at] = GETUTCDATE()
    WHEN NOT MATCHED THEN
        INSERT ([user_id], [module_id], [is_granted], [granted_by], [expires_at], [notes])
        VALUES (source.[user_id], source.[module_id], 1, source.[granted_by], source.[expires_at], source.[notes]);
END;
GO

-- Usage example:
-- EXEC [dbo].[sp_GrantProPermission] 
--     @user_id = '...',
--     @module_code = 'ADV_ANALYTICS',
--     @granted_by = '...', -- Admin user ID
--     @expires_at = NULL, -- NULL = permanent
--     @notes = 'Granted for beta testing';

