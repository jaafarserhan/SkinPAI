-- Create remaining tables that may have failed during initial schema execution
-- This script handles errors gracefully and continues

SET NOCOUNT ON;

-- Product Attributes
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'ProductAttributes')
BEGIN
    CREATE TABLE [dbo].[ProductAttributes] (
        [attribute_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
        [product_id] UNIQUEIDENTIFIER NOT NULL,
        [attribute_type] NVARCHAR(50) NOT NULL CHECK ([attribute_type] IN ('skin_type', 'skin_concern', 'ingredient', 'tag', 'age_range')),
        [attribute_value] NVARCHAR(100) NOT NULL,
        [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        CONSTRAINT [FK_ProductAttributes_Products] FOREIGN KEY ([product_id]) REFERENCES [dbo].[Products]([product_id]) ON DELETE CASCADE,
        CONSTRAINT [UQ_ProductAttributes_ProductTypeValue] UNIQUE ([product_id], [attribute_type], [attribute_value])
    );
    PRINT 'ProductAttributes created';
END

-- Product Reviews
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'ProductReviews')
BEGIN
    CREATE TABLE [dbo].[ProductReviews] (
        [review_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
        [product_id] UNIQUEIDENTIFIER NOT NULL,
        [user_id] UNIQUEIDENTIFIER NOT NULL,
        [rating] INT NOT NULL CHECK ([rating] >= 1 AND [rating] <= 5),
        [review_text] NVARCHAR(MAX) NULL,
        [skin_type] NVARCHAR(20) NULL,
        [verified_purchase] BIT NOT NULL DEFAULT 0,
        [helpful_count] INT NOT NULL DEFAULT 0,
        [images] NVARCHAR(MAX) NULL,
        [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        [is_moderated] BIT NOT NULL DEFAULT 0,
        [moderation_status] NVARCHAR(20) NOT NULL DEFAULT 'pending' CHECK ([moderation_status] IN ('pending', 'approved', 'rejected', 'flagged')),
        CONSTRAINT [FK_ProductReviews_Products] FOREIGN KEY ([product_id]) REFERENCES [dbo].[Products]([product_id]) ON DELETE CASCADE,
        CONSTRAINT [FK_ProductReviews_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE CASCADE,
        CONSTRAINT [UQ_ProductReviews_UserProduct] UNIQUE ([user_id], [product_id])
    );
    PRINT 'ProductReviews created';
END

-- Bundles
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'Bundles')
BEGIN
    CREATE TABLE [dbo].[Bundles] (
        [bundle_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
        [bundle_name] NVARCHAR(200) NOT NULL,
        [description] NVARCHAR(MAX) NULL,
        [brand_id] UNIQUEIDENTIFIER NULL,
        [bundle_type] NVARCHAR(20) NOT NULL CHECK ([bundle_type] IN ('single_brand', 'multi_brand', 'routine_based', 'concern_based')),
        [image_url] NVARCHAR(500) NULL,
        [original_price] DECIMAL(10,2) NOT NULL,
        [bundle_price] DECIMAL(10,2) NOT NULL,
        [discount_percentage] INT NOT NULL,
        [external_purchase_url] NVARCHAR(500) NULL,
        [is_active] BIT NOT NULL DEFAULT 1,
        [display_order] INT NOT NULL DEFAULT 0,
        [target_concerns] NVARCHAR(MAX) NULL,
        [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        CONSTRAINT [FK_Bundles_Brands] FOREIGN KEY ([brand_id]) REFERENCES [dbo].[Brands]([brand_id])
    );
    PRINT 'Bundles created';
END

-- Bundle Products
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'BundleProducts')
BEGIN
    CREATE TABLE [dbo].[BundleProducts] (
        [bundle_product_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
        [bundle_id] UNIQUEIDENTIFIER NOT NULL,
        [product_id] UNIQUEIDENTIFIER NOT NULL,
        [quantity] INT NOT NULL DEFAULT 1,
        [display_order] INT NOT NULL DEFAULT 0,
        [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        CONSTRAINT [FK_BundleProducts_Bundles] FOREIGN KEY ([bundle_id]) REFERENCES [dbo].[Bundles]([bundle_id]) ON DELETE CASCADE,
        CONSTRAINT [FK_BundleProducts_Products] FOREIGN KEY ([product_id]) REFERENCES [dbo].[Products]([product_id]) ON DELETE CASCADE,
        CONSTRAINT [UQ_BundleProducts_BundleProduct] UNIQUE ([bundle_id], [product_id])
    );
    PRINT 'BundleProducts created';
END

-- Influencers
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'Influencers')
BEGIN
    CREATE TABLE [dbo].[Influencers] (
        [influencer_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
        [user_id] UNIQUEIDENTIFIER NULL,
        [brand_id] UNIQUEIDENTIFIER NULL,
        [account_type] NVARCHAR(20) NOT NULL CHECK ([account_type] IN ('influencer', 'brand', 'expert', 'dermatologist')),
        [display_name] NVARCHAR(100) NOT NULL,
        [bio] NVARCHAR(500) NULL,
        [profile_image_url] NVARCHAR(500) NULL,
        [follower_count] INT NOT NULL DEFAULT 0,
        [verification_badge] BIT NOT NULL DEFAULT 0,
        [social_links] NVARCHAR(MAX) NULL,
        [specialty] NVARCHAR(100) NULL,
        [is_active] BIT NOT NULL DEFAULT 1,
        [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        CONSTRAINT [FK_Influencers_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE SET NULL,
        CONSTRAINT [FK_Influencers_Brands] FOREIGN KEY ([brand_id]) REFERENCES [dbo].[Brands]([brand_id]) ON DELETE SET NULL
    );
    PRINT 'Influencers created';
END

-- Community Posts
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'CommunityPosts')
BEGIN
    CREATE TABLE [dbo].[CommunityPosts] (
        [post_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
        [author_id] UNIQUEIDENTIFIER NOT NULL,
        [author_type] NVARCHAR(20) NOT NULL CHECK ([author_type] IN ('user', 'influencer', 'brand')),
        [post_type] NVARCHAR(30) NOT NULL CHECK ([post_type] IN ('routine_share', 'product_review', 'before_after', 'tip', 'question', 'achievement')),
        [content_text] NVARCHAR(MAX) NULL,
        [media_urls] NVARCHAR(MAX) NULL,
        [related_products] NVARCHAR(MAX) NULL,
        [related_scan_id] UNIQUEIDENTIFIER NULL,
        [like_count] INT NOT NULL DEFAULT 0,
        [comment_count] INT NOT NULL DEFAULT 0,
        [share_count] INT NOT NULL DEFAULT 0,
        [view_count] INT NOT NULL DEFAULT 0,
        [is_pinned] BIT NOT NULL DEFAULT 0,
        [is_featured] BIT NOT NULL DEFAULT 0,
        [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        [moderation_status] NVARCHAR(20) NOT NULL DEFAULT 'pending' CHECK ([moderation_status] IN ('pending', 'approved', 'rejected', 'flagged', 'hidden')),
        CONSTRAINT [FK_CommunityPosts_Scans] FOREIGN KEY ([related_scan_id]) REFERENCES [dbo].[Scans]([scan_id]) ON DELETE SET NULL
    );
    PRINT 'CommunityPosts created';
END

-- Post Comments
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'PostComments')
BEGIN
    CREATE TABLE [dbo].[PostComments] (
        [comment_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
        [post_id] UNIQUEIDENTIFIER NOT NULL,
        [user_id] UNIQUEIDENTIFIER NOT NULL,
        [parent_comment_id] UNIQUEIDENTIFIER NULL,
        [comment_text] NVARCHAR(MAX) NOT NULL,
        [like_count] INT NOT NULL DEFAULT 0,
        [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        [is_deleted] BIT NOT NULL DEFAULT 0,
        [moderation_status] NVARCHAR(20) NOT NULL DEFAULT 'pending' CHECK ([moderation_status] IN ('pending', 'approved', 'rejected', 'flagged')),
        CONSTRAINT [FK_PostComments_Posts] FOREIGN KEY ([post_id]) REFERENCES [dbo].[CommunityPosts]([post_id]) ON DELETE CASCADE,
        CONSTRAINT [FK_PostComments_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE CASCADE,
        CONSTRAINT [FK_PostComments_Parent] FOREIGN KEY ([parent_comment_id]) REFERENCES [dbo].[PostComments]([comment_id])
    );
    PRINT 'PostComments created';
END

-- Post Likes
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'PostLikes')
BEGIN
    CREATE TABLE [dbo].[PostLikes] (
        [like_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
        [post_id] UNIQUEIDENTIFIER NOT NULL,
        [user_id] UNIQUEIDENTIFIER NOT NULL,
        [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        CONSTRAINT [FK_PostLikes_Posts] FOREIGN KEY ([post_id]) REFERENCES [dbo].[CommunityPosts]([post_id]) ON DELETE CASCADE,
        CONSTRAINT [FK_PostLikes_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE CASCADE,
        CONSTRAINT [UQ_PostLikes_PostUser] UNIQUE ([post_id], [user_id])
    );
    PRINT 'PostLikes created';
END

-- Comment Likes
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'CommentLikes')
BEGIN
    CREATE TABLE [dbo].[CommentLikes] (
        [like_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
        [comment_id] UNIQUEIDENTIFIER NOT NULL,
        [user_id] UNIQUEIDENTIFIER NOT NULL,
        [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        CONSTRAINT [FK_CommentLikes_Comments] FOREIGN KEY ([comment_id]) REFERENCES [dbo].[PostComments]([comment_id]) ON DELETE CASCADE,
        CONSTRAINT [FK_CommentLikes_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE NO ACTION,
        CONSTRAINT [UQ_CommentLikes_CommentUser] UNIQUE ([comment_id], [user_id])
    );
    PRINT 'CommentLikes created';
END

-- Follows
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'Follows')
BEGIN
    CREATE TABLE [dbo].[Follows] (
        [follow_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
        [follower_user_id] UNIQUEIDENTIFIER NOT NULL,
        [following_id] UNIQUEIDENTIFIER NOT NULL,
        [following_type] NVARCHAR(20) NOT NULL CHECK ([following_type] IN ('influencer', 'brand', 'user')),
        [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        CONSTRAINT [FK_Follows_Follower] FOREIGN KEY ([follower_user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE CASCADE,
        CONSTRAINT [UQ_Follows_FollowerFollowing] UNIQUE ([follower_user_id], [following_id], [following_type])
    );
    PRINT 'Follows created';
END

-- Routines
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'Routines')
BEGIN
    CREATE TABLE [dbo].[Routines] (
        [routine_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
        [user_id] UNIQUEIDENTIFIER NOT NULL,
        [routine_name] NVARCHAR(100) NOT NULL,
        [routine_time] NVARCHAR(20) NOT NULL CHECK ([routine_time] IN ('morning', 'evening', 'custom')),
        [is_active] BIT NOT NULL DEFAULT 1,
        [is_default] BIT NOT NULL DEFAULT 0,
        [estimated_duration_minutes] INT NULL,
        [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        CONSTRAINT [FK_Routines_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE CASCADE
    );
    PRINT 'Routines created';
END

-- Routine Steps
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'RoutineSteps')
BEGIN
    CREATE TABLE [dbo].[RoutineSteps] (
        [step_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
        [routine_id] UNIQUEIDENTIFIER NOT NULL,
        [step_order] INT NOT NULL,
        [step_name] NVARCHAR(100) NOT NULL,
        [product_id] UNIQUEIDENTIFIER NULL,
        [custom_product_name] NVARCHAR(200) NULL,
        [notes] NVARCHAR(MAX) NULL,
        [duration_seconds] INT NULL,
        [is_optional] BIT NOT NULL DEFAULT 0,
        [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        CONSTRAINT [FK_RoutineSteps_Routines] FOREIGN KEY ([routine_id]) REFERENCES [dbo].[Routines]([routine_id]) ON DELETE CASCADE,
        CONSTRAINT [FK_RoutineSteps_Products] FOREIGN KEY ([product_id]) REFERENCES [dbo].[Products]([product_id]) ON DELETE SET NULL
    );
    PRINT 'RoutineSteps created';
END

-- Routine Completions
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'RoutineCompletions')
BEGIN
    CREATE TABLE [dbo].[RoutineCompletions] (
        [completion_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
        [routine_id] UNIQUEIDENTIFIER NOT NULL,
        [user_id] UNIQUEIDENTIFIER NOT NULL,
        [completed_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        [completion_date] DATE NOT NULL,
        [skipped_steps] NVARCHAR(MAX) NULL,
        [actual_duration_minutes] INT NULL,
        [notes] NVARCHAR(MAX) NULL,
        [mood_rating] INT NULL CHECK ([mood_rating] >= 1 AND [mood_rating] <= 5),
        [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        CONSTRAINT [FK_RoutineCompletions_Routines] FOREIGN KEY ([routine_id]) REFERENCES [dbo].[Routines]([routine_id]) ON DELETE CASCADE,
        CONSTRAINT [FK_RoutineCompletions_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE NO ACTION,
        CONSTRAINT [UQ_RoutineCompletions_RoutineUserDate] UNIQUE ([routine_id], [user_id], [completion_date])
    );
    PRINT 'RoutineCompletions created';
END

-- Routine Streaks
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'RoutineStreaks')
BEGIN
    CREATE TABLE [dbo].[RoutineStreaks] (
        [streak_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
        [user_id] UNIQUEIDENTIFIER NOT NULL,
        [routine_id] UNIQUEIDENTIFIER NOT NULL,
        [current_streak_days] INT NOT NULL DEFAULT 0,
        [longest_streak_days] INT NOT NULL DEFAULT 0,
        [last_completion_date] DATE NULL,
        [streak_start_date] DATE NULL,
        [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        CONSTRAINT [FK_RoutineStreaks_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_RoutineStreaks_Routines] FOREIGN KEY ([routine_id]) REFERENCES [dbo].[Routines]([routine_id]) ON DELETE CASCADE,
        CONSTRAINT [UQ_RoutineStreaks_UserRoutine] UNIQUE ([user_id], [routine_id])
    );
    PRINT 'RoutineStreaks created';
END

-- Notifications
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'Notifications')
BEGIN
    CREATE TABLE [dbo].[Notifications] (
        [notification_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
        [user_id] UNIQUEIDENTIFIER NOT NULL,
        [notification_type] NVARCHAR(50) NOT NULL CHECK ([notification_type] IN ('routine_reminder', 'scan_reminder', 'community_activity', 'product_recommendation', 'system_alert', 'tracking_milestone', 'streak_achievement', 'new_follower', 'comment_reply', 'post_like', 'subscription_expiring')),
        [title] NVARCHAR(200) NOT NULL,
        [message] NVARCHAR(MAX) NOT NULL,
        [action_url] NVARCHAR(500) NULL,
        [is_read] BIT NOT NULL DEFAULT 0,
        [sent_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        [read_at] DATETIME2 NULL,
        [priority] NVARCHAR(20) NOT NULL DEFAULT 'medium' CHECK ([priority] IN ('low', 'medium', 'high', 'urgent')),
        [metadata] NVARCHAR(MAX) NULL,
        CONSTRAINT [FK_Notifications_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE CASCADE
    );
    PRINT 'Notifications created';
END

-- Notification Preferences
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'NotificationPreferences')
BEGIN
    CREATE TABLE [dbo].[NotificationPreferences] (
        [preference_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
        [user_id] UNIQUEIDENTIFIER NOT NULL UNIQUE,
        [routine_reminders_enabled] BIT NOT NULL DEFAULT 1,
        [routine_reminder_times] NVARCHAR(MAX) NULL,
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
    PRINT 'NotificationPreferences created';
END

-- Scheduled Reminders
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'ScheduledReminders')
BEGIN
    CREATE TABLE [dbo].[ScheduledReminders] (
        [reminder_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
        [user_id] UNIQUEIDENTIFIER NOT NULL,
        [reminder_type] NVARCHAR(30) NOT NULL CHECK ([reminder_type] IN ('morning_routine', 'evening_routine', 'weekly_scan', 'tracking_scan', 'product_application', 'custom')),
        [scheduled_time] TIME NOT NULL,
        [days_of_week] NVARCHAR(MAX) NULL,
        [is_active] BIT NOT NULL DEFAULT 1,
        [timezone] NVARCHAR(50) NOT NULL DEFAULT 'UTC',
        [last_sent_at] DATETIME2 NULL,
        [next_send_at] DATETIME2 NULL,
        [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        CONSTRAINT [FK_ScheduledReminders_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE CASCADE
    );
    PRINT 'ScheduledReminders created';
END

-- Product Recommendations
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'ProductRecommendations')
BEGIN
    CREATE TABLE [dbo].[ProductRecommendations] (
        [recommendation_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
        [user_id] UNIQUEIDENTIFIER NOT NULL,
        [scan_id] UNIQUEIDENTIFIER NULL,
        [product_id] UNIQUEIDENTIFIER NOT NULL,
        [recommendation_reason] NVARCHAR(500) NULL,
        [match_score] DECIMAL(5,2) NOT NULL CHECK ([match_score] >= 0 AND [match_score] <= 100),
        [priority] INT NOT NULL DEFAULT 0,
        [recommendation_type] NVARCHAR(30) NULL CHECK ([recommendation_type] IN ('scan_based', 'profile_based', 'trending', 'similar_users', 'bundle_suggestion')),
        [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        [expires_at] DATETIME2 NULL,
        [clicked] BIT NOT NULL DEFAULT 0,
        [clicked_at] DATETIME2 NULL,
        [purchased] BIT NOT NULL DEFAULT 0,
        [purchased_at] DATETIME2 NULL,
        CONSTRAINT [FK_ProductRecommendations_Users] FOREIGN KEY ([user_id]) REFERENCES [dbo].[Users]([user_id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_ProductRecommendations_Scans] FOREIGN KEY ([scan_id]) REFERENCES [dbo].[Scans]([scan_id]) ON DELETE SET NULL,
        CONSTRAINT [FK_ProductRecommendations_Products] FOREIGN KEY ([product_id]) REFERENCES [dbo].[Products]([product_id]) ON DELETE CASCADE
    );
    PRINT 'ProductRecommendations created';
END

-- Recommendation Rules
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'RecommendationRules')
BEGIN
    CREATE TABLE [dbo].[RecommendationRules] (
        [rule_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
        [concern_type] NVARCHAR(50) NOT NULL,
        [severity_threshold] DECIMAL(5,2) NULL,
        [recommended_category_id] UNIQUEIDENTIFIER NULL,
        [recommended_ingredients] NVARCHAR(MAX) NULL,
        [avoid_ingredients] NVARCHAR(MAX) NULL,
        [priority_weight] INT NOT NULL DEFAULT 1,
        [is_active] BIT NOT NULL DEFAULT 1,
        [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        [updated_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        CONSTRAINT [FK_RecommendationRules_Categories] FOREIGN KEY ([recommended_category_id]) REFERENCES [dbo].[Categories]([category_id])
    );
    PRINT 'RecommendationRules created';
END

-- Admin Logs
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'AdminLogs')
BEGIN
    CREATE TABLE [dbo].[AdminLogs] (
        [log_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
        [admin_user_id] UNIQUEIDENTIFIER NOT NULL,
        [action_type] NVARCHAR(50) NOT NULL CHECK ([action_type] IN ('content_approved', 'content_rejected', 'user_banned', 'user_unbanned', 'product_edited', 'product_deleted', 'bundle_created', 'influencer_verified', 'permission_granted', 'permission_revoked', 'subscription_modified')),
        [target_entity_type] NVARCHAR(50) NOT NULL,
        [target_entity_id] UNIQUEIDENTIFIER NULL,
        [action_details] NVARCHAR(MAX) NULL,
        [ip_address] NVARCHAR(50) NULL,
        [user_agent] NVARCHAR(500) NULL,
        [timestamp] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        CONSTRAINT [FK_AdminLogs_Users] FOREIGN KEY ([admin_user_id]) REFERENCES [dbo].[Users]([user_id])
    );
    PRINT 'AdminLogs created';
END

-- Reported Content
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'ReportedContent')
BEGIN
    CREATE TABLE [dbo].[ReportedContent] (
        [report_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
        [reporter_user_id] UNIQUEIDENTIFIER NOT NULL,
        [reported_entity_type] NVARCHAR(30) NOT NULL CHECK ([reported_entity_type] IN ('post', 'comment', 'review', 'user', 'influencer')),
        [reported_entity_id] UNIQUEIDENTIFIER NOT NULL,
        [report_reason] NVARCHAR(30) NOT NULL CHECK ([report_reason] IN ('spam', 'inappropriate', 'harassment', 'misinformation', 'copyright', 'fake_review', 'other')),
        [report_details] NVARCHAR(MAX) NULL,
        [status] NVARCHAR(20) NOT NULL DEFAULT 'pending' CHECK ([status] IN ('pending', 'reviewing', 'resolved', 'dismissed')),
        [assigned_admin_id] UNIQUEIDENTIFIER NULL,
        [resolution_notes] NVARCHAR(MAX) NULL,
        [resolved_at] DATETIME2 NULL,
        [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        CONSTRAINT [FK_ReportedContent_Reporter] FOREIGN KEY ([reporter_user_id]) REFERENCES [dbo].[Users]([user_id]),
        CONSTRAINT [FK_ReportedContent_Admin] FOREIGN KEY ([assigned_admin_id]) REFERENCES [dbo].[Users]([user_id])
    );
    PRINT 'ReportedContent created';
END

-- Content Moderation Queue
IF NOT EXISTS (SELECT 1 FROM sys.tables WHERE name = 'ContentModerationQueue')
BEGIN
    CREATE TABLE [dbo].[ContentModerationQueue] (
        [queue_id] UNIQUEIDENTIFIER PRIMARY KEY DEFAULT NEWID(),
        [content_type] NVARCHAR(30) NOT NULL CHECK ([content_type] IN ('post', 'comment', 'review')),
        [content_id] UNIQUEIDENTIFIER NOT NULL,
        [flagged_reason] NVARCHAR(200) NOT NULL,
        [confidence_score] DECIMAL(3,2) NULL CHECK ([confidence_score] >= 0 AND [confidence_score] <= 1),
        [status] NVARCHAR(20) NOT NULL DEFAULT 'pending' CHECK ([status] IN ('pending', 'approved', 'rejected', 'escalated')),
        [reviewed_by] UNIQUEIDENTIFIER NULL,
        [reviewed_at] DATETIME2 NULL,
        [review_notes] NVARCHAR(MAX) NULL,
        [created_at] DATETIME2 NOT NULL DEFAULT GETUTCDATE(),
        CONSTRAINT [FK_ContentModerationQueue_Admin] FOREIGN KEY ([reviewed_by]) REFERENCES [dbo].[Users]([user_id])
    );
    PRINT 'ContentModerationQueue created';
END

PRINT 'All remaining tables creation completed!';

