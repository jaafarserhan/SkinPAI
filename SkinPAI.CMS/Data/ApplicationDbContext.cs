using Microsoft.EntityFrameworkCore;
using SkinPAI.CMS.Models;
using System.Text;

namespace SkinPAI.CMS.Data;

public class ApplicationDbContext : DbContext
{
    public ApplicationDbContext(DbContextOptions<ApplicationDbContext> options)
        : base(options)
    {
    }

    // User Management
    public DbSet<User> Users { get; set; }
    public DbSet<UserProfile> UserProfiles { get; set; }
    public DbSet<SubscriptionPlan> SubscriptionPlans { get; set; }
    public DbSet<UserSubscription> UserSubscriptions { get; set; }

    // JWT Authentication
    public DbSet<RefreshToken> RefreshTokens { get; set; }
    public DbSet<UserDevice> UserDevices { get; set; }
    public DbSet<PasswordResetToken> PasswordResetTokens { get; set; }
    public DbSet<EmailVerificationToken> EmailVerificationTokens { get; set; }
    public DbSet<JwtTokenBlacklist> JwtTokenBlacklist { get; set; }

    // Pro Member Permissions
    public DbSet<Module> Modules { get; set; }
    public DbSet<ProMemberPermission> ProMemberPermissions { get; set; }

    // Skin Scanning
    public DbSet<Scan> Scans { get; set; }
    public DbSet<TrackableSkinScan> TrackableSkinScans { get; set; }
    public DbSet<ScanParameter> ScanParameters { get; set; }
    public DbSet<DailyScanLimit> DailyScanLimits { get; set; }
    public DbSet<ScanHistoryComparison> ScanHistoryComparisons { get; set; }

    // Products
    public DbSet<Category> Categories { get; set; }
    public DbSet<Brand> Brands { get; set; }
    public DbSet<Product> Products { get; set; }
    public DbSet<ProductAttribute> ProductAttributes { get; set; }
    public DbSet<ProductReview> ProductReviews { get; set; }

    // Bundles
    public DbSet<Bundle> Bundles { get; set; }
    public DbSet<BundleProduct> BundleProducts { get; set; }

    // Social Community
    public DbSet<Influencer> Influencers { get; set; }
    public DbSet<CommunityPost> CommunityPosts { get; set; }
    public DbSet<PostComment> PostComments { get; set; }
    public DbSet<PostLike> PostLikes { get; set; }
    public DbSet<CommentLike> CommentLikes { get; set; }
    public DbSet<Follow> Follows { get; set; }

    // Routines
    public DbSet<Routine> Routines { get; set; }
    public DbSet<RoutineStep> RoutineSteps { get; set; }
    public DbSet<RoutineCompletion> RoutineCompletions { get; set; }
    public DbSet<RoutineStreak> RoutineStreaks { get; set; }

    // Notifications
    public DbSet<Notification> Notifications { get; set; }
    public DbSet<NotificationPreference> NotificationPreferences { get; set; }
    public DbSet<ScheduledReminder> ScheduledReminders { get; set; }

    // Recommendations
    public DbSet<ProductRecommendation> ProductRecommendations { get; set; }
    public DbSet<RecommendationRule> RecommendationRules { get; set; }

    // Admin & Moderation
    public DbSet<AdminLog> AdminLogs { get; set; }
    public DbSet<ReportedContent> ReportedContent { get; set; }
    public DbSet<ContentModerationQueue> ContentModerationQueue { get; set; }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        // Configure column name mappings (PascalCase to snake_case)
        foreach (var entityType in modelBuilder.Model.GetEntityTypes())
        {
            foreach (var property in entityType.GetProperties())
            {
                // Convert PascalCase to snake_case for column names
                var columnName = ConvertToSnakeCase(property.Name);
                property.SetColumnName(columnName);
            }
        }

        // Configure table names to match database
        modelBuilder.Entity<User>().ToTable("Users", "dbo");
        modelBuilder.Entity<UserProfile>().ToTable("UserProfiles", "dbo");
        modelBuilder.Entity<SubscriptionPlan>().ToTable("SubscriptionPlans", "dbo");
        modelBuilder.Entity<UserSubscription>().ToTable("UserSubscriptions", "dbo");
        modelBuilder.Entity<RefreshToken>().ToTable("RefreshTokens", "dbo");
        modelBuilder.Entity<UserDevice>().ToTable("UserDevices", "dbo");
        modelBuilder.Entity<PasswordResetToken>().ToTable("PasswordResetTokens", "dbo");
        modelBuilder.Entity<EmailVerificationToken>().ToTable("EmailVerificationTokens", "dbo");
        modelBuilder.Entity<JwtTokenBlacklist>().ToTable("JwtTokenBlacklist", "dbo");
        modelBuilder.Entity<Module>().ToTable("Modules", "dbo");
        modelBuilder.Entity<ProMemberPermission>().ToTable("ProMemberPermissions", "dbo");
        modelBuilder.Entity<Scan>().ToTable("Scans", "dbo");
        modelBuilder.Entity<TrackableSkinScan>().ToTable("TrackableSkinScans", "dbo");
        modelBuilder.Entity<ScanParameter>().ToTable("ScanParameters", "dbo");
        modelBuilder.Entity<DailyScanLimit>().ToTable("DailyScanLimits", "dbo");
        modelBuilder.Entity<ScanHistoryComparison>().ToTable("ScanHistoryComparisons", "dbo");
        modelBuilder.Entity<Category>().ToTable("Categories", "dbo");
        modelBuilder.Entity<Brand>().ToTable("Brands", "dbo");
        modelBuilder.Entity<Product>().ToTable("Products", "dbo");
        modelBuilder.Entity<ProductAttribute>().ToTable("ProductAttributes", "dbo");
        modelBuilder.Entity<ProductReview>().ToTable("ProductReviews", "dbo");
        modelBuilder.Entity<Bundle>().ToTable("Bundles", "dbo");
        modelBuilder.Entity<BundleProduct>().ToTable("BundleProducts", "dbo");
        modelBuilder.Entity<Influencer>().ToTable("Influencers", "dbo");
        modelBuilder.Entity<CommunityPost>().ToTable("CommunityPosts", "dbo");
        modelBuilder.Entity<PostComment>().ToTable("PostComments", "dbo");
        modelBuilder.Entity<PostLike>().ToTable("PostLikes", "dbo");
        modelBuilder.Entity<CommentLike>().ToTable("CommentLikes", "dbo");
        modelBuilder.Entity<Follow>().ToTable("Follows", "dbo");
        modelBuilder.Entity<Routine>().ToTable("Routines", "dbo");
        modelBuilder.Entity<RoutineStep>().ToTable("RoutineSteps", "dbo");
        modelBuilder.Entity<RoutineCompletion>().ToTable("RoutineCompletions", "dbo");
        modelBuilder.Entity<RoutineStreak>().ToTable("RoutineStreaks", "dbo");
        modelBuilder.Entity<Notification>().ToTable("Notifications", "dbo");
        modelBuilder.Entity<NotificationPreference>().ToTable("NotificationPreferences", "dbo");
        modelBuilder.Entity<ScheduledReminder>().ToTable("ScheduledReminders", "dbo");
        modelBuilder.Entity<ProductRecommendation>().ToTable("ProductRecommendations", "dbo");
        modelBuilder.Entity<RecommendationRule>().ToTable("RecommendationRules", "dbo");
        modelBuilder.Entity<AdminLog>().ToTable("AdminLogs", "dbo");
        modelBuilder.Entity<ReportedContent>().ToTable("ReportedContent", "dbo");
        modelBuilder.Entity<ContentModerationQueue>().ToTable("ContentModerationQueue", "dbo");

        // Configure primary keys
        modelBuilder.Entity<User>().HasKey(u => u.UserId);
        modelBuilder.Entity<UserProfile>().HasKey(p => p.ProfileId);
        modelBuilder.Entity<SubscriptionPlan>().HasKey(p => p.PlanId);
        modelBuilder.Entity<UserSubscription>().HasKey(s => s.SubscriptionId);
        modelBuilder.Entity<RefreshToken>().HasKey(t => t.TokenId);
        modelBuilder.Entity<UserDevice>().HasKey(d => d.DeviceId);
        modelBuilder.Entity<PasswordResetToken>().HasKey(t => t.TokenId);
        modelBuilder.Entity<EmailVerificationToken>().HasKey(t => t.TokenId);
        modelBuilder.Entity<JwtTokenBlacklist>().HasKey(b => b.BlacklistId);
        modelBuilder.Entity<Module>().HasKey(m => m.ModuleId);
        modelBuilder.Entity<ProMemberPermission>().HasKey(p => p.PermissionId);
        modelBuilder.Entity<Scan>().HasKey(s => s.ScanId);
        modelBuilder.Entity<TrackableSkinScan>().HasKey(t => t.TrackingId);
        modelBuilder.Entity<ScanParameter>().HasKey(p => p.ParameterId);
        modelBuilder.Entity<DailyScanLimit>().HasKey(t => t.TrackingId);
        modelBuilder.Entity<ScanHistoryComparison>().HasKey(c => c.ComparisonId);
        modelBuilder.Entity<Category>().HasKey(c => c.CategoryId);
        modelBuilder.Entity<Brand>().HasKey(b => b.BrandId);
        modelBuilder.Entity<Product>().HasKey(p => p.ProductId);
        modelBuilder.Entity<ProductAttribute>().HasKey(a => a.AttributeId);
        modelBuilder.Entity<ProductReview>().HasKey(r => r.ReviewId);
        modelBuilder.Entity<Bundle>().HasKey(b => b.BundleId);
        modelBuilder.Entity<BundleProduct>().HasKey(bp => bp.BundleProductId);
        modelBuilder.Entity<Influencer>().HasKey(i => i.InfluencerId);
        modelBuilder.Entity<CommunityPost>().HasKey(p => p.PostId);
        modelBuilder.Entity<PostComment>().HasKey(c => c.CommentId);
        modelBuilder.Entity<PostLike>().HasKey(l => l.LikeId);
        modelBuilder.Entity<CommentLike>().HasKey(l => l.LikeId);
        modelBuilder.Entity<Follow>().HasKey(f => f.FollowId);
        modelBuilder.Entity<Routine>().HasKey(r => r.RoutineId);
        modelBuilder.Entity<RoutineStep>().HasKey(s => s.StepId);
        modelBuilder.Entity<RoutineCompletion>().HasKey(c => c.CompletionId);
        modelBuilder.Entity<RoutineStreak>().HasKey(s => s.StreakId);
        modelBuilder.Entity<Notification>().HasKey(n => n.NotificationId);
        modelBuilder.Entity<NotificationPreference>().HasKey(p => p.PreferenceId);
        modelBuilder.Entity<ScheduledReminder>().HasKey(r => r.ReminderId);
        modelBuilder.Entity<ProductRecommendation>().HasKey(r => r.RecommendationId);
        modelBuilder.Entity<RecommendationRule>().HasKey(r => r.RuleId);
        modelBuilder.Entity<AdminLog>().HasKey(l => l.LogId);
        modelBuilder.Entity<ReportedContent>().HasKey(r => r.ReportId);
        modelBuilder.Entity<ContentModerationQueue>().HasKey(q => q.QueueId);
    }

    private static string ConvertToSnakeCase(string input)
    {
        if (string.IsNullOrEmpty(input))
            return input;

        var result = new StringBuilder();
        result.Append(char.ToLowerInvariant(input[0]));

        for (int i = 1; i < input.Length; i++)
        {
            if (char.IsUpper(input[i]))
            {
                result.Append('_');
                result.Append(char.ToLowerInvariant(input[i]));
            }
            else
            {
                result.Append(input[i]);
            }
        }

        return result.ToString();
    }
}
