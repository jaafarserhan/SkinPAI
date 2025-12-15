using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("AdminLogs")]
public class AdminLog
{
    [Key]
    public Guid LogId { get; set; }

    [Required]
    public Guid AdminUserId { get; set; }

    [Required]
    [MaxLength(50)]
    public string ActionType { get; set; } = string.Empty;

    [Required]
    [MaxLength(50)]
    public string TargetEntityType { get; set; } = string.Empty;

    public Guid? TargetEntityId { get; set; }

    public string? ActionDetails { get; set; } // JSON

    [MaxLength(50)]
    public string? IpAddress { get; set; }

    [MaxLength(500)]
    public string? UserAgent { get; set; }

    public DateTime Timestamp { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("AdminUserId")]
    public virtual User AdminUser { get; set; } = null!;
}

