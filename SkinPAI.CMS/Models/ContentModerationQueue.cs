using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("ContentModerationQueue")]
public class ContentModerationQueue
{
    [Key]
    public Guid QueueId { get; set; }

    [Required]
    [MaxLength(30)]
    public string ContentType { get; set; } = string.Empty;

    [Required]
    public Guid ContentId { get; set; }

    [Required]
    [MaxLength(200)]
    public string FlaggedReason { get; set; } = string.Empty;

    [Column(TypeName = "decimal(3,2)")]
    public decimal? ConfidenceScore { get; set; }

    [Required]
    [MaxLength(20)]
    public string Status { get; set; } = "pending";

    public Guid? ReviewedBy { get; set; }

    public DateTime? ReviewedAt { get; set; }

    public string? ReviewNotes { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("ReviewedBy")]
    public virtual User? ReviewedByUser { get; set; }
}

