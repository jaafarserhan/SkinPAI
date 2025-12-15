using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("ScheduledReminders")]
public class ScheduledReminder
{
    [Key]
    public Guid ReminderId { get; set; }

    [Required]
    public Guid UserId { get; set; }

    [Required]
    [MaxLength(30)]
    public string ReminderType { get; set; } = string.Empty;

    [Required]
    public TimeOnly ScheduledTime { get; set; }

    public string? DaysOfWeek { get; set; } // JSON

    public bool IsActive { get; set; } = true;

    [Required]
    [MaxLength(50)]
    public string Timezone { get; set; } = "UTC";

    public DateTime? LastSentAt { get; set; }

    public DateTime? NextSendAt { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("UserId")]
    public virtual User User { get; set; } = null!;
}

