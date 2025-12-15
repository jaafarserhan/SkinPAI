using SkinPAI.API.DTOs;

namespace SkinPAI.API.Services;

public interface ISubscriptionService
{
    Task<ApiResponse<object>> GetPlansAsync();
    Task<ApiResponse<object>> GetCurrentSubscriptionAsync(Guid userId);
}

