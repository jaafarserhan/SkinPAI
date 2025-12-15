using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.API.Models;

[Table("Users")]
public class User
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    [Required]
    [MaxLength(255)]
    public string Email { get; set; } = string.Empty;

    [Required]
    [MaxLength(500)]
    public string PasswordHash { get; set; } = string.Empty;

    [MaxLength(100)]
    public string? Name { get; set; }

    [MaxLength(20)]
    public string? PhoneNumber { get; set; }

    public DateTime? DateOfBirth { get; set; }

    [MaxLength(500)]
    public string? ProfileImageUrl { get; set; }

    [Required]
    [MaxLength(20)]
    public string MembershipType { get; set; } = "Guest"; // Guest, Member, Pro

    public int ScansToday { get; set; } = 0;

    public int MaxScans { get; set; } = 1;

    [Column(TypeName = "decimal(18,2)")]
    public decimal WalletBalance { get; set; } = 0.00m;

    [MaxLength(20)]
    public string? SubscriptionStatus { get; set; } // Active, Expired, Cancelled

    public DateTime? SubscriptionEndDate { get; set; }

    public bool QuestionnaireCompleted { get; set; } = false;

    public bool IsEmailVerified { get; set; } = false;

    public bool IsActive { get; set; } = true;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    public DateTime? LastLoginAt { get; set; }

    // Navigation properties
    public virtual UserSkinProfile? SkinProfile { get; set; }
    public virtual ICollection<RefreshToken> RefreshTokens { get; set; } = new List<RefreshToken>();
    public virtual ICollection<ScanResult> ScanResults { get; set; } = new List<ScanResult>();
    public virtual ICollection<Subscription> Subscriptions { get; set; } = new List<Subscription>();
    public virtual ICollection<Transaction> Transactions { get; set; } = new List<Transaction>();
    public virtual ICollection<CreatorStation> CreatorStations { get; set; } = new List<CreatorStation>();
    public virtual ICollection<Post> Posts { get; set; } = new List<Post>();
    public virtual ICollection<ProductReview> ProductReviews { get; set; } = new List<ProductReview>();
}

