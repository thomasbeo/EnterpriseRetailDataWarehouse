/*
============================================================
Enterprise Retail Data Warehouse
File: 07_load_dimensions.sql

Purpose:
Load warehouse dimensions from the staging layer and generate
the date dimension required by sales and returns facts.
============================================================
*/

USE EnterpriseRetailDW;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;
GO

BEGIN TRY
    BEGIN TRANSACTION;

    ------------------------------------------------------------
    -- Load DimDate
    --
    -- The date range covers:
    -- 1. all sales dates;
    -- 2. all return dates;
    -- 3. customer registration dates;
    -- 4. store opening dates;
    -- 5. employee hire dates;
    -- 6. promotion start and end dates.
    ------------------------------------------------------------

    DECLARE @StartDate DATE;
    DECLARE @EndDate DATE;

    SELECT
        @StartDate = MIN(source_date),
        @EndDate = MAX(source_date)
    FROM
    (
        SELECT sale_date AS source_date
        FROM stg.Sales

        UNION ALL

        SELECT return_date
        FROM stg.Returns

        UNION ALL

        SELECT registration_date
        FROM stg.Customer

        UNION ALL

        SELECT opening_date
        FROM stg.Store

        UNION ALL

        SELECT hire_date
        FROM stg.Employee

        UNION ALL

        SELECT start_date
        FROM stg.Promotion

        UNION ALL

        SELECT end_date
        FROM stg.Promotion
    ) AS DateSources;

    IF @StartDate IS NULL OR @EndDate IS NULL
    BEGIN
        THROW 50001, 'No source dates were found.', 1;
    END;

    ;WITH DateSequence AS
    (
        SELECT @StartDate AS full_date

        UNION ALL

        SELECT DATEADD(DAY, 1, full_date)
        FROM DateSequence
        WHERE full_date < @EndDate
    )
    INSERT INTO dw.DimDate
    (
        date_key,
        full_date,
        day_number,
        day_name,
        month_number,
        month_name,
        quarter_number,
        year_number,
        is_weekend
    )
    SELECT
        CONVERT(
            INT,
            CONVERT(
                CHAR(8),
                ds.full_date,
                112
            )
        ) AS date_key,

        ds.full_date,
        DAY(ds.full_date),
        DATENAME(WEEKDAY, ds.full_date),
        MONTH(ds.full_date),
        DATENAME(MONTH, ds.full_date),
        DATEPART(QUARTER, ds.full_date),
        YEAR(ds.full_date),

        CASE
            WHEN DATENAME(WEEKDAY, ds.full_date)
                IN ('Saturday', 'Sunday')
            THEN 1
            ELSE 0
        END
    FROM DateSequence AS ds
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM dw.DimDate AS d
        WHERE d.full_date = ds.full_date
    )
    OPTION (MAXRECURSION 0);


    ------------------------------------------------------------
    -- Load DimCustomer
    ------------------------------------------------------------

    INSERT INTO dw.DimCustomer
    (
        customer_id,
        customer_name,
        country,
        city,
        customer_segment,
        registration_date
    )
    SELECT
        s.customer_id,
        s.customer_name,
        s.country,
        s.city,
        s.customer_segment,
        s.registration_date
    FROM stg.Customer AS s
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM dw.DimCustomer AS d
        WHERE d.customer_id = s.customer_id
    );


    ------------------------------------------------------------
    -- Load DimProduct
    ------------------------------------------------------------

    INSERT INTO dw.DimProduct
    (
        product_id,
        product_name,
        brand,
        category,
        subcategory,
        unit_cost,
        unit_price
    )
    SELECT
        s.product_id,
        s.product_name,
        s.brand,
        s.category,
        s.subcategory,
        s.unit_cost,
        s.unit_price
    FROM stg.Product AS s
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM dw.DimProduct AS d
        WHERE d.product_id = s.product_id
    );


    ------------------------------------------------------------
    -- Load DimStore
    ------------------------------------------------------------

    INSERT INTO dw.DimStore
    (
        store_id,
        store_name,
        city,
        region,
        store_type,
        opening_date
    )
    SELECT
        s.store_id,
        s.store_name,
        s.city,
        s.region,
        s.store_type,
        s.opening_date
    FROM stg.Store AS s
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM dw.DimStore AS d
        WHERE d.store_id = s.store_id
    );


    ------------------------------------------------------------
    -- Load DimEmployee
    ------------------------------------------------------------

    INSERT INTO dw.DimEmployee
    (
        employee_id,
        employee_name,
        job_title,
        store_id,
        hire_date
    )
    SELECT
        s.employee_id,
        s.employee_name,
        s.job_title,
        s.store_id,
        s.hire_date
    FROM stg.Employee AS s
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM dw.DimEmployee AS d
        WHERE d.employee_id = s.employee_id
    );


    ------------------------------------------------------------
    -- Load DimPromotion
    ------------------------------------------------------------

    INSERT INTO dw.DimPromotion
    (
        promotion_id,
        promotion_name,
        discount_percentage,
        start_date,
        end_date
    )
    SELECT
        s.promotion_id,
        s.promotion_name,
        s.discount_percentage,
        s.start_date,
        s.end_date
    FROM stg.Promotion AS s
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM dw.DimPromotion AS d
        WHERE d.promotion_id = s.promotion_id
    );


    COMMIT TRANSACTION;

    PRINT 'Dimension loading completed successfully.';
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    SELECT
        ERROR_NUMBER() AS error_number,
        ERROR_MESSAGE() AS error_message,
        ERROR_LINE() AS error_line;

    THROW;
END CATCH;
GO


------------------------------------------------------------
-- Dimension row-count validation
------------------------------------------------------------

SELECT 'DimDate' AS dimension_name, COUNT(*) AS row_count
FROM dw.DimDate

UNION ALL

SELECT 'DimCustomer', COUNT(*)
FROM dw.DimCustomer

UNION ALL

SELECT 'DimProduct', COUNT(*)
FROM dw.DimProduct

UNION ALL

SELECT 'DimStore', COUNT(*)
FROM dw.DimStore

UNION ALL

SELECT 'DimEmployee', COUNT(*)
FROM dw.DimEmployee

UNION ALL

SELECT 'DimPromotion', COUNT(*)
FROM dw.DimPromotion;
GO