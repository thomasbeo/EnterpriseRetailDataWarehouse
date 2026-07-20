/*
============================================================
Enterprise Retail Data Warehouse
File: 05_refine_sales_grain.sql

Purpose:
Add source line identifiers required to uniquely identify
individual sales lines and connect returns to original sales.
============================================================
*/

USE EnterpriseRetailDW;
GO

------------------------------------------------------------
-- Add a line number to staging sales
------------------------------------------------------------

IF COL_LENGTH('stg.Sales', 'sales_line_number') IS NULL
BEGIN
    ALTER TABLE stg.Sales
    ADD sales_line_number INT NULL;

    ALTER TABLE stg.Sales
    ALTER COLUMN sales_line_number INT NOT NULL;
END;
GO

------------------------------------------------------------
-- Add the original sales line number to staging returns
------------------------------------------------------------

IF COL_LENGTH('stg.Returns', 'sales_line_number') IS NULL
BEGIN
    ALTER TABLE stg.Returns
    ADD sales_line_number INT NULL;

    ALTER TABLE stg.Returns
    ALTER COLUMN sales_line_number INT NOT NULL;
END;
GO

------------------------------------------------------------
-- Preserve the source line number in the sales fact
------------------------------------------------------------

IF COL_LENGTH('dw.FactSales', 'sales_line_number') IS NULL
BEGIN
    ALTER TABLE dw.FactSales
    ADD sales_line_number INT NULL;

    ALTER TABLE dw.FactSales
    ALTER COLUMN sales_line_number INT NOT NULL;
END;
GO

------------------------------------------------------------
-- Preserve the original return identifier
------------------------------------------------------------

IF COL_LENGTH('dw.FactReturns', 'source_return_id') IS NULL
BEGIN
    ALTER TABLE dw.FactReturns
    ADD source_return_id INT NULL;

    ALTER TABLE dw.FactReturns
    ALTER COLUMN source_return_id INT NOT NULL;
END;
GO

------------------------------------------------------------
-- Prevent duplicate sales lines
------------------------------------------------------------

IF NOT EXISTS
(
    SELECT 1
    FROM sys.key_constraints
    WHERE name = 'UQ_FactSales_TransactionLine'
)
BEGIN
    ALTER TABLE dw.FactSales
    ADD CONSTRAINT UQ_FactSales_TransactionLine
        UNIQUE (transaction_id, sales_line_number);
END;
GO

------------------------------------------------------------
-- Prevent duplicate source returns
------------------------------------------------------------

IF NOT EXISTS
(
    SELECT 1
    FROM sys.key_constraints
    WHERE name = 'UQ_FactReturns_SourceReturn'
)
BEGIN
    ALTER TABLE dw.FactReturns
    ADD CONSTRAINT UQ_FactReturns_SourceReturn
        UNIQUE (source_return_id);
END;
GO