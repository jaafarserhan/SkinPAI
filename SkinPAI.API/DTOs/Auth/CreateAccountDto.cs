using System.ComponentModel.DataAnnotations;

namespace SkinPAI.API.DTOs.Auth;

public class CreateAccountDto
{
    [Required]
    [EmailAddress]
    [MaxLength(255)]
    public string Email { get; set; } = string.Empty;

    [Required]
    [MinLength(8)]
    [MaxLength(100)]
    public string Password { get; set; } = string.Empty;

    [Required]
    [Compare("Password")]
    public string ConfirmPassword { get; set; } = string.Empty;

    [MaxLength(100)]
    public string? FirstName { get; set; }

    [MaxLength(100)]
    public string? LastName { get; set; }

    [MaxLength(20)]
    public string? PhoneNumber { get; set; }

    public DateTime? DateOfBirth { get; set; }

    [Required]
    public bool AgreedToTerms { get; set; }

    [Required]
    [RegularExpression("^(Guest|Member|Pro)$")]
    public string MembershipTier { get; set; } = "Guest";

    [RegularExpression("^(monthly|yearly)$")]
    public string? BillingPeriod { get; set; }

    [RegularExpression("^(card|wallet)$")]
    public string? PaymentMethod { get; set; }

    public PaymentDetailsDto? PaymentDetails { get; set; }
}

public class PaymentDetailsDto
{
    [MaxLength(255)]
    public string? PaymentMethodId { get; set; }

    [MaxLength(100)]
    public string? CardholderName { get; set; }

    public BillingAddressDto? BillingAddress { get; set; }
}

public class BillingAddressDto
{
    [MaxLength(200)]
    public string? Line1 { get; set; }

    [MaxLength(100)]
    public string? City { get; set; }

    [MaxLength(50)]
    public string? State { get; set; }

    [MaxLength(20)]
    public string? PostalCode { get; set; }

    [MaxLength(50)]
    public string? Country { get; set; }
}

