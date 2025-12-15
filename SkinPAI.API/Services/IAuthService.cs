using SkinPAI.API.DTOs;
using SkinPAI.API.DTOs.Auth;

namespace SkinPAI.API.Services;

public interface IAuthService
{
    Task<ApiResponse<object>> RegisterAsync(RegisterDto dto);
    Task<ApiResponse<object>> CreateAccountAsync(CreateAccountDto dto);
    Task<ApiResponse<TokenResponseDto>> LoginAsync(LoginDto dto);
    Task<ApiResponse<TokenResponseDto>> RefreshTokenAsync(string refreshToken);
    Task<ApiResponse<object>> LogoutAsync(Guid userId, string refreshToken);
    Task<ApiResponse<object>> VerifyEmailAsync(string email, string verificationCode);
    Task<ApiResponse<object>> ForgotPasswordAsync(string email);
    Task<ApiResponse<object>> ResetPasswordAsync(string email, string resetToken, string newPassword);
    string GenerateJwtToken(Guid userId, string email, string name, string membershipType, bool isEmailVerified);
    string GenerateRefreshToken();
}

