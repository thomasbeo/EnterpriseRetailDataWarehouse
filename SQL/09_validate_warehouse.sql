/*
============================================================
Enterprise Retail Data Warehouse
File: 09_validate_warehouse.sql

Purpose:
Validate dimensional completeness, fact-table integrity,
financial calculations, source reconciliation, and warehouse
grain.
============================================================
*/

USE EnterpriseRetailDW;
GO

------------------------------------------------------------
-- Q1. Dimension and fact row counts
------------------------------------------------------------

SELECT 'DimDate' AS table_name, COUNT(*) AS row_count
FROM dw.DimDate

UNION ALL
SELECT 'DimCustomer', COUNT(*) FROM dw.DimCustomer

UNION ALL
SELECT 'DimProduct', COUNT(*) FROM dw.DimProduct

UNION ALL
SELECT 'DimStore', COUNT(*) FROM dw.DimStore

UNION ALL
SELECT 'DimEmployee', COUNT(*) FROM dw.DimEmployee

UNION ALL
SELECT 'DimPromotion', COUNT(*) FROM dw.DimPromotion

UNION ALL
SELECT 'FactSales', COUNT(*) FROM dw.FactSales

UNION ALL
SELECT 'FactReturns', COUNT(*) FROM dw.FactReturns;
GO


------------------------------------------------------------
-- Q2. Reconcile staging sales with FactSales
-- Expected difference: 0
------------------------------------------------------------

SELECT
    (SELECT COUNT(*) FROM stg.Sales)
        AS staging_sales_rows,

    (SELECT COUNT(*) FROM dw.FactSales)
        AS fact_sales_rows,

    (SELECT COUNT(*) FROM stg.Sales)
        - (SELECT COUNT(*) FROM dw.FactSales)
        AS difference;
GO


------------------------------------------------------------
-- Q3. Reconcile staging returns with FactReturns
-- Expected difference: 0
------------------------------------------------------------

SELECT
    (SELECT COUNT(*) FROM stg.Returns)
        AS staging_return_rows,

    (SELECT COUNT(*) FROM dw.FactReturns)
        AS fact_return_rows,

    (SELECT COUNT(*) FROM stg.Returns)
        - (SELECT COUNT(*) FROM dw.FactReturns)
        AS difference;
GO


------------------------------------------------------------
-- Q4. Detect duplicate sales-grain rows
-- Expected: zero rows
------------------------------------------------------------

SELECT
    transaction_id,
    sales_line_number,
    COUNT(*) AS duplicate_count
FROM dw.FactSales
GROUP BY
    transaction_id,
    sales_line_number
HAVING COUNT(*) > 1;
GO


------------------------------------------------------------
-- Q5. Detect duplicate return business identifiers
-- Expected: zero rows
------------------------------------------------------------

SELECT
    source_return_id,
    COUNT(*) AS duplicate_count
FROM dw.FactReturns
GROUP BY source_return_id
HAVING COUNT(*) > 1;
GO


------------------------------------------------------------
-- Q6. Missing date surrogate keys
-- Expected: zero rows
------------------------------------------------------------

SELECT f.*
FROM dw.FactSales AS f
LEFT JOIN dw.DimDate AS d
    ON f.date_key = d.date_key
WHERE d.date_key IS NULL;
GO


------------------------------------------------------------
-- Q7. Missing sales dimension references
-- Expected: zero rows
------------------------------------------------------------

SELECT f.*
FROM dw.FactSales AS f

LEFT JOIN dw.DimCustomer AS c
    ON f.customer_key = c.customer_key

LEFT JOIN dw.DimProduct AS p
    ON f.product_key = p.product_key

LEFT JOIN dw.DimStore AS st
    ON f.store_key = st.store_key

LEFT JOIN dw.DimEmployee AS e
    ON f.employee_key = e.employee_key

WHERE c.customer_key IS NULL
   OR p.product_key IS NULL
   OR st.store_key IS NULL
   OR e.employee_key IS NULL;
GO


------------------------------------------------------------
-- Q8. Returns without valid original sales
-- Expected: zero rows
------------------------------------------------------------

SELECT fr.*
FROM dw.FactReturns AS fr
LEFT JOIN dw.FactSales AS fs
    ON fr.sales_key = fs.sales_key
WHERE fs.sales_key IS NULL;
GO


------------------------------------------------------------
-- Q9. Verify financial calculations
-- Expected: zero rows
------------------------------------------------------------

SELECT *
FROM dw.FactSales
WHERE sales_amount
    <> quantity * unit_price - discount_amount

   OR cost_amount
    <> quantity * unit_cost

   OR profit_amount
    <> sales_amount - cost_amount;
GO


------------------------------------------------------------
-- Q10. Invalid numeric measures
-- Expected: zero rows
------------------------------------------------------------

SELECT *
FROM dw.FactSales
WHERE quantity <= 0
   OR unit_price < 0
   OR unit_cost < 0
   OR discount_amount < 0
   OR sales_amount < 0
   OR cost_amount < 0;
GO


------------------------------------------------------------
-- Q11. Discounts larger than gross line amount
-- Expected: zero rows
------------------------------------------------------------

SELECT *
FROM dw.FactSales
WHERE discount_amount > quantity * unit_price;
GO


------------------------------------------------------------
-- Q12. Return quantity greater than original sold quantity
-- Expected: zero rows
------------------------------------------------------------

SELECT
    fr.return_key,
    fr.return_quantity,
    fs.quantity AS original_quantity
FROM dw.FactReturns AS fr
JOIN dw.FactSales AS fs
    ON fr.sales_key = fs.sales_key
WHERE fr.return_quantity > fs.quantity;
GO


------------------------------------------------------------
-- Q13. Return date earlier than original sale date
-- Expected: zero rows
------------------------------------------------------------

SELECT
    fr.return_key,
    rd.full_date AS return_date,
    sd.full_date AS sale_date
FROM dw.FactReturns AS fr

JOIN dw.DimDate AS rd
    ON fr.date_key = rd.date_key

JOIN dw.FactSales AS fs
    ON fr.sales_key = fs.sales_key

JOIN dw.DimDate AS sd
    ON fs.date_key = sd.date_key

WHERE rd.full_date < sd.full_date;
GO


------------------------------------------------------------
-- Q14. Employee-store consistency
-- Expected: zero rows
------------------------------------------------------------

SELECT
    fs.sales_key,
    e.employee_id,
    e.store_id AS employee_store_id,
    st.store_id AS sale_store_id
FROM dw.FactSales AS fs

JOIN dw.DimEmployee AS e
    ON fs.employee_key = e.employee_key

JOIN dw.DimStore AS st
    ON fs.store_key = st.store_key

WHERE e.store_id <> st.store_id;
GO


------------------------------------------------------------
-- Q15. Promotion date validity
-- Expected: zero rows
------------------------------------------------------------

SELECT
    fs.sales_key,
    d.full_date AS sale_date,
    p.promotion_name,
    p.start_date,
    p.end_date
FROM dw.FactSales AS fs

JOIN dw.DimDate AS d
    ON fs.date_key = d.date_key

JOIN dw.DimPromotion AS p
    ON fs.promotion_key = p.promotion_key

WHERE d.full_date < p.start_date
   OR d.full_date > p.end_date;
GO


------------------------------------------------------------
-- Q16. Final warehouse summary
------------------------------------------------------------

SELECT
    COUNT(*) AS sales_lines,
    COUNT(DISTINCT transaction_id) AS transactions,
    SUM(quantity) AS units_sold,
    SUM(sales_amount) AS gross_revenue,
    SUM(discount_amount) AS discounts,
    SUM(cost_amount) AS cost_of_goods_sold,
    SUM(profit_amount) AS gross_profit,

    CAST(
        100.0 * SUM(profit_amount)
        / NULLIF(SUM(sales_amount), 0)
        AS DECIMAL(10,2)
    ) AS gross_margin_percentage

FROM dw.FactSales;
GO