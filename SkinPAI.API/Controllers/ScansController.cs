using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SkinPAI.API.DTOs;
using SkinPAI.API.Services;
using System.Security.Claims;

namespace SkinPAI.API.Controllers;

[ApiController]
[Route("api/v1/scans")]
[Authorize]
public class ScansController : ControllerBase
{
    private readonly IScanService _scanService;
    private readonly ILogger<ScansController> _logger;

    public ScansController(IScanService scanService, ILogger<ScansController> logger)
    {
        _scanService = scanService;
        _logger = logger;
    }

    /// <summary>
    /// Check scan availability
    /// </summary>
    [HttpGet("availability")]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    public async Task<IActionResult> CheckAvailability()
    {
        var userId = Guid.Parse(User.FindFirst("uid")?.Value ?? throw new UnauthorizedAccessException());
        var response = await _scanService.CheckScanAvailabilityAsync(userId);
        return Ok(response);
    }

    /// <summary>
    /// Upload scan image and start analysis
    /// </summary>
    [HttpPost]
    [ProducesResponseType(typeof(ApiResponse<object>), 202)]
    [ProducesResponseType(typeof(ApiResponse<object>), 400)]
    public async Task<IActionResult> UploadScan(IFormFile image, [FromForm] int? actualAge)
    {
        var userId = Guid.Parse(User.FindFirst("uid")?.Value ?? throw new UnauthorizedAccessException());
        var response = await _scanService.UploadScanAsync(userId, image, actualAge);
        return StatusCode(response.Success ? 202 : 400, response);
    }

    /// <summary>
    /// Get scan result by ID
    /// </summary>
    [HttpGet("{scanId}")]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    [ProducesResponseType(typeof(ApiResponse<object>), 404)]
    public async Task<IActionResult> GetScanResult(Guid scanId)
    {
        var userId = Guid.Parse(User.FindFirst("uid")?.Value ?? throw new UnauthorizedAccessException());
        var response = await _scanService.GetScanResultAsync(userId, scanId);
        return StatusCode(response.Success ? 200 : 404, response);
    }

    /// <summary>
    /// Get scan history (Member and Pro only)
    /// </summary>
    [HttpGet("history")]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    public async Task<IActionResult> GetScanHistory([FromQuery] int page = 1, [FromQuery] int pageSize = 20)
    {
        var userId = Guid.Parse(User.FindFirst("uid")?.Value ?? throw new UnauthorizedAccessException());
        var response = await _scanService.GetScanHistoryAsync(userId, page, pageSize);
        return Ok(response);
    }

    /// <summary>
    /// Delete scan
    /// </summary>
    [HttpDelete("{scanId}")]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    public async Task<IActionResult> DeleteScan(Guid scanId)
    {
        var userId = Guid.Parse(User.FindFirst("uid")?.Value ?? throw new UnauthorizedAccessException());
        var response = await _scanService.DeleteScanAsync(userId, scanId);
        return Ok(response);
    }
}

