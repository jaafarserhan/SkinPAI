using Microsoft.EntityFrameworkCore;
using SkinPAI.API.Data;
using SkinPAI.API.DTOs;

namespace SkinPAI.API.Services;

public class ProductService : IProductService
{
    private readonly ApplicationDbContext _context;
    private readonly ILogger<ProductService> _logger;

    public ProductService(ApplicationDbContext context, ILogger<ProductService> logger)
    {
        _context = context;
        _logger = logger;
    }

    public async Task<ApiResponse<object>> GetProductsAsync(int page = 1, int pageSize = 24, string? category = null)
    {
        try
        {
            var query = _context.Products
                .Include(p => p.Brand)
                .Include(p => p.Category)
                .Where(p => p.IsActive && p.InStock);

            if (!string.IsNullOrEmpty(category))
            {
                query = query.Where(p => p.Category != null && p.Category.Name == category);
            }

            var totalItems = await query.CountAsync();

            var products = await query
                .OrderBy(p => p.Name)
                .Skip((page - 1) * pageSize)
                .Take(pageSize)
                .Select(p => new
                {
                    id = p.Id,
                    name = p.Name,
                    brand = new
                    {
                        id = p.Brand.Id,
                        name = p.Brand.Name,
                        logoUrl = p.Brand.LogoUrl,
                        isVerified = p.Brand.IsVerified
                    },
                    price = p.Price,
                    originalPrice = p.OriginalPrice,
                    discount = p.DiscountPercentage,
                    rating = p.Rating,
                    reviews = p.ReviewCount,
                    imageUrl = p.ImageUrl,
                    category = p.Category != null ? p.Category.Name : null,
                    inStock = p.InStock
                })
                .ToListAsync();

            return new ApiResponse<object>
            {
                Success = true,
                Data = new
                {
                    items = products,
                    pagination = new
                    {
                        currentPage = page,
                        pageSize = pageSize,
                        totalPages = (int)Math.Ceiling(totalItems / (double)pageSize),
                        totalItems = totalItems
                    }
                }
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error getting products");
            return new ApiResponse<object>
            {
                Success = false,
                Message = "Failed to get products"
            };
        }
    }

    public async Task<ApiResponse<object>> GetProductByIdAsync(Guid productId)
    {
        try
        {
            var product = await _context.Products
                .Include(p => p.Brand)
                .Include(p => p.Category)
                .FirstOrDefaultAsync(p => p.Id == productId);

            if (product == null)
            {
                return new ApiResponse<object>
                {
                    Success = false,
                    Message = "Product not found"
                };
            }

            return new ApiResponse<object>
            {
                Success = true,
                Data = new
                {
                    id = product.Id,
                    name = product.Name,
                    brand = new
                    {
                        id = product.Brand.Id,
                        name = product.Brand.Name,
                        logoUrl = product.Brand.LogoUrl,
                        isVerified = product.Brand.IsVerified
                    },
                    price = product.Price,
                    originalPrice = product.OriginalPrice,
                    discount = product.DiscountPercentage,
                    rating = product.Rating,
                    reviews = product.ReviewCount,
                    imageUrl = product.ImageUrl,
                    category = product.Category != null ? product.Category.Name : null,
                    description = product.Description,
                    inStock = product.InStock
                }
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error getting product");
            return new ApiResponse<object>
            {
                Success = false,
                Message = "Failed to get product"
            };
        }
    }

    public async Task<ApiResponse<object>> GetProductReviewsAsync(Guid productId, int page = 1, int pageSize = 10)
    {
        try
        {
            var reviews = await _context.ProductReviews
                .Include(r => r.User)
                .Where(r => r.ProductId == productId)
                .OrderByDescending(r => r.CreatedAt)
                .Skip((page - 1) * pageSize)
                .Take(pageSize)
                .Select(r => new
                {
                    id = r.Id,
                    userId = r.UserId,
                    userName = r.User.Name,
                    rating = r.Rating,
                    reviewText = r.ReviewText,
                    isVerifiedPurchase = r.IsVerifiedPurchase,
                    helpfulCount = r.HelpfulCount,
                    createdAt = r.CreatedAt
                })
                .ToListAsync();

            var averageRating = await _context.ProductReviews
                .Where(r => r.ProductId == productId)
                .Select(r => (double?)r.Rating)
                .AverageAsync() ?? 0.0;

            return new ApiResponse<object>
            {
                Success = true,
                Data = new
                {
                    averageRating = Math.Round((decimal)averageRating, 2),
                    reviews = reviews
                }
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error getting product reviews");
            return new ApiResponse<object>
            {
                Success = false,
                Message = "Failed to get product reviews"
            };
        }
    }

    public async Task<ApiResponse<object>> GetRecommendationsAsync(Guid? userId, Guid? scanId)
    {
        try
        {
            // Simplified recommendation logic
            var products = await _context.Products
                .Include(p => p.Brand)
                .Where(p => p.IsActive && p.InStock)
                .OrderByDescending(p => p.Rating)
                .Take(10)
                .Select(p => new
                {
                    id = p.Id,
                    name = p.Name,
                    brand = new
                    {
                        id = p.Brand.Id,
                        name = p.Brand.Name,
                        logoUrl = p.Brand.LogoUrl,
                        isVerified = p.Brand.IsVerified
                    },
                    price = p.Price,
                    originalPrice = p.OriginalPrice,
                    discount = p.DiscountPercentage,
                    rating = p.Rating,
                    reviews = p.ReviewCount,
                    imageUrl = p.ImageUrl,
                    isRecommended = true,
                    matchScore = 95.5
                })
                .ToListAsync();

            return new ApiResponse<object>
            {
                Success = true,
                Data = new
                {
                    forYou = products
                }
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error getting recommendations");
            return new ApiResponse<object>
            {
                Success = false,
                Message = "Failed to get recommendations"
            };
        }
    }
}

