using Microsoft.EntityFrameworkCore;
using SkinPAI.API.Data;
using SkinPAI.API.DTOs;

namespace SkinPAI.API.Services;

public class WalletService : IWalletService
{
    private readonly ApplicationDbContext _context;
    private readonly ILogger<WalletService> _logger;

    public WalletService(ApplicationDbContext context, ILogger<WalletService> logger)
    {
        _context = context;
        _logger = logger;
    }

    public async Task<ApiResponse<object>> GetWalletBalanceAsync(Guid userId)
    {
        try
        {
            var user = await _context.Users.FindAsync(userId);
            if (user == null)
            {
                return new ApiResponse<object>
                {
                    Success = false,
                    Message = "User not found"
                };
            }

            var lastTransaction = await _context.WalletTransactions
                .Where(wt => wt.UserId == userId)
                .OrderByDescending(wt => wt.CreatedAt)
                .FirstOrDefaultAsync();

            return new ApiResponse<object>
            {
                Success = true,
                Data = new
                {
                    balance = user.WalletBalance,
                    currency = "USD",
                    lastTransaction = lastTransaction != null ? new
                    {
                        id = lastTransaction.Id,
                        type = lastTransaction.TransactionType,
                        amount = lastTransaction.Amount,
                        description = lastTransaction.Description,
                        date = lastTransaction.CreatedAt
                    } : null
                }
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error getting wallet balance");
            return new ApiResponse<object>
            {
                Success = false,
                Message = "Failed to get wallet balance"
            };
        }
    }

    public async Task<ApiResponse<object>> GetTransactionHistoryAsync(Guid userId, int page = 1, int pageSize = 20)
    {
        try
        {
            var totalItems = await _context.WalletTransactions
                .Where(wt => wt.UserId == userId)
                .CountAsync();

            var transactions = await _context.WalletTransactions
                .Where(wt => wt.UserId == userId)
                .OrderByDescending(wt => wt.CreatedAt)
                .Skip((page - 1) * pageSize)
                .Take(pageSize)
                .Select(wt => new
                {
                    id = wt.Id,
                    transactionType = wt.TransactionType,
                    amount = wt.Amount,
                    balanceBefore = wt.BalanceBefore,
                    balanceAfter = wt.BalanceAfter,
                    description = wt.Description,
                    reference = wt.Reference,
                    createdAt = wt.CreatedAt
                })
                .ToListAsync();

            return new ApiResponse<object>
            {
                Success = true,
                Data = new
                {
                    transactions = transactions,
                    pagination = new
                    {
                        currentPage = page,
                        pageSize = pageSize,
                        totalPages = (int)Math.Ceiling(totalItems / (double)pageSize),
                        totalItems = totalItems
                    }
                }
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error getting transaction history");
            return new ApiResponse<object>
            {
                Success = false,
                Message = "Failed to get transaction history"
            };
        }
    }
}

