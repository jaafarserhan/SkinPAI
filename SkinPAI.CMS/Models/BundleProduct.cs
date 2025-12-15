using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("BundleProducts")]
public class BundleProduct
{
    [Key]
    public Guid BundleProductId { get; set; }

    [Required]
    public Guid BundleId { get; set; }

    [Required]
    public Guid ProductId { get; set; }

    public int Quantity { get; set; } = 1;

    public int DisplayOrder { get; set; } = 0;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("BundleId")]
    public virtual Bundle Bundle { get; set; } = null!;

    [ForeignKey("ProductId")]
    public virtual Product Product { get; set; } = null!;
}

