using Microsoft.EntityFrameworkCore;
using SkinPAI.API.Data;
using SkinPAI.API.DTOs;

namespace SkinPAI.API.Services;

public class AnalyticsService : IAnalyticsService
{
    private readonly ApplicationDbContext _context;
    private readonly ILogger<AnalyticsService> _logger;

    public AnalyticsService(ApplicationDbContext context, ILogger<AnalyticsService> logger)
    {
        _context = context;
        _logger = logger;
    }

    public async Task<ApiResponse<object>> GetStationAnalyticsAsync(Guid stationId, Guid userId)
    {
        try
        {
            var station = await _context.CreatorStations
                .FirstOrDefaultAsync(s => s.Id == stationId && s.UserId == userId);

            if (station == null)
            {
                return new ApiResponse<object>
                {
                    Success = false,
                    Message = "Station not found or access denied"
                };
            }

            return new ApiResponse<object>
            {
                Success = true,
                Data = new
                {
                    overview = new
                    {
                        totalViews = station.TotalViews,
                        viewsGrowth = 0.0,
                        totalFollowers = station.FollowerCount,
                        followersGrowth = 0.0,
                        engagementRate = station.TotalViews > 0 
                            ? Math.Round((decimal)station.TotalLikes / station.TotalViews * 100, 2) 
                            : 0,
                        totalRevenue = 0.0m
                    }
                }
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error getting station analytics");
            return new ApiResponse<object>
            {
                Success = false,
                Message = "Failed to get analytics"
            };
        }
    }
}

