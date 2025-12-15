using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Rendering;
using Microsoft.EntityFrameworkCore;
using SkinPAI.CMS.Attributes;
using SkinPAI.CMS.Data;
using SkinPAI.CMS.Models;

namespace SkinPAI.CMS.Controllers;

[AuthorizeAdmin]
public class ProductsController : Controller
{
    private readonly ApplicationDbContext _context;

    public ProductsController(ApplicationDbContext context)
    {
        _context = context;
    }

    // GET: Products
    public async Task<IActionResult> Index(string search, Guid? categoryId, Guid? brandId, string status, string sortBy, string sortOrder)
    {
        ViewData["Title"] = "Product Management";

        var query = _context.Products
            .Include(p => p.Brand)
            .Include(p => p.Category)
            .AsQueryable();

        // Search
        if (!string.IsNullOrEmpty(search))
        {
            query = query.Where(p => 
                p.ProductName.Contains(search) || 
                p.Description != null && p.Description.Contains(search) ||
                p.Sku != null && p.Sku.Contains(search));
        }

        // Filter by category
        if (categoryId.HasValue)
        {
            query = query.Where(p => p.CategoryId == categoryId.Value);
        }

        // Filter by brand
        if (brandId.HasValue)
        {
            query = query.Where(p => p.BrandId == brandId.Value);
        }

        // Filter by status
        if (!string.IsNullOrEmpty(status) && status != "all")
        {
            if (status == "active")
                query = query.Where(p => p.IsActive);
            else if (status == "inactive")
                query = query.Where(p => !p.IsActive);
            else if (status == "featured")
                query = query.Where(p => p.IsFeatured);
        }

        // Sorting
        sortBy ??= "createdAt";
        sortOrder ??= "desc";

        query = sortBy.ToLower() switch
        {
            "name" => sortOrder == "asc" ? query.OrderBy(p => p.ProductName) : query.OrderByDescending(p => p.ProductName),
            "price" => sortOrder == "asc" ? query.OrderBy(p => p.Price) : query.OrderByDescending(p => p.Price),
            "rating" => sortOrder == "asc" ? query.OrderBy(p => p.RatingAverage ?? 0) : query.OrderByDescending(p => p.RatingAverage ?? 0),
            "createdat" => sortOrder == "asc" ? query.OrderBy(p => p.CreatedAt) : query.OrderByDescending(p => p.CreatedAt),
            _ => query.OrderByDescending(p => p.CreatedAt)
        };

        ViewBag.Categories = new SelectList(await _context.Categories.Where(c => c.IsActive).ToListAsync(), "CategoryId", "CategoryName", categoryId);
        ViewBag.Brands = new SelectList(await _context.Brands.Where(b => b.IsActive).ToListAsync(), "BrandId", "BrandName", brandId);
        ViewBag.Search = search;
        ViewBag.CategoryId = categoryId;
        ViewBag.BrandId = brandId;
        ViewBag.Status = status;
        ViewBag.SortBy = sortBy;
        ViewBag.SortOrder = sortOrder;

        var products = await query.ToListAsync();
        return View(products);
    }

    // GET: Products/Details/5
    public async Task<IActionResult> Details(Guid? id)
    {
        if (id == null)
        {
            return NotFound();
        }

        var product = await _context.Products
            .Include(p => p.Brand)
            .Include(p => p.Category)
            .Include(p => p.ProductAttributes)
            .Include(p => p.ProductReviews)
            .FirstOrDefaultAsync(m => m.ProductId == id);

        if (product == null)
        {
            return NotFound();
        }

        ViewData["Title"] = "Product Details";
        return View(product);
    }

    // GET: Products/Create
    public async Task<IActionResult> Create()
    {
        ViewData["Title"] = "Create Product";
        ViewBag.BrandId = new SelectList(await _context.Brands.Where(b => b.IsActive).ToListAsync(), "BrandId", "BrandName");
        ViewBag.CategoryId = new SelectList(await _context.Categories.Where(c => c.IsActive).ToListAsync(), "CategoryId", "CategoryName");
        return View();
    }

    // POST: Products/Create
    [HttpPost]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> Create([Bind("ProductName,BrandId,CategoryId,Description,ShortDescription,Price,Currency,ImageUrl,ExternalShopUrl,IsFeatured,IsActive,StockStatus,Sku,Size,Ingredients")] Product product)
    {
        if (ModelState.IsValid)
        {
            product.ProductId = Guid.NewGuid();
            product.CreatedAt = DateTime.UtcNow;
            product.UpdatedAt = DateTime.UtcNow;
            product.RatingCount = 0;
            _context.Add(product);
            await _context.SaveChangesAsync();
            return RedirectToAction(nameof(Index));
        }
        ViewBag.BrandId = new SelectList(await _context.Brands.Where(b => b.IsActive).ToListAsync(), "BrandId", "BrandName", product.BrandId);
        ViewBag.CategoryId = new SelectList(await _context.Categories.Where(c => c.IsActive).ToListAsync(), "CategoryId", "CategoryName", product.CategoryId);
        return View(product);
    }

    // GET: Products/Edit/5
    public async Task<IActionResult> Edit(Guid? id)
    {
        if (id == null)
        {
            return NotFound();
        }

        var product = await _context.Products.FindAsync(id);
        if (product == null)
        {
            return NotFound();
        }

        ViewData["Title"] = "Edit Product";
        ViewBag.BrandId = new SelectList(await _context.Brands.Where(b => b.IsActive).ToListAsync(), "BrandId", "BrandName", product.BrandId);
        ViewBag.CategoryId = new SelectList(await _context.Categories.Where(c => c.IsActive).ToListAsync(), "CategoryId", "CategoryName", product.CategoryId);
        return View(product);
    }

    // POST: Products/Edit/5
    [HttpPost]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> Edit(Guid id, [Bind("ProductId,ProductName,BrandId,CategoryId,Description,ShortDescription,Price,Currency,ImageUrl,ExternalShopUrl,IsFeatured,IsActive,StockStatus,Sku,Size,Ingredients,RatingAverage")] Product product)
    {
        if (id != product.ProductId)
        {
            return NotFound();
        }

        if (ModelState.IsValid)
        {
            try
            {
                product.UpdatedAt = DateTime.UtcNow;
                _context.Update(product);
                await _context.SaveChangesAsync();
            }
            catch (DbUpdateConcurrencyException)
            {
                if (!ProductExists(product.ProductId))
                {
                    return NotFound();
                }
                throw;
            }
            return RedirectToAction(nameof(Index));
        }
        ViewBag.BrandId = new SelectList(await _context.Brands.Where(b => b.IsActive).ToListAsync(), "BrandId", "BrandName", product.BrandId);
        ViewBag.CategoryId = new SelectList(await _context.Categories.Where(c => c.IsActive).ToListAsync(), "CategoryId", "CategoryName", product.CategoryId);
        return View(product);
    }

    // GET: Products/Delete/5
    public async Task<IActionResult> Delete(Guid? id)
    {
        if (id == null)
        {
            return NotFound();
        }

        var product = await _context.Products
            .Include(p => p.Brand)
            .Include(p => p.Category)
            .FirstOrDefaultAsync(m => m.ProductId == id);
        if (product == null)
        {
            return NotFound();
        }

        ViewData["Title"] = "Delete Product";
        return View(product);
    }

    // POST: Products/Delete/5
    [HttpPost, ActionName("Delete")]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> DeleteConfirmed(Guid id)
    {
        var product = await _context.Products.FindAsync(id);
        if (product != null)
        {
            // Soft delete
            product.IsActive = false;
            product.UpdatedAt = DateTime.UtcNow;
            _context.Update(product);
            await _context.SaveChangesAsync();
        }

        return RedirectToAction(nameof(Index));
    }

    // POST: Products/ToggleStatus/5
    [HttpPost]
    public async Task<IActionResult> ToggleStatus(Guid id)
    {
        var product = await _context.Products.FindAsync(id);
        if (product != null)
        {
            product.IsActive = !product.IsActive;
            product.UpdatedAt = DateTime.UtcNow;
            _context.Update(product);
            await _context.SaveChangesAsync();
        }
        return RedirectToAction(nameof(Index));
    }

    private bool ProductExists(Guid id)
    {
        return _context.Products.Any(e => e.ProductId == id);
    }
}

