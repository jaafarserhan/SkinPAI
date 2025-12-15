using SkinPAI.API.DTOs;

namespace SkinPAI.API.Services;

public interface INotificationService
{
    Task<ApiResponse<object>> GetNotificationsAsync(Guid userId, bool unreadOnly = false, int page = 1, int pageSize = 20);
    Task<ApiResponse<object>> MarkAsReadAsync(Guid userId, Guid notificationId);
}

