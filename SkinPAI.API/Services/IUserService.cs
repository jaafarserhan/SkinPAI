using SkinPAI.API.DTOs;

namespace SkinPAI.API.Services;

public interface IUserService
{
    Task<ApiResponse<object>> GetCurrentUserAsync(Guid userId);
    Task<ApiResponse<object>> UpdateUserProfileAsync(Guid userId, object updateDto);
    Task<ApiResponse<object>> UploadProfileImageAsync(Guid userId, IFormFile image);
}

