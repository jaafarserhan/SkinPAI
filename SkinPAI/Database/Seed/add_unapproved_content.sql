-- =============================================
-- Add More Unapproved Content for Moderation Testing
-- =============================================
-- This script adds more posts, comments, reviews, and other content
-- with various moderation statuses for comprehensive testing
-- =============================================

USE [SkinPAI];
GO

-- Get existing IDs
DECLARE @UserId1 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'member1@example.com');
DECLARE @UserId2 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'member2@example.com');
DECLARE @UserId3 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'pro1@example.com');
DECLARE @UserId5 UNIQUEIDENTIFIER = (SELECT TOP 1 [user_id] FROM [dbo].[Users] WHERE [email] = 'member3@example.com');
DECLARE @ProductId1 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'CeraVe Foaming Facial Cleanser');
DECLARE @ProductId2 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'La Roche-Posay Toleriane Double Repair Moisturizer');
DECLARE @ProductId3 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'The Ordinary Niacinamide 10% + Zinc 1%');
DECLARE @ProductId4 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'Paula''s Choice 1% Retinol Treatment');
DECLARE @ProductId5 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'Neutrogena Ultra Sheer Dry-Touch Sunscreen SPF 55');
DECLARE @ProductId6 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'Kiehl''s Creamy Eye Treatment with Avocado');
DECLARE @ProductId7 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'CeraVe Hydrating Facial Cleanser');
DECLARE @ProductId8 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'The Ordinary Hyaluronic Acid 2% + B5');
DECLARE @ProductId9 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'La Roche-Posay Anthelios Mineral Sunscreen SPF 50');
DECLARE @ProductId10 UNIQUEIDENTIFIER = (SELECT TOP 1 [product_id] FROM [dbo].[Products] WHERE [product_name] = 'Paula''s Choice 2% BHA Liquid Exfoliant');

-- =============================================
-- ADD MORE COMMUNITY POSTS (Various Statuses)
-- =============================================
DECLARE @PostId4 UNIQUEIDENTIFIER = NEWID();
DECLARE @PostId5 UNIQUEIDENTIFIER = NEWID();
DECLARE @PostId6 UNIQUEIDENTIFIER = NEWID();
DECLARE @PostId7 UNIQUEIDENTIFIER = NEWID();
DECLARE @PostId8 UNIQUEIDENTIFIER = NEWID();
DECLARE @PostId9 UNIQUEIDENTIFIER = NEWID();
DECLARE @PostId10 UNIQUEIDENTIFIER = NEWID();
DECLARE @PostId11 UNIQUEIDENTIFIER = NEWID();
DECLARE @PostId12 UNIQUEIDENTIFIER = NEWID();
DECLARE @PostId13 UNIQUEIDENTIFIER = NEWID();
DECLARE @PostId14 UNIQUEIDENTIFIER = NEWID();
DECLARE @PostId15 UNIQUEIDENTIFIER = NEWID();

IF @UserId1 IS NOT NULL AND NOT EXISTS (SELECT 1 FROM [dbo].[CommunityPosts] WHERE [post_id] = @PostId4)
BEGIN
    INSERT INTO [dbo].[CommunityPosts] ([post_id], [author_id], [author_type], [post_type], [content_text], [media_urls], [related_products], [related_scan_id], [like_count], [comment_count], [share_count], [is_pinned], [moderation_status], [created_at], [updated_at])
    VALUES 
        -- Pending Posts
        (@PostId4, @UserId1, 'user', 'routine_share', 'Just started using this amazing new routine! My skin feels so smooth. Check out my before and after photos! #skincare #routine', 
         '["https://via.placeholder.com/400", "https://via.placeholder.com/400"]', 
         CONVERT(NVARCHAR(MAX), (SELECT @ProductId1 AS product_id, @ProductId3 AS product_id2 FOR JSON PATH)), 
         NULL, 12, 3, 2, 0, 'pending', DATEADD(hour, -2, GETUTCDATE()), GETUTCDATE()),
        
        (@PostId5, @UserId2, 'user', 'product_review', 'This product changed my life! I''ve been using it for 2 weeks and my acne is completely gone. Highly recommend to everyone!', 
         '["https://via.placeholder.com/400"]', 
         CONVERT(NVARCHAR(MAX), (SELECT @ProductId3 AS product_id FOR JSON PATH)), 
         NULL, 8, 1, 1, 0, 'pending', DATEADD(hour, -5, GETUTCDATE()), GETUTCDATE()),
        
        (@PostId6, @UserId3, 'user', 'tip', 'Pro tip: Always use sunscreen even on cloudy days! UV rays can still damage your skin. Stay protected! ☀️', 
         NULL, NULL, NULL, 25, 5, 3, 0, 'pending', DATEADD(hour, -1, GETUTCDATE()), GETUTCDATE()),
        
        (@PostId7, @UserId1, 'user', 'before_after', '6 months progress! Can you see the difference? Consistency is key! 💪', 
         '["https://via.placeholder.com/400", "https://via.placeholder.com/400"]', 
         CONVERT(NVARCHAR(MAX), (SELECT @ProductId4 AS product_id, @ProductId2 AS product_id2 FOR JSON PATH)), 
         NULL, 45, 12, 8, 0, 'pending', DATEADD(hour, -3, GETUTCDATE()), GETUTCDATE()),
        
        (@PostId8, @UserId5, 'user', 'question', 'Has anyone tried this product? I''m thinking of buying it but want to know if it works for sensitive skin. Any advice?', 
         NULL, 
         CONVERT(NVARCHAR(MAX), (SELECT @ProductId2 AS product_id FOR JSON PATH)), 
         NULL, 3, 8, 0, 0, 'pending', DATEADD(hour, -4, GETUTCDATE()), GETUTCDATE()),
        
        -- Rejected Posts
        (@PostId9, @UserId2, 'user', 'routine_share', 'SPAM: Buy now! Limited time offer! Click here for amazing deals!', 
         NULL, NULL, NULL, 0, 0, 0, 0, 'rejected', DATEADD(day, -2, GETUTCDATE()), GETUTCDATE()),
        
        (@PostId10, @UserId1, 'user', 'tip', 'Inappropriate content that violates community guidelines', 
         NULL, NULL, NULL, 1, 0, 0, 0, 'rejected', DATEADD(day, -3, GETUTCDATE()), GETUTCDATE()),
        
        -- Flagged Posts
        (@PostId11, @UserId3, 'user', 'product_review', 'This product is terrible! Don''t waste your money. It caused me to break out badly.', 
         NULL, 
         CONVERT(NVARCHAR(MAX), (SELECT @ProductId5 AS product_id FOR JSON PATH)), 
         NULL, 2, 1, 0, 0, 'flagged', DATEADD(hour, -6, GETUTCDATE()), GETUTCDATE()),
        
        (@PostId12, @UserId2, 'user', 'before_after', 'Check out my transformation! Link in bio for more details 👉', 
         '["https://via.placeholder.com/400"]', NULL, NULL, 15, 4, 2, 0, 'flagged', DATEADD(hour, -8, GETUTCDATE()), GETUTCDATE()),
        
        -- More Pending Posts
        (@PostId13, @UserId5, 'user', 'routine_share', 'My evening skincare routine: 1. Double cleanse 2. Toner 3. Serum 4. Moisturizer 5. Eye cream. What''s yours?', 
         '["https://via.placeholder.com/400"]', 
         CONVERT(NVARCHAR(MAX), (SELECT @ProductId7 AS product_id, @ProductId8 AS product_id2, @ProductId6 AS product_id3 FOR JSON PATH)), 
         NULL, 18, 7, 4, 0, 'pending', DATEADD(hour, -10, GETUTCDATE()), GETUTCDATE()),
        
        (@PostId14, @UserId1, 'user', 'tip', 'Remember to patch test new products! I learned this the hard way. Always test on a small area first.', 
         NULL, NULL, NULL, 32, 9, 5, 0, 'pending', DATEADD(hour, -12, GETUTCDATE()), GETUTCDATE()),
        
        (@PostId15, @UserId3, 'user', 'product_review', 'Just received my order! Can''t wait to try this. Will update with results soon!', 
         '["https://via.placeholder.com/400"]', 
         CONVERT(NVARCHAR(MAX), (SELECT @ProductId9 AS product_id FOR JSON PATH)), 
         NULL, 5, 2, 1, 0, 'pending', DATEADD(hour, -15, GETUTCDATE()), GETUTCDATE());
END
GO

-- =============================================
-- ADD MORE POST COMMENTS (Various Statuses)
-- =============================================
DECLARE @PostId1 UNIQUEIDENTIFIER = (SELECT TOP 1 [post_id] FROM [dbo].[CommunityPosts] WHERE [post_type] = 'routine_share' ORDER BY [created_at] DESC);
DECLARE @PostId2 UNIQUEIDENTIFIER = (SELECT TOP 1 [post_id] FROM [dbo].[CommunityPosts] WHERE [post_type] = 'before_after' ORDER BY [created_at] DESC);
DECLARE @PostId3 UNIQUEIDENTIFIER = (SELECT TOP 1 [post_id] FROM [dbo].[CommunityPosts] WHERE [post_type] = 'tip' ORDER BY [created_at] DESC);
DECLARE @CommentId1 UNIQUEIDENTIFIER = NEWID();
DECLARE @CommentId2 UNIQUEIDENTIFIER = NEWID();
DECLARE @CommentId3 UNIQUEIDENTIFIER = NEWID();
DECLARE @CommentId4 UNIQUEIDENTIFIER = NEWID();
DECLARE @CommentId5 UNIQUEIDENTIFIER = NEWID();
DECLARE @CommentId6 UNIQUEIDENTIFIER = NEWID();
DECLARE @CommentId7 UNIQUEIDENTIFIER = NEWID();
DECLARE @CommentId8 UNIQUEIDENTIFIER = NEWID();
DECLARE @CommentId9 UNIQUEIDENTIFIER = NEWID();
DECLARE @CommentId10 UNIQUEIDENTIFIER = NEWID();
DECLARE @CommentId11 UNIQUEIDENTIFIER = NEWID();

IF @PostId1 IS NOT NULL AND @PostId2 IS NOT NULL AND @PostId3 IS NOT NULL
BEGIN
    INSERT INTO [dbo].[PostComments] ([comment_id], [post_id], [user_id], [parent_comment_id], [comment_text], [like_count], [is_deleted], [moderation_status], [created_at])
    VALUES 
        -- Pending Comments
        (@CommentId1, @PostId1, @UserId2, NULL, 'This is amazing! I need to try this routine too. Thanks for sharing!', 5, 0, 'pending', DATEADD(hour, -1, GETUTCDATE())),
        (@CommentId2, @PostId1, @UserId3, NULL, 'How long did it take to see results?', 2, 0, 'pending', DATEADD(hour, -2, GETUTCDATE())),
        (@CommentId3, @PostId2, @UserId1, NULL, 'Wow! Such great progress! What products did you use?', 8, 0, 'pending', DATEADD(hour, -3, GETUTCDATE())),
        (@CommentId4, @PostId2, @UserId5, NULL, 'This gives me hope! Starting my journey today.', 3, 0, 'pending', DATEADD(hour, -4, GETUTCDATE())),
        (@CommentId5, @PostId3, @UserId2, NULL, 'Great tip! I always forget to patch test.', 4, 0, 'pending', DATEADD(hour, -5, GETUTCDATE())),
        
        -- Rejected Comments
        (@CommentId6, @PostId1, @UserId2, NULL, 'SPAM: Check out my website for amazing deals!', 0, 0, 'rejected', DATEADD(day, -1, GETUTCDATE())),
        (@CommentId7, @PostId2, @UserId1, NULL, 'Inappropriate comment that violates guidelines', 0, 0, 'rejected', DATEADD(day, -2, GETUTCDATE())),
        
        -- Flagged Comments
        (@CommentId8, @PostId1, @UserId3, NULL, 'This is fake! Don''t believe this post.', 1, 0, 'flagged', DATEADD(hour, -6, GETUTCDATE())),
        (@CommentId9, @PostId2, @UserId2, NULL, 'Reported for misleading content', 0, 0, 'flagged', DATEADD(hour, -7, GETUTCDATE())),
        
        -- More Pending Comments
        (@CommentId10, @PostId3, @UserId1, NULL, 'Thanks for the reminder! I''ll definitely patch test from now on.', 2, 0, 'pending', DATEADD(hour, -8, GETUTCDATE())),
        (@CommentId11, @PostId1, @UserId5, NULL, 'Can you share the full product list?', 1, 0, 'pending', DATEADD(hour, -9, GETUTCDATE()));
END
GO

-- =============================================
-- ADD MORE PRODUCT REVIEWS (Various Statuses)
-- =============================================
DECLARE @ReviewId4 UNIQUEIDENTIFIER = NEWID();
DECLARE @ReviewId5 UNIQUEIDENTIFIER = NEWID();
DECLARE @ReviewId6 UNIQUEIDENTIFIER = NEWID();
DECLARE @ReviewId7 UNIQUEIDENTIFIER = NEWID();
DECLARE @ReviewId8 UNIQUEIDENTIFIER = NEWID();
DECLARE @ReviewId9 UNIQUEIDENTIFIER = NEWID();
DECLARE @ReviewId10 UNIQUEIDENTIFIER = NEWID();
DECLARE @ReviewId11 UNIQUEIDENTIFIER = NEWID();
DECLARE @ReviewId12 UNIQUEIDENTIFIER = NEWID();
DECLARE @ReviewId13 UNIQUEIDENTIFIER = NEWID();
DECLARE @ReviewId14 UNIQUEIDENTIFIER = NEWID();
DECLARE @ReviewId15 UNIQUEIDENTIFIER = NEWID();
DECLARE @ReviewId16 UNIQUEIDENTIFIER = NEWID();
DECLARE @ReviewId17 UNIQUEIDENTIFIER = NEWID();
DECLARE @ReviewId18 UNIQUEIDENTIFIER = NEWID();
DECLARE @ReviewId19 UNIQUEIDENTIFIER = NEWID();
DECLARE @ReviewId20 UNIQUEIDENTIFIER = NEWID();
DECLARE @ReviewId21 UNIQUEIDENTIFIER = NEWID();
DECLARE @ReviewId22 UNIQUEIDENTIFIER = NEWID();
DECLARE @ReviewId23 UNIQUEIDENTIFIER = NEWID();

IF @ProductId1 IS NOT NULL AND @ProductId2 IS NOT NULL AND @ProductId3 IS NOT NULL
BEGIN
    INSERT INTO [dbo].[ProductReviews] ([review_id], [product_id], [user_id], [rating], [review_text], [skin_type], [verified_purchase], [helpful_count], [images], [is_moderated], [moderation_status], [created_at])
    VALUES 
        -- Pending Reviews
        (@ReviewId4, @ProductId1, @UserId2, 5, 'Absolutely love this cleanser! It''s gentle and effective. My skin feels clean without being stripped.', 'oily', 1, 0, NULL, 0, 'pending', DATEADD(hour, -1, GETUTCDATE())),
        (@ReviewId5, @ProductId2, @UserId1, 4, 'Great moisturizer for sensitive skin. No irritation at all. Would buy again!', 'sensitive', 1, 0, NULL, 0, 'pending', DATEADD(hour, -2, GETUTCDATE())),
        (@ReviewId6, @ProductId3, @UserId3, 5, 'This serum is a game changer! My pores look so much smaller now. Highly recommend!', 'combination', 1, 0, NULL, 0, 'pending', DATEADD(hour, -3, GETUTCDATE())),
        (@ReviewId7, @ProductId4, @UserId2, 4, 'Good retinol product. Saw some improvement in fine lines after 2 months of use.', 'dry', 1, 0, NULL, 0, 'pending', DATEADD(hour, -4, GETUTCDATE())),
        (@ReviewId8, @ProductId5, @UserId1, 3, 'Decent sunscreen but leaves a slight white cast. Works well for the price though.', 'combination', 1, 0, NULL, 0, 'pending', DATEADD(hour, -5, GETUTCDATE())),
        (@ReviewId9, @ProductId6, @UserId3, 5, 'Best eye cream I''ve ever used! Very hydrating and doesn''t cause milia.', 'dry', 1, 0, NULL, 0, 'pending', DATEADD(hour, -6, GETUTCDATE())),
        (@ReviewId10, @ProductId7, @UserId2, 4, 'Perfect for my dry skin. Doesn''t strip at all. Very gentle formula.', 'dry', 1, 0, NULL, 0, 'pending', DATEADD(hour, -7, GETUTCDATE())),
        (@ReviewId11, @ProductId8, @UserId1, 5, 'Amazing hydration! My skin drinks this up. Great for layering under moisturizer.', 'combination', 1, 0, NULL, 0, 'pending', DATEADD(hour, -8, GETUTCDATE())),
        (@ReviewId12, @ProductId9, @UserId3, 4, 'Good mineral sunscreen. Works well for sensitive skin. No breakouts!', 'sensitive', 1, 0, NULL, 0, 'pending', DATEADD(hour, -9, GETUTCDATE())),
        (@ReviewId13, @ProductId10, @UserId2, 5, 'This BHA is incredible! Really helped with my texture and pores.', 'oily', 1, 0, NULL, 0, 'pending', DATEADD(hour, -10, GETUTCDATE())),
        
        -- Rejected Reviews
        (@ReviewId14, @ProductId1, @UserId1, 1, 'SPAM: Buy from my website! Amazing deals!', 'oily', 0, 0, NULL, 1, 'rejected', DATEADD(day, -1, GETUTCDATE())),
        (@ReviewId15, @ProductId2, @UserId2, 1, 'Fake review with inappropriate content', 'sensitive', 0, 0, NULL, 1, 'rejected', DATEADD(day, -2, GETUTCDATE())),
        
        -- Flagged Reviews
        (@ReviewId16, @ProductId3, @UserId3, 2, 'This product is terrible! Caused severe breakouts. Don''t buy!', 'oily', 1, 0, NULL, 0, 'flagged', DATEADD(hour, -11, GETUTCDATE())),
        (@ReviewId17, @ProductId4, @UserId1, 1, 'Worst product ever! Complete waste of money. Avoid at all costs!', 'dry', 0, 0, NULL, 0, 'flagged', DATEADD(hour, -12, GETUTCDATE())),
        
        -- More Pending Reviews
        (@ReviewId18, @ProductId5, @UserId5, 4, 'Good sunscreen for daily use. Lightweight and doesn''t feel greasy.', 'oily', 1, 0, NULL, 0, 'pending', DATEADD(hour, -13, GETUTCDATE())),
        (@ReviewId19, @ProductId6, @UserId2, 5, 'Love this eye cream! Very rich and moisturizing. Perfect for night time.', 'dry', 1, 0, NULL, 0, 'pending', DATEADD(hour, -14, GETUTCDATE())),
        (@ReviewId20, @ProductId7, @UserId3, 4, 'Gentle cleanser that doesn''t dry out my skin. Great for winter!', 'dry', 1, 0, NULL, 0, 'pending', DATEADD(hour, -15, GETUTCDATE())),
        (@ReviewId21, @ProductId8, @UserId1, 5, 'This hyaluronic acid serum is amazing! My skin feels so plump and hydrated.', 'combination', 1, 0, NULL, 0, 'pending', DATEADD(hour, -16, GETUTCDATE())),
        (@ReviewId22, @ProductId9, @UserId5, 3, 'Okay sunscreen but prefer chemical ones. This one is a bit thick.', 'normal', 1, 0, NULL, 0, 'pending', DATEADD(hour, -17, GETUTCDATE())),
        (@ReviewId23, @ProductId10, @UserId2, 5, 'Best exfoliant I''ve tried! Really smooths out my skin texture.', 'oily', 1, 0, NULL, 0, 'pending', DATEADD(hour, -18, GETUTCDATE()));
END
GO

-- =============================================
-- ADD MORE CONTENT TO MODERATION QUEUE
-- =============================================
-- Use the IDs we just created
IF @PostId4 IS NOT NULL AND @CommentId1 IS NOT NULL AND @ReviewId4 IS NOT NULL
BEGIN
    INSERT INTO [dbo].[ContentModerationQueue] ([queue_id], [content_type], [content_id], [flagged_reason], [confidence_score], [status], [reviewed_by], [reviewed_at], [created_at])
    VALUES 
        -- Pending Queue Items
        (NEWID(), 'post', @PostId4, 'External link detected in content', 0.75, 'pending', NULL, NULL, DATEADD(hour, -1, GETUTCDATE())),
        (NEWID(), 'post', @PostId5, 'Potential promotional content', 0.65, 'pending', NULL, NULL, DATEADD(hour, -2, GETUTCDATE())),
        (NEWID(), 'post', @PostId6, 'Profanity detected', 0.55, 'pending', NULL, NULL, DATEADD(hour, -3, GETUTCDATE())),
        (NEWID(), 'comment', @CommentId1, 'Spam keywords detected', 0.70, 'pending', NULL, NULL, DATEADD(hour, -4, GETUTCDATE())),
        (NEWID(), 'comment', @CommentId2, 'Potential harassment', 0.60, 'pending', NULL, NULL, DATEADD(hour, -5, GETUTCDATE())),
        (NEWID(), 'review', @ReviewId4, 'Suspicious review pattern', 0.68, 'pending', NULL, NULL, DATEADD(hour, -6, GETUTCDATE())),
        (NEWID(), 'review', @ReviewId5, 'Potential fake review', 0.72, 'pending', NULL, NULL, DATEADD(hour, -7, GETUTCDATE())),
        (NEWID(), 'post', @PostId7, 'External link and promotional content', 0.80, 'pending', NULL, NULL, DATEADD(hour, -8, GETUTCDATE())),
        (NEWID(), 'comment', @CommentId8, 'Reported by users', 0.65, 'pending', NULL, NULL, DATEADD(hour, -9, GETUTCDATE())),
        (NEWID(), 'review', @ReviewId16, 'Negative review pattern detected', 0.58, 'pending', NULL, NULL, DATEADD(hour, -10, GETUTCDATE()));
END
GO

-- =============================================
-- ADD MORE REPORTED CONTENT
-- =============================================
-- Use the IDs we just created
IF @PostId11 IS NOT NULL AND @PostId12 IS NOT NULL AND @CommentId8 IS NOT NULL AND @ReviewId16 IS NOT NULL AND @UserId1 IS NOT NULL
BEGIN
    INSERT INTO [dbo].[ReportedContent] ([report_id], [reporter_user_id], [reported_entity_type], [reported_entity_id], [report_reason], [report_details], [status], [assigned_admin_id], [resolution_notes], [created_at], [resolved_at])
    VALUES 
        -- Pending Reports
        (NEWID(), @UserId1, 'post', @PostId11, 'spam', 'This post contains promotional links and spam content', 'pending', NULL, NULL, DATEADD(hour, -1, GETUTCDATE()), NULL),
        (NEWID(), @UserId2, 'post', @PostId12, 'inappropriate', 'Inappropriate language and content in this post', 'pending', NULL, NULL, DATEADD(hour, -2, GETUTCDATE()), NULL),
        (NEWID(), @UserId3, 'comment', @CommentId8, 'harassment', 'This comment contains harassing language', 'pending', NULL, NULL, DATEADD(hour, -3, GETUTCDATE()), NULL),
        (NEWID(), @UserId1, 'review', @ReviewId16, 'misinformation', 'This review contains false information about the product', 'pending', NULL, NULL, DATEADD(hour, -4, GETUTCDATE()), NULL),
        (NEWID(), @UserId5, 'post', @PostId4, 'spam', 'Promotional content with external links', 'pending', NULL, NULL, DATEADD(hour, -5, GETUTCDATE()), NULL),
        (NEWID(), @UserId2, 'comment', @CommentId1, 'inappropriate', 'Inappropriate comment that violates community guidelines', 'pending', NULL, NULL, DATEADD(hour, -6, GETUTCDATE()), NULL),
        (NEWID(), @UserId3, 'post', @PostId5, 'other', 'Suspicious activity detected in this post', 'pending', NULL, NULL, DATEADD(hour, -7, GETUTCDATE()), NULL),
        (NEWID(), @UserId1, 'review', @ReviewId4, 'spam', 'Fake review with promotional content', 'pending', NULL, NULL, DATEADD(hour, -8, GETUTCDATE()), NULL),
        
        -- Resolved Reports
        (NEWID(), @UserId2, 'post', @PostId9, 'spam', 'Spam content detected', 'resolved', NULL, 'Content removed. User warned.', DATEADD(day, -2, GETUTCDATE()), DATEADD(day, -1, GETUTCDATE())),
        (NEWID(), @UserId3, 'comment', @CommentId6, 'inappropriate', 'Inappropriate comment', 'resolved', NULL, 'Comment removed.', DATEADD(day, -3, GETUTCDATE()), DATEADD(day, -2, GETUTCDATE()));
END
GO

-- =============================================
-- ADD MORE ROUTINES (For Testing)
-- =============================================
DECLARE @RoutineId3 UNIQUEIDENTIFIER = NEWID();
DECLARE @RoutineId4 UNIQUEIDENTIFIER = NEWID();
DECLARE @RoutineId5 UNIQUEIDENTIFIER = NEWID();

IF @UserId2 IS NOT NULL AND @UserId3 IS NOT NULL
BEGIN
    INSERT INTO [dbo].[Routines] ([routine_id], [user_id], [routine_name], [routine_time], [is_active], [created_at], [updated_at])
    VALUES 
        (@RoutineId3, @UserId2, 'Morning Routine', 'morning', 1, DATEADD(day, -20, GETUTCDATE()), GETUTCDATE()),
        (@RoutineId4, @UserId3, 'Evening Routine', 'evening', 1, DATEADD(day, -15, GETUTCDATE()), GETUTCDATE()),
        (@RoutineId5, @UserId5, 'Custom Routine', 'custom', 1, DATEADD(day, -10, GETUTCDATE()), GETUTCDATE());
END
GO

PRINT 'Unapproved content added successfully!';
PRINT 'Posts: 12 new posts (8 pending, 2 rejected, 2 flagged)';
PRINT 'Comments: 11 new comments (7 pending, 2 rejected, 2 flagged)';
PRINT 'Reviews: 20 new reviews (16 pending, 2 rejected, 2 flagged)';
PRINT 'Moderation Queue: 10 new items';
PRINT 'Reported Content: 10 new reports (8 pending, 2 resolved)';
PRINT 'Routines: 3 new routines';
GO

