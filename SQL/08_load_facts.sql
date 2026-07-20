/*
============================================================
Enterprise Retail Data Warehouse
File: 08_load_facts.sql

Purpose:
Resolve staging business identifiers to dimensional surrogate
keys and load FactSales and FactReturns.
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
    -- Load FactSales
    --
    -- Grain:
    -- One row represents one product line in one retail
    -- transaction.
    ------------------------------------------------------------

    INSERT INTO dw.FactSales
    (
        date_key,
        customer_key,
        product_key,
        store_key,
        employee_key,
        promotion_key,
        transaction_id,
        sales_line_number,
        quantity,
        unit_price,
        unit_cost,
        discount_amount,
        sales_amount,
        cost_amount,
        profit_amount
    )
    SELECT
        d.date_key,
        c.customer_key,
        p.product_key,
        st.store_key,
        e.employee_key,
        pr.promotion_key,

        s.transaction_id,
        s.sales_line_number,
        s.quantity,
        s.unit_price,
        s.unit_cost,
        s.discount_amount,

        CAST(
            ROUND(
                s.quantity * s.unit_price
                - s.discount_amount,
                2
            )
            AS DECIMAL(12,2)
        ) AS sales_amount,

        CAST(
            ROUND(
                s.quantity * s.unit_cost,
                2
            )
            AS DECIMAL(12,2)
        ) AS cost_amount,

        CAST(
            ROUND(
                (
                    s.quantity * s.unit_price
                    - s.discount_amount
                )
                - (
                    s.quantity * s.unit_cost
                ),
                2
            )
            AS DECIMAL(12,2)
        ) AS profit_amount

    FROM stg.Sales AS s

    JOIN dw.DimDate AS d
        ON d.full_date = s.sale_date

    JOIN dw.DimCustomer AS c
        ON c.customer_id = s.customer_id

    JOIN dw.DimProduct AS p
        ON p.product_id = s.product_id

    JOIN dw.DimStore AS st
        ON st.store_id = s.store_id

    JOIN dw.DimEmployee AS e
        ON e.employee_id = s.employee_id

    LEFT JOIN dw.DimPromotion AS pr
        ON pr.promotion_id = s.promotion_id

    WHERE NOT EXISTS
    (
        SELECT 1
        FROM dw.FactSales AS f
        WHERE f.transaction_id = s.transaction_id
          AND f.sales_line_number = s.sales_line_number
    );


    ------------------------------------------------------------
    -- Load FactReturns
    --
    -- Returns are linked to their original sales line using:
    -- transaction_id + sales_line_number.
    ------------------------------------------------------------

    INSERT INTO dw.FactReturns
    (
        date_key,
        customer_key,
        product_key,
        store_key,
        sales_key,
        source_return_id,
        return_quantity,
        return_amount,
        return_reason
    )
    SELECT
        d.date_key,
        c.customer_key,
        p.product_key,
        st.store_key,
        fs.sales_key,
        r.return_id,
        r.return_quantity,
        r.return_amount,
        r.return_reason

    FROM stg.Returns AS r

    JOIN dw.DimDate AS d
        ON d.full_date = r.return_date

    JOIN dw.DimCustomer AS c
        ON c.customer_id = r.customer_id

    JOIN dw.DimProduct AS p
        ON p.product_id = r.product_id

    JOIN dw.DimStore AS st
        ON st.store_id = r.store_id

    JOIN dw.FactSales AS fs
        ON fs.transaction_id = r.transaction_id
       AND fs.sales_line_number = r.sales_line_number

    WHERE NOT EXISTS
    (
        SELECT 1
        FROM dw.FactReturns AS fr
        WHERE fr.source_return_id = r.return_id
    );


    COMMIT TRANSACTION;

    PRINT 'Fact loading completed successfully.';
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
-- Fact row-count validation
------------------------------------------------------------

SELECT
    'FactSales' AS fact_table,
    COUNT(*) AS row_count
FROM dw.FactSales

UNION ALL

SELECT
    'FactReturns',
    COUNT(*)
FROM dw.FactReturns;
GO


------------------------------------------------------------
-- Initial warehouse KPI summary
------------------------------------------------------------

SELECT
    COUNT(*) AS total_sales_lines,
    COUNT(DISTINCT transaction_id) AS total_transactions,
    SUM(quantity) AS total_units_sold,
    SUM(sales_amount) AS gross_revenue,
    SUM(cost_amount) AS total_cost,
    SUM(profit_amount) AS gross_profit,
    SUM(discount_amount) AS total_discount
FROM dw.FactSales;
GO


------------------------------------------------------------
-- Return KPI summary
------------------------------------------------------------

SELECT
    COUNT(*) AS total_return_lines,
    SUM(return_quantity) AS total_units_returned,
    SUM(return_amount) AS total_return_amount
FROM dw.FactReturns;
GO