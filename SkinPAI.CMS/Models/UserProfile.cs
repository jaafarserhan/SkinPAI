using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("UserProfiles")]
public class UserProfile
{
    [Key]
    public Guid ProfileId { get; set; }

    [Required]
    public Guid UserId { get; set; }

    [MaxLength(10)]
    public string? AgeRange { get; set; }

    [MaxLength(20)]
    public string? SkinType { get; set; }

    public string? PrimaryConcerns { get; set; } // JSON

    public string? Allergies { get; set; }

    public string? CurrentProducts { get; set; } // JSON

    public string? SkincareGoals { get; set; }

    public string? PreferredBrands { get; set; } // JSON

    [MaxLength(20)]
    public string? BudgetRange { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("UserId")]
    public virtual User User { get; set; } = null!;
}

