using Microsoft.EntityFrameworkCore;
using SkinPAI.API.Data;
using SkinPAI.API.DTOs;

namespace SkinPAI.API.Services;

public class CommunityService : ICommunityService
{
    private readonly ApplicationDbContext _context;
    private readonly ILogger<CommunityService> _logger;

    public CommunityService(ApplicationDbContext context, ILogger<CommunityService> logger)
    {
        _context = context;
        _logger = logger;
    }

    public async Task<ApiResponse<object>> GetFeedAsync(Guid? userId, string filter = "all", int page = 1, int pageSize = 20)
    {
        try
        {
            var query = _context.Posts
                .Include(p => p.User)
                .Include(p => p.Station)
                .Where(p => p.IsPublished);

            if (filter == "following" && userId.HasValue)
            {
                var followedStations = await _context.Follows
                    .Where(f => f.FollowerUserId == userId.Value)
                    .Select(f => f.FollowingStationId)
                    .ToListAsync();

                query = query.Where(p => p.StationId.HasValue && followedStations.Contains(p.StationId.Value));
            }

            var totalItems = await query.CountAsync();

            var posts = await query
                .OrderByDescending(p => p.CreatedAt)
                .Skip((page - 1) * pageSize)
                .Take(pageSize)
                .Select(p => new
                {
                    id = p.Id,
                    author = new
                    {
                        id = p.User.Id,
                        name = p.User.Name,
                        avatar = p.User.ProfileImageUrl
                    },
                    postType = p.PostType,
                    caption = p.Caption,
                    mediaUrl = p.MediaUrl,
                    hashtags = p.Hashtags,
                    engagement = new
                    {
                        likeCount = p.LikeCount,
                        commentCount = p.CommentCount,
                        shareCount = p.ShareCount,
                        viewCount = p.ViewCount
                    },
                    createdAt = p.CreatedAt
                })
                .ToListAsync();

            return new ApiResponse<object>
            {
                Success = true,
                Data = new
                {
                    posts = posts,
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
            _logger.LogError(ex, "Error getting feed");
            return new ApiResponse<object>
            {
                Success = false,
                Message = "Failed to get feed"
            };
        }
    }

    public Task<ApiResponse<object>> CreatePostAsync(Guid userId, object createPostDto)
    {
        // TODO: Implement
        return Task.FromResult(new ApiResponse<object>
        {
            Success = false,
            Message = "Not implemented"
        });
    }

    public async Task<ApiResponse<object>> GetPostByIdAsync(Guid postId)
    {
        try
        {
            var post = await _context.Posts
                .Include(p => p.User)
                .Include(p => p.Comments)
                .FirstOrDefaultAsync(p => p.Id == postId);

            if (post == null)
            {
                return new ApiResponse<object>
                {
                    Success = false,
                    Message = "Post not found"
                };
            }

            // Increment view count
            post.ViewCount++;
            await _context.SaveChangesAsync();

            return new ApiResponse<object>
            {
                Success = true,
                Data = new
                {
                    id = post.Id,
                    author = new
                    {
                        id = post.User.Id,
                        name = post.User.Name
                    },
                    caption = post.Caption,
                    mediaUrl = post.MediaUrl,
                    likeCount = post.LikeCount,
                    commentCount = post.CommentCount
                }
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error getting post");
            return new ApiResponse<object>
            {
                Success = false,
                Message = "Failed to get post"
            };
        }
    }

    public async Task<ApiResponse<object>> LikePostAsync(Guid userId, Guid postId)
    {
        try
        {
            var existingLike = await _context.Likes
                .FirstOrDefaultAsync(l => l.UserId == userId && l.PostId == postId);

            var post = await _context.Posts.FindAsync(postId);
            if (post == null)
            {
                return new ApiResponse<object>
                {
                    Success = false,
                    Message = "Post not found"
                };
            }

            if (existingLike != null)
            {
                // Unlike
                _context.Likes.Remove(existingLike);
                post.LikeCount = Math.Max(0, post.LikeCount - 1);
            }
            else
            {
                // Like
                var like = new Models.Like
                {
                    UserId = userId,
                    PostId = postId,
                    CreatedAt = DateTime.UtcNow
                };
                _context.Likes.Add(like);
                post.LikeCount++;
            }

            await _context.SaveChangesAsync();

            return new ApiResponse<object>
            {
                Success = true,
                Data = new
                {
                    isLiked = existingLike == null,
                    likeCount = post.LikeCount
                }
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error liking post");
            return new ApiResponse<object>
            {
                Success = false,
                Message = "Failed to like post"
            };
        }
    }

    public async Task<ApiResponse<object>> CommentOnPostAsync(Guid userId, Guid postId, string commentText)
    {
        try
        {
            var post = await _context.Posts.FindAsync(postId);
            if (post == null)
            {
                return new ApiResponse<object>
                {
                    Success = false,
                    Message = "Post not found"
                };
            }

            var comment = new Models.Comment
            {
                PostId = postId,
                UserId = userId,
                CommentText = commentText,
                CreatedAt = DateTime.UtcNow,
                UpdatedAt = DateTime.UtcNow
            };

            _context.Comments.Add(comment);
            post.CommentCount++;
            await _context.SaveChangesAsync();

            return new ApiResponse<object>
            {
                Success = true,
                Data = new
                {
                    id = comment.Id,
                    commentText = comment.CommentText,
                    createdAt = comment.CreatedAt
                }
            };
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error commenting on post");
            return new ApiResponse<object>
            {
                Success = false,
                Message = "Failed to comment"
            };
        }
    }
}

