using SkinPAI.API.DTOs;

namespace SkinPAI.API.Services;

public interface ICommunityService
{
    Task<ApiResponse<object>> GetFeedAsync(Guid? userId, string filter = "all", int page = 1, int pageSize = 20);
    Task<ApiResponse<object>> CreatePostAsync(Guid userId, object createPostDto);
    Task<ApiResponse<object>> GetPostByIdAsync(Guid postId);
    Task<ApiResponse<object>> LikePostAsync(Guid userId, Guid postId);
    Task<ApiResponse<object>> CommentOnPostAsync(Guid userId, Guid postId, string commentText);
}

