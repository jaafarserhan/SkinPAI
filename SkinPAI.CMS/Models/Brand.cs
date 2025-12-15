using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("Brands")]
public class Brand
{
    [Key]
    public Guid BrandId { get; set; }

    [Required]
    [MaxLength(100)]
    public string BrandName { get; set; } = string.Empty;

    [MaxLength(500)]
    public string? BrandLogoUrl { get; set; }

    public string? Description { get; set; }

    [MaxLength(500)]
    public string? WebsiteUrl { get; set; }

    public bool IsVerified { get; set; } = false;

    [MaxLength(100)]
    public string? SocialHandle { get; set; }

    [MaxLength(100)]
    public string? CountryOfOrigin { get; set; }

    public int? FoundedYear { get; set; }

    public bool IsActive { get; set; } = true;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    public virtual ICollection<Product> Products { get; set; } = new List<Product>();
}

