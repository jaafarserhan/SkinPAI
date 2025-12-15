using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.API.Models;

[Table("UserSkinProfiles")]
public class UserSkinProfile
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    [Required]
    public Guid UserId { get; set; }

    [MaxLength(50)]
    public string? SkinType { get; set; } // Oily, Dry, Combination, Normal, Sensitive

    [MaxLength(2000)]
    public string? SkinConcerns { get; set; } // JSON array

    [MaxLength(50)]
    public string? CurrentRoutine { get; set; }

    [MaxLength(50)]
    public string? SunExposure { get; set; }

    [MaxLength(50)]
    public string? Lifestyle { get; set; }

    [MaxLength(1000)]
    public string? Allergies { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("UserId")]
    public virtual User User { get; set; } = null!;
}

