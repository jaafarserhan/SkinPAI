using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SkinPAI.CMS.Attributes;
using SkinPAI.CMS.Data;
using SkinPAI.CMS.Models;

namespace SkinPAI.CMS.Controllers;

[AuthorizeAdmin]
public class BrandsController : Controller
{
    private readonly ApplicationDbContext _context;

    public BrandsController(ApplicationDbContext context)
    {
        _context = context;
    }

    // GET: Brands
    public async Task<IActionResult> Index(string search, string status, string sortBy, string sortOrder)
    {
        ViewData["Title"] = "Brand Management";

        var query = _context.Brands.AsQueryable();

        // Search
        if (!string.IsNullOrEmpty(search))
        {
            query = query.Where(b => 
                b.BrandName.Contains(search) || 
                (b.Description != null && b.Description.Contains(search)) ||
                (b.SocialHandle != null && b.SocialHandle.Contains(search)));
        }

        // Filter by status
        if (!string.IsNullOrEmpty(status) && status != "all")
        {
            bool isActive = status == "active";
            query = query.Where(b => b.IsActive == isActive);
        }

        // Sorting
        sortBy ??= "name";
        sortOrder ??= "asc";

        query = sortBy.ToLower() switch
        {
            "name" => sortOrder == "asc" ? query.OrderBy(b => b.BrandName) : query.OrderByDescending(b => b.BrandName),
            "verified" => sortOrder == "asc" ? query.OrderBy(b => b.IsVerified) : query.OrderByDescending(b => b.IsVerified),
            "created" => sortOrder == "asc" ? query.OrderBy(b => b.CreatedAt) : query.OrderByDescending(b => b.CreatedAt),
            _ => query.OrderBy(b => b.BrandName)
        };

        ViewBag.Search = search;
        ViewBag.Status = status;
        ViewBag.SortBy = sortBy;
        ViewBag.SortOrder = sortOrder;

        var brands = await query.ToListAsync();
        return View(brands);
    }

    // GET: Brands/Details/5
    public async Task<IActionResult> Details(Guid? id)
    {
        if (id == null)
        {
            return NotFound();
        }

        var brand = await _context.Brands
            .Include(b => b.Products)
            .FirstOrDefaultAsync(m => m.BrandId == id);

        if (brand == null)
        {
            return NotFound();
        }

        ViewData["Title"] = "Brand Details";
        return View(brand);
    }

    // GET: Brands/Create
    public IActionResult Create()
    {
        ViewData["Title"] = "Create Brand";
        return View();
    }

    // POST: Brands/Create
    [HttpPost]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> Create([Bind("BrandName,BrandLogoUrl,Description,WebsiteUrl,IsVerified,SocialHandle,CountryOfOrigin,FoundedYear,IsActive")] Brand brand)
    {
        if (ModelState.IsValid)
        {
            brand.BrandId = Guid.NewGuid();
            brand.CreatedAt = DateTime.UtcNow;
            brand.UpdatedAt = DateTime.UtcNow;
            _context.Add(brand);
            await _context.SaveChangesAsync();
            return RedirectToAction(nameof(Index));
        }
        ViewData["Title"] = "Create Brand";
        return View(brand);
    }

    // GET: Brands/Edit/5
    public async Task<IActionResult> Edit(Guid? id)
    {
        if (id == null)
        {
            return NotFound();
        }

        var brand = await _context.Brands.FindAsync(id);
        if (brand == null)
        {
            return NotFound();
        }
        ViewData["Title"] = "Edit Brand";
        return View(brand);
    }

    // POST: Brands/Edit/5
    [HttpPost]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> Edit(Guid id, [Bind("BrandId,BrandName,BrandLogoUrl,Description,WebsiteUrl,IsVerified,SocialHandle,CountryOfOrigin,FoundedYear,IsActive,CreatedAt,UpdatedAt")] Brand brand)
    {
        if (id != brand.BrandId)
        {
            return NotFound();
        }

        if (ModelState.IsValid)
        {
            try
            {
                brand.UpdatedAt = DateTime.UtcNow;
                _context.Update(brand);
                await _context.SaveChangesAsync();
            }
            catch (DbUpdateConcurrencyException)
            {
                if (!BrandExists(brand.BrandId))
                {
                    return NotFound();
                }
                throw;
            }
            return RedirectToAction(nameof(Index));
        }
        ViewData["Title"] = "Edit Brand";
        return View(brand);
    }

    // GET: Brands/Delete/5
    public async Task<IActionResult> Delete(Guid? id)
    {
        if (id == null)
        {
            return NotFound();
        }

        var brand = await _context.Brands
            .FirstOrDefaultAsync(m => m.BrandId == id);
        if (brand == null)
        {
            return NotFound();
        }

        ViewData["Title"] = "Delete Brand";
        return View(brand);
    }

    // POST: Brands/Delete/5
    [HttpPost, ActionName("Delete")]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> DeleteConfirmed(Guid id)
    {
        var brand = await _context.Brands.FindAsync(id);
        if (brand != null)
        {
            // Soft delete
            brand.IsActive = false;
            brand.UpdatedAt = DateTime.UtcNow;
            _context.Update(brand);
            await _context.SaveChangesAsync();
        }

        return RedirectToAction(nameof(Index));
    }

    // POST: Brands/ToggleStatus/5
    [HttpPost]
    public async Task<IActionResult> ToggleStatus(Guid id)
    {
        var brand = await _context.Brands.FindAsync(id);
        if (brand != null)
        {
            brand.IsActive = !brand.IsActive;
            brand.UpdatedAt = DateTime.UtcNow;
            _context.Update(brand);
            await _context.SaveChangesAsync();
        }
        return RedirectToAction(nameof(Index));
    }

    private bool BrandExists(Guid id)
    {
        return _context.Brands.Any(e => e.BrandId == id);
    }
}

