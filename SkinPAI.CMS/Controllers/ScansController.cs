using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SkinPAI.CMS.Attributes;
using SkinPAI.CMS.Data;
using SkinPAI.CMS.Models;

namespace SkinPAI.CMS.Controllers;

[AuthorizeAdmin]
public class ScansController : Controller
{
    private readonly ApplicationDbContext _context;

    public ScansController(ApplicationDbContext context)
    {
        _context = context;
    }

    // GET: Scans
    public async Task<IActionResult> Index(string search, string status, Guid? userId, string sortBy, string sortOrder)
    {
        ViewData["Title"] = "Scan Management";

        var query = _context.Scans
            .Include(s => s.User)
            .Include(s => s.ScanParameters)
            .AsQueryable();

        // Search
        if (!string.IsNullOrEmpty(search))
        {
            query = query.Where(s => 
                s.User != null && s.User.Email.Contains(search));
        }

        // Filter by status
        if (!string.IsNullOrEmpty(status) && status != "all")
        {
            query = query.Where(s => s.ScanStatus == status);
        }

        // Filter by user
        if (userId.HasValue)
        {
            query = query.Where(s => s.UserId == userId.Value);
        }

        // Sorting
        sortBy ??= "createdAt";
        sortOrder ??= "desc";

        query = sortBy.ToLower() switch
        {
            "user" => sortOrder == "asc" ? query.OrderBy(s => s.User != null ? s.User.Email : "") : query.OrderByDescending(s => s.User != null ? s.User.Email : ""),
            "status" => sortOrder == "asc" ? query.OrderBy(s => s.ScanStatus) : query.OrderByDescending(s => s.ScanStatus),
            "score" => sortOrder == "asc" ? query.OrderBy(s => s.OverallSkinScore ?? 0) : query.OrderByDescending(s => s.OverallSkinScore ?? 0),
            "createdat" => sortOrder == "asc" ? query.OrderBy(s => s.CreatedAt) : query.OrderByDescending(s => s.CreatedAt),
            _ => query.OrderByDescending(s => s.CreatedAt)
        };

        ViewBag.Users = new Microsoft.AspNetCore.Mvc.Rendering.SelectList(
            await _context.Users.OrderBy(u => u.Email).ToListAsync(), 
            "UserId", "Email", userId);
        ViewBag.Search = search;
        ViewBag.Status = status;
        ViewBag.UserId = userId;
        ViewBag.SortBy = sortBy;
        ViewBag.SortOrder = sortOrder;

        var scans = await query.ToListAsync();
        return View(scans);
    }

    // GET: Scans/Details/5
    public async Task<IActionResult> Details(Guid? id)
    {
        if (id == null)
        {
            return NotFound();
        }

        var scan = await _context.Scans
            .Include(s => s.User)
            .Include(s => s.ScanParameters)
            .FirstOrDefaultAsync(m => m.ScanId == id);

        if (scan == null)
        {
            return NotFound();
        }

        ViewData["Title"] = "Scan Details";
        return View(scan);
    }
}

