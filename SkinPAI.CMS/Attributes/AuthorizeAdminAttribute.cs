using Microsoft.AspNetCore.Authorization;

namespace SkinPAI.CMS.Attributes;

public class AuthorizeAdminAttribute : AuthorizeAttribute
{
    public AuthorizeAdminAttribute()
    {
        Roles = "admin";
    }
}

