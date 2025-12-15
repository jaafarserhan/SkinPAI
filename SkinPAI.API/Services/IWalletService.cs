using SkinPAI.API.DTOs;

namespace SkinPAI.API.Services;

public interface IWalletService
{
    Task<ApiResponse<object>> GetWalletBalanceAsync(Guid userId);
    Task<ApiResponse<object>> GetTransactionHistoryAsync(Guid userId, int page = 1, int pageSize = 20);
}

