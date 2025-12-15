using Microsoft.EntityFrameworkCore;
using SkinPAI.API.Data;
using SkinPAI.API.DTOs;

namespace SkinPAI.API.Services;

public class SubscriptionService : ISubscriptionService
{
    private readonly ApplicationDbContext _context;
    private readonly ILogger<SubscriptionService> _logger;

    public SubscriptionService(ApplicationDbContext context, ILogger<SubscriptionService> logger)
    {
        _context = context;
        _logger = logger;
    }

    public Task<ApiResponse<object>> GetPlansAsync()
    {
        try
        {
            var memberFeatures = new[] { "5 scans total", "Progress tracking", "Routine reminders", "Achievements", "Data backup" };
            var proFeatures = new[] { "Unlimited scans", "Creator Station", "Analytics Dashboard", "Priority support", "Monetization tools" };

            var plans = new List<object>
            {
                new
                {
                    id = "member-monthly",
                    planType = "Member",
                    billingCycle = "Monthly",
                    price = 9.99m,
                    originalPrice = 9.99m,
                    currency = "USD",
                    features = memberFeatures
                },
                new
                {
                    id = "member-yearly",
                    planType = "Member",
                    billingCycle = "Yearly",
                    price = 79.99m,
                    originalPrice = 119.88m,
                    savings = 39.89m,
                    savingsPercentage = 33,
                    currency = "USD",
                    pricePerMonth = 6.67m,
                    features = memberFeatures
                },
                new
                {
                    id = "pro-monthly",
                    planType = "Pro",
                    billingCycle = "Monthly",
                    price = 29.99m,
                    originalPrice = 29.99m,
                    currency = "USD",
                    features = proFeatures
                },
                new
                {
                    id = "pro-yearly",
                    planType = "Pro",
                    billingCycle = "Yearly",
                    price = 239.99m,
                    originalPrice = 359.88m,
                    savings = 119.89m,
                    savingsPercentage = 33,
                    currency = "USD",
                    pricePerMonth = 19.99m,
                    features = proFeatures
                }
            };

            return Task.FromResult(new ApiResponse<object>
            {
                Success = true,
                Data = new { plans }
            });
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error getting plans");
            return Task.FromResult(new ApiResponse<object>
            {
                Success = false,
                Message = "Failed to get plans"
            });
        }
    }

    public async Task<ApiResponse<object>> GetCurrentSubscriptionAsync(Guid userId)
    {
        try
        {
            var subscription = await _context.Subscriptions
                .Where(s => s.UserId == userId && s.Status == "Active")
                .OrderByDescending(s => s.CreatedAt)
                .FirstOrDefaultAsync();

            if (subscription == null)
            {
                return new ApiResponse<object>
                {
                    Success = false,
                    Message = "No active subscription found"
                };
            }

            var daysRemaining = (subscription.EndDate - DateTime.UtcNow).Days;

            return new ApiResponse<object>
            {
                Success = true,
                Data = new
                {
                    subscriptionId = subscription.Id,
                    planType = subscription.PlanType,
                    billingCycle = subscription.BillingCycle,
                    amount = subscription.Amount,
                    status = subscription.Status,
                    startDate = subscription.StartDate,
                    endDate = subscription.EndDate,
                    nextBillingDate = subscription.NextBillingDate,
                    daysRemaining = daysRemaining,
                    autoRenew = true
                }
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error getting current subscription");
            return new ApiResponse<object>
            {
                Success = false,
                Message = "Failed to get subscription"
            };
        }
    }
}
