using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("RoutineCompletions")]
public class RoutineCompletion
{
    [Key]
    public Guid CompletionId { get; set; }

    [Required]
    public Guid RoutineId { get; set; }

    [Required]
    public Guid UserId { get; set; }

    public DateTime CompletedAt { get; set; } = DateTime.UtcNow;

    [Required]
    public DateOnly CompletionDate { get; set; }

    public string? SkippedSteps { get; set; } // JSON

    public int? ActualDurationMinutes { get; set; }

    public string? Notes { get; set; }

    [Range(1, 5)]
    public int? MoodRating { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("RoutineId")]
    public virtual Routine Routine { get; set; } = null!;

    [ForeignKey("UserId")]
    public virtual User User { get; set; } = null!;
}

