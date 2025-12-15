using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("ScanParameters")]
public class ScanParameter
{
    [Key]
    public Guid ParameterId { get; set; }

    [Required]
    public Guid ScanId { get; set; }

    [Required]
    [MaxLength(50)]
    public string ParameterName { get; set; } = string.Empty;

    [Required]
    [Column(TypeName = "decimal(5,2)")]
    public decimal ParameterValue { get; set; }

    [Required]
    [MaxLength(20)]
    public string SeverityLevel { get; set; } = string.Empty;

    public string? AffectedRegions { get; set; } // JSON

    [Column(TypeName = "decimal(3,2)")]
    public decimal? ConfidenceScore { get; set; }

    public string? RecommendationsText { get; set; }

    [MaxLength(20)]
    public string? TrendDirection { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("ScanId")]
    public virtual Scan Scan { get; set; } = null!;
}

