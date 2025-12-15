using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SkinPAI.CMS.Attributes;
using SkinPAI.CMS.Data;
using SkinPAI.CMS.Models;

namespace SkinPAI.CMS.Controllers;

[AuthorizeAdmin]
public class UsersController : Controller
{
    private readonly ApplicationDbContext _context;

    public UsersController(ApplicationDbContext context)
    {
        _context = context;
    }

    // GET: Users
    public async Task<IActionResult> Index(string search, string role, string status, string sortBy, string sortOrder)
    {
        ViewData["Title"] = "User Management";

        var query = _context.Users
            .Include(u => u.UserProfile)
            .Include(u => u.UserSubscriptions)
                .ThenInclude(us => us.Plan)
            .AsQueryable();

        // Search
        if (!string.IsNullOrEmpty(search))
        {
            query = query.Where(u => 
                u.Email.Contains(search) || 
                u.DisplayName != null && u.DisplayName.Contains(search));
        }

        // Filter by role
        if (!string.IsNullOrEmpty(role) && role != "all")
        {
            query = query.Where(u => u.Role == role);
        }

        // Filter by status
        if (!string.IsNullOrEmpty(status) && status != "all")
        {
            bool isActive = status == "active";
            query = query.Where(u => u.IsActive == isActive);
        }

        // Sorting
        sortBy ??= "createdAt";
        sortOrder ??= "desc";

        query = sortBy.ToLower() switch
        {
            "email" => sortOrder == "asc" ? query.OrderBy(u => u.Email) : query.OrderByDescending(u => u.Email),
            "role" => sortOrder == "asc" ? query.OrderBy(u => u.Role) : query.OrderByDescending(u => u.Role),
            "createdat" => sortOrder == "asc" ? query.OrderBy(u => u.CreatedAt) : query.OrderByDescending(u => u.CreatedAt),
            "lastlogin" => sortOrder == "asc" ? query.OrderBy(u => u.LastLogin ?? DateTime.MinValue) : query.OrderByDescending(u => u.LastLogin ?? DateTime.MinValue),
            _ => query.OrderByDescending(u => u.CreatedAt)
        };

        ViewBag.Search = search;
        ViewBag.Role = role;
        ViewBag.Status = status;
        ViewBag.SortBy = sortBy;
        ViewBag.SortOrder = sortOrder;

        var users = await query.ToListAsync();
        return View(users);
    }

    // GET: Users/Details/5
    public async Task<IActionResult> Details(Guid? id)
    {
        if (id == null)
        {
            return NotFound();
        }

        var user = await _context.Users
            .Include(u => u.UserProfile)
            .Include(u => u.UserSubscriptions)
                .ThenInclude(us => us.Plan)
            .Include(u => u.Scans)
            .Include(u => u.CommunityPosts)
            .Include(u => u.ProductReviews)
            .FirstOrDefaultAsync(m => m.UserId == id);

        if (user == null)
        {
            return NotFound();
        }

        ViewData["Title"] = "User Details";
        return View(user);
    }

    // GET: Users/Create
    public IActionResult Create()
    {
        ViewData["Title"] = "Create User";
        ViewBag.SubscriptionPlans = _context.SubscriptionPlans.Where(p => p.IsActive).ToList();
        return View();
    }

    // POST: Users/Create
    [HttpPost]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> Create([Bind("Email,PasswordHash,Role,DisplayName,IsActive,EmailVerified")] User user)
    {
        if (ModelState.IsValid)
        {
            user.UserId = Guid.NewGuid();
            user.CreatedAt = DateTime.UtcNow;
            user.UpdatedAt = DateTime.UtcNow;
            _context.Add(user);
            await _context.SaveChangesAsync();
            return RedirectToAction(nameof(Index));
        }
        ViewBag.SubscriptionPlans = _context.SubscriptionPlans.Where(p => p.IsActive).ToList();
        return View(user);
    }

    // GET: Users/Edit/5
    public async Task<IActionResult> Edit(Guid? id)
    {
        if (id == null)
        {
            return NotFound();
        }

        var user = await _context.Users.FindAsync(id);
        if (user == null)
        {
            return NotFound();
        }

        ViewData["Title"] = "Edit User";
        return View(user);
    }

    // POST: Users/Edit/5
    [HttpPost]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> Edit(Guid id, [Bind("UserId,Email,Role,DisplayName,AvatarUrl,IsActive,EmailVerified,PhoneNumber,Timezone")] User user)
    {
        if (id != user.UserId)
        {
            return NotFound();
        }

        if (ModelState.IsValid)
        {
            try
            {
                user.UpdatedAt = DateTime.UtcNow;
                _context.Update(user);
                await _context.SaveChangesAsync();
            }
            catch (DbUpdateConcurrencyException)
            {
                if (!UserExists(user.UserId))
                {
                    return NotFound();
                }
                throw;
            }
            return RedirectToAction(nameof(Index));
        }
        return View(user);
    }

    // GET: Users/Delete/5
    public async Task<IActionResult> Delete(Guid? id)
    {
        if (id == null)
        {
            return NotFound();
        }

        var user = await _context.Users
            .FirstOrDefaultAsync(m => m.UserId == id);
        if (user == null)
        {
            return NotFound();
        }

        ViewData["Title"] = "Delete User";
        return View(user);
    }

    // POST: Users/Delete/5
    [HttpPost, ActionName("Delete")]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> DeleteConfirmed(Guid id)
    {
        var user = await _context.Users.FindAsync(id);
        if (user != null)
        {
            // Soft delete
            user.IsActive = false;
            user.UpdatedAt = DateTime.UtcNow;
            _context.Update(user);
            await _context.SaveChangesAsync();
        }

        return RedirectToAction(nameof(Index));
    }

    // POST: Users/ToggleStatus/5
    [HttpPost]
    public async Task<IActionResult> ToggleStatus(Guid id)
    {
        var user = await _context.Users.FindAsync(id);
        if (user != null)
        {
            user.IsActive = !user.IsActive;
            user.UpdatedAt = DateTime.UtcNow;
            _context.Update(user);
            await _context.SaveChangesAsync();
        }
        return RedirectToAction(nameof(Index));
    }

    private bool UserExists(Guid id)
    {
        return _context.Users.Any(e => e.UserId == id);
    }
}

