using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.API.Models;

[Table("ScanRecommendations")]
public class ScanRecommendation
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    [Required]
    public Guid ScanResultId { get; set; }

    [Required]
    [MaxLength(500)]
    public string RecommendationText { get; set; } = string.Empty;

    [MaxLength(100)]
    public string? Category { get; set; }

    public int Priority { get; set; } = 0;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("ScanResultId")]
    public virtual ScanResult ScanResult { get; set; } = null!;
}

