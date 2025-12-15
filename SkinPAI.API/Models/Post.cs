using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.API.Models;

[Table("Posts")]
public class Post
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    [Required]
    public Guid UserId { get; set; }

    public Guid? StationId { get; set; }

    [Required]
    [MaxLength(20)]
    public string PostType { get; set; } = "Image"; // Image, Video, Article, Poll

    [MaxLength(2000)]
    public string? Caption { get; set; }

    [MaxLength(500)]
    public string? MediaUrl { get; set; }

    [MaxLength(50)]
    public string? MediaType { get; set; }

    [MaxLength(255)]
    public string? MediaBlobName { get; set; }

    [MaxLength(1000)]
    public string? Hashtags { get; set; } // JSON array

    public int LikeCount { get; set; } = 0;

    public int CommentCount { get; set; } = 0;

    public int ShareCount { get; set; } = 0;

    public int ViewCount { get; set; } = 0;

    public bool IsPublished { get; set; } = true;

    public bool IsFeatured { get; set; } = false;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("UserId")]
    public virtual User User { get; set; } = null!;

    [ForeignKey("StationId")]
    public virtual CreatorStation? Station { get; set; }

    public virtual ICollection<Comment> Comments { get; set; } = new List<Comment>();
    public virtual ICollection<Like> Likes { get; set; } = new List<Like>();
    public virtual ICollection<PostProduct> TaggedProducts { get; set; } = new List<PostProduct>();
}

