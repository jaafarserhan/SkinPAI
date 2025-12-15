# Quick Azure Deployment Guide

## Prerequisites
- Azure account (free tier available)
- Azure CLI installed (optional)

## Step 1: Create SQL Database

### Using Azure Portal:

1. Go to https://portal.azure.com
2. Create → SQL Database
3. **Settings:**
   - Database name: `skinpai-db`
   - Server: Create new
     - Server name: `skinpai-server-[unique]`
     - Admin: `skinpaiadmin`
     - Password: [Strong password - save it!]
   - Compute: **Basic** (free tier)
4. **Networking:**
   - Public endpoint: Yes
   - Firewall: Allow Azure services = Yes
   - Add your IP address
5. Create and wait for deployment

### Get Connection String:

1. Go to your SQL Database
2. Connection strings → ADO.NET
3. Copy and replace `{your_password}`

## Step 2: Create App Service

### Using Azure Portal:

1. Create → Web App
2. **Settings:**
   - Name: `skinpai-api-[unique]`
   - Runtime: .NET 8
   - OS: Windows or Linux
   - Plan: Create new → **F1 Free** (or B1 Basic)
3. Create

### Configure App:

1. Go to App Service → Configuration
2. **Connection strings:**
   - Add: `DefaultConnection`
   - Value: [Your SQL connection string]
   - Type: SQLAzure
3. **Application settings:**
   - Add:
     ```
     JwtSettings__Secret: [Generate 32+ char secret]
     JwtSettings__Issuer: SkinPAIAPI
     JwtSettings__Audience: SkinPAIApp
     ASPNETCORE_ENVIRONMENT: Production
   ```
4. Save

## Step 3: Deploy Code

### Option A: GitHub Actions (Recommended)

1. App Service → Deployment Center
2. Source: GitHub
3. Connect your repository
4. Branch: main/master
5. Save - Azure will auto-deploy on push

### Option B: VS Code Extension

1. Install "Azure App Service" extension
2. Right-click project → "Deploy to Web App"
3. Select your App Service
4. Wait for deployment

### Option C: Azure CLI

```bash
# Login
az login

# Create deployment package
dotnet publish -c Release

# Deploy
az webapp deployment source config-zip \
  --resource-group SkinPAI-RG \
  --name skinpai-api-[yourname] \
  --src ./bin/Release/net8.0/publish.zip
```

## Step 4: Run Migrations

After deployment, run migrations:

```bash
# Using Azure Cloud Shell or locally
az webapp ssh --resource-group SkinPAI-RG --name skinpai-api-[yourname]

# Or use EF Core tools with connection string
dotnet ef database update --connection "YourConnectionString"
```

## Step 5: Test

Your API will be at: `https://skinpai-api-[yourname].azurewebsites.net`

Test Swagger: `https://skinpai-api-[yourname].azurewebsites.net/swagger`

## Important Notes

- **Free Tier Limits:**
  - F1 App Service: 60 minutes/day compute time
  - SQL Basic: 2 GB max, limited performance
  - Services may sleep after inactivity

- **Cost:**
  - F1 App Service: Free
  - SQL Basic: ~$5/month (or use Serverless for auto-pause)

- **Upgrade Path:**
  - When ready, upgrade to B1 App Service ($13/month)
  - Upgrade SQL to S0 Standard ($15/month)

## Troubleshooting

**Can't connect to database:**
- Check firewall rules in SQL Server
- Verify connection string format
- Ensure "Allow Azure services" is enabled

**App won't start:**
- Check logs: App Service → Log stream
- Verify environment variables
- Check .NET version compatibility

**Migrations fail:**
- Run manually using EF Core tools
- Check database permissions
- Verify connection string

