/*
============================================================
Enterprise Retail Data Warehouse
File: 12_stored_procedures.sql

Purpose:
Create parameterized stored procedures for operational
reporting and reusable business analysis.
============================================================
*/

USE EnterpriseRetailDW;
GO

------------------------------------------------------------
-- P1. Sales by date range
------------------------------------------------------------

CREATE OR ALTER PROCEDURE dw.usp_GetSalesByDateRange
    @StartDate DATE,
    @EndDate DATE
AS
BEGIN
    SET NOCOUNT ON;

    IF @StartDate IS NULL OR @EndDate IS NULL
        THROW 51001, 'Start date and end date are required.', 1;

    IF @EndDate < @StartDate
        THROW 51002, 'End date cannot be earlier than start date.', 1;

    SELECT
        d.full_date,
        s.store_name,
        p.category,
        p.product_name,
        c.customer_segment,
        f.transaction_id,
        f.sales_line_number,
        f.quantity,
        f.sales_amount,
        f.profit_amount

    FROM dw.FactSales AS f
    JOIN dw.DimDate AS d
        ON f.date_key = d.date_key
    JOIN dw.DimStore AS s
        ON f.store_key = s.store_key
    JOIN dw.DimProduct AS p
        ON f.product_key = p.product_key
    JOIN dw.DimCustomer AS c
        ON f.customer_key = c.customer_key

    WHERE d.full_date BETWEEN @StartDate AND @EndDate

    ORDER BY
        d.full_date,
        f.transaction_id,
        f.sales_line_number;
END;
GO


------------------------------------------------------------
-- P2. Store performance
------------------------------------------------------------

CREATE OR ALTER PROCEDURE dw.usp_GetStorePerformance
    @StartDate DATE = NULL,
    @EndDate DATE = NULL,
    @Region VARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @StartDate IS NOT NULL
       AND @EndDate IS NOT NULL
       AND @EndDate < @StartDate
    BEGIN
        THROW 51003, 'End date cannot be earlier than start date.', 1;
    END;

    SELECT
        s.store_key,
        s.store_name,
        s.city,
        s.region,
        s.store_type,

        COUNT(DISTINCT f.transaction_id) AS transactions,
        SUM(f.quantity) AS units_sold,
        SUM(f.sales_amount) AS revenue,
        SUM(f.profit_amount) AS profit,

        CAST(
            100.0 * SUM(f.profit_amount)
            / NULLIF(SUM(f.sales_amount), 0)
            AS DECIMAL(10,2)
        ) AS margin_percentage

    FROM dw.FactSales AS f
    JOIN dw.DimStore AS s
        ON f.store_key = s.store_key
    JOIN dw.DimDate AS d
        ON f.date_key = d.date_key

    WHERE
        (@StartDate IS NULL OR d.full_date >= @StartDate)
        AND
        (@EndDate IS NULL OR d.full_date <= @EndDate)
        AND
        (@Region IS NULL OR s.region = @Region)

    GROUP BY
        s.store_key,
        s.store_name,
        s.city,
        s.region,
        s.store_type

    ORDER BY revenue DESC;
END;
GO


------------------------------------------------------------
-- P3. Product performance
------------------------------------------------------------

CREATE OR ALTER PROCEDURE dw.usp_GetProductPerformance
    @Category VARCHAR(60) = NULL,
    @TopN INT = 10,
    @OrderBy VARCHAR(20) = 'Revenue'
AS
BEGIN
    SET NOCOUNT ON;

    IF @TopN IS NULL OR @TopN <= 0
        THROW 51004, 'TopN must be greater than zero.', 1;

    IF @OrderBy NOT IN ('Revenue', 'Profit', 'Units')
        THROW 51005, 'OrderBy must be Revenue, Profit, or Units.', 1;

    SELECT TOP (@TopN)
        p.product_key,
        p.product_name,
        p.brand,
        p.category,
        p.subcategory,
        SUM(f.quantity) AS units_sold,
        SUM(f.sales_amount) AS revenue,
        SUM(f.profit_amount) AS profit,

        CAST(
            100.0 * SUM(f.profit_amount)
            / NULLIF(SUM(f.sales_amount), 0)
            AS DECIMAL(10,2)
        ) AS margin_percentage

    FROM dw.FactSales AS f
    JOIN dw.DimProduct AS p
        ON f.product_key = p.product_key

    WHERE @Category IS NULL
       OR p.category = @Category

    GROUP BY
        p.product_key,
        p.product_name,
        p.brand,
        p.category,
        p.subcategory

    ORDER BY
        CASE WHEN @OrderBy = 'Revenue'
            THEN SUM(f.sales_amount) END DESC,

        CASE WHEN @OrderBy = 'Profit'
            THEN SUM(f.profit_amount) END DESC,

        CASE WHEN @OrderBy = 'Units'
            THEN SUM(f.quantity) END DESC;
END;
GO


------------------------------------------------------------
-- P4. Customer sales history
------------------------------------------------------------

CREATE OR ALTER PROCEDURE dw.usp_GetCustomerSalesHistory
    @CustomerID INT
AS
BEGIN
    SET NOCOUNT ON;

    IF @CustomerID IS NULL
        THROW 51006, 'CustomerID is required.', 1;

    IF NOT EXISTS
    (
        SELECT 1
        FROM dw.DimCustomer
        WHERE customer_id = @CustomerID
    )
    BEGIN
        THROW 51007, 'CustomerID was not found.', 1;
    END;

    SELECT
        c.customer_id,
        c.customer_name,
        c.customer_segment,
        d.full_date,
        f.transaction_id,
        f.sales_line_number,
        p.product_name,
        p.category,
        s.store_name,
        f.quantity,
        f.sales_amount,
        f.profit_amount

    FROM dw.FactSales AS f
    JOIN dw.DimCustomer AS c
        ON f.customer_key = c.customer_key
    JOIN dw.DimDate AS d
        ON f.date_key = d.date_key
    JOIN dw.DimProduct AS p
        ON f.product_key = p.product_key
    JOIN dw.DimStore AS s
        ON f.store_key = s.store_key

    WHERE c.customer_id = @CustomerID

    ORDER BY
        d.full_date,
        f.transaction_id,
        f.sales_line_number;
END;
GO


------------------------------------------------------------
-- P5. Return analysis
------------------------------------------------------------

CREATE OR ALTER PROCEDURE dw.usp_GetReturnAnalysis
    @Category VARCHAR(60) = NULL,
    @ReturnReason VARCHAR(100) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        p.category,
        p.product_name,
        fr.return_reason,
        COUNT(*) AS return_lines,
        SUM(fr.return_quantity) AS units_returned,
        SUM(fr.return_amount) AS return_amount

    FROM dw.FactReturns AS fr
    JOIN dw.DimProduct AS p
        ON fr.product_key = p.product_key

    WHERE
        (@Category IS NULL OR p.category = @Category)
        AND
        (@ReturnReason IS NULL
            OR fr.return_reason = @ReturnReason)

    GROUP BY
        p.category,
        p.product_name,
        fr.return_reason

    ORDER BY return_amount DESC;
END;
GO


------------------------------------------------------------
-- P6. Warehouse load audit
------------------------------------------------------------

CREATE OR ALTER PROCEDURE dw.usp_GetWarehouseLoadSummary
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        (SELECT COUNT(*) FROM stg.Sales)
            AS staging_sales_rows,

        (SELECT COUNT(*) FROM dw.FactSales)
            AS fact_sales_rows,

        (SELECT COUNT(*) FROM stg.Returns)
            AS staging_return_rows,

        (SELECT COUNT(*) FROM dw.FactReturns)
            AS fact_return_rows,

        (SELECT COUNT(*) FROM dw.DimCustomer)
            AS customers,

        (SELECT COUNT(*) FROM dw.DimProduct)
            AS products,

        (SELECT COUNT(*) FROM dw.DimStore)
            AS stores,

        (SELECT COUNT(*) FROM dw.DimEmployee)
            AS employees,

        (SELECT MAX(full_date) FROM dw.DimDate)
            AS maximum_date_loaded;
END;
GO


------------------------------------------------------------
-- Validate stored procedures
------------------------------------------------------------

SELECT
    s.name AS schema_name,
    p.name AS procedure_name
FROM sys.procedures AS p
JOIN sys.schemas AS s
    ON p.schema_id = s.schema_id
WHERE s.name = 'dw'
ORDER BY p.name;
GO