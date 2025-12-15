using System.ComponentModel.DataAnnotations;

namespace SkinPAI.API.DTOs.Auth;

public class LoginDto
{
    [Required]
    [EmailAddress]
    public string Email { get; set; } = string.Empty;

    [Required]
    public string Password { get; set; } = string.Empty;

    [MaxLength(500)]
    public string? DeviceInfo { get; set; }
}

