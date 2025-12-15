using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.API.Models;

[Table("NotificationSettings")]
public class NotificationSetting
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    [Required]
    public Guid UserId { get; set; }

    public bool ScanReminders { get; set; } = true;

    public bool RoutineReminders { get; set; } = true;

    public bool ProductDeals { get; set; } = true;

    public bool CommunityUpdates { get; set; } = false;

    public bool InfluencerPosts { get; set; } = true;

    public bool EmailNotifications { get; set; } = true;

    public bool PushNotifications { get; set; } = true;

    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("UserId")]
    public virtual User User { get; set; } = null!;
}

