using Microsoft.EntityFrameworkCore;
using SkinPAI.API.Models;

namespace SkinPAI.API.Data;

public class ApplicationDbContext : DbContext
{
    public ApplicationDbContext(DbContextOptions<ApplicationDbContext> options)
        : base(options)
    {
    }

    // User Management
    public DbSet<User> Users { get; set; }
    public DbSet<UserSkinProfile> UserSkinProfiles { get; set; }
    public DbSet<RefreshToken> RefreshTokens { get; set; }

    // Skin Analysis
    public DbSet<ScanResult> ScanResults { get; set; }
    public DbSet<ScanRecommendation> ScanRecommendations { get; set; }
    public DbSet<DailyScanLimit> DailyScanLimits { get; set; }

    // Products
    public DbSet<Brand> Brands { get; set; }
    public DbSet<Category> Categories { get; set; }
    public DbSet<Product> Products { get; set; }
    public DbSet<ProductReview> ProductReviews { get; set; }

    // Community
    public DbSet<CreatorStation> CreatorStations { get; set; }
    public DbSet<Post> Posts { get; set; }
    public DbSet<Comment> Comments { get; set; }
    public DbSet<Like> Likes { get; set; }
    public DbSet<Follow> Follows { get; set; }
    public DbSet<PostProduct> PostProducts { get; set; }

    // Subscriptions & Payments
    public DbSet<Subscription> Subscriptions { get; set; }
    public DbSet<Transaction> Transactions { get; set; }
    public DbSet<WalletTransaction> WalletTransactions { get; set; }

    // Notifications
    public DbSet<Notification> Notifications { get; set; }
    public DbSet<NotificationSetting> NotificationSettings { get; set; }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);

        // User constraints
        modelBuilder.Entity<User>()
            .HasIndex(u => u.Email)
            .IsUnique();

        modelBuilder.Entity<User>()
            .HasCheckConstraint("CK_MaxScans", 
                "(MembershipType = 'Guest' AND MaxScans = 1) OR " +
                "(MembershipType = 'Member' AND MaxScans = 5) OR " +
                "(MembershipType = 'Pro' AND MaxScans = 9999)");

        // UserSkinProfile - one per user
        modelBuilder.Entity<UserSkinProfile>()
            .HasIndex(usp => usp.UserId)
            .IsUnique();

        // DailyScanLimit - unique per user per date
        modelBuilder.Entity<DailyScanLimit>()
            .HasIndex(dsl => new { dsl.UserId, dsl.ScanDate })
            .IsUnique();

        // CreatorStation - one per user, username unique
        modelBuilder.Entity<CreatorStation>()
            .HasIndex(cs => cs.UserId)
            .IsUnique();

        modelBuilder.Entity<CreatorStation>()
            .HasIndex(cs => cs.StationUsername)
            .IsUnique();

        // Follow - unique follower-following combination
        modelBuilder.Entity<Follow>()
            .HasIndex(f => new { f.FollowerUserId, f.FollowingStationId })
            .IsUnique();

        // Like - unique user-post or user-comment combination
        modelBuilder.Entity<Like>()
            .HasIndex(l => new { l.UserId, l.PostId })
            .IsUnique()
            .HasFilter("[PostId] IS NOT NULL");

        modelBuilder.Entity<Like>()
            .HasIndex(l => new { l.UserId, l.CommentId })
            .IsUnique()
            .HasFilter("[CommentId] IS NOT NULL");

        // PostProduct - unique post-product combination
        modelBuilder.Entity<PostProduct>()
            .HasIndex(pp => new { pp.PostId, pp.ProductId })
            .IsUnique();

        // ProductReview - one review per user per product
        modelBuilder.Entity<ProductReview>()
            .HasIndex(pr => new { pr.UserId, pr.ProductId })
            .IsUnique();

        // NotificationSettings - one per user
        modelBuilder.Entity<NotificationSetting>()
            .HasIndex(ns => ns.UserId)
            .IsUnique();

        // Relationships
        modelBuilder.Entity<User>()
            .HasOne(u => u.SkinProfile)
            .WithOne(usp => usp.User)
            .HasForeignKey<UserSkinProfile>(usp => usp.UserId)
            .OnDelete(DeleteBehavior.Cascade);

        modelBuilder.Entity<ScanResult>()
            .HasMany(sr => sr.Recommendations)
            .WithOne(sr => sr.ScanResult)
            .HasForeignKey(sr => sr.ScanResultId)
            .OnDelete(DeleteBehavior.Cascade);

        modelBuilder.Entity<Post>()
            .HasMany(p => p.Comments)
            .WithOne(c => c.Post)
            .HasForeignKey(c => c.PostId)
            .OnDelete(DeleteBehavior.Cascade);

        // Comment relationships - use Restrict for User to prevent cascade cycles
        modelBuilder.Entity<Comment>()
            .HasOne(c => c.User)
            .WithMany()
            .HasForeignKey(c => c.UserId)
            .OnDelete(DeleteBehavior.Restrict);

        modelBuilder.Entity<Comment>()
            .HasMany(c => c.Replies)
            .WithOne(c => c.ParentComment)
            .HasForeignKey(c => c.ParentCommentId)
            .OnDelete(DeleteBehavior.Restrict);

        // Follow relationships - use Restrict to prevent cascade cycles
        modelBuilder.Entity<Follow>()
            .HasOne(f => f.FollowerUser)
            .WithMany()
            .HasForeignKey(f => f.FollowerUserId)
            .OnDelete(DeleteBehavior.Restrict);

        modelBuilder.Entity<Follow>()
            .HasOne(f => f.FollowingStation)
            .WithMany(cs => cs.Followers)
            .HasForeignKey(f => f.FollowingStationId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}

