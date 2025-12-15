using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.API.Models;

[Table("CreatorStations")]
public class CreatorStation
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    [Required]
    public Guid UserId { get; set; }

    [Required]
    [MaxLength(200)]
    public string StationName { get; set; } = string.Empty;

    [Required]
    [MaxLength(100)]
    public string StationUsername { get; set; } = string.Empty;

    [MaxLength(500)]
    public string? Bio { get; set; }

    [MaxLength(2000)]
    public string? Description { get; set; }

    [MaxLength(200)]
    public string? Location { get; set; }

    [MaxLength(500)]
    public string? CoverImageUrl { get; set; }

    [MaxLength(500)]
    public string? AvatarImageUrl { get; set; }

    [MaxLength(1000)]
    public string? Specialties { get; set; } // JSON array

    [MaxLength(50)]
    public string? Theme { get; set; }

    [MaxLength(500)]
    public string? InstagramUrl { get; set; }

    [MaxLength(500)]
    public string? YoutubeUrl { get; set; }

    [MaxLength(500)]
    public string? TwitterUrl { get; set; }

    [MaxLength(500)]
    public string? WebsiteUrl { get; set; }

    [MaxLength(255)]
    public string? ContactEmail { get; set; }

    [MaxLength(1000)]
    public string? Certifications { get; set; } // JSON array

    [MaxLength(200)]
    public string? Experience { get; set; }

    [MaxLength(100)]
    public string? ContentFrequency { get; set; }

    public bool IsActive { get; set; } = true;

    public bool IsVerified { get; set; } = false;

    public int FollowerCount { get; set; } = 0;

    public int PostCount { get; set; } = 0;

    public long TotalViews { get; set; } = 0;

    public long TotalLikes { get; set; } = 0;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("UserId")]
    public virtual User User { get; set; } = null!;

    public virtual ICollection<Post> Posts { get; set; } = new List<Post>();
    public virtual ICollection<Follow> Followers { get; set; } = new List<Follow>();
}

