using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("ProductAttributes")]
public class ProductAttribute
{
    [Key]
    public Guid AttributeId { get; set; }

    [Required]
    public Guid ProductId { get; set; }

    [Required]
    [MaxLength(50)]
    public string AttributeType { get; set; } = string.Empty;

    [Required]
    [MaxLength(100)]
    public string AttributeValue { get; set; } = string.Empty;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("ProductId")]
    public virtual Product Product { get; set; } = null!;
}

