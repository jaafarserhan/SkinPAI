# 🚀 Start Here - Deploy Your API for Free

## Quick Decision Guide

**Choose based on your needs:**

| If you want... | Choose... | Time to Deploy |
|----------------|-----------|----------------|
| **Easiest setup** | Railway | 5 minutes |
| **Best .NET support** | Azure | 15 minutes |
| **Docker-based** | Render | 10 minutes |
| **Global distribution** | Fly.io | 15 minutes |

---

## 🎯 Recommended: Railway (Easiest)

### Why Railway?
- ✅ Simplest setup
- ✅ Free $5 credit/month
- ✅ Auto-deploys from GitHub
- ✅ Built-in PostgreSQL
- ✅ No credit card needed initially

### 5-Minute Setup:

1. **Sign up:** https://railway.app (GitHub login)

2. **Create Project:**
   ```
   New Project → Deploy from GitHub repo → Select SkinPAI
   ```

3. **Add PostgreSQL:**
   ```
   New → Database → Add PostgreSQL
   Copy the connection string from Variables tab
   ```

4. **Deploy API:**
   ```
   New → GitHub Repo → Select SkinPAI.API
   Add Environment Variables:
   - ConnectionStrings__DefaultConnection = [PostgreSQL connection string]
   - JwtSettings__Secret = [Generate: openssl rand -base64 32]
   - JwtSettings__Issuer = SkinPAIAPI
   - JwtSettings__Audience = SkinPAIApp
   - ASPNETCORE_ENVIRONMENT = Production
   ```

5. **Done!** Your API is live at: `https://your-app.railway.app/swagger`

**Note:** The code already supports PostgreSQL automatically!

---

## 🏢 Alternative: Azure (Best for .NET)

### Why Azure?
- ✅ Native SQL Server (no migration)
- ✅ Professional hosting
- ✅ Free tier available
- ✅ Microsoft ecosystem

### Quick Steps:

1. **Create account:** https://azure.microsoft.com/free

2. **Create SQL Database:**
   - Portal → Create → SQL Database
   - Basic tier (free eligible)
   - Save connection string

3. **Create App Service:**
   - Portal → Create → Web App
   - .NET 8, F1 Free plan

4. **Configure:**
   - Add connection string
   - Add JWT settings
   - Deploy via GitHub Actions or VS Code

**Full guide:** See `DEPLOY_AZURE.md`

---

## 📋 What You Need Before Deploying

### 1. Generate JWT Secret

**PowerShell:**
```powershell
[Convert]::ToBase64String([System.Security.Cryptography.RandomNumberGenerator]::GetBytes(32))
```

**Or use online:** https://www.guidgenerator.com/

### 2. Prepare Connection String

**For PostgreSQL (Railway/Render):**
```
Host=hostname;Database=railway;Username=postgres;Password=password;Port=5432
```

**For SQL Server (Azure):**
```
Server=tcp:server.database.windows.net,1433;Database=db;User ID=user;Password=pass;Encrypt=True;
```

### 3. Environment Variables Needed

```
ConnectionStrings__DefaultConnection = [Your connection string]
JwtSettings__Secret = [32+ character secret]
JwtSettings__Issuer = SkinPAIAPI
JwtSettings__Audience = SkinPAIApp
JwtSettings__AccessTokenExpirationMinutes = 30
JwtSettings__RefreshTokenExpirationDays = 30
ASPNETCORE_ENVIRONMENT = Production
```

**Note:** Use `__` (double underscore) for nested settings in environment variables!

---

## ✅ Post-Deployment Checklist

After deployment:

- [ ] API is accessible (test: `https://your-api.com/swagger`)
- [ ] Database connection works
- [ ] Migrations run (schema created)
- [ ] Seed data populated (test users created)
- [ ] Test login endpoint works
- [ ] JWT tokens generate correctly
- [ ] CORS configured (if frontend exists)

---

## 🆘 Common Issues

### "Cannot connect to database"
- ✅ Check firewall rules
- ✅ Verify connection string format
- ✅ Ensure database is running

### "Migration failed"
- ✅ Run migrations manually
- ✅ Check database permissions
- ✅ Verify connection string

### "App won't start"
- ✅ Check application logs
- ✅ Verify environment variables (use `__` for nested)
- ✅ Check .NET version compatibility

---

## 📚 Detailed Guides

- **QUICK_DEPLOY.md** - Quick start for all platforms
- **DEPLOYMENT_GUIDE.md** - Comprehensive guide
- **DEPLOY_AZURE.md** - Azure-specific guide

---

## 🎉 You're Ready!

**Recommended path:**
1. Start with **Railway** (easiest)
2. Test everything works
3. Migrate to **Azure** if you need more features

**Need help?** Check the detailed guides or hosting provider documentation.

---

## 💡 Pro Tips

1. **Always use environment variables** for secrets (never commit them)
2. **Test locally first** with production connection string
3. **Enable logging** to debug issues
4. **Use HTTPS only** in production
5. **Set up monitoring** (most platforms provide this)

Good luck with your deployment! 🚀

