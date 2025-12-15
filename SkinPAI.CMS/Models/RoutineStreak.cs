using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("RoutineStreaks")]
public class RoutineStreak
{
    [Key]
    public Guid StreakId { get; set; }

    [Required]
    public Guid UserId { get; set; }

    [Required]
    public Guid RoutineId { get; set; }

    public int CurrentStreakDays { get; set; } = 0;

    public int LongestStreakDays { get; set; } = 0;

    public DateOnly? LastCompletionDate { get; set; }

    public DateOnly? StreakStartDate { get; set; }

    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("UserId")]
    public virtual User User { get; set; } = null!;

    [ForeignKey("RoutineId")]
    public virtual Routine Routine { get; set; } = null!;
}

