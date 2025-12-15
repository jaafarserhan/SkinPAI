using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("UserDevices")]
public class UserDevice
{
    [Key]
    public Guid DeviceId { get; set; }

    [Required]
    public Guid UserId { get; set; }

    [MaxLength(200)]
    public string? DeviceName { get; set; }

    [MaxLength(50)]
    public string? DeviceType { get; set; }

    [MaxLength(200)]
    public string? DeviceIdentifier { get; set; }

    [MaxLength(50)]
    public string? Platform { get; set; }

    [MaxLength(50)]
    public string? PlatformVersion { get; set; }

    [MaxLength(50)]
    public string? AppVersion { get; set; }

    [MaxLength(500)]
    public string? FcmToken { get; set; }

    public DateTime LastActiveAt { get; set; } = DateTime.UtcNow;

    public bool IsActive { get; set; } = true;

    public bool IsTrusted { get; set; } = false;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("UserId")]
    public virtual User User { get; set; } = null!;
}

