using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("ProductReviews")]
public class ProductReview
{
    [Key]
    public Guid ReviewId { get; set; }

    [Required]
    public Guid ProductId { get; set; }

    [Required]
    public Guid UserId { get; set; }

    [Required]
    [Range(1, 5)]
    public int Rating { get; set; }

    public string? ReviewText { get; set; }

    [MaxLength(20)]
    public string? SkinType { get; set; }

    public bool VerifiedPurchase { get; set; } = false;

    public int HelpfulCount { get; set; } = 0;

    public string? Images { get; set; } // JSON

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    public bool IsModerated { get; set; } = false;

    [Required]
    [MaxLength(20)]
    public string ModerationStatus { get; set; } = "pending";

    // Navigation
    [ForeignKey("ProductId")]
    public virtual Product Product { get; set; } = null!;

    [ForeignKey("UserId")]
    public virtual User User { get; set; } = null!;
}

