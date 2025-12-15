using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("CommunityPosts")]
public class CommunityPost
{
    [Key]
    public Guid PostId { get; set; }

    [Required]
    public Guid AuthorId { get; set; }

    [Required]
    [MaxLength(20)]
    public string AuthorType { get; set; } = "user";

    [Required]
    [MaxLength(30)]
    public string PostType { get; set; } = string.Empty;

    public string? ContentText { get; set; }

    public string? MediaUrls { get; set; } // JSON

    public string? RelatedProducts { get; set; } // JSON

    public Guid? RelatedScanId { get; set; }

    public int LikeCount { get; set; } = 0;

    public int CommentCount { get; set; } = 0;

    public int ShareCount { get; set; } = 0;

    public int ViewCount { get; set; } = 0;

    public bool IsPinned { get; set; } = false;

    public bool IsFeatured { get; set; } = false;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    [Required]
    [MaxLength(20)]
    public string ModerationStatus { get; set; } = "pending";

    // Navigation
    [ForeignKey("AuthorId")]
    public virtual User? User { get; set; }

    public virtual ICollection<PostComment> PostComments { get; set; } = new List<PostComment>();
    public virtual ICollection<PostLike> PostLikes { get; set; } = new List<PostLike>();
}

