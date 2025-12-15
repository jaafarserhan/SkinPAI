using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("Modules")]
public class Module
{
    [Key]
    public Guid ModuleId { get; set; }

    [Required]
    [MaxLength(100)]
    public string ModuleName { get; set; } = string.Empty;

    [Required]
    [MaxLength(50)]
    public string ModuleCode { get; set; } = string.Empty;

    [MaxLength(500)]
    public string? ModuleDescription { get; set; }

    public bool IsActive { get; set; } = true;

    public int DisplayOrder { get; set; } = 0;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    public virtual ICollection<ProMemberPermission> ProMemberPermissions { get; set; } = new List<ProMemberPermission>();
}

