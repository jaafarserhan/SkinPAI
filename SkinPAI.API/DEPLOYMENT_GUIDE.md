# SkinPAI API Deployment Guide - Free Hosting

This guide covers deploying the SkinPAI API and database to free hosting services.

## Option 1: Azure (Recommended for .NET)

Azure offers free tiers for both SQL Database and App Service.

### Prerequisites
- Microsoft Azure account (free tier available)
- Azure CLI or Azure Portal access

### Step 1: Create Azure SQL Database

1. **Go to Azure Portal:** https://portal.azure.com
2. **Create SQL Database:**
   - Click "Create a resource"
   - Search for "SQL Database"
   - Click "Create"
   - **Basics:**
     - Subscription: Free Trial or Pay-As-You-Go
     - Resource Group: Create new (e.g., "SkinPAI-RG")
     - Database name: `skinpai-db`
     - Server: Create new
       - Server name: `skinpai-server-[yourname]` (must be unique)
       - Location: Choose closest to you
       - Authentication: SQL authentication
       - Admin username: `skinpaiadmin`
       - Password: Create strong password (save it!)
   - **Compute + storage:**
     - Service tier: **Basic** (free tier eligible)
     - Or use **Serverless** for auto-pause
   - Click "Review + create" then "Create"

3. **Configure Firewall:**
   - Go to your SQL Server resource
   - Click "Networking" → "Public access"
   - Add firewall rule: Allow Azure services = Yes
   - Add your current IP address
   - Click "Save"

4. **Get Connection String:**
   - Go to your SQL Database
   - Click "Connection strings"
   - Copy the ADO.NET connection string
   - Replace `{your_password}` with your actual password

### Step 2: Deploy API to Azure App Service

#### Method A: Using Azure Portal

1. **Create App Service:**
   - Go to Azure Portal
   - Click "Create a resource"
   - Search for "Web App"
   - Click "Create"
   - **Basics:**
     - Subscription: Your subscription
     - Resource Group: Same as database (SkinPAI-RG)
     - Name: `skinpai-api-[yourname]` (must be unique)
     - Publish: Code
     - Runtime stack: .NET 8
     - Operating System: Windows (or Linux)
     - Region: Same as database
   - **App Service Plan:**
     - Create new
     - Name: `skinpai-plan`
     - Operating System: Windows/Linux
     - Region: Same as database
     - **SKU and size:** F1 (Free) - Note: Limited features
     - Or B1 (Basic) - $13/month but more features
   - Click "Review + create" then "Create"

2. **Configure Connection String:**
   - Go to your App Service
   - Click "Configuration" → "Connection strings"
   - Click "New connection string"
     - Name: `DefaultConnection`
     - Value: Your SQL connection string from Step 1
     - Type: SQLAzure
   - Click "Save"

3. **Configure App Settings:**
   - Go to "Configuration" → "Application settings"
   - Add these settings:
     ```
     JwtSettings__Secret: [Generate a strong secret key - at least 32 characters]
     JwtSettings__Issuer: SkinPAIAPI
     JwtSettings__Audience: SkinPAIApp
     JwtSettings__AccessTokenExpirationMinutes: 30
     JwtSettings__RefreshTokenExpirationDays: 30
     ASPNETCORE_ENVIRONMENT: Production
     ```
   - Click "Save"

4. **Deploy Code:**
   - Go to "Deployment Center"
   - Choose deployment method:
     - **GitHub Actions** (recommended)
     - **Local Git**
     - **VS Code** (if using VS Code)
   - Follow the wizard to connect your repository

#### Method B: Using Azure CLI

```bash
# Login to Azure
az login

# Create resource group
az group create --name SkinPAI-RG --location eastus

# Create App Service Plan (Free tier)
az appservice plan create --name skinpai-plan --resource-group SkinPAI-RG --sku FREE

# Create Web App
az webapp create --resource-group SkinPAI-RG --plan skinpai-plan --name skinpai-api-[yourname] --runtime "DOTNET|8.0"

# Set connection string
az webapp config connection-string set --resource-group SkinPAI-RG --name skinpai-api-[yourname] --connection-string-type SQLAzure --settings DefaultConnection="[Your connection string]"

# Deploy from local folder
az webapp deployment source config-zip --resource-group SkinPAI-RG --name skinpai-api-[yourname] --src ./publish.zip
```

### Step 3: Update Connection String Format

Update your `appsettings.json` or use Azure App Settings:

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=tcp:skinpai-server.database.windows.net,1433;Initial Catalog=skinpai-db;Persist Security Info=False;User ID=skinpaiadmin;Password={YourPassword};MultipleActiveResultSets=False;Encrypt=True;TrustServerCertificate=False;Connection Timeout=30;"
  }
}
```

### Step 4: Run Migrations

After deployment, run migrations to create database schema:

```bash
# Using Azure Cloud Shell or locally with Azure CLI
az webapp ssh --resource-group SkinPAI-RG --name skinpai-api-[yourname]

# Or use EF Core tools
dotnet ef database update --connection "Your connection string"
```

### Step 5: Enable Swagger in Production (Optional)

If you want Swagger in production, update `Program.cs`:

```csharp
// Remove the Development check
app.UseSwagger();
app.UseSwaggerUI(c =>
{
    c.SwaggerEndpoint("/swagger/v1/swagger.json", "SkinPAI API v1");
    c.RoutePrefix = "swagger";
});
```

---

## Option 2: Railway (Easier, All-in-One)

Railway offers free tier with PostgreSQL and easy deployment.

### Step 1: Prepare for PostgreSQL

Since Railway uses PostgreSQL, we need to update the project:

1. **Update NuGet Package:**
   ```bash
   dotnet add package Npgsql.EntityFrameworkCore.PostgreSQL
   ```

2. **Update DbContext:**
   ```csharp
   // In Program.cs, change:
   options.UseSqlServer(connectionString);
   // To:
   options.UseNpgsql(connectionString);
   ```

3. **Update Connection String Format:**
   ```
   Host=hostname;Database=railway;Username=postgres;Password=password;Port=5432
   ```

### Step 2: Deploy to Railway

1. **Sign up:** https://railway.app (GitHub login)

2. **Create New Project:**
   - Click "New Project"
   - Select "Deploy from GitHub repo" (connect your repo)
   - Or "Empty Project" to deploy manually

3. **Add PostgreSQL Database:**
   - Click "New" → "Database" → "Add PostgreSQL"
   - Railway will create database automatically
   - Copy the connection string from "Variables" tab

4. **Deploy API:**
   - Click "New" → "GitHub Repo" (select your repo)
   - Or "Empty Service" to deploy from local
   - Railway will auto-detect .NET
   - Add environment variables:
     ```
     ConnectionStrings__DefaultConnection=[PostgreSQL connection string from Railway]
     JwtSettings__Secret=[Your secret key]
     JwtSettings__Issuer=SkinPAIAPI
     JwtSettings__Audience=SkinPAIApp
     ASPNETCORE_ENVIRONMENT=Production
     ```

5. **Configure Build:**
   - Railway will auto-build and deploy
   - Your API will be available at: `https://your-app.railway.app`

---

## Option 3: Render (Free Tier)

### Step 1: Deploy Database

1. **Sign up:** https://render.com
2. **Create PostgreSQL:**
   - Dashboard → "New" → "PostgreSQL"
   - Name: `skinpai-db`
   - Plan: Free
   - Click "Create"

### Step 2: Deploy API

1. **Create Web Service:**
   - Dashboard → "New" → "Web Service"
   - Connect your GitHub repo
   - Settings:
     - Name: `skinpai-api`
     - Environment: .NET
     - Build Command: `dotnet publish -c Release -o ./publish`
     - Start Command: `dotnet SkinPAI.API.dll`
   - Add Environment Variables:
     ```
     ConnectionStrings__DefaultConnection=[From PostgreSQL service]
     JwtSettings__Secret=[Your secret]
     ASPNETCORE_ENVIRONMENT=Production
     ```

---

## Option 4: Fly.io (Free Tier)

1. **Install Fly CLI:**
   ```bash
   powershell -Command "iwr https://fly.io/install.ps1 -useb | iex"
   ```

2. **Login:**
   ```bash
   fly auth login
   ```

3. **Create App:**
   ```bash
   fly launch
   ```

4. **Add PostgreSQL:**
   ```bash
   fly postgres create --name skinpai-db
   fly postgres attach skinpai-db
   ```

5. **Deploy:**
   ```bash
   fly deploy
   ```

---

## Quick Comparison

| Service | Database | API Hosting | Free Tier | Ease of Use |
|---------|----------|-------------|-----------|-------------|
| **Azure** | SQL Server | App Service | ✅ Limited | ⭐⭐⭐ |
| **Railway** | PostgreSQL | Railway | ✅ $5 credit/month | ⭐⭐⭐⭐⭐ |
| **Render** | PostgreSQL | Web Service | ✅ Limited | ⭐⭐⭐⭐ |
| **Fly.io** | PostgreSQL | Fly.io | ✅ Limited | ⭐⭐⭐ |

---

## Post-Deployment Steps

### 1. Run Database Migrations

After deployment, run migrations:

```bash
# Using EF Core tools
dotnet ef database update --connection "YourConnectionString"
```

Or create a migration script and run it manually.

### 2. Seed Initial Data

The seed data will run automatically on first app start (if using `EnsureCreatedAsync`).

Or manually seed:
```bash
# Create a simple console app or use EF Core tools
dotnet ef dbcontext scaffold ... # Then run seed logic
```

### 3. Update CORS Settings

Update `Program.cs` for production:

```csharp
builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowAll", policy =>
    {
        policy.WithOrigins("https://your-frontend-domain.com")
              .AllowAnyMethod()
              .AllowAnyHeader();
    });
});
```

### 4. Configure HTTPS

Most hosting services provide HTTPS automatically. Ensure:
- SSL certificates are enabled
- Force HTTPS redirects

### 5. Monitor and Logs

- **Azure:** Application Insights (free tier available)
- **Railway:** Built-in logs dashboard
- **Render:** Logs in dashboard
- **Fly.io:** `fly logs`

---

## Important Notes

### Free Tier Limitations:

1. **Azure:**
   - App Service F1: 1 GB storage, 60 minutes/day compute
   - SQL Database Basic: Limited to 2 GB, 5 DTU

2. **Railway:**
   - $5 free credit/month
   - Sleeps after inactivity

3. **Render:**
   - Web services sleep after 15 min inactivity
   - PostgreSQL: 90 days free trial

4. **Fly.io:**
   - 3 shared-cpu VMs
   - 3 GB persistent volumes

### Security Recommendations:

1. **Never commit secrets** to Git
2. **Use environment variables** for all sensitive data
3. **Enable HTTPS** only
4. **Set up proper CORS** policies
5. **Use strong JWT secrets** (32+ characters)
6. **Enable SQL firewall** rules

---

## Troubleshooting

### Database Connection Issues:
- Check firewall rules
- Verify connection string format
- Ensure database is running

### Deployment Failures:
- Check build logs
- Verify .NET version compatibility
- Check environment variables

### Migration Issues:
- Run migrations manually
- Check database permissions
- Verify connection string

---

## Next Steps

1. Choose a hosting provider
2. Set up database
3. Deploy API
4. Run migrations
5. Test endpoints
6. Update frontend to use new API URL

Need help with a specific provider? Let me know!

