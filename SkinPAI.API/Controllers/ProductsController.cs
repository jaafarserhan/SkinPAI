using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SkinPAI.API.DTOs;
using SkinPAI.API.Services;
using System.Security.Claims;

namespace SkinPAI.API.Controllers;

[ApiController]
[Route("api/v1/products")]
public class ProductsController : ControllerBase
{
    private readonly IProductService _productService;
    private readonly ILogger<ProductsController> _logger;

    public ProductsController(IProductService productService, ILogger<ProductsController> logger)
    {
        _productService = productService;
        _logger = logger;
    }

    /// <summary>
    /// Get all products with filters
    /// </summary>
    [HttpGet]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    public async Task<IActionResult> GetProducts(
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 24,
        [FromQuery] string? category = null)
    {
        var response = await _productService.GetProductsAsync(page, pageSize, category);
        return Ok(response);
    }

    /// <summary>
    /// Get product by ID
    /// </summary>
    [HttpGet("{productId}")]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    [ProducesResponseType(typeof(ApiResponse<object>), 404)]
    public async Task<IActionResult> GetProduct(Guid productId)
    {
        var response = await _productService.GetProductByIdAsync(productId);
        return StatusCode(response.Success ? 200 : 404, response);
    }

    /// <summary>
    /// Get product reviews
    /// </summary>
    [HttpGet("{productId}/reviews")]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    public async Task<IActionResult> GetProductReviews(
        Guid productId,
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 10)
    {
        var response = await _productService.GetProductReviewsAsync(productId, page, pageSize);
        return Ok(response);
    }

    /// <summary>
    /// Get product recommendations
    /// </summary>
    [HttpGet("recommendations")]
    [Authorize]
    [ProducesResponseType(typeof(ApiResponse<object>), 200)]
    public async Task<IActionResult> GetRecommendations(
        [FromQuery] Guid? scanId = null,
        [FromQuery] string? basedOn = null)
    {
        var userId = Guid.Parse(User.FindFirst("uid")?.Value ?? throw new UnauthorizedAccessException());
        var response = await _productService.GetRecommendationsAsync(userId, scanId);
        return Ok(response);
    }
}

