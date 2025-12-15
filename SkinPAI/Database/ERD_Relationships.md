# SkinPAI Database - Entity Relationship Summary

## Core Entity Relationships

### User Management Hierarchy
```
Users (1) ──────── (1) UserProfiles
  │
  ├── (Many) UserSubscriptions ──── (1) SubscriptionPlans
  │
  ├── (Many) Scans
  │     ├── (Many) ScanParameters
  │     ├── (1) TrackableSkinScans
  │     └── (Many) ScanHistoryComparisons [as earlier_scan_id]
  │     └── (Many) ScanHistoryComparisons [as later_scan_id]
  │
  ├── (Many) ProMemberPermissions ──── (1) Modules
  │
  ├── (Many) Routines
  │     ├── (Many) RoutineSteps ──── (0..1) Products
  │     ├── (Many) RoutineCompletions
  │     └── (1) RoutineStreaks
  │
  ├── (Many) CommunityPosts
  ├── (Many) PostComments
  ├── (Many) PostLikes
  ├── (Many) ProductReviews
  ├── (Many) ProductRecommendations
  ├── (Many) Notifications
  ├── (1) NotificationPreferences
  ├── (Many) ScheduledReminders
  └── (Many) Follows [as follower]
```

### Product Catalog Hierarchy
```
Brands (1) ──────── (Many) Products
  │
  └── (Many) Bundles ──────── (Many) BundleProducts ──── (1) Products

Categories (1) ──────── (Many) Products
  │
  └── (Many) RecommendationRules

Products (1) ──────── (Many) ProductAttributes
  │
  ├── (Many) ProductReviews ──── (1) Users
  ├── (Many) BundleProducts ──── (1) Bundles
  ├── (Many) RoutineSteps ──── (1) Routines
  └── (Many) ProductRecommendations ──── (1) Users
```

### Social Community Network
```
Influencers (1) ──────── (0..1) Users
  │
  └── (Many) CommunityPosts

Users (Many) ──────── (Many) Influencers [via Follows]
Users (Many) ──────── (Many) Users [via Follows]

CommunityPosts (1) ──────── (Many) PostComments ──── (1) Users
  │
  ├── (Many) PostLikes ──── (1) Users
  └── (0..1) Scans [for before/after posts]
```

### Admin & Moderation
```
Users [role='admin'] (1) ──────── (Many) AdminLogs
  │
  ├── (Many) ReportedContent [as assigned_admin]
  └── (Many) ContentModerationQueue [as reviewed_by]

Users (1) ──────── (Many) ReportedContent [as reporter]
```

## Key Relationship Patterns

### One-to-Many (1:N)
- Users → Scans
- Users → Routines
- Products → ProductAttributes
- CommunityPosts → PostComments
- Routines → RoutineSteps

### Many-to-Many (M:N)
- Products ↔ Bundles (via BundleProducts)
- Users ↔ Influencers (via Follows)
- Users ↔ Modules (via ProMemberPermissions)

### One-to-One (1:1)
- Users → UserProfiles
- Scans → TrackableSkinScans
- Users → NotificationPreferences
- Routines → RoutineStreaks

### Self-Referencing
- PostComments → PostComments (parent_comment_id for nested comments)
- TrackableSkinScans → Scans (baseline_scan_id)
- ScanHistoryComparisons → Scans (earlier_scan_id, later_scan_id)

## Foreign Key Summary

### Users Table References
- Referenced by: UserProfiles, UserSubscriptions, Scans, ProMemberPermissions, Routines, CommunityPosts, PostComments, PostLikes, ProductReviews, ProductRecommendations, Notifications, NotificationPreferences, ScheduledReminders, Follows, RoutineCompletions, RoutineStreaks, AdminLogs, ReportedContent

### Scans Table References
- References: Users
- Referenced by: ScanParameters, TrackableSkinScans, ScanHistoryComparisons, ProductRecommendations, CommunityPosts

### Products Table References
- References: Brands, Categories
- Referenced by: ProductAttributes, ProductReviews, BundleProducts, RoutineSteps, ProductRecommendations

### Modules Table References
- Referenced by: ProMemberPermissions

### SubscriptionPlans Table References
- Referenced by: UserSubscriptions

## Index Strategy

### Primary Indexes (Clustered)
- All tables: Primary key on UUID column

### Foreign Key Indexes (Non-Clustered)
- All foreign key columns are indexed for join performance

### Composite Indexes
- `DailyScanLimits`: (user_id, scan_date) - Unique constraint
- `ProMemberPermissions`: (user_id, module_id) - Unique constraint
- `PostLikes`: (post_id, user_id) - Unique constraint
- `Follows`: (follower_user_id, following_id, following_type) - Unique constraint
- `RoutineCompletions`: (routine_id, user_id, completion_date) - Unique constraint

### Query Optimization Indexes
- `Scans`: (user_id, scan_date DESC) for user history
- `CommunityPosts`: (created_at DESC) for feed queries
- `Notifications`: (user_id, is_read, sent_at DESC) for notification queries
- `ProductRecommendations`: (user_id, priority ASC) for recommendation queries

## Data Flow Patterns

### Scan Creation Flow
1. Check scan permission → `sp_CheckScanPermission`
2. Create scan record → `Scans`
3. Update daily count → `sp_UpdateDailyScanCount` → `DailyScanLimits`
4. Process scan → Create `ScanParameters`
5. Generate recommendations → `ProductRecommendations`
6. If trackable → Create/Update `TrackableSkinScans`

### Routine Completion Flow
1. User completes routine → `RoutineCompletions`
2. Update streak → `RoutineStreaks`
3. Trigger notification if milestone → `Notifications`

### Content Moderation Flow
1. User creates content → `CommunityPosts`/`PostComments`/`ProductReviews` (status='pending')
2. Auto-flag if needed → `ContentModerationQueue`
3. Admin reviews → Update status to 'approved'/'rejected'
4. Log action → `AdminLogs`

### Pro Permission Flow
1. User upgrades to Pro → `UserSubscriptions` (plan='pro')
2. Admin grants permissions → `sp_GrantProPermission` → `ProMemberPermissions`
3. Application checks permissions → Query `ProMemberPermissions` with module_code

## Cardinality Notes

- **Users to Scans**: High cardinality (users can have many scans over time)
- **Products to Reviews**: Medium-high cardinality (popular products get many reviews)
- **CommunityPosts to Comments**: High cardinality (viral posts get many comments)
- **Users to Routines**: Low-medium cardinality (users typically have 1-3 routines)
- **Scans to Parameters**: Fixed cardinality (15-20 parameters per scan)

## Cascade Behaviors

### ON DELETE CASCADE
- UserProfiles → Users
- ScanParameters → Scans
- TrackableSkinScans → Scans
- RoutineSteps → Routines
- RoutineCompletions → Routines
- PostComments → CommunityPosts
- PostLikes → CommunityPosts
- ProductAttributes → Products
- BundleProducts → Bundles

### ON DELETE SET NULL
- Influencers → Users (if user deleted, keep influencer record)
- CommunityPosts → Scans (if scan deleted, keep post)
- ProductRecommendations → Scans (if scan deleted, keep recommendation)

### ON DELETE RESTRICT
- Most parent-child relationships prevent deletion if children exist

## Temporal Relationships

### Time-Based Tracking
- `DailyScanLimits`: Tracks scans per calendar day
- `RoutineCompletions`: Tracks completion dates for streak calculation
- `ScanHistoryComparisons`: Compares scans across time periods
- `TrackableSkinScans`: Long-term progress tracking

### Audit Trails
- `AdminLogs`: All admin actions with timestamps
- `created_at`/`updated_at`: Most tables track creation and modification times

