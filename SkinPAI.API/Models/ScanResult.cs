using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.API.Models;

[Table("ScanResults")]
public class ScanResult
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    [Required]
    public Guid UserId { get; set; }

    [Required]
    [MaxLength(500)]
    public string ImageUrl { get; set; } = string.Empty;

    [Required]
    [MaxLength(255)]
    public string ImageBlobName { get; set; } = string.Empty;

    public DateTime ScanDate { get; set; } = DateTime.UtcNow;

    // Overall Metrics
    [Column(TypeName = "decimal(5,2)")]
    public decimal OverallScore { get; set; }

    public int? EstimatedAge { get; set; }

    public int? ActualAge { get; set; }

    [MaxLength(50)]
    public string? SkinType { get; set; }

    // Health Metrics (0-100 scale)
    [Column(TypeName = "decimal(5,2)")]
    public decimal? Hydration { get; set; }

    [Column(TypeName = "decimal(5,2)")]
    public decimal? Moisture { get; set; }

    [Column(TypeName = "decimal(5,2)")]
    public decimal? Oiliness { get; set; }

    [Column(TypeName = "decimal(5,2)")]
    public decimal? Evenness { get; set; }

    [Column(TypeName = "decimal(5,2)")]
    public decimal? Texture { get; set; }

    [Column(TypeName = "decimal(5,2)")]
    public decimal? Clarity { get; set; }

    [Column(TypeName = "decimal(5,2)")]
    public decimal? Firmness { get; set; }

    [Column(TypeName = "decimal(5,2)")]
    public decimal? Elasticity { get; set; }

    [Column(TypeName = "decimal(5,2)")]
    public decimal? PoreSize { get; set; }

    [Column(TypeName = "decimal(5,2)")]
    public decimal? Smoothness { get; set; }

    [Column(TypeName = "decimal(5,2)")]
    public decimal? Radiance { get; set; }

    // Concerns (0-100 severity)
    [Column(TypeName = "decimal(5,2)")]
    public decimal? Acne { get; set; }

    [Column(TypeName = "decimal(5,2)")]
    public decimal? Wrinkles { get; set; }

    [Column(TypeName = "decimal(5,2)")]
    public decimal? DarkCircles { get; set; }

    [Column(TypeName = "decimal(5,2)")]
    public decimal? DarkSpots { get; set; }

    [Column(TypeName = "decimal(5,2)")]
    public decimal? Redness { get; set; }

    [Column(TypeName = "decimal(5,2)")]
    public decimal? UVDamage { get; set; }

    // AI Analysis
    [MaxLength(5000)]
    public string? AIAnalysis { get; set; } // JSON with detailed analysis

    [Required]
    [MaxLength(20)]
    public string ProcessingStatus { get; set; } = "Pending"; // Pending, Processing, Completed, Failed

    [MaxLength(2000)]
    public string? ProcessingError { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("UserId")]
    public virtual User User { get; set; } = null!;

    public virtual ICollection<ScanRecommendation> Recommendations { get; set; } = new List<ScanRecommendation>();
}

