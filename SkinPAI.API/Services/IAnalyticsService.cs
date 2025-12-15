using SkinPAI.API.DTOs;

namespace SkinPAI.API.Services;

public interface IAnalyticsService
{
    Task<ApiResponse<object>> GetStationAnalyticsAsync(Guid stationId, Guid userId);
}

