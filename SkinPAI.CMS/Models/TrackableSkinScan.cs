using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("TrackableSkinScans")]
public class TrackableSkinScan
{
    [Key]
    public Guid TrackingId { get; set; }

    [Required]
    public Guid ScanId { get; set; }

    [Required]
    public Guid UserId { get; set; }

    [MaxLength(200)]
    public string? TrackingName { get; set; }

    [MaxLength(500)]
    public string? TrackingGoal { get; set; }

    public Guid? BaselineScanId { get; set; }

    public bool IsBaseline { get; set; } = false;

    public int? TrackingPeriodDays { get; set; }

    public string? TargetParameters { get; set; } // JSON

    public int CurrentStreakDays { get; set; } = 0;

    public int TotalScansInTracking { get; set; } = 1;

    [Column(TypeName = "decimal(5,2)")]
    public decimal? ProgressPercentage { get; set; }

    public string? Milestones { get; set; } // JSON

    public bool ReminderEnabled { get; set; } = true;

    [MaxLength(20)]
    public string? ReminderFrequency { get; set; }

    public bool IsActive { get; set; } = true;

    public DateTime? CompletedAt { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("ScanId")]
    public virtual Scan Scan { get; set; } = null!;

    [ForeignKey("UserId")]
    public virtual User User { get; set; } = null!;

    [ForeignKey("BaselineScanId")]
    public virtual Scan? BaselineScan { get; set; }
}

