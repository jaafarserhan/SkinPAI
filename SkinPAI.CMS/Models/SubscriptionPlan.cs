using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("SubscriptionPlans")]
public class SubscriptionPlan
{
    [Key]
    public Guid PlanId { get; set; }

    [Required]
    [MaxLength(50)]
    public string PlanName { get; set; } = string.Empty;

    [Required]
    [MaxLength(20)]
    public string PlanCode { get; set; } = string.Empty;

    public int? DailyScanLimit { get; set; }

    [Column(TypeName = "decimal(10,2)")]
    public decimal? PriceMonthly { get; set; }

    [Column(TypeName = "decimal(10,2)")]
    public decimal? PriceYearly { get; set; }

    public string? Features { get; set; } // JSON

    [MaxLength(500)]
    public string? Description { get; set; }

    public bool IsActive { get; set; } = true;

    public int DisplayOrder { get; set; } = 0;

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    public virtual ICollection<UserSubscription> UserSubscriptions { get; set; } = new List<UserSubscription>();
}

