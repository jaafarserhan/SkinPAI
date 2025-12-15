using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("RoutineSteps")]
public class RoutineStep
{
    [Key]
    public Guid StepId { get; set; }

    [Required]
    public Guid RoutineId { get; set; }

    [Required]
    public int StepOrder { get; set; }

    [Required]
    [MaxLength(100)]
    public string StepName { get; set; } = string.Empty;

    public Guid? ProductId { get; set; }

    [MaxLength(200)]
    public string? CustomProductName { get; set; }

    public string? Notes { get; set; }

    public int? DurationSeconds { get; set; }

    public bool IsOptional { get; set; } = false;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("RoutineId")]
    public virtual Routine Routine { get; set; } = null!;

    [ForeignKey("ProductId")]
    public virtual Product? Product { get; set; }
}

