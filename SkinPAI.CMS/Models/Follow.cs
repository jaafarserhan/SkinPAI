using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("Follows")]
public class Follow
{
    [Key]
    public Guid FollowId { get; set; }

    [Required]
    public Guid FollowerUserId { get; set; }

    [Required]
    public Guid FollowingId { get; set; }

    [Required]
    [MaxLength(20)]
    public string FollowingType { get; set; } = string.Empty;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("FollowerUserId")]
    public virtual User FollowerUser { get; set; } = null!;
}

