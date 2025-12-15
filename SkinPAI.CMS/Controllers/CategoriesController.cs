using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Rendering;
using Microsoft.EntityFrameworkCore;
using SkinPAI.CMS.Attributes;
using SkinPAI.CMS.Data;
using SkinPAI.CMS.Models;

namespace SkinPAI.CMS.Controllers;

[AuthorizeAdmin]
public class CategoriesController : Controller
{
    private readonly ApplicationDbContext _context;

    public CategoriesController(ApplicationDbContext context)
    {
        _context = context;
    }

    // GET: Categories
    public async Task<IActionResult> Index(string search, string status, string sortBy, string sortOrder)
    {
        ViewData["Title"] = "Category Management";

        var query = _context.Categories.AsQueryable();

        // Search
        if (!string.IsNullOrEmpty(search))
        {
            query = query.Where(c => 
                c.CategoryName.Contains(search) || 
                c.CategorySlug.Contains(search) ||
                (c.Description != null && c.Description.Contains(search)));
        }

        // Filter by status
        if (!string.IsNullOrEmpty(status) && status != "all")
        {
            bool isActive = status == "active";
            query = query.Where(c => c.IsActive == isActive);
        }

        // Sorting
        sortBy ??= "displayOrder";
        sortOrder ??= "asc";

        query = sortBy.ToLower() switch
        {
            "name" => sortOrder == "asc" ? query.OrderBy(c => c.CategoryName) : query.OrderByDescending(c => c.CategoryName),
            "slug" => sortOrder == "asc" ? query.OrderBy(c => c.CategorySlug) : query.OrderByDescending(c => c.CategorySlug),
            "displayorder" => sortOrder == "asc" ? query.OrderBy(c => c.DisplayOrder) : query.OrderByDescending(c => c.DisplayOrder),
            _ => query.OrderBy(c => c.DisplayOrder)
        };

        ViewBag.Search = search;
        ViewBag.Status = status;
        ViewBag.SortBy = sortBy;
        ViewBag.SortOrder = sortOrder;

        var categories = await query.ToListAsync();
        return View(categories);
    }

    // GET: Categories/Details/5
    public async Task<IActionResult> Details(Guid? id)
    {
        if (id == null)
        {
            return NotFound();
        }

        var category = await _context.Categories
            .Include(c => c.Products)
            .FirstOrDefaultAsync(m => m.CategoryId == id);

        if (category == null)
        {
            return NotFound();
        }

        ViewData["Title"] = "Category Details";
        return View(category);
    }

    // GET: Categories/Create
    public IActionResult Create()
    {
        ViewData["Title"] = "Create Category";
        return View();
    }

    // POST: Categories/Create
    [HttpPost]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> Create([Bind("CategoryName,CategorySlug,IconName,DisplayOrder,Description,IsActive")] Category category)
    {
        if (ModelState.IsValid)
        {
            category.CategoryId = Guid.NewGuid();
            category.CreatedAt = DateTime.UtcNow;
            _context.Add(category);
            await _context.SaveChangesAsync();
            return RedirectToAction(nameof(Index));
        }
        ViewData["Title"] = "Create Category";
        return View(category);
    }

    // GET: Categories/Edit/5
    public async Task<IActionResult> Edit(Guid? id)
    {
        if (id == null)
        {
            return NotFound();
        }

        var category = await _context.Categories.FindAsync(id);
        if (category == null)
        {
            return NotFound();
        }
        ViewData["Title"] = "Edit Category";
        return View(category);
    }

    // POST: Categories/Edit/5
    [HttpPost]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> Edit(Guid id, [Bind("CategoryId,CategoryName,CategorySlug,IconName,DisplayOrder,Description,IsActive,CreatedAt")] Category category)
    {
        if (id != category.CategoryId)
        {
            return NotFound();
        }

        if (ModelState.IsValid)
        {
            try
            {
                _context.Update(category);
                await _context.SaveChangesAsync();
            }
            catch (DbUpdateConcurrencyException)
            {
                if (!CategoryExists(category.CategoryId))
                {
                    return NotFound();
                }
                throw;
            }
            return RedirectToAction(nameof(Index));
        }
        ViewData["Title"] = "Edit Category";
        return View(category);
    }

    // GET: Categories/Delete/5
    public async Task<IActionResult> Delete(Guid? id)
    {
        if (id == null)
        {
            return NotFound();
        }

        var category = await _context.Categories
            .FirstOrDefaultAsync(m => m.CategoryId == id);
        if (category == null)
        {
            return NotFound();
        }

        ViewData["Title"] = "Delete Category";
        return View(category);
    }

    // POST: Categories/Delete/5
    [HttpPost, ActionName("Delete")]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> DeleteConfirmed(Guid id)
    {
        var category = await _context.Categories.FindAsync(id);
        if (category != null)
        {
            // Soft delete
            category.IsActive = false;
            _context.Update(category);
            await _context.SaveChangesAsync();
        }

        return RedirectToAction(nameof(Index));
    }

    // POST: Categories/ToggleStatus/5
    [HttpPost]
    public async Task<IActionResult> ToggleStatus(Guid id)
    {
        var category = await _context.Categories.FindAsync(id);
        if (category != null)
        {
            category.IsActive = !category.IsActive;
            _context.Update(category);
            await _context.SaveChangesAsync();
        }
        return RedirectToAction(nameof(Index));
    }

    private bool CategoryExists(Guid id)
    {
        return _context.Categories.Any(e => e.CategoryId == id);
    }
}

