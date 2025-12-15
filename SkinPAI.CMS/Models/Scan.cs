using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("Scans")]
public class Scan
{
    [Key]
    public Guid ScanId { get; set; }

    [Required]
    public Guid UserId { get; set; }

    public DateTime ScanDate { get; set; } = DateTime.UtcNow;

    [Required]
    [MaxLength(500)]
    public string ImageUrl { get; set; } = string.Empty;

    [MaxLength(500)]
    public string? ImageThumbnailUrl { get; set; }

    [Required]
    [MaxLength(20)]
    public string ScanStatus { get; set; } = "processing";

    public int? ProcessingTimeMs { get; set; }

    public int? OverallSkinScore { get; set; }

    [MaxLength(50)]
    public string? AiModelVersion { get; set; }

    [MaxLength(200)]
    public string? DeviceInfo { get; set; }

    [MaxLength(20)]
    public string? ScanQuality { get; set; }

    public bool IsTrackable { get; set; } = false;

    public string? TrackingNotes { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("UserId")]
    public virtual User User { get; set; } = null!;

    public virtual ICollection<ScanParameter> ScanParameters { get; set; } = new List<ScanParameter>();
}

