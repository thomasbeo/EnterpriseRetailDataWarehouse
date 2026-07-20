/*
============================================================
Enterprise Retail Data Warehouse
File: 01_create_database.sql

Purpose:
Create the SQL Server database used by the retail data
warehouse project.
============================================================
*/

USE master;
GO

IF DB_ID('EnterpriseRetailDW') IS NULL
BEGIN
    CREATE DATABASE EnterpriseRetailDW;
END;
GO

USE EnterpriseRetailDW;
GO

/*
Separate schemas make the architecture clearer:

stg = source/staging layer
dw  = dimensional warehouse layer
*/

IF NOT EXISTS (
    SELECT 1
    FROM sys.schemas
    WHERE name = 'stg'
)
BEGIN
    EXEC('CREATE SCHEMA stg');
END;
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.schemas
    WHERE name = 'dw'
)
BEGIN
    EXEC('CREATE SCHEMA dw');
END;
GO