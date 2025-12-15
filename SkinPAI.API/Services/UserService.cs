using Microsoft.EntityFrameworkCore;
using SkinPAI.API.Data;
using SkinPAI.API.DTOs;

namespace SkinPAI.API.Services;

public class UserService : IUserService
{
    private readonly ApplicationDbContext _context;
    private readonly ILogger<UserService> _logger;

    public UserService(ApplicationDbContext context, ILogger<UserService> logger)
    {
        _context = context;
        _logger = logger;
    }

    public async Task<ApiResponse<object>> GetCurrentUserAsync(Guid userId)
    {
        try
        {
            var user = await _context.Users
                .Include(u => u.SkinProfile)
                .Include(u => u.CreatorStations)
                .FirstOrDefaultAsync(u => u.Id == userId);

            if (user == null)
            {
                return new ApiResponse<object>
                {
                    Success = false,
                    Message = "User not found"
                };
            }

            var station = user.CreatorStations.FirstOrDefault();

            return new ApiResponse<object>
            {
                Success = true,
                Data = new
                {
                    id = user.Id,
                    email = user.Email,
                    name = user.Name,
                    phoneNumber = user.PhoneNumber,
                    dateOfBirth = user.DateOfBirth,
                    profileImageUrl = user.ProfileImageUrl,
                    membershipType = user.MembershipType,
                    scansToday = user.ScansToday,
                    maxScans = user.MaxScans,
                    walletBalance = user.WalletBalance,
                    subscriptionStatus = user.SubscriptionStatus,
                    subscriptionEndDate = user.SubscriptionEndDate,
                    questionnaireCompleted = user.QuestionnaireCompleted,
                    isEmailVerified = user.IsEmailVerified,
                    createdAt = user.CreatedAt,
                    skinProfile = user.SkinProfile != null ? new
                    {
                        skinType = user.SkinProfile.SkinType,
                        skinConcerns = user.SkinProfile.SkinConcerns,
                        currentRoutine = user.SkinProfile.CurrentRoutine,
                        sunExposure = user.SkinProfile.SunExposure,
                        lifestyle = user.SkinProfile.Lifestyle
                    } : null,
                    hasStation = station != null,
                    stationData = station != null ? new
                    {
                        id = station.Id,
                        stationName = station.StationName,
                        stationUsername = station.StationUsername
                    } : null
                }
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error getting current user");
            return new ApiResponse<object>
            {
                Success = false,
                Message = "Failed to get user profile"
            };
        }
    }

    public async Task<ApiResponse<object>> UpdateUserProfileAsync(Guid userId, object updateDto)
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

            // TODO: Map updateDto properties to user
            user.UpdatedAt = DateTime.UtcNow;
            await _context.SaveChangesAsync();

            return new ApiResponse<object>
            {
                Success = true,
                Message = "Profile updated successfully"
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error updating user profile");
            return new ApiResponse<object>
            {
                Success = false,
                Message = "Failed to update profile"
            };
        }
    }

    public async Task<ApiResponse<object>> UploadProfileImageAsync(Guid userId, IFormFile image)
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

            if (image == null || image.Length == 0)
            {
                return new ApiResponse<object>
                {
                    Success = false,
                    Message = "Image file is required"
                };
            }

            // TODO: Upload to blob storage and resize
            var imageUrl = $"https://storage.skinpai.com/profiles/{userId}/{Guid.NewGuid()}.jpg";

            user.ProfileImageUrl = imageUrl;
            user.UpdatedAt = DateTime.UtcNow;
            await _context.SaveChangesAsync();

            return new ApiResponse<object>
            {
                Success = true,
                Data = new
                {
                    profileImageUrl = imageUrl
                }
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error uploading profile image");
            return new ApiResponse<object>
            {
                Success = false,
                Message = "Failed to upload profile image"
            };
        }
    }
}

