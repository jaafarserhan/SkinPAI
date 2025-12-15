# Quick Deployment Guide - Choose Your Platform

## 🚀 Fastest Option: Railway (Recommended for Beginners)

### Why Railway?
- ✅ Easiest setup (5 minutes)
- ✅ Free $5 credit/month
- ✅ Auto-deploys from GitHub
- ✅ Built-in PostgreSQL database
- ✅ No credit card required initially

### Steps:

1. **Sign up:** https://railway.app (use GitHub login)

2. **Create Project:**
   - Click "New Project"
   - Select "Deploy from GitHub repo"
   - Choose your SkinPAI repository

3. **Add Database:**
   - Click "New" → "Database" → "Add PostgreSQL"
   - Railway creates it automatically

4. **Deploy API:**
   - Click "New" → "GitHub Repo" (if not already added)
   - Railway auto-detects .NET
   - Add environment variables:
     ```
     ConnectionStrings__DefaultConnection=[Copy from PostgreSQL service]
     JwtSettings__Secret=[Generate: openssl rand -base64 32]
     JwtSettings__Issuer=SkinPAIAPI
     JwtSettings__Audience=SkinPAIApp
     ASPNETCORE_ENVIRONMENT=Production
     ```

5. **Done!** Your API is live at: `https://your-app.railway.app`

**Note:** You'll need to switch to PostgreSQL. See "PostgreSQL Migration" section below.

---

## 🏢 Best for .NET: Azure (Microsoft Ecosystem)

### Why Azure?
- ✅ Native .NET support
- ✅ SQL Server (no migration needed)
- ✅ Free tier available
- ✅ Professional hosting

### Quick Steps:

1. **Create Azure account:** https://azure.microsoft.com/free

2. **Create SQL Database:**
   - Portal → Create → SQL Database
   - Use Basic tier (free eligible)
   - Save connection string

3. **Create App Service:**
   - Portal → Create → Web App
   - Runtime: .NET 8
   - Plan: F1 Free

4. **Deploy:**
   - Use VS Code Azure extension, or
   - GitHub Actions (see `.github/workflows/azure-deploy.yml`)

**Full guide:** See `DEPLOY_AZURE.md`

---

## 🐳 Docker Option: Render

### Why Render?
- ✅ Free tier
- ✅ Easy Docker deployment
- ✅ PostgreSQL included

### Steps:

1. **Sign up:** https://render.com

2. **Create PostgreSQL:**
   - New → PostgreSQL
   - Free tier

3. **Create Web Service:**
   - New → Web Service
   - Connect GitHub repo
   - Build: `dotnet publish -c Release -o ./publish`
   - Start: `dotnet SkinPAI.API.dll`
   - Add environment variables

---

## 📋 PostgreSQL Migration (For Railway/Render)

If you choose Railway or Render, you need to switch from SQL Server to PostgreSQL:

### Step 1: Add PostgreSQL Package

```bash
cd SkinPAI.API
dotnet add package Npgsql.EntityFrameworkCore.PostgreSQL
```

### Step 2: Update Program.cs

```csharp
// Change this:
options.UseSqlServer(connectionString);

// To this:
options.UseNpgsql(connectionString);
```

### Step 3: Update Connection String Format

```
Host=hostname;Database=railway;Username=postgres;Password=password;Port=5432
```

### Step 4: Rebuild

```bash
dotnet build
dotnet ef migrations remove
dotnet ef migrations add InitialCreate
```

---

## 🔑 Generate JWT Secret

Use one of these methods:

**PowerShell:**
```powershell
[Convert]::ToBase64String([System.Security.Cryptography.RandomNumberGenerator]::GetBytes(32))
```

**Online:**
- https://www.guidgenerator.com/online-guid-generator.aspx
- Generate GUID and use it

**Manual:**
- Create a random 32+ character string
- Example: `YourSuperSecretKeyForJWTTokenGenerationMustBeAtLeast32CharactersLong!`

---

## ✅ Post-Deployment Checklist

- [ ] Database created and accessible
- [ ] Connection string configured
- [ ] JWT secret set
- [ ] Environment variables configured
- [ ] Migrations run (database schema created)
- [ ] API accessible via HTTPS
- [ ] Swagger UI working (if enabled)
- [ ] Test endpoints working
- [ ] CORS configured (if frontend exists)

---

## 🆘 Troubleshooting

### "Cannot connect to database"
- Check firewall rules
- Verify connection string
- Ensure database is running

### "Migration failed"
- Run migrations manually
- Check database permissions
- Verify connection string format

### "App won't start"
- Check application logs
- Verify environment variables
- Check .NET version compatibility

---

## 📞 Need Help?

1. Check the detailed guides:
   - `DEPLOYMENT_GUIDE.md` - Full guide
   - `DEPLOY_AZURE.md` - Azure specific

2. Check hosting provider docs:
   - Railway: https://docs.railway.app
   - Azure: https://docs.microsoft.com/azure
   - Render: https://render.com/docs

3. Common issues:
   - Connection strings format
   - Environment variable naming (use `__` for nested)
   - Database migrations timing

---

## 💰 Cost Comparison

| Platform | Free Tier | Paid Tier | Best For |
|----------|-----------|-----------|----------|
| **Railway** | $5 credit/month | Pay as you go | Quick setup |
| **Azure** | Limited free | $13-30/month | Enterprise |
| **Render** | Sleeps after 15min | $7+/month | Simple apps |
| **Fly.io** | 3 VMs free | Pay as you go | Global scale |

---

**Recommendation:** Start with **Railway** for easiest deployment, then migrate to Azure if you need more features.

