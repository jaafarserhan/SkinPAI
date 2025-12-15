using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("ReportedContent")]
public class ReportedContent
{
    [Key]
    public Guid ReportId { get; set; }

    [Required]
    public Guid ReporterUserId { get; set; }

    [Required]
    [MaxLength(30)]
    public string ReportedEntityType { get; set; } = string.Empty;

    [Required]
    public Guid ReportedEntityId { get; set; }

    [Required]
    [MaxLength(30)]
    public string ReportReason { get; set; } = string.Empty;

    public string? ReportDetails { get; set; }

    [Required]
    [MaxLength(20)]
    public string Status { get; set; } = "pending";

    public Guid? AssignedAdminId { get; set; }

    public string? ResolutionNotes { get; set; }

    public DateTime? ResolvedAt { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("ReporterUserId")]
    public virtual User ReporterUser { get; set; } = null!;

    [ForeignKey("AssignedAdminId")]
    public virtual User? AssignedAdmin { get; set; }
}

