using Microsoft.EntityFrameworkCore;
using SkinPAI.API.Data;
using SkinPAI.API.DTOs;
using SkinPAI.API.Models;

namespace SkinPAI.API.Services;

public class ScanService : IScanService
{
    private readonly ApplicationDbContext _context;
    private readonly ILogger<ScanService> _logger;

    public ScanService(ApplicationDbContext context, ILogger<ScanService> logger)
    {
        _context = context;
        _logger = logger;
    }

    public async Task<ApiResponse<object>> CheckScanAvailabilityAsync(Guid userId)
    {
        try
        {
            var user = await _context.Users.FindAsync(userId);
            if (user == null)
            {
                return new ApiResponse<object>
                {
                    Success = false,
                    Message = "User not found"
                };
            }

            var today = DateTime.UtcNow.Date;
            int scansUsedToday = 0;
            int scansRemaining = 0;
            bool canScan = false;
            DateTime? resetTime = null;

            if (user.MembershipType == "Guest")
            {
                var dailyLimit = await _context.DailyScanLimits
                    .FirstOrDefaultAsync(d => d.UserId == userId && d.ScanDate == today);

                scansUsedToday = dailyLimit?.ScanCount ?? 0;
                scansRemaining = user.MaxScans - scansUsedToday;
                canScan = scansRemaining > 0;
                resetTime = today.AddDays(1);
            }
            else if (user.MembershipType == "Member")
            {
                scansUsedToday = user.ScansToday;
                scansRemaining = 5 - scansUsedToday;
                canScan = scansRemaining > 0;
                resetTime = null;
            }
            else if (user.MembershipType == "Pro")
            {
                canScan = true;
                scansRemaining = 9999;
                resetTime = null;
            }

            return new ApiResponse<object>
            {
                Success = true,
                Data = new
                {
                    canScan,
                    scansUsedToday,
                    scansRemaining,
                    maxScans = user.MaxScans,
                    membershipType = user.MembershipType,
                    resetTime,
                    isUnlimited = user.MembershipType == "Pro"
                }
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error checking scan availability");
            return new ApiResponse<object>
            {
                Success = false,
                Message = "Failed to check scan availability"
            };
        }
    }

    public async Task<ApiResponse<object>> UploadScanAsync(Guid userId, IFormFile image, int? actualAge)
    {
        try
        {
            // Check availability
            var availability = await CheckScanAvailabilityAsync(userId);
            if (!availability.Success)
                return availability;

            var data = availability.Data as dynamic;
            if (data?.canScan == false)
            {
                return new ApiResponse<object>
                {
                    Success = false,
                    Message = "Scan limit reached. Please upgrade your membership."
                };
            }

            var user = await _context.Users.FindAsync(userId);
            if (user == null)
            {
                return new ApiResponse<object>
                {
                    Success = false,
                    Message = "User not found"
                };
            }

            // Validate image
            if (image == null || image.Length == 0)
            {
                return new ApiResponse<object>
                {
                    Success = false,
                    Message = "Image file is required"
                };
            }

            if (image.Length > 10 * 1024 * 1024) // 10MB
            {
                return new ApiResponse<object>
                {
                    Success = false,
                    Message = "Image size must be less than 10MB"
                };
            }

            // TODO: Upload to blob storage
            var imageUrl = $"https://storage.skinpai.com/scans/{Guid.NewGuid()}/{image.FileName}";
            var blobName = $"{Guid.NewGuid()}/{image.FileName}";

            // Create scan result
            var scanResult = new ScanResult
            {
                UserId = userId,
                ImageUrl = imageUrl,
                ImageBlobName = blobName,
                ActualAge = actualAge,
                ProcessingStatus = "Processing",
                CreatedAt = DateTime.UtcNow
            };

            _context.ScanResults.Add(scanResult);

            // Update scan counts
            var today = DateTime.UtcNow.Date;
            if (user.MembershipType == "Guest")
            {
                var dailyLimit = await _context.DailyScanLimits
                    .FirstOrDefaultAsync(d => d.UserId == userId && d.ScanDate == today);

                if (dailyLimit == null)
                {
                    dailyLimit = new DailyScanLimit
                    {
                        UserId = userId,
                        ScanDate = today,
                        ScanCount = 1
                    };
                    _context.DailyScanLimits.Add(dailyLimit);
                }
                else
                {
                    dailyLimit.ScanCount++;
                }
            }
            else
            {
                user.ScansToday++;
            }

            await _context.SaveChangesAsync();

            // TODO: Trigger async AI analysis job

            return new ApiResponse<object>
            {
                Success = true,
                Message = "Scan uploaded. Processing started.",
                Data = new
                {
                    scanId = scanResult.Id,
                    status = "Processing",
                    estimatedCompletionTime = DateTime.UtcNow.AddMinutes(2)
                }
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error uploading scan");
            return new ApiResponse<object>
            {
                Success = false,
                Message = "Failed to upload scan"
            };
        }
    }

    public async Task<ApiResponse<object>> GetScanResultAsync(Guid userId, Guid scanId)
    {
        try
        {
            var scanResult = await _context.ScanResults
                .Include(sr => sr.Recommendations)
                .FirstOrDefaultAsync(sr => sr.Id == scanId && sr.UserId == userId);

            if (scanResult == null)
            {
                return new ApiResponse<object>
                {
                    Success = false,
                    Message = "Scan not found"
                };
            }

            return new ApiResponse<object>
            {
                Success = true,
                Data = new
                {
                    id = scanResult.Id,
                    userId = scanResult.UserId,
                    imageUrl = scanResult.ImageUrl,
                    scanDate = scanResult.ScanDate,
                    processingStatus = scanResult.ProcessingStatus,
                    overallScore = scanResult.OverallScore,
                    estimatedAge = scanResult.EstimatedAge,
                    actualAge = scanResult.ActualAge,
                    skinType = scanResult.SkinType,
                    metrics = new
                    {
                        hydration = scanResult.Hydration,
                        moisture = scanResult.Moisture,
                        oiliness = scanResult.Oiliness,
                        evenness = scanResult.Evenness,
                        texture = scanResult.Texture,
                        clarity = scanResult.Clarity,
                        firmness = scanResult.Firmness,
                        elasticity = scanResult.Elasticity,
                        poreSize = scanResult.PoreSize,
                        smoothness = scanResult.Smoothness,
                        radiance = scanResult.Radiance
                    },
                    concerns = new
                    {
                        acne = scanResult.Acne,
                        wrinkles = scanResult.Wrinkles,
                        darkCircles = scanResult.DarkCircles,
                        darkSpots = scanResult.DarkSpots,
                        redness = scanResult.Redness,
                        uvDamage = scanResult.UVDamage
                    },
                    aiAnalysis = scanResult.AIAnalysis,
                    recommendations = scanResult.Recommendations.Select(r => new
                    {
                        text = r.RecommendationText,
                        category = r.Category,
                        priority = r.Priority
                    }).ToList()
                }
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error getting scan result");
            return new ApiResponse<object>
            {
                Success = false,
                Message = "Failed to get scan result"
            };
        }
    }

    public async Task<ApiResponse<object>> GetScanHistoryAsync(Guid userId, int page = 1, int pageSize = 20)
    {
        try
        {
            var user = await _context.Users.FindAsync(userId);
            if (user == null)
            {
                return new ApiResponse<object>
                {
                    Success = false,
                    Message = "User not found"
                };
            }

            if (user.MembershipType == "Guest")
            {
                return new ApiResponse<object>
                {
                    Success = false,
                    Message = "Upgrade to Member to access scan history"
                };
            }

            var totalItems = await _context.ScanResults
                .Where(sr => sr.UserId == userId && sr.ProcessingStatus == "Completed")
                .CountAsync();

            var scans = await _context.ScanResults
                .Where(sr => sr.UserId == userId && sr.ProcessingStatus == "Completed")
                .OrderByDescending(sr => sr.ScanDate)
                .Skip((page - 1) * pageSize)
                .Take(pageSize)
                .Select(sr => new
                {
                    id = sr.Id,
                    imageUrl = sr.ImageUrl,
                    scanDate = sr.ScanDate,
                    overallScore = sr.OverallScore,
                    skinType = sr.SkinType
                })
                .ToListAsync();

            return new ApiResponse<object>
            {
                Success = true,
                Data = new
                {
                    items = scans,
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
            _logger.LogError(ex, "Error getting scan history");
            return new ApiResponse<object>
            {
                Success = false,
                Message = "Failed to get scan history"
            };
        }
    }

    public async Task<ApiResponse<object>> DeleteScanAsync(Guid userId, Guid scanId)
    {
        try
        {
            var scanResult = await _context.ScanResults
                .FirstOrDefaultAsync(sr => sr.Id == scanId && sr.UserId == userId);

            if (scanResult == null)
            {
                return new ApiResponse<object>
                {
                    Success = false,
                    Message = "Scan not found"
                };
            }

            // TODO: Delete image from blob storage

            _context.ScanResults.Remove(scanResult);
            await _context.SaveChangesAsync();

            return new ApiResponse<object>
            {
                Success = true,
                Message = "Scan deleted successfully"
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error deleting scan");
            return new ApiResponse<object>
            {
                Success = false,
                Message = "Failed to delete scan"
            };
        }
    }

    public async Task ResetDailyScanLimitsAsync()
    {
        try
        {
            // Reset ONLY Guest users' scan counter
            await _context.Database.ExecuteSqlRawAsync(
                "UPDATE Users SET ScansToday = 0 WHERE ScansToday > 0 AND MembershipType = 'Guest'"
            );

            // Clean up old daily scan limit records (older than 30 days)
            var cutoffDate = DateTime.UtcNow.Date.AddDays(-30);
            var oldRecords = await _context.DailyScanLimits
                .Where(d => d.ScanDate < cutoffDate)
                .ToListAsync();

            _context.DailyScanLimits.RemoveRange(oldRecords);
            await _context.SaveChangesAsync();
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error resetting daily scan limits");
        }
    }
}

