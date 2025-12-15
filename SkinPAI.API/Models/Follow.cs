using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.API.Models;

[Table("Follows")]
public class Follow
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    [Required]
    public Guid FollowerUserId { get; set; }

    [Required]
    public Guid FollowingStationId { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("FollowerUserId")]
    public virtual User FollowerUser { get; set; } = null!;

    [ForeignKey("FollowingStationId")]
    public virtual CreatorStation FollowingStation { get; set; } = null!;
}

