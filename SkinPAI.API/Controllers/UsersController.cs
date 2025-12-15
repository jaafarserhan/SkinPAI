using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SkinPAI.API.DTOs;
using SkinPAI.API.Services;
using System.Security.Claims;

namespace SkinPAI.API.Controllers;

[ApiController]
[Route("api/v1/users")]
[Authorize]
public class UsersController : ControllerBase
{
    private readonly IUserService _userService;
    private readonly ILogger<UsersController> _logger;

    public UsersController(IUserService userService, ILogger<UsersController> logger)
    {
        _userService = userService;
        _logger = logger;
    }

    /// <summary>
    /// Get current user profile
    /// </summary>
    [HttpGet("me")]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    public async Task<IActionResult> GetCurrentUser()
    {
        var userId = Guid.Parse(User.FindFirst("uid")?.Value ?? throw new UnauthorizedAccessException());
        var response = await _userService.GetCurrentUserAsync(userId);
        return Ok(response);
    }

    /// <summary>
    /// Update user profile
    /// </summary>
    [HttpPut("me")]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    public async Task<IActionResult> UpdateProfile([FromBody] UpdateProfileDto dto)
    {
        var userId = Guid.Parse(User.FindFirst("uid")?.Value ?? throw new UnauthorizedAccessException());
        var response = await _userService.UpdateUserProfileAsync(userId, dto);
        return Ok(response);
    }

    /// <summary>
    /// Upload profile image
    /// </summary>
    [HttpPost("me/profile-image")]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    public async Task<IActionResult> UploadProfileImage(IFormFile image)
    {
        var userId = Guid.Parse(User.FindFirst("uid")?.Value ?? throw new UnauthorizedAccessException());
        var response = await _userService.UploadProfileImageAsync(userId, image);
        return Ok(response);
    }
}

public class UpdateProfileDto
{
    public string? Name { get; set; }
    public string? PhoneNumber { get; set; }
    public DateTime? DateOfBirth { get; set; }
}

