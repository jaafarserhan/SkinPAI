using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("ScanHistoryComparisons")]
public class ScanHistoryComparison
{
    [Key]
    public Guid ComparisonId { get; set; }

    [Required]
    public Guid UserId { get; set; }

    [Required]
    public Guid EarlierScanId { get; set; }

    [Required]
    public Guid LaterScanId { get; set; }

    [Required]
    [MaxLength(50)]
    public string ParameterName { get; set; } = string.Empty;

    [Required]
    [Column(TypeName = "decimal(5,2)")]
    public decimal ChangePercentage { get; set; }

    [Required]
    [Column(TypeName = "decimal(5,2)")]
    public decimal ChangeValue { get; set; }

    [Required]
    [MaxLength(20)]
    public string Trend { get; set; } = string.Empty;

    public int? DaysBetweenScans { get; set; }

    [MaxLength(20)]
    public string? SignificanceLevel { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("UserId")]
    public virtual User User { get; set; } = null!;

    [ForeignKey("EarlierScanId")]
    public virtual Scan EarlierScan { get; set; } = null!;

    [ForeignKey("LaterScanId")]
    public virtual Scan LaterScan { get; set; } = null!;
}

