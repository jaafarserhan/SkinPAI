using System.Security.Claims;
using System.Text.Json;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using SkinPAI.CMS.Attributes;
using SkinPAI.CMS.Data;
using SkinPAI.CMS.Models;

namespace SkinPAI.CMS.Controllers;

[AuthorizeAdmin]
public class ModerationController : Controller
{
    private readonly ApplicationDbContext _context;
    private readonly IHttpContextAccessor _httpContextAccessor;

    public ModerationController(ApplicationDbContext context, IHttpContextAccessor httpContextAccessor)
    {
        _context = context;
        _httpContextAccessor = httpContextAccessor;
    }

    private Guid? GetCurrentUserId()
    {
        var userIdClaim = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        return userIdClaim != null && Guid.TryParse(userIdClaim, out var userId) ? userId : null;
    }

    private async Task LogAction(string actionType, string entityType, Guid? entityId, object? previousState = null, object? newState = null, string? notes = null)
    {
        var adminId = GetCurrentUserId();
        if (adminId == null) return;

        var log = new AdminLog
        {
            LogId = Guid.NewGuid(),
            AdminUserId = adminId.Value,
            ActionType = actionType,
            TargetEntityType = entityType,
            TargetEntityId = entityId,
            IpAddress = _httpContextAccessor.HttpContext?.Connection?.RemoteIpAddress?.ToString(),
            UserAgent = _httpContextAccessor.HttpContext?.Request?.Headers["User-Agent"].ToString(),
            Timestamp = DateTime.UtcNow
        };

        var details = new Dictionary<string, object?>();
        if (previousState != null) details["previous_state"] = previousState;
        if (newState != null) details["new_state"] = newState;
        if (!string.IsNullOrEmpty(notes)) details["notes"] = notes;

        if (details.Any())
        {
            log.ActionDetails = JsonSerializer.Serialize(details);
        }

        _context.AdminLogs.Add(log);
        await _context.SaveChangesAsync();
    }

    // GET: Moderation
    public async Task<IActionResult> Index(string status, string entityType, string sortBy, string sortOrder)
    {
        ViewData["Title"] = "Reported Content";

        var query = _context.ReportedContent
            .Include(r => r.ReporterUser)
            .Include(r => r.AssignedAdmin)
            .AsQueryable();

        // Filter by status
        if (!string.IsNullOrEmpty(status) && status != "all")
        {
            query = query.Where(r => r.Status == status);
        }

        // Filter by entity type
        if (!string.IsNullOrEmpty(entityType) && entityType != "all")
        {
            query = query.Where(r => r.ReportedEntityType == entityType);
        }

        // Sorting
        sortBy ??= "createdAt";
        sortOrder ??= "desc";

        query = sortBy.ToLower() switch
        {
            "reporter" => sortOrder == "asc" ? query.OrderBy(r => r.ReporterUser != null ? r.ReporterUser.Email : "") : query.OrderByDescending(r => r.ReporterUser != null ? r.ReporterUser.Email : ""),
            "status" => sortOrder == "asc" ? query.OrderBy(r => r.Status) : query.OrderByDescending(r => r.Status),
            "entity" => sortOrder == "asc" ? query.OrderBy(r => r.ReportedEntityType) : query.OrderByDescending(r => r.ReportedEntityType),
            "createdat" => sortOrder == "asc" ? query.OrderBy(r => r.CreatedAt) : query.OrderByDescending(r => r.CreatedAt),
            _ => query.OrderByDescending(r => r.CreatedAt)
        };

        ViewBag.Status = status;
        ViewBag.EntityType = entityType;
        ViewBag.SortBy = sortBy;
        ViewBag.SortOrder = sortOrder;

        var reports = await query.ToListAsync();
        
        // Get action history for each report
        var reportIds = reports.Select(r => r.ReportId).ToList();
        var actionHistory = await _context.AdminLogs
            .Include(l => l.AdminUser)
            .Where(l => l.TargetEntityType == "reported_content" && l.TargetEntityId.HasValue && reportIds.Contains(l.TargetEntityId.Value))
            .OrderByDescending(l => l.Timestamp)
            .ToListAsync();

        ViewBag.ActionHistory = actionHistory.GroupBy(h => h.TargetEntityId).ToDictionary(g => g.Key, g => g.ToList());

        return View(reports);
    }

    // GET: Moderation/Details/{id}
    public async Task<IActionResult> Details(Guid id)
    {
        var report = await _context.ReportedContent
            .Include(r => r.ReporterUser)
            .Include(r => r.AssignedAdmin)
            .FirstOrDefaultAsync(r => r.ReportId == id);

        if (report == null)
        {
            return NotFound();
        }

        // Get content details based on type
        object? contentDetails = null;
        switch (report.ReportedEntityType.ToLower())
        {
            case "post":
                contentDetails = await _context.CommunityPosts
                    .Include(p => p.User)
                    .FirstOrDefaultAsync(p => p.PostId == report.ReportedEntityId);
                break;
            case "comment":
                contentDetails = await _context.PostComments
                    .Include(c => c.User)
                    .Include(c => c.Post)
                    .FirstOrDefaultAsync(c => c.CommentId == report.ReportedEntityId);
                break;
            case "review":
                contentDetails = await _context.ProductReviews
                    .Include(r => r.User)
                    .Include(r => r.Product)
                    .FirstOrDefaultAsync(r => r.ReviewId == report.ReportedEntityId);
                break;
            case "user":
                contentDetails = await _context.Users
                    .FirstOrDefaultAsync(u => u.UserId == report.ReportedEntityId);
                break;
            case "routine":
                contentDetails = await _context.Routines
                    .Include(r => r.User)
                    .FirstOrDefaultAsync(r => r.RoutineId == report.ReportedEntityId);
                break;
            case "influencer":
                contentDetails = await _context.Influencers
                    .Include(i => i.User)
                    .FirstOrDefaultAsync(i => i.InfluencerId == report.ReportedEntityId);
                break;
            case "bundle":
                contentDetails = await _context.Bundles
                    .Include(b => b.Brand)
                    .FirstOrDefaultAsync(b => b.BundleId == report.ReportedEntityId);
                break;
            case "scan":
                contentDetails = await _context.Scans
                    .Include(s => s.User)
                    .FirstOrDefaultAsync(s => s.ScanId == report.ReportedEntityId);
                break;
        }

        // Get action history
        var actionHistory = await _context.AdminLogs
            .Include(l => l.AdminUser)
            .Where(l => (l.TargetEntityType == "reported_content" && l.TargetEntityId == report.ReportId) ||
                       (l.TargetEntityType == report.ReportedEntityType && l.TargetEntityId == report.ReportedEntityId))
            .OrderByDescending(l => l.Timestamp)
            .ToListAsync();

        ViewBag.ContentDetails = contentDetails;
        ViewBag.ActionHistory = actionHistory;

        return View(report);
    }

    // GET: Moderation/Queue
    public async Task<IActionResult> Queue(string status, string contentType, string sortBy, string sortOrder)
    {
        ViewData["Title"] = "Moderation Queue";

        var query = _context.ContentModerationQueue
            .Include(q => q.ReviewedByUser)
            .AsQueryable();

        // Filter by status
        if (!string.IsNullOrEmpty(status) && status != "all")
        {
            query = query.Where(q => q.Status == status);
        }
        else
        {
            // Default to pending
            query = query.Where(q => q.Status == "pending");
        }

        // Filter by content type
        if (!string.IsNullOrEmpty(contentType) && contentType != "all")
        {
            query = query.Where(q => q.ContentType == contentType);
        }

        // Sorting
        sortBy ??= "createdAt";
        sortOrder ??= "desc";

        query = sortBy.ToLower() switch
        {
            "contenttype" => sortOrder == "asc" ? query.OrderBy(q => q.ContentType) : query.OrderByDescending(q => q.ContentType),
            "confidence" => sortOrder == "asc" ? query.OrderBy(q => q.ConfidenceScore ?? 0) : query.OrderByDescending(q => q.ConfidenceScore ?? 0),
            "createdat" => sortOrder == "asc" ? query.OrderBy(q => q.CreatedAt) : query.OrderByDescending(q => q.CreatedAt),
            _ => query.OrderByDescending(q => q.CreatedAt)
        };

        ViewBag.Status = status ?? "pending";
        ViewBag.ContentType = contentType;
        ViewBag.SortBy = sortBy;
        ViewBag.SortOrder = sortOrder;

        var queue = await query.ToListAsync();
        
        // Get action history
        var queueIds = queue.Select(q => q.QueueId).ToList();
        var actionHistory = await _context.AdminLogs
            .Include(l => l.AdminUser)
            .Where(l => l.TargetEntityType == "moderation_queue" && l.TargetEntityId.HasValue && queueIds.Contains(l.TargetEntityId.Value))
            .OrderByDescending(l => l.Timestamp)
            .ToListAsync();

        ViewBag.ActionHistory = actionHistory.GroupBy(h => h.TargetEntityId).ToDictionary(g => g.Key, g => g.ToList());

        return View(queue);
    }

    // GET: Moderation/QueueDetails/{id}
    public async Task<IActionResult> QueueDetails(Guid id)
    {
        var queueItem = await _context.ContentModerationQueue
            .Include(q => q.ReviewedByUser)
            .FirstOrDefaultAsync(q => q.QueueId == id);

        if (queueItem == null)
        {
            return NotFound();
        }

        // Get content details
        object? contentDetails = null;
        switch (queueItem.ContentType.ToLower())
        {
            case "post":
                contentDetails = await _context.CommunityPosts
                    .Include(p => p.User)
                    .FirstOrDefaultAsync(p => p.PostId == queueItem.ContentId);
                break;
            case "comment":
                contentDetails = await _context.PostComments
                    .Include(c => c.User)
                    .Include(c => c.Post)
                    .FirstOrDefaultAsync(c => c.CommentId == queueItem.ContentId);
                break;
            case "review":
                contentDetails = await _context.ProductReviews
                    .Include(r => r.User)
                    .Include(r => r.Product)
                    .FirstOrDefaultAsync(r => r.ReviewId == queueItem.ContentId);
                break;
        }

        // Get action history
        var actionHistory = await _context.AdminLogs
            .Include(l => l.AdminUser)
            .Where(l => (l.TargetEntityType == "moderation_queue" && l.TargetEntityId == queueItem.QueueId) ||
                       (l.TargetEntityType == queueItem.ContentType && l.TargetEntityId == queueItem.ContentId))
            .OrderByDescending(l => l.Timestamp)
            .ToListAsync();

        ViewBag.ContentDetails = contentDetails;
        ViewBag.ActionHistory = actionHistory;

        return View(queueItem);
    }

    // POST: Moderation/Approve
    [HttpPost]
    public async Task<IActionResult> Approve(Guid queueId, string contentType, Guid contentId, string? notes = null)
    {
        var queueItem = await _context.ContentModerationQueue.FindAsync(queueId);
        if (queueItem == null)
        {
            return NotFound();
        }

        var previousStatus = queueItem.Status;
        queueItem.Status = "approved";
        queueItem.ReviewedAt = DateTime.UtcNow;
        queueItem.ReviewedBy = GetCurrentUserId();

        // Update the actual content status
        object? content = null;
        string? previousContentStatus = null;

        if (contentType == "post")
        {
            var post = await _context.CommunityPosts.FindAsync(contentId);
            if (post != null)
            {
                previousContentStatus = post.ModerationStatus;
                post.ModerationStatus = "approved";
                content = post;
                _context.Update(post);
            }
        }
        else if (contentType == "comment")
        {
            var comment = await _context.PostComments.FindAsync(contentId);
            if (comment != null)
            {
                previousContentStatus = comment.ModerationStatus;
                comment.ModerationStatus = "approved";
                content = comment;
                _context.Update(comment);
            }
        }
        else if (contentType == "review")
        {
            var review = await _context.ProductReviews.FindAsync(contentId);
            if (review != null)
            {
                previousContentStatus = review.ModerationStatus;
                review.ModerationStatus = "approved";
                review.IsModerated = true;
                content = review;
                _context.Update(review);
            }
        }

        _context.Update(queueItem);
        await _context.SaveChangesAsync();

        // Log action
        await LogAction("content_approved", "moderation_queue", queueId, 
            new { status = previousStatus }, 
            new { status = "approved", content_type = contentType, content_id = contentId },
            notes);

        if (content != null)
        {
            await LogAction("content_approved", contentType, contentId,
                new { moderation_status = previousContentStatus },
                new { moderation_status = "approved" },
                notes);
        }

        return RedirectToAction(nameof(Queue));
    }

    // POST: Moderation/Reject
    [HttpPost]
    public async Task<IActionResult> Reject(Guid queueId, string contentType, Guid contentId, string? notes = null)
    {
        var queueItem = await _context.ContentModerationQueue.FindAsync(queueId);
        if (queueItem == null)
        {
            return NotFound();
        }

        var previousStatus = queueItem.Status;
        queueItem.Status = "rejected";
        queueItem.ReviewedAt = DateTime.UtcNow;
        queueItem.ReviewedBy = GetCurrentUserId();

        // Update the actual content status
        object? content = null;
        string? previousContentStatus = null;

        if (contentType == "post")
        {
            var post = await _context.CommunityPosts.FindAsync(contentId);
            if (post != null)
            {
                previousContentStatus = post.ModerationStatus;
                post.ModerationStatus = "rejected";
                content = post;
                _context.Update(post);
            }
        }
        else if (contentType == "comment")
        {
            var comment = await _context.PostComments.FindAsync(contentId);
            if (comment != null)
            {
                previousContentStatus = comment.ModerationStatus;
                comment.ModerationStatus = "rejected";
                content = comment;
                _context.Update(comment);
            }
        }
        else if (contentType == "review")
        {
            var review = await _context.ProductReviews.FindAsync(contentId);
            if (review != null)
            {
                previousContentStatus = review.ModerationStatus;
                review.ModerationStatus = "rejected";
                review.IsModerated = true;
                content = review;
                _context.Update(review);
            }
        }

        _context.Update(queueItem);
        await _context.SaveChangesAsync();

        // Log action
        await LogAction("content_rejected", "moderation_queue", queueId,
            new { status = previousStatus },
            new { status = "rejected", content_type = contentType, content_id = contentId },
            notes);

        if (content != null)
        {
            await LogAction("content_rejected", contentType, contentId,
                new { moderation_status = previousContentStatus },
                new { moderation_status = "rejected" },
                notes);
        }

        return RedirectToAction(nameof(Queue));
    }

    // POST: Moderation/ResolveReport
    [HttpPost]
    public async Task<IActionResult> ResolveReport(Guid reportId, string resolution, string? notes = null)
    {
        var report = await _context.ReportedContent.FindAsync(reportId);
        if (report == null)
        {
            return NotFound();
        }

        var previousStatus = report.Status;
        report.Status = resolution;
        report.ResolutionNotes = notes;
        report.ResolvedAt = DateTime.UtcNow;
        report.AssignedAdminId = GetCurrentUserId();

        _context.Update(report);
        await _context.SaveChangesAsync();

        // Log action
        await LogAction("report_resolved", "reported_content", reportId,
            new { status = previousStatus },
            new { status = resolution, reported_entity_type = report.ReportedEntityType, reported_entity_id = report.ReportedEntityId },
            notes);

        return RedirectToAction(nameof(Index));
    }

    // POST: Moderation/RevertAction
    [HttpPost]
    public async Task<IActionResult> RevertAction(Guid logId)
    {
        var log = await _context.AdminLogs
            .Include(l => l.AdminUser)
            .FirstOrDefaultAsync(l => l.LogId == logId);

        if (log == null || !log.TargetEntityId.HasValue)
        {
            return NotFound();
        }

        try
        {
            // Revert based on action type and entity type
            switch (log.ActionType)
            {
                case "content_approved":
                case "content_rejected":
                    if (log.TargetEntityType == "post")
                    {
                        var post = await _context.CommunityPosts.FindAsync(log.TargetEntityId);
                        if (post != null)
                        {
                            var details = !string.IsNullOrEmpty(log.ActionDetails) 
                                ? JsonSerializer.Deserialize<Dictionary<string, object>>(log.ActionDetails) 
                                : null;
                            
                            if (details != null && details.ContainsKey("previous_state"))
                            {
                                var prevState = JsonSerializer.Deserialize<Dictionary<string, object>>(details["previous_state"].ToString()!);
                                if (prevState != null && prevState.ContainsKey("moderation_status"))
                                {
                                    post.ModerationStatus = prevState["moderation_status"].ToString()!;
                                    _context.Update(post);
                                }
                            }
                        }
                    }
                    else if (log.TargetEntityType == "comment" && log.TargetEntityId.HasValue)
                    {
                        var comment = await _context.PostComments.FindAsync(log.TargetEntityId.Value);
                        if (comment != null)
                        {
                            var details = !string.IsNullOrEmpty(log.ActionDetails)
                                ? JsonSerializer.Deserialize<Dictionary<string, object>>(log.ActionDetails)
                                : null;

                            if (details != null && details.ContainsKey("previous_state"))
                            {
                                var prevState = JsonSerializer.Deserialize<Dictionary<string, object>>(details["previous_state"].ToString()!);
                                if (prevState != null && prevState.ContainsKey("moderation_status"))
                                {
                                    comment.ModerationStatus = prevState["moderation_status"].ToString()!;
                                    _context.Update(comment);
                                }
                            }
                        }
                    }
                    else if (log.TargetEntityType == "review" && log.TargetEntityId.HasValue)
                    {
                        var review = await _context.ProductReviews.FindAsync(log.TargetEntityId.Value);
                        if (review != null)
                        {
                            var details = !string.IsNullOrEmpty(log.ActionDetails)
                                ? JsonSerializer.Deserialize<Dictionary<string, object>>(log.ActionDetails)
                                : null;

                            if (details != null && details.ContainsKey("previous_state"))
                            {
                                var prevState = JsonSerializer.Deserialize<Dictionary<string, object>>(details["previous_state"].ToString()!);
                                if (prevState != null && prevState.ContainsKey("moderation_status"))
                                {
                                    review.ModerationStatus = prevState["moderation_status"].ToString()!;
                                    _context.Update(review);
                                }
                            }
                        }
                    }
                    break;

                case "report_resolved":
                    if (!log.TargetEntityId.HasValue) break;
                    var report = await _context.ReportedContent.FindAsync(log.TargetEntityId.Value);
                    if (report != null)
                    {
                        var details = !string.IsNullOrEmpty(log.ActionDetails)
                            ? JsonSerializer.Deserialize<Dictionary<string, object>>(log.ActionDetails)
                            : null;

                        if (details != null && details.ContainsKey("previous_state"))
                        {
                            var prevState = JsonSerializer.Deserialize<Dictionary<string, object>>(details["previous_state"].ToString()!);
                            if (prevState != null && prevState.ContainsKey("status"))
                            {
                                report.Status = prevState["status"].ToString()!;
                                report.ResolvedAt = null;
                                _context.Update(report);
                            }
                        }
                    }
                    break;
            }

            await _context.SaveChangesAsync();

            // Log the revert action
            await LogAction("action_reverted", log.TargetEntityType, log.TargetEntityId,
                new { reverted_action = log.ActionType, reverted_log_id = logId },
                null,
                $"Reverted action: {log.ActionType}");

            return Json(new { success = true, message = "Action reverted successfully" });
        }
        catch (Exception ex)
        {
            return Json(new { success = false, message = $"Error reverting action: {ex.Message}" });
        }
    }

    // GET: Moderation/ActionHistory
    public async Task<IActionResult> ActionHistory(string entityType, Guid? entityId)
    {
        var query = _context.AdminLogs
            .Include(l => l.AdminUser)
            .AsQueryable();

        if (!string.IsNullOrEmpty(entityType))
        {
            query = query.Where(l => l.TargetEntityType == entityType);
        }

        if (entityId.HasValue)
        {
            query = query.Where(l => l.TargetEntityId == entityId);
        }

        var history = await query
            .OrderByDescending(l => l.Timestamp)
            .Take(100)
            .ToListAsync();

        return PartialView("_ActionHistory", history);
    }
}
