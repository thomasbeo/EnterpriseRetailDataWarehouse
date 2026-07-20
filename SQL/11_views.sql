/*
============================================================
Enterprise Retail Data Warehouse
File: 11_views.sql

Purpose:
Create reusable analytical views for reporting, Power BI,
business analysis, and stored procedures.
============================================================
*/

USE EnterpriseRetailDW;
GO

------------------------------------------------------------
-- V1. Executive KPI summary
------------------------------------------------------------

CREATE OR ALTER VIEW dw.vw_ExecutiveKPIs
AS
SELECT
    COUNT_BIG(*) AS sales_lines,
    COUNT(DISTINCT transaction_id) AS transactions,
    SUM(quantity) AS units_sold,
    SUM(sales_amount) AS gross_revenue,
    SUM(discount_amount) AS total_discounts,
    SUM(cost_amount) AS cost_of_goods_sold,
    SUM(profit_amount) AS gross_profit,

    CAST(
        100.0 * SUM(profit_amount)
        / NULLIF(SUM(sales_amount), 0)
        AS DECIMAL(10,2)
    ) AS gross_margin_percentage

FROM dw.FactSales;
GO


------------------------------------------------------------
-- V2. Monthly sales performance
------------------------------------------------------------

CREATE OR ALTER VIEW dw.vw_MonthlySales
AS
SELECT
    d.year_number,
    d.month_number,
    d.month_name,

    CONCAT(
        d.year_number,
        '-',
        RIGHT('0' + CAST(d.month_number AS VARCHAR(2)), 2)
    ) AS year_month,

    COUNT(DISTINCT f.transaction_id) AS transactions,
    SUM(f.quantity) AS units_sold,
    SUM(f.discount_amount) AS discounts,
    SUM(f.sales_amount) AS revenue,
    SUM(f.cost_amount) AS cost,
    SUM(f.profit_amount) AS profit,

    CAST(
        100.0 * SUM(f.profit_amount)
        / NULLIF(SUM(f.sales_amount), 0)
        AS DECIMAL(10,2)
    ) AS margin_percentage

FROM dw.FactSales AS f
JOIN dw.DimDate AS d
    ON f.date_key = d.date_key

GROUP BY
    d.year_number,
    d.month_number,
    d.month_name;
GO


------------------------------------------------------------
-- V3. Store performance
------------------------------------------------------------

CREATE OR ALTER VIEW dw.vw_StorePerformance
AS
SELECT
    s.store_key,
    s.store_id,
    s.store_name,
    s.city,
    s.region,
    s.store_type,

    COUNT(DISTINCT f.transaction_id) AS transactions,
    SUM(f.quantity) AS units_sold,
    SUM(f.discount_amount) AS discounts,
    SUM(f.sales_amount) AS revenue,
    SUM(f.cost_amount) AS cost,
    SUM(f.profit_amount) AS profit,

    CAST(
        100.0 * SUM(f.profit_amount)
        / NULLIF(SUM(f.sales_amount), 0)
        AS DECIMAL(10,2)
    ) AS margin_percentage

FROM dw.FactSales AS f
JOIN dw.DimStore AS s
    ON f.store_key = s.store_key

GROUP BY
    s.store_key,
    s.store_id,
    s.store_name,
    s.city,
    s.region,
    s.store_type;
GO


------------------------------------------------------------
-- V4. Product performance
------------------------------------------------------------

CREATE OR ALTER VIEW dw.vw_ProductPerformance
AS
SELECT
    p.product_key,
    p.product_id,
    p.product_name,
    p.brand,
    p.category,
    p.subcategory,

    COUNT(DISTINCT f.transaction_id) AS transactions,
    SUM(f.quantity) AS units_sold,
    SUM(f.discount_amount) AS discounts,
    SUM(f.sales_amount) AS revenue,
    SUM(f.cost_amount) AS cost,
    SUM(f.profit_amount) AS profit,

    CAST(
        100.0 * SUM(f.profit_amount)
        / NULLIF(SUM(f.sales_amount), 0)
        AS DECIMAL(10,2)
    ) AS margin_percentage

FROM dw.FactSales AS f
JOIN dw.DimProduct AS p
    ON f.product_key = p.product_key

GROUP BY
    p.product_key,
    p.product_id,
    p.product_name,
    p.brand,
    p.category,
    p.subcategory;
GO


------------------------------------------------------------
-- V5. Customer performance
------------------------------------------------------------

CREATE OR ALTER VIEW dw.vw_CustomerPerformance
AS
SELECT
    c.customer_key,
    c.customer_id,
    c.customer_name,
    c.country,
    c.city,
    c.customer_segment,

    COUNT(DISTINCT f.transaction_id) AS transactions,
    SUM(f.quantity) AS units_purchased,
    SUM(f.sales_amount) AS total_spending,
    SUM(f.profit_amount) AS generated_profit,

    CAST(
        SUM(f.sales_amount)
        / NULLIF(COUNT(DISTINCT f.transaction_id), 0)
        AS DECIMAL(12,2)
    ) AS average_transaction_value

FROM dw.FactSales AS f
JOIN dw.DimCustomer AS c
    ON f.customer_key = c.customer_key

GROUP BY
    c.customer_key,
    c.customer_id,
    c.customer_name,
    c.country,
    c.city,
    c.customer_segment;
GO


------------------------------------------------------------
-- V6. Employee performance
------------------------------------------------------------

CREATE OR ALTER VIEW dw.vw_EmployeePerformance
AS
SELECT
    e.employee_key,
    e.employee_id,
    e.employee_name,
    e.job_title,
    s.store_key,
    s.store_name,

    COUNT(DISTINCT f.transaction_id) AS transactions,
    SUM(f.quantity) AS units_sold,
    SUM(f.sales_amount) AS revenue,
    SUM(f.profit_amount) AS profit

FROM dw.FactSales AS f
JOIN dw.DimEmployee AS e
    ON f.employee_key = e.employee_key
JOIN dw.DimStore AS s
    ON f.store_key = s.store_key

GROUP BY
    e.employee_key,
    e.employee_id,
    e.employee_name,
    e.job_title,
    s.store_key,
    s.store_name;
GO


------------------------------------------------------------
-- V7. Promotion performance
------------------------------------------------------------

CREATE OR ALTER VIEW dw.vw_PromotionPerformance
AS
SELECT
    COALESCE(p.promotion_key, 0) AS promotion_key,
    COALESCE(p.promotion_name, 'No Promotion')
        AS promotion_name,

    COUNT_BIG(*) AS sales_lines,
    COUNT(DISTINCT f.transaction_id) AS transactions,
    SUM(f.discount_amount) AS discounts,
    SUM(f.sales_amount) AS revenue,
    SUM(f.profit_amount) AS profit

FROM dw.FactSales AS f
LEFT JOIN dw.DimPromotion AS p
    ON f.promotion_key = p.promotion_key

GROUP BY
    COALESCE(p.promotion_key, 0),
    COALESCE(p.promotion_name, 'No Promotion');
GO


------------------------------------------------------------
-- V8. Product return performance
------------------------------------------------------------

CREATE OR ALTER VIEW dw.vw_ProductReturnPerformance
AS
WITH SalesSummary AS
(
    SELECT
        product_key,
        SUM(quantity) AS units_sold,
        SUM(sales_amount) AS revenue
    FROM dw.FactSales
    GROUP BY product_key
),
ReturnSummary AS
(
    SELECT
        product_key,
        COUNT_BIG(*) AS return_lines,
        SUM(return_quantity) AS units_returned,
        SUM(return_amount) AS return_amount
    FROM dw.FactReturns
    GROUP BY product_key
)
SELECT
    p.product_key,
    p.product_id,
    p.product_name,
    p.brand,
    p.category,

    ss.units_sold,
    ss.revenue,

    COALESCE(rs.return_lines, 0) AS return_lines,
    COALESCE(rs.units_returned, 0) AS units_returned,
    COALESCE(rs.return_amount, 0) AS return_amount,

    CAST(
        100.0 * COALESCE(rs.units_returned, 0)
        / NULLIF(ss.units_sold, 0)
        AS DECIMAL(10,2)
    ) AS unit_return_rate_percentage

FROM SalesSummary AS ss
JOIN dw.DimProduct AS p
    ON ss.product_key = p.product_key
LEFT JOIN ReturnSummary AS rs
    ON ss.product_key = rs.product_key;
GO


------------------------------------------------------------
-- Validate views
------------------------------------------------------------

SELECT
    s.name AS schema_name,
    v.name AS view_name
FROM sys.views AS v
JOIN sys.schemas AS s
    ON v.schema_id = s.schema_id
WHERE s.name = 'dw'
ORDER BY v.name;
GO