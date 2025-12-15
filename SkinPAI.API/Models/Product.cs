using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.API.Models;

[Table("Products")]
public class Product
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    [Required]
    public Guid BrandId { get; set; }

    public Guid? DistributorId { get; set; }

    public Guid? CategoryId { get; set; }

    [Required]
    [MaxLength(300)]
    public string Name { get; set; } = string.Empty;

    [MaxLength(2000)]
    public string? Description { get; set; }

    [Required]
    [Column(TypeName = "decimal(18,2)")]
    public decimal Price { get; set; }

    [Column(TypeName = "decimal(18,2)")]
    public decimal? OriginalPrice { get; set; }

    [Column(TypeName = "decimal(5,2)")]
    public decimal? DiscountPercentage { get; set; }

    [MaxLength(500)]
    public string? ImageUrl { get; set; }

    [Required]
    [MaxLength(500)]
    public string ShopUrl { get; set; } = string.Empty;

    [Column(TypeName = "decimal(3,2)")]
    public decimal Rating { get; set; } = 0.00m;

    public int ReviewCount { get; set; } = 0;

    public bool InStock { get; set; } = true;

    public bool IsActive { get; set; } = true;

    [MaxLength(1000)]
    public string? KeyIngredients { get; set; } // JSON array

    [MaxLength(500)]
    public string? SkinTypes { get; set; } // JSON array

    [MaxLength(500)]
    public string? SkinConcerns { get; set; } // JSON array

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("BrandId")]
    public virtual Brand Brand { get; set; } = null!;

    [ForeignKey("CategoryId")]
    public virtual Category? Category { get; set; }

    public virtual ICollection<ProductReview> Reviews { get; set; } = new List<ProductReview>();
}

