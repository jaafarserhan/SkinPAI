-- ============================================================================
-- SkinPAI Database Creation Script
-- Version: 1.0
-- Description: Creates the SkinPAI database and executes schema
-- ============================================================================

-- Check if database exists and drop if needed (for development)
-- WARNING: This will delete all data! Remove in production.
IF EXISTS (SELECT name FROM sys.databases WHERE name = 'SkinPAI')
BEGIN
    ALTER DATABASE [SkinPAI] SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE [SkinPAI];
END
GO

-- Create the database
-- Using default file locations (SQL Server will use default data directory)
CREATE DATABASE [SkinPAI]
ON 
( NAME = 'SkinPAI_Data',
  SIZE = 100MB,
  MAXSIZE = 1GB,
  FILEGROWTH = 10MB )
LOG ON 
( NAME = 'SkinPAI_Log',
  SIZE = 10MB,
  MAXSIZE = 100MB,
  FILEGROWTH = 5MB );
GO

-- Use the database
USE [SkinPAI];
GO

-- Set database options
ALTER DATABASE [SkinPAI] SET RECOVERY SIMPLE;
ALTER DATABASE [SkinPAI] SET AUTO_CLOSE OFF;
ALTER DATABASE [SkinPAI] SET AUTO_SHRINK OFF;
GO

PRINT 'Database SkinPAI created successfully!';
PRINT 'Now executing schema script...';
GO

-- Execute the schema script
-- Note: The schema file will be executed separately
-- You can run: sqlcmd -S server -d SkinPAI -i "Database\Schema\skinpai_schema.sql"

