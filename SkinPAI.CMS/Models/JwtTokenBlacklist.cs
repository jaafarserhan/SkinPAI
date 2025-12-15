using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("JwtTokenBlacklist")]
public class JwtTokenBlacklist
{
    [Key]
    public Guid BlacklistId { get; set; }

    [Required]
    [MaxLength(100)]
    public string JwtId { get; set; } = string.Empty;

    [Required]
    public Guid UserId { get; set; }

    [Required]
    public DateTime ExpiresAt { get; set; }

    public DateTime RevokedAt { get; set; } = DateTime.UtcNow;

    [MaxLength(100)]
    public string? RevokedReason { get; set; }

    [MaxLength(50)]
    public string? RevokedByIp { get; set; }

    // Navigation
    [ForeignKey("UserId")]
    public virtual User User { get; set; } = null!;
}

