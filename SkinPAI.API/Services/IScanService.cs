using SkinPAI.API.DTOs;

namespace SkinPAI.API.Services;

public interface IScanService
{
    Task<ApiResponse<object>> CheckScanAvailabilityAsync(Guid userId);
    Task<ApiResponse<object>> UploadScanAsync(Guid userId, IFormFile image, int? actualAge);
    Task<ApiResponse<object>> GetScanResultAsync(Guid userId, Guid scanId);
    Task<ApiResponse<object>> GetScanHistoryAsync(Guid userId, int page = 1, int pageSize = 20);
    Task<ApiResponse<object>> DeleteScanAsync(Guid userId, Guid scanId);
    Task ResetDailyScanLimitsAsync();
}

