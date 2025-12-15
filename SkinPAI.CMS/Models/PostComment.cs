using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("PostComments")]
public class PostComment
{
    [Key]
    public Guid CommentId { get; set; }

    [Required]
    public Guid PostId { get; set; }

    [Required]
    public Guid UserId { get; set; }

    public Guid? ParentCommentId { get; set; }

    [Required]
    public string CommentText { get; set; } = string.Empty;

    public int LikeCount { get; set; } = 0;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    public bool IsDeleted { get; set; } = false;

    [Required]
    [MaxLength(20)]
    public string ModerationStatus { get; set; } = "pending";

    // Navigation
    [ForeignKey("PostId")]
    public virtual CommunityPost Post { get; set; } = null!;

    [ForeignKey("UserId")]
    public virtual User User { get; set; } = null!;
}

