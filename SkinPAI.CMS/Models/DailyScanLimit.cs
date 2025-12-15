using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("DailyScanLimits")]
public class DailyScanLimit
{
    [Key]
    public Guid TrackingId { get; set; }

    [Required]
    public Guid UserId { get; set; }

    [Required]
    public DateOnly ScanDate { get; set; }

    public int ScanCount { get; set; } = 0;

    public DateTime? LastScanAt { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("UserId")]
    public virtual User User { get; set; } = null!;
}

