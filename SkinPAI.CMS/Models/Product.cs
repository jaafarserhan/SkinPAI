using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("Products")]
public class Product
{
    [Key]
    public Guid ProductId { get; set; }

    [Required]
    [MaxLength(200)]
    public string ProductName { get; set; } = string.Empty;

    [Required]
    public Guid BrandId { get; set; }

    [Required]
    public Guid CategoryId { get; set; }

    public string? Description { get; set; }

    [MaxLength(150)]
    public string? ShortDescription { get; set; }

    [Required]
    [Column(TypeName = "decimal(10,2)")]
    public decimal Price { get; set; }

    [Required]
    [MaxLength(3)]
    public string Currency { get; set; } = "USD";

    [MaxLength(500)]
    public string? ImageUrl { get; set; }

    public string? ImageUrls { get; set; } // JSON

    [MaxLength(500)]
    public string? ExternalShopUrl { get; set; }

    [Column(TypeName = "decimal(3,2)")]
    public decimal? RatingAverage { get; set; }

    public int RatingCount { get; set; } = 0;

    public bool IsFeatured { get; set; } = false;

    public bool IsActive { get; set; } = true;

    [Required]
    [MaxLength(20)]
    public string StockStatus { get; set; } = "in_stock";

    [MaxLength(100)]
    public string? Sku { get; set; }

    [MaxLength(50)]
    public string? Size { get; set; }

    public string? Ingredients { get; set; }

    public string? KeyIngredients { get; set; } // JSON

    public string? HowToUse { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("BrandId")]
    public virtual Brand Brand { get; set; } = null!;

    [ForeignKey("CategoryId")]
    public virtual Category Category { get; set; } = null!;

    public virtual ICollection<ProductAttribute> ProductAttributes { get; set; } = new List<ProductAttribute>();
    public virtual ICollection<ProductReview> ProductReviews { get; set; } = new List<ProductReview>();
}

