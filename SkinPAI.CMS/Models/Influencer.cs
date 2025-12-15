using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("Influencers")]
public class Influencer
{
    [Key]
    public Guid InfluencerId { get; set; }

    public Guid? UserId { get; set; }

    public Guid? BrandId { get; set; }

    [Required]
    [MaxLength(20)]
    public string AccountType { get; set; } = string.Empty;

    [Required]
    [MaxLength(100)]
    public string DisplayName { get; set; } = string.Empty;

    [MaxLength(500)]
    public string? Bio { get; set; }

    [MaxLength(500)]
    public string? ProfileImageUrl { get; set; }

    public int FollowerCount { get; set; } = 0;

    public bool VerificationBadge { get; set; } = false;

    public string? SocialLinks { get; set; } // JSON

    [MaxLength(100)]
    public string? Specialty { get; set; }

    public bool IsActive { get; set; } = true;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("UserId")]
    public virtual User? User { get; set; }

    [ForeignKey("BrandId")]
    public virtual Brand? Brand { get; set; }
}

