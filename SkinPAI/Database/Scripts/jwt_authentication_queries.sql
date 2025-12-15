-- ============================================================================
-- SkinPAI Database - JWT Authentication Example Queries
-- Common queries for JWT authentication implementation
-- ============================================================================

-- ============================================================================
-- REFRESH TOKEN QUERIES
-- ============================================================================

-- Store refresh token after login
-- Example: After successful authentication, store the refresh token
INSERT INTO [dbo].[RefreshTokens] (
    [user_id],
    [token], -- Hashed token
    [jwt_id], -- JWT ID from access token
    [device_id], -- Optional: link to device
    [expires_at],
    [created_by_ip]
)
VALUES (
    @user_id,
    @hashed_token, -- Hash the refresh token before storing
    @jwt_id,
    @device_id, -- NULL if not tracking devices
    DATEADD(DAY, 30, GETUTCDATE()), -- 30 days expiration
    @ip_address
);

-- Validate refresh token
SELECT 
    rt.[token_id],
    rt.[user_id],
    rt.[device_id],
    rt.[expires_at],
    rt.[is_revoked],
    u.[is_active] AS user_is_active,
    u.[role]
FROM [dbo].[RefreshTokens] rt
INNER JOIN [dbo].[Users] u ON rt.[user_id] = u.[user_id]
WHERE rt.[token] = @hashed_token
    AND rt.[is_revoked] = 0
    AND rt.[expires_at] > GETUTCDATE()
    AND u.[is_active] = 1;

-- Revoke refresh token (on logout)
UPDATE [dbo].[RefreshTokens]
SET 
    [is_revoked] = 1,
    [revoked_at] = GETUTCDATE()
WHERE [token] = @hashed_token
    OR [jwt_id] = @jwt_id;

-- Revoke all refresh tokens for a user (on password change, security breach, etc.)
UPDATE [dbo].[RefreshTokens]
SET 
    [is_revoked] = 1,
    [revoked_at] = GETUTCDATE()
WHERE [user_id] = @user_id
    AND [is_revoked] = 0;

-- Revoke all refresh tokens for a specific device
UPDATE [dbo].[RefreshTokens]
SET 
    [is_revoked] = 1,
    [revoked_at] = GETUTCDATE()
WHERE [device_id] = @device_id
    AND [is_revoked] = 0;

-- Token rotation: Replace old token with new one
UPDATE [dbo].[RefreshTokens]
SET 
    [is_revoked] = 1,
    [revoked_at] = GETUTCDATE(),
    [replaced_by_token] = @new_hashed_token
WHERE [token] = @old_hashed_token;

-- Clean up expired refresh tokens (run periodically)
DELETE FROM [dbo].[RefreshTokens]
WHERE [expires_at] < DATEADD(DAY, -7, GETUTCDATE()) -- Keep for 7 days after expiration
    AND [is_revoked] = 1;

-- ============================================================================
-- USER DEVICES/SESSIONS QUERIES
-- ============================================================================

-- Register or update device after login
MERGE [dbo].[UserDevices] AS target
USING (
    SELECT 
        @user_id AS [user_id],
        @device_identifier AS [device_identifier],
        @device_name AS [device_name],
        @device_type AS [device_type],
        @platform AS [platform],
        @platform_version AS [platform_version],
        @app_version AS [app_version],
        @fcm_token AS [fcm_token]
) AS source
ON target.[user_id] = source.[user_id] 
    AND target.[device_identifier] = source.[device_identifier]
WHEN MATCHED THEN
    UPDATE SET 
        [device_name] = source.[device_name],
        [device_type] = source.[device_type],
        [platform] = source.[platform],
        [platform_version] = source.[platform_version],
        [app_version] = source.[app_version],
        [fcm_token] = source.[fcm_token],
        [last_active_at] = GETUTCDATE(),
        [is_active] = 1,
        [updated_at] = GETUTCDATE()
WHEN NOT MATCHED THEN
    INSERT ([user_id], [device_name], [device_type], [device_identifier], [platform], [platform_version], [app_version], [fcm_token])
    VALUES (source.[user_id], source.[device_name], source.[device_type], source.[device_identifier], 
            source.[platform], source.[platform_version], source.[app_version], source.[fcm_token]);

-- Get all active devices for a user
SELECT 
    [device_id],
    [device_name],
    [device_type],
    [platform],
    [platform_version],
    [app_version],
    [last_active_at],
    [is_trusted],
    [created_at]
FROM [dbo].[UserDevices]
WHERE [user_id] = @user_id
    AND [is_active] = 1
ORDER BY [last_active_at] DESC;

-- Deactivate device (on logout or device removal)
UPDATE [dbo].[UserDevices]
SET 
    [is_active] = 0,
    [updated_at] = GETUTCDATE()
WHERE [device_id] = @device_id;

-- Update device last active time
UPDATE [dbo].[UserDevices]
SET 
    [last_active_at] = GETUTCDATE(),
    [updated_at] = GETUTCDATE()
WHERE [device_id] = @device_id
    AND [is_active] = 1;

-- Clean up inactive devices (run periodically)
DELETE FROM [dbo].[UserDevices]
WHERE [is_active] = 0
    AND [last_active_at] < DATEADD(MONTH, -6, GETUTCDATE()); -- Keep for 6 months

-- ============================================================================
-- PASSWORD RESET QUERIES
-- ============================================================================

-- Create password reset token
INSERT INTO [dbo].[PasswordResetTokens] (
    [user_id],
    [token], -- Hashed token
    [expires_at],
    [created_by_ip]
)
VALUES (
    @user_id,
    @hashed_token,
    DATEADD(HOUR, 1, GETUTCDATE()), -- 1 hour expiration
    @ip_address
);

-- Validate password reset token
SELECT 
    prt.[token_id],
    prt.[user_id],
    prt.[expires_at],
    prt.[is_used],
    u.[email],
    u.[is_active]
FROM [dbo].[PasswordResetTokens] prt
INNER JOIN [dbo].[Users] u ON prt.[user_id] = u.[user_id]
WHERE prt.[token] = @hashed_token
    AND prt.[is_used] = 0
    AND prt.[expires_at] > GETUTCDATE()
    AND u.[is_active] = 1;

-- Mark password reset token as used
UPDATE [dbo].[PasswordResetTokens]
SET 
    [is_used] = 1,
    [used_at] = GETUTCDATE()
WHERE [token] = @hashed_token;

-- Revoke all password reset tokens for user (after successful password change)
UPDATE [dbo].[PasswordResetTokens]
SET 
    [is_used] = 1,
    [used_at] = GETUTCDATE()
WHERE [user_id] = @user_id
    AND [is_used] = 0;

-- Clean up expired password reset tokens (run periodically)
DELETE FROM [dbo].[PasswordResetTokens]
WHERE [expires_at] < DATEADD(DAY, -1, GETUTCDATE());

-- ============================================================================
-- EMAIL VERIFICATION QUERIES
-- ============================================================================

-- Create email verification token
INSERT INTO [dbo].[EmailVerificationTokens] (
    [user_id],
    [token], -- Hashed token
    [email],
    [expires_at]
)
VALUES (
    @user_id,
    @hashed_token,
    @email,
    DATEADD(DAY, 7, GETUTCDATE()) -- 7 days expiration
);

-- Validate email verification token
SELECT 
    evt.[token_id],
    evt.[user_id],
    evt.[email],
    evt.[expires_at],
    evt.[is_used],
    u.[is_active]
FROM [dbo].[EmailVerificationTokens] evt
INNER JOIN [dbo].[Users] u ON evt.[user_id] = u.[user_id]
WHERE evt.[token] = @hashed_token
    AND evt.[is_used] = 0
    AND evt.[expires_at] > GETUTCDATE()
    AND u.[is_active] = 1;

-- Mark email verification token as used and verify user email
BEGIN TRANSACTION;
    UPDATE [dbo].[EmailVerificationTokens]
    SET 
        [is_used] = 1,
        [used_at] = GETUTCDATE()
    WHERE [token] = @hashed_token;
    
    UPDATE [dbo].[Users]
    SET 
        [email_verified] = 1,
        [updated_at] = GETUTCDATE()
    WHERE [user_id] = @user_id;
COMMIT;

-- Clean up expired email verification tokens (run periodically)
DELETE FROM [dbo].[EmailVerificationTokens]
WHERE [expires_at] < DATEADD(DAY, -1, GETUTCDATE());

-- ============================================================================
-- JWT TOKEN BLACKLIST QUERIES
-- ============================================================================

-- Add JWT token to blacklist (on logout or security event)
INSERT INTO [dbo].[JwtTokenBlacklist] (
    [jwt_id],
    [user_id],
    [expires_at],
    [revoked_reason],
    [revoked_by_ip]
)
VALUES (
    @jwt_id,
    @user_id,
    @token_expires_at, -- From JWT expiration claim
    @revoked_reason, -- 'logout', 'security_breach', 'password_change', etc.
    @ip_address
);

-- Check if JWT token is blacklisted
SELECT COUNT(*) AS is_blacklisted
FROM [dbo].[JwtTokenBlacklist]
WHERE [jwt_id] = @jwt_id
    AND [expires_at] > GETUTCDATE();

-- Blacklist all tokens for a user (on password change, security breach)
-- Note: This requires knowing all JWT IDs, which may not be practical
-- Better approach: Revoke all refresh tokens and let access tokens expire naturally

-- Clean up expired blacklist entries (run periodically)
DELETE FROM [dbo].[JwtTokenBlacklist]
WHERE [expires_at] < GETUTCDATE();

-- ============================================================================
-- AUTHENTICATION FLOW QUERIES
-- ============================================================================

-- Complete login flow: Update last login, create device, create refresh token
BEGIN TRANSACTION;
    -- Update user last login
    UPDATE [dbo].[Users]
    SET [last_login] = GETUTCDATE()
    WHERE [user_id] = @user_id;
    
    -- Register/update device (using MERGE from above)
    -- ... device registration code ...
    
    -- Create refresh token (using INSERT from above)
    -- ... refresh token creation code ...
COMMIT;

-- Complete logout flow: Revoke refresh tokens, deactivate device, blacklist JWT
BEGIN TRANSACTION;
    -- Revoke refresh tokens
    UPDATE [dbo].[RefreshTokens]
    SET 
        [is_revoked] = 1,
        [revoked_at] = GETUTCDATE()
    WHERE [user_id] = @user_id
        AND [device_id] = @device_id
        AND [is_revoked] = 0;
    
    -- Deactivate device (optional - keep for history)
    UPDATE [dbo].[UserDevices]
    SET [is_active] = 0
    WHERE [device_id] = @device_id;
    
    -- Blacklist current JWT token
    INSERT INTO [dbo].[JwtTokenBlacklist] ([jwt_id], [user_id], [expires_at], [revoked_reason])
    VALUES (@jwt_id, @user_id, @token_expires_at, 'logout');
COMMIT;

