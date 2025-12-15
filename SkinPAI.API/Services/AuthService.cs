using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Security.Cryptography;
using System.Text;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using SkinPAI.API.Data;
using SkinPAI.API.DTOs;
using SkinPAI.API.DTOs.Auth;
using SkinPAI.API.Models;
using BCrypt.Net;

namespace SkinPAI.API.Services;

public class AuthService : IAuthService
{
    private readonly ApplicationDbContext _context;
    private readonly IConfiguration _configuration;
    private readonly ILogger<AuthService> _logger;

    public AuthService(
        ApplicationDbContext context,
        IConfiguration configuration,
        ILogger<AuthService> logger)
    {
        _context = context;
        _configuration = configuration;
        _logger = logger;
    }

    public async Task<ApiResponse<object>> RegisterAsync(RegisterDto dto)
    {
        try
        {
            // Check if email exists
            if (await _context.Users.AnyAsync(u => u.Email == dto.Email))
            {
                return new ApiResponse<object>
                {
                    Success = false,
                    Message = "Email already registered",
                    Errors = new List<ErrorDetail>
                    {
                        new ErrorDetail { Field = "Email", Message = "Email already exists" }
                    }
                };
            }

            // Validate age (must be 13+)
            if (dto.DateOfBirth.HasValue)
            {
                var age = DateTime.UtcNow.Year - dto.DateOfBirth.Value.Year;
                if (age < 13)
                {
                    return new ApiResponse<object>
                    {
                        Success = false,
                        Message = "You must be at least 13 years old to register",
                        Errors = new List<ErrorDetail>
                        {
                            new ErrorDetail { Field = "DateOfBirth", Message = "Age must be 13 or older" }
                        }
                    };
                }
            }

            // Create user
            var user = new User
            {
                Email = dto.Email.ToLower(),
                PasswordHash = BCrypt.Net.BCrypt.HashPassword(dto.Password),
                Name = dto.Name,
                PhoneNumber = dto.PhoneNumber,
                DateOfBirth = dto.DateOfBirth,
                MembershipType = "Guest",
                MaxScans = 1,
                IsEmailVerified = false,
                CreatedAt = DateTime.UtcNow,
                UpdatedAt = DateTime.UtcNow
            };

            _context.Users.Add(user);
            await _context.SaveChangesAsync();

            // TODO: Send verification email

            return new ApiResponse<object>
            {
                Success = true,
                Message = "Registration successful. Please verify your email.",
                Data = new
                {
                    userId = user.Id,
                    email = user.Email,
                    name = user.Name,
                    membershipType = user.MembershipType,
                    requiresEmailVerification = true
                }
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error during registration");
            return new ApiResponse<object>
            {
                Success = false,
                Message = "Registration failed. Please try again."
            };
        }
    }

    public async Task<ApiResponse<object>> CreateAccountAsync(CreateAccountDto dto)
    {
        try
        {
            // Validate terms agreement
            if (!dto.AgreedToTerms)
            {
                return new ApiResponse<object>
                {
                    Success = false,
                    Message = "You must agree to the terms and conditions",
                    Errors = new List<ErrorDetail>
                    {
                        new ErrorDetail { Field = "AgreedToTerms", Message = "Terms must be accepted" }
                    }
                };
            }

            // Validate passwords match
            if (dto.Password != dto.ConfirmPassword)
            {
                return new ApiResponse<object>
                {
                    Success = false,
                    Message = "Passwords do not match",
                    Errors = new List<ErrorDetail>
                    {
                        new ErrorDetail { Field = "ConfirmPassword", Message = "Passwords must match" }
                    }
                };
            }

            // Check if email exists
            if (await _context.Users.AnyAsync(u => u.Email == dto.Email.ToLower()))
            {
                return new ApiResponse<object>
                {
                    Success = false,
                    Message = "Email already registered",
                    Errors = new List<ErrorDetail>
                    {
                        new ErrorDetail { Field = "Email", Message = "Email already exists" }
                    }
                };
            }

            // Validate age
            if (dto.DateOfBirth.HasValue)
            {
                var age = DateTime.UtcNow.Year - dto.DateOfBirth.Value.Year;
                if (age < 13)
                {
                    return new ApiResponse<object>
                    {
                        Success = false,
                        Message = "You must be at least 13 years old",
                        Errors = new List<ErrorDetail>
                        {
                            new ErrorDetail { Field = "DateOfBirth", Message = "Age must be 13 or older" }
                        }
                    };
                }
            }

            // Determine membership settings
            int maxScans = 1;
            if (dto.MembershipTier == "Member")
                maxScans = 5;
            else if (dto.MembershipTier == "Pro")
                maxScans = 9999;

            // Create user
            var user = new User
            {
                Email = dto.Email.ToLower(),
                PasswordHash = BCrypt.Net.BCrypt.HashPassword(dto.Password),
                Name = $"{dto.FirstName} {dto.LastName}".Trim(),
                PhoneNumber = dto.PhoneNumber,
                DateOfBirth = dto.DateOfBirth,
                MembershipType = dto.MembershipTier,
                MaxScans = maxScans,
                IsEmailVerified = false,
                QuestionnaireCompleted = false,
                CreatedAt = DateTime.UtcNow,
                UpdatedAt = DateTime.UtcNow
            };

            _context.Users.Add(user);
            await _context.SaveChangesAsync();

            // For Guest tier, no payment needed
            if (dto.MembershipTier == "Guest")
            {
                var tokenResponse = GenerateTokenResponse(user);
                return new ApiResponse<object>
                {
                    Success = true,
                    Message = "Account created successfully",
                    Data = new
                    {
                        userId = user.Id,
                        email = user.Email,
                        name = user.Name,
                        membershipType = user.MembershipType,
                        scansAvailable = maxScans,
                        maxScans = maxScans,
                        accessToken = tokenResponse.AccessToken,
                        refreshToken = tokenResponse.RefreshToken,
                        expiresAt = tokenResponse.ExpiresAt,
                        requiresQuestionnaireCompletion = true
                    }
                };
            }

            // For Member/Pro, process payment (simplified - in production, integrate with Stripe)
            // TODO: Integrate with Stripe payment processing
            // For now, we'll create the subscription without payment processing

            var subscription = new Subscription
            {
                UserId = user.Id,
                PlanType = dto.MembershipTier,
                BillingCycle = dto.BillingPeriod == "yearly" ? "Yearly" : "Monthly",
                Amount = GetPlanPrice(dto.MembershipTier, dto.BillingPeriod ?? "monthly"),
                Status = "Active",
                StartDate = DateTime.UtcNow,
                EndDate = dto.BillingPeriod == "yearly" 
                    ? DateTime.UtcNow.AddYears(1) 
                    : DateTime.UtcNow.AddMonths(1),
                NextBillingDate = dto.BillingPeriod == "yearly" 
                    ? DateTime.UtcNow.AddYears(1) 
                    : DateTime.UtcNow.AddMonths(1),
                CreatedAt = DateTime.UtcNow,
                UpdatedAt = DateTime.UtcNow
            };

            user.SubscriptionStatus = "Active";
            user.SubscriptionEndDate = subscription.EndDate;

            _context.Subscriptions.Add(subscription);
            await _context.SaveChangesAsync();

            var tokenResponse2 = GenerateTokenResponse(user);
            return new ApiResponse<object>
            {
                Success = true,
                Message = "Account created successfully",
                Data = new
                {
                    userId = user.Id,
                    email = user.Email,
                    name = user.Name,
                    membershipType = user.MembershipType,
                    scansAvailable = maxScans,
                    maxScans = maxScans,
                    accessToken = tokenResponse2.AccessToken,
                    refreshToken = tokenResponse2.RefreshToken,
                    expiresAt = tokenResponse2.ExpiresAt,
                    subscription = new
                    {
                        subscriptionId = subscription.Id,
                        planType = subscription.PlanType,
                        billingCycle = subscription.BillingCycle,
                        amount = subscription.Amount,
                        status = subscription.Status,
                        startDate = subscription.StartDate,
                        endDate = subscription.EndDate,
                        nextBillingDate = subscription.NextBillingDate
                    },
                    requiresQuestionnaireCompletion = true
                }
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error during account creation");
            return new ApiResponse<object>
            {
                Success = false,
                Message = "Account creation failed. Please try again."
            };
        }
    }

    public async Task<ApiResponse<TokenResponseDto>> LoginAsync(LoginDto dto)
    {
        try
        {
            var user = await _context.Users
                .FirstOrDefaultAsync(u => u.Email == dto.Email.ToLower());

            if (user == null || !BCrypt.Net.BCrypt.Verify(dto.Password, user.PasswordHash))
            {
                return new ApiResponse<TokenResponseDto>
                {
                    Success = false,
                    Message = "Invalid email or password"
                };
            }

            if (!user.IsActive)
            {
                return new ApiResponse<TokenResponseDto>
                {
                    Success = false,
                    Message = "Account is inactive"
                };
            }

            // Update last login
            user.LastLoginAt = DateTime.UtcNow;
            await _context.SaveChangesAsync();

            // Generate tokens
            var tokenResponse = GenerateTokenResponse(user);

            // Save refresh token
            var refreshToken = new RefreshToken
            {
                UserId = user.Id,
                Token = tokenResponse.RefreshToken,
                ExpiresAt = DateTime.UtcNow.AddDays(30),
                DeviceInfo = dto.DeviceInfo,
                CreatedAt = DateTime.UtcNow
            };

            _context.RefreshTokens.Add(refreshToken);
            await _context.SaveChangesAsync();

            return new ApiResponse<TokenResponseDto>
            {
                Success = true,
                Data = tokenResponse
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error during login");
            return new ApiResponse<TokenResponseDto>
            {
                Success = false,
                Message = "Login failed. Please try again."
            };
        }
    }

    public async Task<ApiResponse<TokenResponseDto>> RefreshTokenAsync(string refreshToken)
    {
        try
        {
            var token = await _context.RefreshTokens
                .Include(rt => rt.User)
                .FirstOrDefaultAsync(rt => rt.Token == refreshToken && !rt.IsRevoked);

            if (token == null || token.ExpiresAt < DateTime.UtcNow)
            {
                return new ApiResponse<TokenResponseDto>
                {
                    Success = false,
                    Message = "Invalid or expired refresh token"
                };
            }

            // Revoke old token
            token.IsRevoked = true;
            token.RevokedAt = DateTime.UtcNow;

            // Generate new tokens
            var tokenResponse = GenerateTokenResponse(token.User);

            // Save new refresh token
            var newRefreshToken = new RefreshToken
            {
                UserId = token.UserId,
                Token = tokenResponse.RefreshToken,
                ExpiresAt = DateTime.UtcNow.AddDays(30),
                DeviceInfo = token.DeviceInfo,
                CreatedAt = DateTime.UtcNow
            };

            _context.RefreshTokens.Add(newRefreshToken);
            await _context.SaveChangesAsync();

            return new ApiResponse<TokenResponseDto>
            {
                Success = true,
                Data = tokenResponse
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error refreshing token");
            return new ApiResponse<TokenResponseDto>
            {
                Success = false,
                Message = "Token refresh failed"
            };
        }
    }

    public async Task<ApiResponse<object>> LogoutAsync(Guid userId, string refreshToken)
    {
        try
        {
            var token = await _context.RefreshTokens
                .FirstOrDefaultAsync(rt => rt.Token == refreshToken && rt.UserId == userId);

            if (token != null)
            {
                token.IsRevoked = true;
                token.RevokedAt = DateTime.UtcNow;
                await _context.SaveChangesAsync();
            }

            return new ApiResponse<object>
            {
                Success = true,
                Message = "Logged out successfully"
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error during logout");
            return new ApiResponse<object>
            {
                Success = false,
                Message = "Logout failed"
            };
        }
    }

    public Task<ApiResponse<object>> VerifyEmailAsync(string email, string verificationCode)
    {
        // TODO: Implement email verification
        return Task.FromResult(new ApiResponse<object>
        {
            Success = true,
            Message = "Email verified successfully"
        });
    }

    public Task<ApiResponse<object>> ForgotPasswordAsync(string email)
    {
        // TODO: Implement forgot password
        return Task.FromResult(new ApiResponse<object>
        {
            Success = true,
            Message = "Password reset email sent"
        });
    }

    public Task<ApiResponse<object>> ResetPasswordAsync(string email, string resetToken, string newPassword)
    {
        // TODO: Implement password reset
        return Task.FromResult(new ApiResponse<object>
        {
            Success = true,
            Message = "Password reset successfully"
        });
    }

    public string GenerateJwtToken(Guid userId, string email, string name, string membershipType, bool isEmailVerified)
    {
        var jwtSettings = _configuration.GetSection("JwtSettings");
        var secretKey = jwtSettings["Secret"] ?? throw new InvalidOperationException("JWT Secret not configured");
        var key = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(secretKey));
        var creds = new SigningCredentials(key, SecurityAlgorithms.HmacSha256);

        var claims = new[]
        {
            new Claim("uid", userId.ToString()),
            new Claim("email", email),
            new Claim("name", name ?? ""),
            new Claim("membership", membershipType),
            new Claim("email_verified", isEmailVerified.ToString().ToLower()),
            new Claim(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString())
        };

        var expirationMinutes = int.Parse(jwtSettings["AccessTokenExpirationMinutes"] ?? "30");
        var token = new JwtSecurityToken(
            issuer: jwtSettings["Issuer"],
            audience: jwtSettings["Audience"],
            claims: claims,
            expires: DateTime.UtcNow.AddMinutes(expirationMinutes),
            signingCredentials: creds
        );

        return new JwtSecurityTokenHandler().WriteToken(token);
    }

    public string GenerateRefreshToken()
    {
        var randomNumber = new byte[64];
        using var rng = RandomNumberGenerator.Create();
        rng.GetBytes(randomNumber);
        return Convert.ToBase64String(randomNumber);
    }

    private TokenResponseDto GenerateTokenResponse(User user)
    {
        var accessToken = GenerateJwtToken(
            user.Id,
            user.Email,
            user.Name ?? "",
            user.MembershipType,
            user.IsEmailVerified
        );

        var refreshToken = GenerateRefreshToken();
        var expirationMinutes = int.Parse(_configuration["JwtSettings:AccessTokenExpirationMinutes"] ?? "30");

        return new TokenResponseDto
        {
            AccessToken = accessToken,
            RefreshToken = refreshToken,
            ExpiresAt = DateTime.UtcNow.AddMinutes(expirationMinutes),
            TokenType = "Bearer"
        };
    }

    private decimal GetPlanPrice(string membershipTier, string billingPeriod)
    {
        return (membershipTier, billingPeriod) switch
        {
            ("Member", "monthly") => 9.99m,
            ("Member", "yearly") => 79.99m,
            ("Pro", "monthly") => 29.99m,
            ("Pro", "yearly") => 239.99m,
            _ => 0m
        };
    }
}

