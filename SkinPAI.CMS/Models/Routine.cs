using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("Routines")]
public class Routine
{
    [Key]
    public Guid RoutineId { get; set; }

    [Required]
    public Guid UserId { get; set; }

    [Required]
    [MaxLength(100)]
    public string RoutineName { get; set; } = string.Empty;

    [Required]
    [MaxLength(20)]
    public string RoutineTime { get; set; } = string.Empty;

    public bool IsActive { get; set; } = true;

    public bool IsDefault { get; set; } = false;

    public int? EstimatedDurationMinutes { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("UserId")]
    public virtual User User { get; set; } = null!;

    public virtual ICollection<RoutineStep> RoutineSteps { get; set; } = new List<RoutineStep>();
}

