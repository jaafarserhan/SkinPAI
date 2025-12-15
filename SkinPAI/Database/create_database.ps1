# SkinPAI Database Creation PowerShell Script
# Run this script to create the database and execute the schema

param(
    [string]$ServerInstance = "localhost",
    [string]$DatabaseName = "SkinPAI",
    [switch]$SkipDatabaseCreation = $false
)

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "SkinPAI Database Setup Script" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Get script directory
$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Path
$schemaPath = Join-Path $scriptPath "Schema\skinpai_schema.sql"
$seedPath = Join-Path $scriptPath "Seed\seed_data.sql"

# Check if SQL Server module is available
try {
    Import-Module SqlServer -ErrorAction Stop
    Write-Host "✓ SQL Server PowerShell module loaded" -ForegroundColor Green
} catch {
    Write-Host "⚠ SQL Server PowerShell module not found. Using Invoke-Sqlcmd (may require installation)" -ForegroundColor Yellow
}

# Step 1: Create Database
if (-not $SkipDatabaseCreation) {
    Write-Host ""
    Write-Host "Step 1: Creating database '$DatabaseName'..." -ForegroundColor Yellow
    
    $createDbQuery = @"
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = '$DatabaseName')
BEGIN
    CREATE DATABASE [$DatabaseName]
    ON 
    ( NAME = '${DatabaseName}_Data',
      SIZE = 100MB,
      MAXSIZE = 1GB,
      FILEGROWTH = 10MB )
    LOG ON 
    ( NAME = '${DatabaseName}_Log',
      SIZE = 10MB,
      MAXSIZE = 100MB,
      FILEGROWTH = 5MB );
    PRINT 'Database $DatabaseName created successfully!';
END
ELSE
BEGIN
    PRINT 'Database $DatabaseName already exists.';
END
"@
    
    try {
        Invoke-Sqlcmd -ServerInstance $ServerInstance -Query $createDbQuery -ErrorAction Stop
        Write-Host "✓ Database created successfully" -ForegroundColor Green
    } catch {
        Write-Host "✗ Error creating database: $_" -ForegroundColor Red
        Write-Host "  You may need to run this script as Administrator or use SQL Server Authentication" -ForegroundColor Yellow
        exit 1
    }
} else {
    Write-Host "Skipping database creation (using existing database)" -ForegroundColor Yellow
}

# Step 2: Execute Schema
Write-Host ""
Write-Host "Step 2: Executing schema script..." -ForegroundColor Yellow

if (-not (Test-Path $schemaPath)) {
    Write-Host "✗ Schema file not found: $schemaPath" -ForegroundColor Red
    exit 1
}

try {
    $schemaContent = Get-Content $schemaPath -Raw -Encoding UTF8
    Invoke-Sqlcmd -ServerInstance $ServerInstance -Database $DatabaseName -Query $schemaContent -ErrorAction Stop
    Write-Host "✓ Schema executed successfully" -ForegroundColor Green
} catch {
    Write-Host "✗ Error executing schema: $_" -ForegroundColor Red
    Write-Host "  Some errors may be expected if tables already exist" -ForegroundColor Yellow
}

# Step 3: Execute Seed Data
Write-Host ""
Write-Host "Step 3: Loading seed data..." -ForegroundColor Yellow

if (-not (Test-Path $seedPath)) {
    Write-Host "⚠ Seed file not found: $seedPath (skipping)" -ForegroundColor Yellow
} else {
    try {
        $seedContent = Get-Content $seedPath -Raw -Encoding UTF8
        Invoke-Sqlcmd -ServerInstance $ServerInstance -Database $DatabaseName -Query $seedContent -ErrorAction Stop
        Write-Host "✓ Seed data loaded successfully" -ForegroundColor Green
    } catch {
        Write-Host "✗ Error loading seed data: $_" -ForegroundColor Red
        Write-Host "  Some errors may be expected if data already exists" -ForegroundColor Yellow
    }
}

# Step 4: Verify Installation
Write-Host ""
Write-Host "Step 4: Verifying installation..." -ForegroundColor Yellow

$verifyQuery = @"
SELECT 
    COUNT(*) AS TableCount
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE';
"@

try {
    $result = Invoke-Sqlcmd -ServerInstance $ServerInstance -Database $DatabaseName -Query $verifyQuery
    $tableCount = $result.TableCount
    Write-Host "✓ Found $tableCount tables in database" -ForegroundColor Green
    
    if ($tableCount -lt 30) {
        Write-Host "⚠ Warning: Expected ~35 tables, found $tableCount" -ForegroundColor Yellow
    }
} catch {
    Write-Host "✗ Error verifying installation: $_" -ForegroundColor Red
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Setup Complete!" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "1. Review SETUP_INSTRUCTIONS.md for connection string configuration" -ForegroundColor White
Write-Host "2. Create an admin user (see SETUP_INSTRUCTIONS.md)" -ForegroundColor White
Write-Host "3. Configure your application's connection string" -ForegroundColor White
Write-Host ""

