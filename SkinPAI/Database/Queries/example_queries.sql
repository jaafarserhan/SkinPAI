-- ============================================================================
-- SkinPAI Database - Example Queries
-- Common queries for application development
-- ============================================================================

-- ============================================================================
-- USER MANAGEMENT QUERIES
-- ============================================================================

-- Get user with profile and active subscription
SELECT 
    u.[user_id],
    u.[email],
    u.[role],
    u.[display_name],
    u.[is_active],
    up.[skin_type],
    up.[primary_concerns],
    sp.[plan_name],
    us.[status] AS subscription_status,
    us.[end_date]
FROM [dbo].[Users] u
LEFT JOIN [dbo].[UserProfiles] up ON u.[user_id] = up.[user_id]
LEFT JOIN [dbo].[UserSubscriptions] us ON u.[user_id] = us.[user_id] AND us.[status] = 'active'
LEFT JOIN [dbo].[SubscriptionPlans] sp ON us.[plan_id] = sp.[plan_id]
WHERE u.[email] = @email;

-- Check if user can perform scan (daily limit check)
DECLARE @user_id UNIQUEIDENTIFIER = @input_user_id;
DECLARE @user_role NVARCHAR(20);
DECLARE @today DATE = CAST(GETUTCDATE() AS DATE);
DECLARE @scan_limit INT;
DECLARE @current_count INT;

-- Get user role and scan limit
SELECT 
    @user_role = u.[role],
    @scan_limit = CASE 
        WHEN sp.[daily_scan_limit] IS NULL THEN 999999 -- Unlimited
        ELSE sp.[daily_scan_limit]
    END
FROM [dbo].[Users] u
LEFT JOIN [dbo].[UserSubscriptions] us ON u.[user_id] = us.[user_id] AND us.[status] = 'active'
LEFT JOIN [dbo].[SubscriptionPlans] sp ON us.[plan_id] = sp.[plan_id]
WHERE u.[user_id] = @user_id;

-- Get current scan count for today
SELECT @current_count = ISNULL([scan_count], 0)
FROM [dbo].[DailyScanLimits]
WHERE [user_id] = @user_id AND [scan_date] = @today;

-- Check if scan is allowed
IF @current_count < @scan_limit
BEGIN
    -- Allow scan
    SELECT 1 AS can_scan, @scan_limit - @current_count AS remaining_scans;
END
ELSE
BEGIN
    -- Deny scan
    SELECT 0 AS can_scan, 0 AS remaining_scans;
END;

-- ============================================================================
-- PRO MEMBER PERMISSIONS QUERIES
-- ============================================================================

-- Get all active permissions for a Pro user
SELECT 
    m.[module_name],
    m.[module_code],
    m.[module_description],
    pmp.[is_granted],
    pmp.[expires_at],
    CASE 
        WHEN pmp.[expires_at] IS NULL THEN 1
        WHEN pmp.[expires_at] > GETUTCDATE() THEN 1
        ELSE 0
    END AS is_active_permission
FROM [dbo].[ProMemberPermissions] pmp
INNER JOIN [dbo].[Modules] m ON pmp.[module_id] = m.[module_id]
WHERE pmp.[user_id] = @user_id
    AND pmp.[is_granted] = 1
    AND (pmp.[expires_at] IS NULL OR pmp.[expires_at] > GETUTCDATE());

-- Check if user has specific module permission
SELECT 
    CASE 
        WHEN COUNT(*) > 0 THEN 1 
        ELSE 0 
    END AS has_permission
FROM [dbo].[ProMemberPermissions] pmp
INNER JOIN [dbo].[Modules] m ON pmp.[module_id] = m.[module_id]
WHERE pmp.[user_id] = @user_id
    AND m.[module_code] = @module_code
    AND pmp.[is_granted] = 1
    AND (pmp.[expires_at] IS NULL OR pmp.[expires_at] > GETUTCDATE());

-- ============================================================================
-- SCAN QUERIES
-- ============================================================================

-- Get user's scan history with parameters summary
SELECT 
    s.[scan_id],
    s.[scan_date],
    s.[overall_skin_score],
    s.[scan_status],
    s.[is_trackable],
    COUNT(sp.[parameter_id]) AS parameter_count,
    AVG(sp.[parameter_value]) AS avg_parameter_value
FROM [dbo].[Scans] s
LEFT JOIN [dbo].[ScanParameters] sp ON s.[scan_id] = sp.[scan_id]
WHERE s.[user_id] = @user_id
    AND s.[scan_status] = 'completed'
GROUP BY s.[scan_id], s.[scan_date], s.[overall_skin_score], s.[scan_status], s.[is_trackable]
ORDER BY s.[scan_date] DESC;

-- Get latest scan with all parameters
SELECT 
    s.[scan_id],
    s.[scan_date],
    s.[overall_skin_score],
    sp.[parameter_name],
    sp.[parameter_value],
    sp.[severity_level],
    sp.[recommendations_text]
FROM [dbo].[Scans] s
INNER JOIN [dbo].[ScanParameters] sp ON s.[scan_id] = sp.[scan_id]
WHERE s.[user_id] = @user_id
    AND s.[scan_id] = (
        SELECT TOP 1 [scan_id]
        FROM [dbo].[Scans]
        WHERE [user_id] = @user_id
            AND [scan_status] = 'completed'
        ORDER BY [scan_date] DESC
    )
ORDER BY sp.[parameter_name];

-- Get trackable scan with progress
SELECT 
    tss.[tracking_id],
    tss.[tracking_name],
    tss.[tracking_goal],
    tss.[progress_percentage],
    tss.[current_streak_days],
    tss.[total_scans_in_tracking],
    tss.[is_active],
    s.[scan_id],
    s.[scan_date],
    s.[overall_skin_score]
FROM [dbo].[TrackableSkinScans] tss
INNER JOIN [dbo].[Scans] s ON tss.[scan_id] = s.[scan_id]
WHERE tss.[user_id] = @user_id
    AND tss.[is_active] = 1
ORDER BY s.[scan_date] DESC;

-- Compare two scans
SELECT 
    sp1.[parameter_name],
    sp1.[parameter_value] AS earlier_value,
    sp2.[parameter_value] AS later_value,
    sp2.[parameter_value] - sp1.[parameter_value] AS change_value,
    CASE 
        WHEN sp2.[parameter_value] > sp1.[parameter_value] THEN 'improving'
        WHEN sp2.[parameter_value] < sp1.[parameter_value] THEN 'declining'
        ELSE 'stable'
    END AS trend
FROM [dbo].[ScanParameters] sp1
INNER JOIN [dbo].[ScanParameters] sp2 
    ON sp1.[parameter_name] = sp2.[parameter_name]
    AND sp1.[scan_id] = @earlier_scan_id
    AND sp2.[scan_id] = @later_scan_id
ORDER BY ABS(sp2.[parameter_value] - sp1.[parameter_value]) DESC;

-- ============================================================================
-- PRODUCT QUERIES
-- ============================================================================

-- Get products by category with filters
SELECT 
    p.[product_id],
    p.[product_name],
    b.[brand_name],
    c.[category_name],
    p.[price],
    p.[rating_average],
    p.[rating_count],
    p.[image_url]
FROM [dbo].[Products] p
INNER JOIN [dbo].[Brands] b ON p.[brand_id] = b.[brand_id]
INNER JOIN [dbo].[Categories] c ON p.[category_id] = c.[category_id]
WHERE p.[is_active] = 1
    AND (@category_id IS NULL OR p.[category_id] = @category_id)
    AND (@brand_id IS NULL OR p.[brand_id] = @brand_id)
    AND (@min_price IS NULL OR p.[price] >= @min_price)
    AND (@max_price IS NULL OR p.[price] <= @max_price)
    AND (
        @skin_type IS NULL OR 
        EXISTS (
            SELECT 1 
            FROM [dbo].[ProductAttributes] pa 
            WHERE pa.[product_id] = p.[product_id] 
                AND pa.[attribute_type] = 'skin_type' 
                AND (pa.[attribute_value] = @skin_type OR pa.[attribute_value] = 'all')
        )
    )
ORDER BY 
    CASE WHEN @sort_by = 'rating' THEN p.[rating_average] END DESC,
    CASE WHEN @sort_by = 'price_low' THEN p.[price] END ASC,
    CASE WHEN @sort_by = 'price_high' THEN p.[price] END DESC,
    p.[product_name] ASC;

-- Get product recommendations for user based on scan
SELECT 
    pr.[recommendation_id],
    pr.[product_id],
    p.[product_name],
    b.[brand_name],
    p.[price],
    p.[rating_average],
    pr.[recommendation_reason],
    pr.[match_score],
    pr.[priority]
FROM [dbo].[ProductRecommendations] pr
INNER JOIN [dbo].[Products] p ON pr.[product_id] = p.[product_id]
INNER JOIN [dbo].[Brands] b ON p.[brand_id] = b.[brand_id]
WHERE pr.[user_id] = @user_id
    AND pr.[scan_id] = @scan_id
    AND (pr.[expires_at] IS NULL OR pr.[expires_at] > GETUTCDATE())
    AND pr.[clicked] = 0
    AND p.[is_active] = 1
ORDER BY pr.[priority] ASC, pr.[match_score] DESC;

-- ============================================================================
-- ROUTINE QUERIES
-- ============================================================================

-- Get user's active routines with steps
SELECT 
    r.[routine_id],
    r.[routine_name],
    r.[routine_time],
    rs.[step_id],
    rs.[step_order],
    rs.[step_name],
    rs.[product_id],
    p.[product_name],
    rs.[custom_product_name],
    rs.[duration_seconds]
FROM [dbo].[Routines] r
LEFT JOIN [dbo].[RoutineSteps] rs ON r.[routine_id] = rs.[routine_id]
LEFT JOIN [dbo].[Products] p ON rs.[product_id] = p.[product_id]
WHERE r.[user_id] = @user_id
    AND r.[is_active] = 1
ORDER BY r.[routine_time], rs.[step_order];

-- Get routine completion statistics
SELECT 
    r.[routine_id],
    r.[routine_name],
    COUNT(rc.[completion_id]) AS total_completions,
    COUNT(DISTINCT CAST(rc.[completion_date] AS DATE)) AS unique_days,
    AVG(rc.[actual_duration_minutes]) AS avg_duration_minutes,
    MAX(rs.[current_streak_days]) AS current_streak,
    MAX(rs.[longest_streak_days]) AS longest_streak
FROM [dbo].[Routines] r
LEFT JOIN [dbo].[RoutineCompletions] rc ON r.[routine_id] = rc.[routine_id]
LEFT JOIN [dbo].[RoutineStreaks] rs ON r.[routine_id] = rs.[routine_id] AND r.[user_id] = rs.[user_id]
WHERE r.[user_id] = @user_id
    AND r.[is_active] = 1
GROUP BY r.[routine_id], r.[routine_name];

-- ============================================================================
-- COMMUNITY QUERIES
-- ============================================================================

-- Get community feed (approved posts)
SELECT 
    cp.[post_id],
    cp.[author_id],
    cp.[author_type],
    cp.[post_type],
    cp.[content_text],
    cp.[media_urls],
    cp.[like_count],
    cp.[comment_count],
    cp.[view_count],
    cp.[created_at],
    CASE 
        WHEN cp.[author_type] = 'user' THEN u.[display_name]
        WHEN cp.[author_type] = 'influencer' THEN i.[display_name]
        ELSE 'Unknown'
    END AS author_name,
    CASE 
        WHEN cp.[author_type] = 'influencer' THEN i.[profile_image_url]
        WHEN cp.[author_type] = 'user' THEN u.[avatar_url]
        ELSE NULL
    END AS author_avatar
FROM [dbo].[CommunityPosts] cp
LEFT JOIN [dbo].[Users] u ON cp.[author_id] = u.[user_id] AND cp.[author_type] = 'user'
LEFT JOIN [dbo].[Influencers] i ON cp.[author_id] = i.[influencer_id] AND cp.[author_type] = 'influencer'
WHERE cp.[moderation_status] = 'approved'
    AND cp.[is_pinned] = 0
ORDER BY cp.[created_at] DESC
OFFSET @offset ROWS FETCH NEXT @page_size ROWS ONLY;

-- Get post with comments
SELECT 
    cp.[post_id],
    cp.[content_text],
    cp.[like_count],
    pc.[comment_id],
    pc.[comment_text],
    pc.[like_count] AS comment_likes,
    pc.[created_at] AS comment_date,
    u.[display_name] AS commenter_name,
    u.[avatar_url] AS commenter_avatar
FROM [dbo].[CommunityPosts] cp
LEFT JOIN [dbo].[PostComments] pc ON cp.[post_id] = pc.[post_id] AND pc.[is_deleted] = 0 AND pc.[moderation_status] = 'approved'
LEFT JOIN [dbo].[Users] u ON pc.[user_id] = u.[user_id]
WHERE cp.[post_id] = @post_id
ORDER BY pc.[created_at] ASC;

-- ============================================================================
-- NOTIFICATION QUERIES
-- ============================================================================

-- Get unread notifications for user
SELECT 
    [notification_id],
    [notification_type],
    [title],
    [message],
    [action_url],
    [priority],
    [sent_at]
FROM [dbo].[Notifications]
WHERE [user_id] = @user_id
    AND [is_read] = 0
ORDER BY 
    CASE [priority]
        WHEN 'urgent' THEN 1
        WHEN 'high' THEN 2
        WHEN 'medium' THEN 3
        WHEN 'low' THEN 4
    END,
    [sent_at] DESC;

-- ============================================================================
-- ADMIN QUERIES
-- ============================================================================

-- Get moderation queue
SELECT 
    cmq.[queue_id],
    cmq.[content_type],
    cmq.[content_id],
    cmq.[flagged_reason],
    cmq.[confidence_score],
    cmq.[status],
    cmq.[created_at],
    CASE cmq.[content_type]
        WHEN 'post' THEN cp.[content_text]
        WHEN 'comment' THEN pc.[comment_text]
        WHEN 'review' THEN pr.[review_text]
    END AS content_preview
FROM [dbo].[ContentModerationQueue] cmq
LEFT JOIN [dbo].[CommunityPosts] cp ON cmq.[content_id] = cp.[post_id] AND cmq.[content_type] = 'post'
LEFT JOIN [dbo].[PostComments] pc ON cmq.[content_id] = pc.[comment_id] AND cmq.[content_type] = 'comment'
LEFT JOIN [dbo].[ProductReviews] pr ON cmq.[content_id] = pr.[review_id] AND cmq.[content_type] = 'review'
WHERE cmq.[status] = 'pending'
ORDER BY cmq.[confidence_score] DESC, cmq.[created_at] ASC;

-- Get user activity summary (admin dashboard)
SELECT 
    COUNT(DISTINCT u.[user_id]) AS total_users,
    COUNT(DISTINCT CASE WHEN u.[role] = 'member' THEN u.[user_id] END) AS member_count,
    COUNT(DISTINCT CASE WHEN u.[role] = 'pro' THEN u.[user_id] END) AS pro_count,
    COUNT(DISTINCT s.[scan_id]) AS total_scans,
    COUNT(DISTINCT cp.[post_id]) AS total_posts,
    COUNT(DISTINCT pr.[review_id]) AS total_reviews
FROM [dbo].[Users] u
LEFT JOIN [dbo].[Scans] s ON u.[user_id] = s.[user_id]
LEFT JOIN [dbo].[CommunityPosts] cp ON u.[user_id] = cp.[author_id]
LEFT JOIN [dbo].[ProductReviews] pr ON u.[user_id] = pr.[user_id]
WHERE u.[created_at] >= DATEADD(DAY, -30, GETUTCDATE());

