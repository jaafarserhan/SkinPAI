using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("ProductRecommendations")]
public class ProductRecommendation
{
    [Key]
    public Guid RecommendationId { get; set; }

    [Required]
    public Guid UserId { get; set; }

    public Guid? ScanId { get; set; }

    [Required]
    public Guid ProductId { get; set; }

    [MaxLength(500)]
    public string? RecommendationReason { get; set; }

    [Required]
    [Column(TypeName = "decimal(5,2)")]
    public decimal MatchScore { get; set; }

    public int Priority { get; set; } = 0;

    [MaxLength(30)]
    public string? RecommendationType { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime? ExpiresAt { get; set; }

    public bool Clicked { get; set; } = false;

    public DateTime? ClickedAt { get; set; }

    public bool Purchased { get; set; } = false;

    public DateTime? PurchasedAt { get; set; }

    // Navigation
    [ForeignKey("UserId")]
    public virtual User User { get; set; } = null!;

    [ForeignKey("ScanId")]
    public virtual Scan? Scan { get; set; }

    [ForeignKey("ProductId")]
    public virtual Product Product { get; set; } = null!;
}

