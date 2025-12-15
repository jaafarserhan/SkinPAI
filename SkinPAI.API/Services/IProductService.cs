using SkinPAI.API.DTOs;

namespace SkinPAI.API.Services;

public interface IProductService
{
    Task<ApiResponse<object>> GetProductsAsync(int page = 1, int pageSize = 24, string? category = null);
    Task<ApiResponse<object>> GetProductByIdAsync(Guid productId);
    Task<ApiResponse<object>> GetProductReviewsAsync(Guid productId, int page = 1, int pageSize = 10);
    Task<ApiResponse<object>> GetRecommendationsAsync(Guid? userId, Guid? scanId);
}

