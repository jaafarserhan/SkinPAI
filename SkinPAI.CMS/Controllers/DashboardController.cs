using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SkinPAI.CMS.Attributes;
using SkinPAI.CMS.Data;
using SkinPAI.CMS.Models;

namespace SkinPAI.CMS.Controllers;

[AuthorizeAdmin]
public class DashboardController : Controller
{
    private readonly ApplicationDbContext _context;

    public DashboardController(ApplicationDbContext context)
    {
        _context = context;
    }

    public async Task<IActionResult> Index()
    {
        ViewData["Title"] = "Dashboard";

        var thirtyDaysAgo = DateTime.UtcNow.AddDays(-30);
        var sevenDaysAgo = DateTime.UtcNow.AddDays(-7);
        var today = DateTime.UtcNow.Date;

        var stats = new DashboardStats
        {
            // Users
            TotalUsers = await _context.Users.CountAsync(),
            ActiveUsers = await _context.Users.CountAsync(u => u.IsActive),
            GuestUsers = await _context.Users.CountAsync(u => u.Role == "guest"),
            MemberUsers = await _context.Users.CountAsync(u => u.Role == "member"),
            ProUsers = await _context.Users.CountAsync(u => u.Role == "pro"),
            NewUsersLast30Days = await _context.Users.CountAsync(u => u.CreatedAt >= thirtyDaysAgo),
            NewUsersLast7Days = await _context.Users.CountAsync(u => u.CreatedAt >= sevenDaysAgo),
            NewUsersToday = await _context.Users.CountAsync(u => u.CreatedAt >= today),

            // Scans
            TotalScans = await _context.Scans.CountAsync(),
            CompletedScans = await _context.Scans.CountAsync(s => s.ScanStatus == "completed"),
            ProcessingScans = await _context.Scans.CountAsync(s => s.ScanStatus == "processing"),
            FailedScans = await _context.Scans.CountAsync(s => s.ScanStatus == "failed"),
            NewScansLast30Days = await _context.Scans.CountAsync(s => s.CreatedAt >= thirtyDaysAgo),
            NewScansLast7Days = await _context.Scans.CountAsync(s => s.CreatedAt >= sevenDaysAgo),
            NewScansToday = await _context.Scans.CountAsync(s => s.CreatedAt >= today),
            AverageSkinScore = await _context.Scans
                .Where(s => s.OverallSkinScore != null)
                .Select(s => (double?)s.OverallSkinScore)
                .AverageAsync() ?? 0,

            // Products
            TotalProducts = await _context.Products.CountAsync(),
            ActiveProducts = await _context.Products.CountAsync(p => p.IsActive),
            FeaturedProducts = await _context.Products.CountAsync(p => p.IsFeatured),
            InStockProducts = await _context.Products.CountAsync(p => p.StockStatus == "in_stock"),
            OutOfStockProducts = await _context.Products.CountAsync(p => p.StockStatus == "out_of_stock"),

            // Categories & Brands
            TotalCategories = await _context.Categories.CountAsync(),
            ActiveCategories = await _context.Categories.CountAsync(c => c.IsActive),
            TotalBrands = await _context.Brands.CountAsync(),
            ActiveBrands = await _context.Brands.CountAsync(b => b.IsActive),
            VerifiedBrands = await _context.Brands.CountAsync(b => b.IsVerified),

            // Community
            TotalPosts = await _context.CommunityPosts.CountAsync(),
            ApprovedPosts = await _context.CommunityPosts.CountAsync(p => p.ModerationStatus == "approved"),
            PendingPosts = await _context.CommunityPosts.CountAsync(p => p.ModerationStatus == "pending"),
            RejectedPosts = await _context.CommunityPosts.CountAsync(p => p.ModerationStatus == "rejected"),
            TotalComments = await _context.PostComments.CountAsync(),
            TotalLikes = await _context.PostLikes.CountAsync(),

            // Reviews
            TotalReviews = await _context.ProductReviews.CountAsync(),
            PendingReviews = await _context.ProductReviews.CountAsync(r => r.ModerationStatus == "pending"),
            ApprovedReviews = await _context.ProductReviews.CountAsync(r => r.ModerationStatus == "approved"),
            AverageRating = await _context.ProductReviews
                .Where(r => r.Rating != null)
                .Select(r => (double?)r.Rating)
                .AverageAsync() ?? 0,

            // Moderation
            PendingModeration = await _context.ContentModerationQueue.CountAsync(q => q.Status == "pending"),
            ReportedContent = await _context.ReportedContent.CountAsync(r => r.Status == "pending"),
            TotalAdminActions = await _context.AdminLogs.CountAsync(),
            AdminActionsLast30Days = await _context.AdminLogs.CountAsync(l => l.Timestamp >= thirtyDaysAgo),

            // Routines
            TotalRoutines = await _context.Routines.CountAsync(),
            ActiveRoutines = await _context.Routines.CountAsync(r => r.IsActive),
            TotalRoutineCompletions = await _context.RoutineCompletions.CountAsync(),

            // Subscriptions
            ActiveSubscriptions = await _context.UserSubscriptions.CountAsync(s => s.Status == "active"),
            ExpiredSubscriptions = await _context.UserSubscriptions.CountAsync(s => s.Status == "expired"),

            // Recent Data
            RecentScans = await _context.Scans
                .Include(s => s.User)
                .OrderByDescending(s => s.CreatedAt)
                .Take(10)
                .ToListAsync(),
            RecentUsers = await _context.Users
                .OrderByDescending(u => u.CreatedAt)
                .Take(10)
                .ToListAsync(),
            RecentPosts = await _context.CommunityPosts
                .Include(p => p.User)
                .OrderByDescending(p => p.CreatedAt)
                .Take(10)
                .ToListAsync(),
            RecentReviews = await _context.ProductReviews
                .Include(r => r.User)
                .Include(r => r.Product)
                .OrderByDescending(r => r.CreatedAt)
                .Take(10)
                .ToListAsync(),
            RecentAdminActions = await _context.AdminLogs
                .Include(l => l.AdminUser)
                .OrderByDescending(l => l.Timestamp)
                .Take(10)
                .ToListAsync()
        };

        return View(stats);
    }
}

public class DashboardStats
{
    // Users
    public int TotalUsers { get; set; }
    public int ActiveUsers { get; set; }
    public int GuestUsers { get; set; }
    public int MemberUsers { get; set; }
    public int ProUsers { get; set; }
    public int NewUsersLast30Days { get; set; }
    public int NewUsersLast7Days { get; set; }
    public int NewUsersToday { get; set; }

    // Scans
    public int TotalScans { get; set; }
    public int CompletedScans { get; set; }
    public int ProcessingScans { get; set; }
    public int FailedScans { get; set; }
    public int NewScansLast30Days { get; set; }
    public int NewScansLast7Days { get; set; }
    public int NewScansToday { get; set; }
    public double AverageSkinScore { get; set; }

    // Products
    public int TotalProducts { get; set; }
    public int ActiveProducts { get; set; }
    public int FeaturedProducts { get; set; }
    public int InStockProducts { get; set; }
    public int OutOfStockProducts { get; set; }

    // Categories & Brands
    public int TotalCategories { get; set; }
    public int ActiveCategories { get; set; }
    public int TotalBrands { get; set; }
    public int ActiveBrands { get; set; }
    public int VerifiedBrands { get; set; }

    // Community
    public int TotalPosts { get; set; }
    public int ApprovedPosts { get; set; }
    public int PendingPosts { get; set; }
    public int RejectedPosts { get; set; }
    public int TotalComments { get; set; }
    public int TotalLikes { get; set; }

    // Reviews
    public int TotalReviews { get; set; }
    public int PendingReviews { get; set; }
    public int ApprovedReviews { get; set; }
    public double AverageRating { get; set; }

    // Moderation
    public int PendingModeration { get; set; }
    public int ReportedContent { get; set; }
    public int TotalAdminActions { get; set; }
    public int AdminActionsLast30Days { get; set; }

    // Routines
    public int TotalRoutines { get; set; }
    public int ActiveRoutines { get; set; }
    public int TotalRoutineCompletions { get; set; }

    // Subscriptions
    public int ActiveSubscriptions { get; set; }
    public int ExpiredSubscriptions { get; set; }

    // Recent Data
    public List<Scan> RecentScans { get; set; } = new();
    public List<User> RecentUsers { get; set; } = new();
    public List<CommunityPost> RecentPosts { get; set; } = new();
    public List<ProductReview> RecentReviews { get; set; } = new();
    public List<AdminLog> RecentAdminActions { get; set; } = new();
}
