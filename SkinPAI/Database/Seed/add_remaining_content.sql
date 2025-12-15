-- =============================================
-- Add Remaining Unapproved Content
-- =============================================

USE [SkinPAI];
GO

-- Get existing IDs
DECLARE @UserId1 UNIQUEIDENTIFIER;
DECLARE @UserId2 UNIQUEIDENTIFIER;
DECLARE @UserId3 UNIQUEIDENTIFIER;
DECLARE @UserId5 UNIQUEIDENTIFIER;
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

SELECT TOP 1 @UserId1 = [user_id] FROM [dbo].[Users] WHERE [email] = 'member1@example.com';
SELECT TOP 1 @UserId2 = [user_id] FROM [dbo].[Users] WHERE [email] = 'member2@example.com';
SELECT TOP 1 @UserId3 = [user_id] FROM [dbo].[Users] WHERE [email] = 'pro1@example.com';
SELECT TOP 1 @UserId5 = [user_id] FROM [dbo].[Users] WHERE [email] = 'member3@example.com';
SELECT TOP 1 @ProductId1 = [product_id] FROM [dbo].[Products] WHERE [product_name] = 'CeraVe Foaming Facial Cleanser';
SELECT TOP 1 @ProductId2 = [product_id] FROM [dbo].[Products] WHERE [product_name] = 'La Roche-Posay Toleriane Double Repair Moisturizer';
SELECT TOP 1 @ProductId3 = [product_id] FROM [dbo].[Products] WHERE [product_name] = 'The Ordinary Niacinamide 10% + Zinc 1%';
SELECT TOP 1 @ProductId4 = [product_id] FROM [dbo].[Products] WHERE [product_name] = 'Paula''s Choice 1% Retinol Treatment';
SELECT TOP 1 @ProductId5 = [product_id] FROM [dbo].[Products] WHERE [product_name] = 'Neutrogena Ultra Sheer Dry-Touch Sunscreen SPF 55';
SELECT TOP 1 @ProductId6 = [product_id] FROM [dbo].[Products] WHERE [product_name] = 'Kiehl''s Creamy Eye Treatment with Avocado';
SELECT TOP 1 @ProductId7 = [product_id] FROM [dbo].[Products] WHERE [product_name] = 'CeraVe Hydrating Facial Cleanser';
SELECT TOP 1 @ProductId8 = [product_id] FROM [dbo].[Products] WHERE [product_name] = 'The Ordinary Hyaluronic Acid 2% + B5';
SELECT TOP 1 @ProductId9 = [product_id] FROM [dbo].[Products] WHERE [product_name] = 'La Roche-Posay Anthelios Mineral Sunscreen SPF 50';
SELECT TOP 1 @ProductId10 = [product_id] FROM [dbo].[Products] WHERE [product_name] = 'Paula''s Choice 2% BHA Liquid Exfoliant';

-- =============================================
-- ADD MORE PRODUCT REVIEWS
-- =============================================
IF @ProductId1 IS NOT NULL AND @ProductId2 IS NOT NULL AND @ProductId3 IS NOT NULL AND @UserId1 IS NOT NULL
BEGIN
    INSERT INTO [dbo].[ProductReviews] ([review_id], [product_id], [user_id], [rating], [review_text], [skin_type], [verified_purchase], [helpful_count], [images], [is_moderated], [moderation_status], [created_at])
    VALUES 
        (NEWID(), @ProductId1, @UserId2, 5, 'Absolutely love this cleanser! It''s gentle and effective. My skin feels clean without being stripped.', 'oily', 1, 0, NULL, 0, 'pending', DATEADD(hour, -1, GETUTCDATE())),
        (NEWID(), @ProductId2, @UserId1, 4, 'Great moisturizer for sensitive skin. No irritation at all. Would buy again!', 'sensitive', 1, 0, NULL, 0, 'pending', DATEADD(hour, -2, GETUTCDATE())),
        (NEWID(), @ProductId3, @UserId3, 5, 'This serum is a game changer! My pores look so much smaller now. Highly recommend!', 'combination', 1, 0, NULL, 0, 'pending', DATEADD(hour, -3, GETUTCDATE())),
        (NEWID(), @ProductId4, @UserId2, 4, 'Good retinol product. Saw some improvement in fine lines after 2 months of use.', 'dry', 1, 0, NULL, 0, 'pending', DATEADD(hour, -4, GETUTCDATE())),
        (NEWID(), @ProductId5, @UserId1, 3, 'Decent sunscreen but leaves a slight white cast. Works well for the price though.', 'combination', 1, 0, NULL, 0, 'pending', DATEADD(hour, -5, GETUTCDATE())),
        (NEWID(), @ProductId6, @UserId3, 5, 'Best eye cream I''ve ever used! Very hydrating and doesn''t cause milia.', 'dry', 1, 0, NULL, 0, 'pending', DATEADD(hour, -6, GETUTCDATE())),
        (NEWID(), @ProductId7, @UserId2, 4, 'Perfect for my dry skin. Doesn''t strip at all. Very gentle formula.', 'dry', 1, 0, NULL, 0, 'pending', DATEADD(hour, -7, GETUTCDATE())),
        (NEWID(), @ProductId8, @UserId1, 5, 'Amazing hydration! My skin drinks this up. Great for layering under moisturizer.', 'combination', 1, 0, NULL, 0, 'pending', DATEADD(hour, -8, GETUTCDATE())),
        (NEWID(), @ProductId9, @UserId3, 4, 'Good mineral sunscreen. Works well for sensitive skin. No breakouts!', 'sensitive', 1, 0, NULL, 0, 'pending', DATEADD(hour, -9, GETUTCDATE())),
        (NEWID(), @ProductId10, @UserId2, 5, 'This BHA is incredible! Really helped with my texture and pores.', 'oily', 1, 0, NULL, 0, 'pending', DATEADD(hour, -10, GETUTCDATE())),
        (NEWID(), @ProductId5, @UserId5, 4, 'Good sunscreen for daily use. Lightweight and doesn''t feel greasy.', 'oily', 1, 0, NULL, 0, 'pending', DATEADD(hour, -13, GETUTCDATE())),
        (NEWID(), @ProductId6, @UserId2, 5, 'Love this eye cream! Very rich and moisturizing. Perfect for night time.', 'dry', 1, 0, NULL, 0, 'pending', DATEADD(hour, -14, GETUTCDATE())),
        (NEWID(), @ProductId7, @UserId3, 4, 'Gentle cleanser that doesn''t dry out my skin. Great for winter!', 'dry', 1, 0, NULL, 0, 'pending', DATEADD(hour, -15, GETUTCDATE())),
        (NEWID(), @ProductId8, @UserId1, 5, 'This hyaluronic acid serum is amazing! My skin feels so plump and hydrated.', 'combination', 1, 0, NULL, 0, 'pending', DATEADD(hour, -16, GETUTCDATE())),
        (NEWID(), @ProductId9, @UserId5, 3, 'Okay sunscreen but prefer chemical ones. This one is a bit thick.', 'normal', 1, 0, NULL, 0, 'pending', DATEADD(hour, -17, GETUTCDATE())),
        (NEWID(), @ProductId10, @UserId2, 5, 'Best exfoliant I''ve tried! Really smooths out my skin texture.', 'oily', 1, 0, NULL, 0, 'pending', DATEADD(hour, -18, GETUTCDATE())),
        (NEWID(), @ProductId1, @UserId1, 1, 'SPAM: Buy from my website! Amazing deals!', 'oily', 0, 0, NULL, 1, 'rejected', DATEADD(day, -1, GETUTCDATE())),
        (NEWID(), @ProductId2, @UserId2, 1, 'Fake review with inappropriate content', 'sensitive', 0, 0, NULL, 1, 'rejected', DATEADD(day, -2, GETUTCDATE())),
        (NEWID(), @ProductId3, @UserId3, 2, 'This product is terrible! Caused severe breakouts. Don''t buy!', 'oily', 1, 0, NULL, 0, 'flagged', DATEADD(hour, -11, GETUTCDATE())),
        (NEWID(), @ProductId4, @UserId1, 1, 'Worst product ever! Complete waste of money. Avoid at all costs!', 'dry', 0, 0, NULL, 0, 'flagged', DATEADD(hour, -12, GETUTCDATE()));
END
GO

-- =============================================
-- ADD CONTENT TO MODERATION QUEUE
-- =============================================
DECLARE @PostId4 UNIQUEIDENTIFIER;
DECLARE @PostId5 UNIQUEIDENTIFIER;
DECLARE @PostId6 UNIQUEIDENTIFIER;
DECLARE @PostId7 UNIQUEIDENTIFIER;
DECLARE @CommentId1 UNIQUEIDENTIFIER;
DECLARE @CommentId2 UNIQUEIDENTIFIER;
DECLARE @ReviewId1 UNIQUEIDENTIFIER;
DECLARE @ReviewId2 UNIQUEIDENTIFIER;
DECLARE @CommentId3 UNIQUEIDENTIFIER;
DECLARE @ReviewId3 UNIQUEIDENTIFIER;

SELECT TOP 1 @PostId4 = [post_id] FROM [dbo].[CommunityPosts] WHERE [moderation_status] = 'pending' ORDER BY [created_at] DESC;
SELECT TOP 1 @PostId5 = [post_id] FROM [dbo].[CommunityPosts] WHERE [moderation_status] = 'pending' AND [post_id] != @PostId4 ORDER BY [created_at] DESC;
SELECT TOP 1 @PostId6 = [post_id] FROM [dbo].[CommunityPosts] WHERE [moderation_status] = 'pending' AND [post_id] NOT IN (@PostId4, @PostId5) ORDER BY [created_at] DESC;
SELECT TOP 1 @PostId7 = [post_id] FROM [dbo].[CommunityPosts] WHERE [moderation_status] = 'pending' AND [post_id] NOT IN (@PostId4, @PostId5, @PostId6) ORDER BY [created_at] DESC;
SELECT TOP 1 @CommentId1 = [comment_id] FROM [dbo].[PostComments] WHERE [moderation_status] = 'pending' ORDER BY [created_at] DESC;
SELECT TOP 1 @CommentId2 = [comment_id] FROM [dbo].[PostComments] WHERE [moderation_status] = 'pending' AND [comment_id] != @CommentId1 ORDER BY [created_at] DESC;
SELECT TOP 1 @ReviewId1 = [review_id] FROM [dbo].[ProductReviews] WHERE [moderation_status] = 'pending' ORDER BY [created_at] DESC;
SELECT TOP 1 @ReviewId2 = [review_id] FROM [dbo].[ProductReviews] WHERE [moderation_status] = 'pending' AND [review_id] != @ReviewId1 ORDER BY [created_at] DESC;
SELECT TOP 1 @CommentId3 = [comment_id] FROM [dbo].[PostComments] WHERE [moderation_status] = 'flagged' ORDER BY [created_at] DESC;
SELECT TOP 1 @ReviewId3 = [review_id] FROM [dbo].[ProductReviews] WHERE [moderation_status] = 'flagged' ORDER BY [created_at] DESC;

IF @PostId4 IS NOT NULL AND @PostId5 IS NOT NULL AND @PostId6 IS NOT NULL
BEGIN
    INSERT INTO [dbo].[ContentModerationQueue] ([queue_id], [content_type], [content_id], [flagged_reason], [confidence_score], [status], [reviewed_by], [reviewed_at], [created_at])
    VALUES 
        (NEWID(), 'post', @PostId4, 'External link detected in content', 0.75, 'pending', NULL, NULL, DATEADD(hour, -1, GETUTCDATE())),
        (NEWID(), 'post', @PostId5, 'Potential promotional content', 0.65, 'pending', NULL, NULL, DATEADD(hour, -2, GETUTCDATE())),
        (NEWID(), 'post', @PostId6, 'Profanity detected', 0.55, 'pending', NULL, NULL, DATEADD(hour, -3, GETUTCDATE())),
        (NEWID(), 'post', @PostId7, 'External link and promotional content', 0.80, 'pending', NULL, NULL, DATEADD(hour, -8, GETUTCDATE())),
        (NEWID(), 'comment', @CommentId1, 'Spam keywords detected', 0.70, 'pending', NULL, NULL, DATEADD(hour, -4, GETUTCDATE())),
        (NEWID(), 'comment', @CommentId2, 'Potential harassment', 0.60, 'pending', NULL, NULL, DATEADD(hour, -5, GETUTCDATE())),
        (NEWID(), 'comment', @CommentId3, 'Reported by users', 0.65, 'pending', NULL, NULL, DATEADD(hour, -9, GETUTCDATE())),
        (NEWID(), 'review', @ReviewId1, 'Suspicious review pattern', 0.68, 'pending', NULL, NULL, DATEADD(hour, -6, GETUTCDATE())),
        (NEWID(), 'review', @ReviewId2, 'Potential fake review', 0.72, 'pending', NULL, NULL, DATEADD(hour, -7, GETUTCDATE())),
        (NEWID(), 'review', @ReviewId3, 'Negative review pattern detected', 0.58, 'pending', NULL, NULL, DATEADD(hour, -10, GETUTCDATE()));
END
GO

-- =============================================
-- ADD MORE REPORTED CONTENT
-- =============================================
DECLARE @UserId1 UNIQUEIDENTIFIER;
DECLARE @UserId2 UNIQUEIDENTIFIER;
DECLARE @UserId3 UNIQUEIDENTIFIER;
DECLARE @UserId5 UNIQUEIDENTIFIER;
DECLARE @PostId11 UNIQUEIDENTIFIER;
DECLARE @PostId12 UNIQUEIDENTIFIER;
DECLARE @PostId4 UNIQUEIDENTIFIER;
DECLARE @PostId5 UNIQUEIDENTIFIER;
DECLARE @PostId9 UNIQUEIDENTIFIER;
DECLARE @CommentId4 UNIQUEIDENTIFIER;
DECLARE @ReviewId4 UNIQUEIDENTIFIER;
DECLARE @CommentId5 UNIQUEIDENTIFIER;
DECLARE @CommentId1 UNIQUEIDENTIFIER;
DECLARE @ReviewId1 UNIQUEIDENTIFIER;

SELECT TOP 1 @UserId1 = [user_id] FROM [dbo].[Users] WHERE [email] = 'member1@example.com';
SELECT TOP 1 @UserId2 = [user_id] FROM [dbo].[Users] WHERE [email] = 'member2@example.com';
SELECT TOP 1 @UserId3 = [user_id] FROM [dbo].[Users] WHERE [email] = 'pro1@example.com';
SELECT TOP 1 @UserId5 = [user_id] FROM [dbo].[Users] WHERE [email] = 'member3@example.com';
SELECT TOP 1 @PostId11 = [post_id] FROM [dbo].[CommunityPosts] WHERE [moderation_status] = 'flagged' ORDER BY [created_at] DESC;
SELECT TOP 1 @PostId12 = [post_id] FROM [dbo].[CommunityPosts] WHERE [moderation_status] = 'flagged' AND [post_id] != @PostId11 ORDER BY [created_at] DESC;
SELECT TOP 1 @PostId4 = [post_id] FROM [dbo].[CommunityPosts] WHERE [moderation_status] = 'pending' ORDER BY [created_at] DESC;
SELECT TOP 1 @PostId5 = [post_id] FROM [dbo].[CommunityPosts] WHERE [moderation_status] = 'pending' AND [post_id] != @PostId4 ORDER BY [created_at] DESC;
SELECT TOP 1 @PostId9 = [post_id] FROM [dbo].[CommunityPosts] WHERE [moderation_status] = 'rejected' ORDER BY [created_at] DESC;
SELECT TOP 1 @CommentId4 = [comment_id] FROM [dbo].[PostComments] WHERE [moderation_status] = 'flagged' ORDER BY [created_at] DESC;
SELECT TOP 1 @ReviewId4 = [review_id] FROM [dbo].[ProductReviews] WHERE [moderation_status] = 'flagged' ORDER BY [created_at] DESC;
SELECT TOP 1 @CommentId5 = [comment_id] FROM [dbo].[PostComments] WHERE [moderation_status] = 'rejected' ORDER BY [created_at] DESC;
SELECT TOP 1 @CommentId1 = [comment_id] FROM [dbo].[PostComments] WHERE [moderation_status] = 'pending' ORDER BY [created_at] DESC;
SELECT TOP 1 @ReviewId1 = [review_id] FROM [dbo].[ProductReviews] WHERE [moderation_status] = 'pending' ORDER BY [created_at] DESC;

IF @PostId11 IS NOT NULL AND @PostId12 IS NOT NULL AND @UserId1 IS NOT NULL
BEGIN
    INSERT INTO [dbo].[ReportedContent] ([report_id], [reporter_user_id], [reported_entity_type], [reported_entity_id], [report_reason], [report_details], [status], [assigned_admin_id], [resolution_notes], [created_at], [resolved_at])
    VALUES 
        (NEWID(), @UserId1, 'post', @PostId11, 'spam', 'This post contains promotional links and spam content', 'pending', NULL, NULL, DATEADD(hour, -1, GETUTCDATE()), NULL),
        (NEWID(), @UserId2, 'post', @PostId12, 'inappropriate', 'Inappropriate language and content in this post', 'pending', NULL, NULL, DATEADD(hour, -2, GETUTCDATE()), NULL),
        (NEWID(), @UserId3, 'comment', @CommentId4, 'harassment', 'This comment contains harassing language', 'pending', NULL, NULL, DATEADD(hour, -3, GETUTCDATE()), NULL),
        (NEWID(), @UserId1, 'review', @ReviewId4, 'misinformation', 'This review contains false information about the product', 'pending', NULL, NULL, DATEADD(hour, -4, GETUTCDATE()), NULL),
        (NEWID(), @UserId5, 'post', @PostId4, 'spam', 'Promotional content with external links', 'pending', NULL, NULL, DATEADD(hour, -5, GETUTCDATE()), NULL),
        (NEWID(), @UserId2, 'comment', @CommentId1, 'inappropriate', 'Inappropriate comment that violates community guidelines', 'pending', NULL, NULL, DATEADD(hour, -6, GETUTCDATE()), NULL),
        (NEWID(), @UserId3, 'post', @PostId5, 'other', 'Suspicious activity detected in this post', 'pending', NULL, NULL, DATEADD(hour, -7, GETUTCDATE()), NULL),
        (NEWID(), @UserId1, 'review', @ReviewId1, 'spam', 'Fake review with promotional content', 'pending', NULL, NULL, DATEADD(hour, -8, GETUTCDATE()), NULL),
        (NEWID(), @UserId2, 'post', @PostId9, 'spam', 'Spam content detected', 'resolved', NULL, 'Content removed. User warned.', DATEADD(day, -2, GETUTCDATE()), DATEADD(day, -1, GETUTCDATE())),
        (NEWID(), @UserId3, 'comment', @CommentId5, 'inappropriate', 'Inappropriate comment', 'resolved', NULL, 'Comment removed.', DATEADD(day, -3, GETUTCDATE()), DATEADD(day, -2, GETUTCDATE()));
END
GO

PRINT 'Remaining unapproved content added successfully!';
PRINT 'Reviews: 20 new reviews (16 pending, 2 rejected, 2 flagged)';
PRINT 'Moderation Queue: 10 new items';
PRINT 'Reported Content: 10 new reports (8 pending, 2 resolved)';
GO

