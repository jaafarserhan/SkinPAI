# SkinPAI Database Schema Documentation

## Overview

This database schema is designed for the SkinPAI mobile application - an AI-powered skincare platform with comprehensive features including skin analysis, product recommendations, social community, routine tracking, and tiered user access.

## Database Structure

### Core Systems

1. **User Management & Authentication** (`Users`, `UserProfiles`, `SubscriptionPlans`, `UserSubscriptions`)
2. **Pro Member Permissions** (`Modules`, `ProMemberPermissions`)
3. **Skin Scanning & Analysis** (`Scans`, `TrackableSkinScans`, `ScanParameters`, `DailyScanLimits`, `ScanHistoryComparisons`)
4. **Product Catalog** (`Products`, `Categories`, `Brands`, `ProductAttributes`, `ProductReviews`)
5. **Brand Bundles** (`Bundles`, `BundleProducts`)
6. **Social Community** (`Influencers`, `CommunityPosts`, `PostComments`, `PostLikes`, `Follows`)
7. **Routine Tracking** (`Routines`, `RoutineSteps`, `RoutineCompletions`, `RoutineStreaks`)
8. **Notifications** (`Notifications`, `NotificationPreferences`, `ScheduledReminders`)
9. **Recommendations Engine** (`ProductRecommendations`, `RecommendationRules`)
10. **Admin & Moderation** (`AdminLogs`, `ReportedContent`, `ContentModerationQueue`)

## Key Features

### User Tiers

- **Guest**: 1 scan per day, basic browsing
- **Member**: 5 scans per day, full feature access
- **Pro**: Unlimited scans, advanced analytics, trackable scans, custom modules
- **Admin**: Full system access

### Pro Member Permissions System

The Pro member system includes a flexible module-based permissions system:

- **Modules Table**: Defines available features/modules
- **ProMemberPermissions Table**: Assigns module access to Pro users
- Supports time-limited permissions
- Tracks who granted permissions and when

**Available Modules:**
- Advanced Analytics
- Export Data
- AI Insights
- Trackable Scans
- Custom Routines
- Priority Support
- Advanced Comparisons
- Data Visualization
- API Access
- Bulk Operations

### Trackable Skin Scans

Enhanced tracking system for Pro members:

- **TrackableSkinScans Table**: Stores comprehensive tracking information
- Baseline scan tracking
- Progress percentage calculation
- Milestone tracking
- Streak tracking
- Custom tracking goals
- Reminder integration

**Key Fields:**
- `tracking_name`: User-defined name for tracking session
- `tracking_goal`: What the user wants to track/improve
- `baseline_scan_id`: Reference to first scan in series
- `target_parameters`: JSON array of parameters to focus on
- `progress_percentage`: Overall progress calculation
- `milestones`: JSON array of achieved milestones

## Database Design Principles

### 1. Scalability
- UUID primary keys for distributed systems
- Indexed foreign keys for performance
- JSON fields for flexible data storage
- Soft deletes using `is_active` flags

### 2. Data Integrity
- Foreign key constraints
- Check constraints for enums
- Unique constraints where needed
- Cascading deletes where appropriate

### 3. Performance
- Comprehensive indexing strategy
- Composite indexes for common queries
- Triggers for automatic count updates
- Date-based partitioning ready

### 4. Security
- Password hashing (stored, not plain text)
- Role-based access control
- Audit trails via AdminLogs
- Moderation queue for content

## Table Relationships

### User Hierarchy
```
Users (1) ──→ (Many) UserProfiles
Users (1) ──→ (Many) UserSubscriptions
Users (1) ──→ (Many) Scans
Users (1) ──→ (Many) ProMemberPermissions
```

### Scan System
```
Scans (1) ──→ (Many) ScanParameters
Scans (1) ──→ (1) TrackableSkinScans
Scans (1) ──→ (Many) ScanHistoryComparisons (as earlier_scan_id)
Scans (1) ──→ (Many) ScanHistoryComparisons (as later_scan_id)
```

### Product System
```
Brands (1) ──→ (Many) Products
Categories (1) ──→ (Many) Products
Products (1) ──→ (Many) ProductAttributes
Products (1) ──→ (Many) ProductReviews
```

### Social System
```
CommunityPosts (1) ──→ (Many) PostComments
CommunityPosts (1) ──→ (Many) PostLikes
Users (Many) ──→ (Many) Influencers (via Follows)
```

### Routine System
```
Routines (1) ──→ (Many) RoutineSteps
Routines (1) ──→ (Many) RoutineCompletions
Routines (1) ──→ (1) RoutineStreaks
```

## Business Rules

### Scan Limits
- **Guest**: Maximum 1 scan per calendar day
- **Member**: Maximum 5 scans per calendar day
- **Pro**: Unlimited scans
- Enforced via `DailyScanLimits` table with composite unique index on `(user_id, scan_date)`

### Member-Only Features
- Scan history comparisons
- Routine tracking and completions
- Trackable scans (Pro only)
- Advanced analytics (Pro only)

### Moderation
- All user-generated content (posts, comments, reviews) goes through moderation queue
- Status workflow: `pending` → `approved`/`rejected`
- Auto-flagging via `ContentModerationQueue`
- User reporting via `ReportedContent`

### Soft Deletes
- Use `is_active` flag instead of hard deletes
- Use `is_deleted` flag for comments
- Preserves data integrity and audit trails

## Indexes

The schema includes comprehensive indexing:

- **Primary Keys**: All tables have UUID primary keys
- **Foreign Keys**: Indexed for join performance
- **Common Queries**: Indexed on frequently queried columns
- **Composite Indexes**: For multi-column queries (e.g., `(user_id, scan_date)`)
- **Sorting**: Indexes on `created_at` DESC for chronological queries

## Triggers

Automatic maintenance triggers:

1. **TR_Users_UpdateTimestamp**: Updates `updated_at` on user changes
2. **TR_Products_UpdateTimestamp**: Updates `updated_at` on product changes
3. **TR_CommunityPosts_UpdateCommentCount**: Maintains comment count
4. **TR_CommunityPosts_UpdateLikeCount**: Maintains like count

## JSON Fields

Several tables use JSON for flexible data storage:

- `UserProfiles.primary_concerns`: Array of concern strings
- `UserProfiles.current_products`: Array of product names
- `UserProfiles.preferred_brands`: Array of brand names
- `ScanParameters.affected_regions`: Array of region strings
- `SubscriptionPlans.features`: Object with feature flags
- `Influencers.social_links`: Object with social media links
- `CommunityPosts.media_urls`: Array of media URLs
- `CommunityPosts.related_products`: Array of product IDs
- `TrackableSkinScans.target_parameters`: Array of parameter names
- `TrackableSkinScans.milestones`: Array of milestone objects

**Note**: SQL Server 2016+ supports JSON functions. Consider validation at application level.

## Timezone Handling

- All timestamps stored in UTC (`DATETIME2` with `GETUTCDATE()`)
- User timezone stored in `Users.timezone` field
- Convert to user timezone at application level for display

## Setup Instructions

### 1. Create Database
```sql
CREATE DATABASE SkinPAI;
GO
USE SkinPAI;
GO
```

### 2. Run Schema
```sql
-- Execute skinpai_schema.sql
```

### 3. Seed Initial Data
```sql
-- Execute seed_data.sql
```

### 4. Create Admin User
```sql
-- Create through application or manually:
INSERT INTO [dbo].[Users] ([email], [password_hash], [role], [display_name], [is_active], [email_verified])
VALUES ('admin@skinpai.com', '<hashed_password>', 'admin', 'Admin User', 1, 1);
```

## Maintenance

### Regular Tasks
- Clean up expired subscriptions
- Archive old scans (consider partitioning)
- Purge old notifications
- Review moderation queue
- Update product ratings from reviews

### Performance Monitoring
- Monitor index usage
- Review slow queries
- Check for missing indexes
- Analyze JSON field usage

## Security Considerations

1. **Password Storage**: Always hash passwords (use bcrypt, Argon2, etc.)
2. **SQL Injection**: Use parameterized queries
3. **Access Control**: Implement at application level
4. **Audit Logging**: All admin actions logged
5. **Data Privacy**: Consider GDPR compliance for user data

## Future Enhancements

Potential additions:
- Partitioning for large tables (Scans, Notifications)
- Full-text search indexes
- Materialized views for analytics
- Archive tables for historical data
- Data retention policies

## Support

For questions or issues with the database schema, please refer to:
- Application documentation
- Database administrator
- Development team

---

**Version**: 1.0  
**Last Updated**: 2024  
**Database**: SQL Server (compatible with 2016+)

