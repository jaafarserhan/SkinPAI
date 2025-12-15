using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("RecommendationRules")]
public class RecommendationRule
{
    [Key]
    public Guid RuleId { get; set; }

    [Required]
    [MaxLength(50)]
    public string ConcernType { get; set; } = string.Empty;

    [Column(TypeName = "decimal(5,2)")]
    public decimal? SeverityThreshold { get; set; }

    public Guid? RecommendedCategoryId { get; set; }

    public string? RecommendedIngredients { get; set; } // JSON

    public string? AvoidIngredients { get; set; } // JSON

    public int PriorityWeight { get; set; } = 1;

    public bool IsActive { get; set; } = true;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("RecommendedCategoryId")]
    public virtual Category? RecommendedCategory { get; set; }
}

