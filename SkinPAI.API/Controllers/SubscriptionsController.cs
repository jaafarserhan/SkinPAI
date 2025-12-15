using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SkinPAI.API.DTOs;
using SkinPAI.API.Services;
using System.Security.Claims;

namespace SkinPAI.API.Controllers;

[ApiController]
[Route("api/v1/subscriptions")]
public class SubscriptionsController : ControllerBase
{
    private readonly ISubscriptionService _subscriptionService;
    private readonly ILogger<SubscriptionsController> _logger;

    public SubscriptionsController(ISubscriptionService subscriptionService, ILogger<SubscriptionsController> logger)
    {
        _subscriptionService = subscriptionService;
        _logger = logger;
    }

    /// <summary>
    /// Get all subscription plans
    /// </summary>
    [HttpGet("plans")]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    public async Task<IActionResult> GetPlans()
    {
        var response = await _subscriptionService.GetPlansAsync();
        return Ok(response);
    }

    /// <summary>
    /// Get current subscription
    /// </summary>
    [HttpGet("current")]
    [Authorize]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    public async Task<IActionResult> GetCurrentSubscription()
    {
        var userId = Guid.Parse(User.FindFirst("uid")?.Value ?? throw new UnauthorizedAccessException());
        var response = await _subscriptionService.GetCurrentSubscriptionAsync(userId);
        return Ok(response);
    }
}

