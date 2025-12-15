using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("ProMemberPermissions")]
public class ProMemberPermission
{
    [Key]
    public Guid PermissionId { get; set; }

    [Required]
    public Guid UserId { get; set; }

    [Required]
    public Guid ModuleId { get; set; }

    public bool IsGranted { get; set; } = true;

    public DateTime GrantedAt { get; set; } = DateTime.UtcNow;

    public Guid? GrantedBy { get; set; }

    public DateTime? ExpiresAt { get; set; }

    [MaxLength(500)]
    public string? Notes { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("UserId")]
    public virtual User User { get; set; } = null!;

    [ForeignKey("ModuleId")]
    public virtual Module Module { get; set; } = null!;
}

