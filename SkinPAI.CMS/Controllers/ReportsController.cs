using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SkinPAI.CMS.Attributes;
using SkinPAI.CMS.Data;
using SkinPAI.CMS.Models;

namespace SkinPAI.CMS.Controllers;

[AuthorizeAdmin]
public class ReportsController : Controller
{
    private readonly ApplicationDbContext _context;

    public ReportsController(ApplicationDbContext context)
    {
        _context = context;
    }

    // GET: Reports
    public async Task<IActionResult> Index()
    {
        ViewData["Title"] = "Reports & Statistics";

        var model = new ReportsViewModel
        {
            TotalUsers = await _context.Users.CountAsync(),
            ActiveUsers = await _context.Users.CountAsync(u => u.IsActive),
            TotalProducts = await _context.Products.CountAsync(),
            ActiveProducts = await _context.Products.CountAsync(p => p.IsActive),
            TotalScans = await _context.Scans.CountAsync(),
            CompletedScans = await _context.Scans.CountAsync(s => s.ScanStatus == "completed"),
            TotalReports = await _context.ReportedContent.CountAsync(),
            PendingReports = await _context.ReportedContent.CountAsync(r => r.Status == "pending"),
            TotalPosts = await _context.CommunityPosts.CountAsync(),
            TotalReviews = await _context.ProductReviews.CountAsync(),
            RecentUsers = await _context.Users
                .OrderByDescending(u => u.CreatedAt)
                .Take(10)
                .ToListAsync(),
            RecentScans = await _context.Scans
                .Include(s => s.User)
                .OrderByDescending(s => s.CreatedAt)
                .Take(10)
                .ToListAsync(),
            TopProducts = await _context.Products
                .OrderByDescending(p => p.RatingAverage ?? 0)
                .Take(10)
                .Include(p => p.Brand)
                .Include(p => p.Category)
                .ToListAsync()
        };

        // User growth (last 30 days)
        var thirtyDaysAgo = DateTime.UtcNow.AddDays(-30);
        model.NewUsersLast30Days = await _context.Users
            .CountAsync(u => u.CreatedAt >= thirtyDaysAgo);

        // Scan statistics
        model.ScansLast30Days = await _context.Scans
            .CountAsync(s => s.CreatedAt >= thirtyDaysAgo);

        // User roles breakdown
        model.UsersByRole = await _context.Users
            .GroupBy(u => u.Role)
            .Select(g => new { Role = g.Key, Count = g.Count() })
            .ToDictionaryAsync(x => x.Role, x => x.Count);

        return View(model);
    }

    // GET: Reports/Users
    public async Task<IActionResult> Users()
    {
        ViewData["Title"] = "User Reports";

        var model = new UserReportsViewModel
        {
            TotalUsers = await _context.Users.CountAsync(),
            ActiveUsers = await _context.Users.CountAsync(u => u.IsActive),
            GuestUsers = await _context.Users.CountAsync(u => u.Role == "guest"),
            MemberUsers = await _context.Users.CountAsync(u => u.Role == "member"),
            ProUsers = await _context.Users.CountAsync(u => u.Role == "pro"),
            AdminUsers = await _context.Users.CountAsync(u => u.Role == "admin"),
            VerifiedUsers = await _context.Users.CountAsync(u => u.EmailVerified),
            UsersWithSubscriptions = await _context.UserSubscriptions
                .Where(us => us.Status == "active")
                .Select(us => us.UserId)
                .Distinct()
                .CountAsync()
        };

        // Growth over time
        var last7Days = DateTime.UtcNow.AddDays(-7);
        var last30Days = DateTime.UtcNow.AddDays(-30);
        var last90Days = DateTime.UtcNow.AddDays(-90);

        model.NewUsersLast7Days = await _context.Users.CountAsync(u => u.CreatedAt >= last7Days);
        model.NewUsersLast30Days = await _context.Users.CountAsync(u => u.CreatedAt >= last30Days);
        model.NewUsersLast90Days = await _context.Users.CountAsync(u => u.CreatedAt >= last90Days);

        return View(model);
    }

    // GET: Reports/Products
    public async Task<IActionResult> Products()
    {
        ViewData["Title"] = "Product Reports";

        var model = new ProductReportsViewModel
        {
            TotalProducts = await _context.Products.CountAsync(),
            ActiveProducts = await _context.Products.CountAsync(p => p.IsActive),
            FeaturedProducts = await _context.Products.CountAsync(p => p.IsFeatured),
            ProductsByCategory = await _context.Products
                .GroupBy(p => p.CategoryId)
                .Select(g => new { CategoryId = g.Key, Count = g.Count() })
                .Join(_context.Categories, g => g.CategoryId, c => c.CategoryId, (g, c) => new { c.CategoryName, g.Count })
                .ToDictionaryAsync(x => x.CategoryName, x => x.Count),
            ProductsByBrand = await _context.Products
                .GroupBy(p => p.BrandId)
                .Select(g => new { BrandId = g.Key, Count = g.Count() })
                .Join(_context.Brands, g => g.BrandId, b => b.BrandId, (g, b) => new { b.BrandName, g.Count })
                .ToDictionaryAsync(x => x.BrandName, x => x.Count),
            AverageRating = await _context.Products
                .Where(p => p.RatingAverage.HasValue)
                .AverageAsync(p => (double?)p.RatingAverage) ?? 0,
            TotalReviews = await _context.ProductReviews.CountAsync()
        };

        return View(model);
    }

    // GET: Reports/Scans
    public async Task<IActionResult> Scans()
    {
        ViewData["Title"] = "Scan Reports";

        var model = new ScanReportsViewModel
        {
            TotalScans = await _context.Scans.CountAsync(),
            CompletedScans = await _context.Scans.CountAsync(s => s.ScanStatus == "completed"),
            ProcessingScans = await _context.Scans.CountAsync(s => s.ScanStatus == "processing"),
            FailedScans = await _context.Scans.CountAsync(s => s.ScanStatus == "failed"),
            TrackableScans = await _context.Scans.CountAsync(s => s.IsTrackable),
            AverageSkinScore = await _context.Scans
                .Where(s => s.OverallSkinScore.HasValue)
                .AverageAsync(s => (double?)s.OverallSkinScore) ?? 0,
            ScansLast7Days = await _context.Scans.CountAsync(s => s.CreatedAt >= DateTime.UtcNow.AddDays(-7)),
            ScansLast30Days = await _context.Scans.CountAsync(s => s.CreatedAt >= DateTime.UtcNow.AddDays(-30))
        };

        return View(model);
    }
}

// View Models
public class ReportsViewModel
{
    public int TotalUsers { get; set; }
    public int ActiveUsers { get; set; }
    public int TotalProducts { get; set; }
    public int ActiveProducts { get; set; }
    public int TotalScans { get; set; }
    public int CompletedScans { get; set; }
    public int TotalReports { get; set; }
    public int PendingReports { get; set; }
    public int TotalPosts { get; set; }
    public int TotalReviews { get; set; }
    public int NewUsersLast30Days { get; set; }
    public int ScansLast30Days { get; set; }
    public Dictionary<string, int> UsersByRole { get; set; } = new();
    public List<User> RecentUsers { get; set; } = new();
    public List<Scan> RecentScans { get; set; } = new();
    public List<Product> TopProducts { get; set; } = new();
}

public class UserReportsViewModel
{
    public int TotalUsers { get; set; }
    public int ActiveUsers { get; set; }
    public int GuestUsers { get; set; }
    public int MemberUsers { get; set; }
    public int ProUsers { get; set; }
    public int AdminUsers { get; set; }
    public int VerifiedUsers { get; set; }
    public int UsersWithSubscriptions { get; set; }
    public int NewUsersLast7Days { get; set; }
    public int NewUsersLast30Days { get; set; }
    public int NewUsersLast90Days { get; set; }
}

public class ProductReportsViewModel
{
    public int TotalProducts { get; set; }
    public int ActiveProducts { get; set; }
    public int FeaturedProducts { get; set; }
    public Dictionary<string, int> ProductsByCategory { get; set; } = new();
    public Dictionary<string, int> ProductsByBrand { get; set; } = new();
    public double AverageRating { get; set; }
    public int TotalReviews { get; set; }
}

public class ScanReportsViewModel
{
    public int TotalScans { get; set; }
    public int CompletedScans { get; set; }
    public int ProcessingScans { get; set; }
    public int FailedScans { get; set; }
    public int TrackableScans { get; set; }
    public double AverageSkinScore { get; set; }
    public int ScansLast7Days { get; set; }
    public int ScansLast30Days { get; set; }
}

