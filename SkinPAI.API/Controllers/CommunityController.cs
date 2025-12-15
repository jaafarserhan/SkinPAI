using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SkinPAI.API.DTOs;
using SkinPAI.API.Services;
using System.Security.Claims;

namespace SkinPAI.API.Controllers;

[ApiController]
[Route("api/v1/community")]
[Authorize]
public class CommunityController : ControllerBase
{
    private readonly ICommunityService _communityService;
    private readonly ILogger<CommunityController> _logger;

    public CommunityController(ICommunityService communityService, ILogger<CommunityController> logger)
    {
        _communityService = communityService;
        _logger = logger;
    }

    /// <summary>
    /// Get community feed
    /// </summary>
    [HttpGet("feed")]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    public async Task<IActionResult> GetFeed(
        [FromQuery] string filter = "all",
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 20)
    {
        var userId = Guid.Parse(User.FindFirst("uid")?.Value ?? throw new UnauthorizedAccessException());
        var response = await _communityService.GetFeedAsync(userId, filter, page, pageSize);
        return Ok(response);
    }

    /// <summary>
    /// Get post by ID
    /// </summary>
    [HttpGet("posts/{postId}")]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    public async Task<IActionResult> GetPost(Guid postId)
    {
        var response = await _communityService.GetPostByIdAsync(postId);
        return Ok(response);
    }

    /// <summary>
    /// Like or unlike a post
    /// </summary>
    [HttpPost("posts/{postId}/like")]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    public async Task<IActionResult> LikePost(Guid postId)
    {
        var userId = Guid.Parse(User.FindFirst("uid")?.Value ?? throw new UnauthorizedAccessException());
        var response = await _communityService.LikePostAsync(userId, postId);
        return Ok(response);
    }

    /// <summary>
    /// Comment on a post
    /// </summary>
    [HttpPost("posts/{postId}/comments")]
    [ProducesResponseType(typeof(ApiResponse<object>), 201)]
    public async Task<IActionResult> CommentOnPost(Guid postId, [FromBody] CommentDto dto)
    {
        var userId = Guid.Parse(User.FindFirst("uid")?.Value ?? throw new UnauthorizedAccessException());
        var response = await _communityService.CommentOnPostAsync(userId, postId, dto.CommentText);
        return StatusCode(response.Success ? 201 : 400, response);
    }
}

public class CommentDto
{
    public string CommentText { get; set; } = string.Empty;
}

