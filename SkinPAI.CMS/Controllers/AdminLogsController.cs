using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SkinPAI.CMS.Attributes;
using SkinPAI.CMS.Data;
using SkinPAI.CMS.Models;

namespace SkinPAI.CMS.Controllers;

[AuthorizeAdmin]
public class AdminLogsController : Controller
{
    private readonly ApplicationDbContext _context;

    public AdminLogsController(ApplicationDbContext context)
    {
        _context = context;
    }

    // GET: AdminLogs
    public async Task<IActionResult> Index(string search, string actionType, string entityType, Guid? adminId, string sortBy, string sortOrder)
    {
        ViewData["Title"] = "Admin Logs";

        var query = _context.AdminLogs
            .Include(l => l.AdminUser)
            .AsQueryable();

        // Search
        if (!string.IsNullOrEmpty(search))
        {
            query = query.Where(l => 
                l.ActionDetails.Contains(search) ||
                (l.AdminUser != null && l.AdminUser.Email.Contains(search)));
        }

        // Filter by action type
        if (!string.IsNullOrEmpty(actionType) && actionType != "all")
        {
            query = query.Where(l => l.ActionType == actionType);
        }

        // Filter by entity type
        if (!string.IsNullOrEmpty(entityType) && entityType != "all")
        {
            query = query.Where(l => l.TargetEntityType == entityType);
        }

        // Filter by admin user
        if (adminId.HasValue)
        {
            query = query.Where(l => l.AdminUserId == adminId.Value);
        }

        // Sorting
        sortBy ??= "timestamp";
        sortOrder ??= "desc";

        query = sortBy.ToLower() switch
        {
            "admin" => sortOrder == "asc" ? query.OrderBy(l => l.AdminUser != null ? l.AdminUser.Email : "") : query.OrderByDescending(l => l.AdminUser != null ? l.AdminUser.Email : ""),
            "action" => sortOrder == "asc" ? query.OrderBy(l => l.ActionType) : query.OrderByDescending(l => l.ActionType),
            "entity" => sortOrder == "asc" ? query.OrderBy(l => l.TargetEntityType) : query.OrderByDescending(l => l.TargetEntityType),
            "timestamp" => sortOrder == "asc" ? query.OrderBy(l => l.Timestamp) : query.OrderByDescending(l => l.Timestamp),
            _ => query.OrderByDescending(l => l.Timestamp)
        };

        ViewBag.Search = search;
        ViewBag.ActionType = actionType;
        ViewBag.EntityType = entityType;
        ViewBag.AdminId = adminId;
        ViewBag.SortBy = sortBy;
        ViewBag.SortOrder = sortOrder;

        // Get admin users for filter dropdown
        ViewBag.Admins = new Microsoft.AspNetCore.Mvc.Rendering.SelectList(
            await _context.Users.Where(u => u.Role == "admin").OrderBy(u => u.Email).ToListAsync(),
            "UserId", "Email", adminId);

        var logs = await query.Take(1000).ToListAsync(); // Limit to 1000 most recent
        return View(logs);
    }

    // GET: AdminLogs/Details/5
    public async Task<IActionResult> Details(Guid? id)
    {
        if (id == null)
        {
            return NotFound();
        }

        var adminLog = await _context.AdminLogs
            .Include(l => l.AdminUser)
            .FirstOrDefaultAsync(m => m.LogId == id);

        if (adminLog == null)
        {
            return NotFound();
        }

        ViewData["Title"] = "Admin Log Details";
        return View(adminLog);
    }
}

