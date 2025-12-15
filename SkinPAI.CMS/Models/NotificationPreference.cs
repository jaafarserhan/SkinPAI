using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("NotificationPreferences")]
public class NotificationPreference
{
    [Key]
    public Guid PreferenceId { get; set; }

    [Required]
    public Guid UserId { get; set; }

    public bool RoutineRemindersEnabled { get; set; } = true;

    public string? RoutineReminderTimes { get; set; } // JSON

    public bool ScanRemindersEnabled { get; set; } = true;

    public bool CommunityNotifications { get; set; } = true;

    public bool ProductRecommendations { get; set; } = true;

    public bool EmailNotifications { get; set; } = false;

    public bool PushNotifications { get; set; } = true;

    public bool TrackingMilestones { get; set; } = true;

    public bool StreakReminders { get; set; } = true;

    public bool MarketingEmails { get; set; } = false;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("UserId")]
    public virtual User User { get; set; } = null!;
}

