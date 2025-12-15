using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkinPAI.CMS.Models;

[Table("UserSubscriptions")]
public class UserSubscription
{
    [Key]
    public Guid SubscriptionId { get; set; }

    [Required]
    public Guid UserId { get; set; }

    [Required]
    public Guid PlanId { get; set; }

    public DateTime StartDate { get; set; } = DateTime.UtcNow;

    public DateTime? EndDate { get; set; }

    [Required]
    [MaxLength(20)]
    public string Status { get; set; } = "active";

    public bool AutoRenew { get; set; } = true;

    [MaxLength(50)]
    public string? PaymentMethod { get; set; }

    public DateTime? LastPaymentDate { get; set; }

    public DateTime? NextBillingDate { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    // Navigation
    [ForeignKey("UserId")]
    public virtual User User { get; set; } = null!;

    [ForeignKey("PlanId")]
    public virtual SubscriptionPlan Plan { get; set; } = null!;
}

