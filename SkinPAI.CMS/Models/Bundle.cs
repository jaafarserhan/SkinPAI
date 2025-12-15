using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("Bundles")]
public class Bundle
{
    [Key]
    public Guid BundleId { get; set; }

    [Required]
    [MaxLength(200)]
    public string BundleName { get; set; } = string.Empty;

    public string? Description { get; set; }

    public Guid? BrandId { get; set; }

    [Required]
    [MaxLength(20)]
    public string BundleType { get; set; } = string.Empty;

    [MaxLength(500)]
    public string? ImageUrl { get; set; }

    [Required]
    [Column(TypeName = "decimal(10,2)")]
    public decimal OriginalPrice { get; set; }

    [Required]
    [Column(TypeName = "decimal(10,2)")]
    public decimal BundlePrice { get; set; }

    [Required]
    public int DiscountPercentage { get; set; }

    [MaxLength(500)]
    public string? ExternalPurchaseUrl { get; set; }

    public bool IsActive { get; set; } = true;

    public int DisplayOrder { get; set; } = 0;

    public string? TargetConcerns { get; set; } // JSON

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("BrandId")]
    public virtual Brand? Brand { get; set; }

    public virtual ICollection<BundleProduct> BundleProducts { get; set; } = new List<BundleProduct>();
}

