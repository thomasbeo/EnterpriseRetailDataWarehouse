/*
============================================================
Enterprise Retail Data Warehouse
File: 14_performance_tuning.sql

Purpose:
Demonstrate query-performance analysis using STATISTICS IO,
STATISTICS TIME, execution plans, and index-usage metadata.

Recommended workflow:
1. Run Section A before creating optional indexes.
2. Capture statistics and actual execution plan.
3. Execute 13_indexes.sql.
4. Run Section A again.
5. Compare scans, seeks, logical reads, and elapsed time.
============================================================
*/

USE EnterpriseRetailDW;
GO

SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

------------------------------------------------------------
-- Section A1. Revenue by store and month
------------------------------------------------------------

SELECT
    s.store_name,
    d.year_number,
    d.month_number,
    SUM(f.sales_amount) AS revenue,
    SUM(f.profit_amount) AS profit

FROM dw.FactSales AS f

JOIN dw.DimStore AS s
    ON f.store_key = s.store_key

JOIN dw.DimDate AS d
    ON f.date_key = d.date_key

WHERE d.full_date BETWEEN '2025-01-01' AND '2025-12-31'
  AND s.region = 'Southern Europe'

GROUP BY
    s.store_name,
    d.year_number,
    d.month_number

ORDER BY
    s.store_name,
    d.month_number;
GO


------------------------------------------------------------
-- Section A2. Product-category performance
------------------------------------------------------------

SELECT
    p.category,
    p.subcategory,
    SUM(f.quantity) AS units_sold,
    SUM(f.sales_amount) AS revenue,
    SUM(f.profit_amount) AS profit

FROM dw.FactSales AS f

JOIN dw.DimProduct AS p
    ON f.product_key = p.product_key

WHERE p.category = 'Electronics'

GROUP BY
    p.category,
    p.subcategory

ORDER BY revenue DESC;
GO


------------------------------------------------------------
-- Section A3. Customer segment analysis
------------------------------------------------------------

SELECT
    c.customer_segment,
    c.country,
    COUNT(DISTINCT f.transaction_id) AS transactions,
    SUM(f.sales_amount) AS revenue

FROM dw.FactSales AS f

JOIN dw.DimCustomer AS c
    ON f.customer_key = c.customer_key

WHERE c.customer_segment = 'Corporate'

GROUP BY
    c.customer_segment,
    c.country

ORDER BY revenue DESC;
GO


------------------------------------------------------------
-- Section A4. Return analysis
------------------------------------------------------------

SELECT
    p.category,
    fr.return_reason,
    SUM(fr.return_quantity) AS units_returned,
    SUM(fr.return_amount) AS return_amount

FROM dw.FactReturns AS fr

JOIN dw.DimProduct AS p
    ON fr.product_key = p.product_key

GROUP BY
    p.category,
    fr.return_reason

ORDER BY return_amount DESC;
GO


SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO


------------------------------------------------------------
-- Section B. Display index definitions
------------------------------------------------------------

SELECT
    OBJECT_SCHEMA_NAME(i.object_id) AS schema_name,
    OBJECT_NAME(i.object_id) AS table_name,
    i.name AS index_name,
    i.type_desc,
    i.is_unique,
    i.is_primary_key

FROM sys.indexes AS i

WHERE OBJECT_SCHEMA_NAME(i.object_id) = 'dw'
  AND i.name IS NOT NULL

ORDER BY
    table_name,
    index_name;
GO


------------------------------------------------------------
-- Section C. Index usage statistics
--
-- Usage statistics reset when SQL Server restarts.
------------------------------------------------------------

SELECT
    OBJECT_SCHEMA_NAME(i.object_id) AS schema_name,
    OBJECT_NAME(i.object_id) AS table_name,
    i.name AS index_name,

    COALESCE(us.user_seeks, 0) AS user_seeks,
    COALESCE(us.user_scans, 0) AS user_scans,
    COALESCE(us.user_lookups, 0) AS user_lookups,
    COALESCE(us.user_updates, 0) AS user_updates,

    us.last_user_seek,
    us.last_user_scan

FROM sys.indexes AS i

LEFT JOIN sys.dm_db_index_usage_stats AS us
    ON us.database_id = DB_ID()
   AND us.object_id = i.object_id
   AND us.index_id = i.index_id

WHERE OBJECT_SCHEMA_NAME(i.object_id) = 'dw'
  AND i.name IS NOT NULL

ORDER BY
    table_name,
    index_name;
GO


------------------------------------------------------------
-- Section D. Physical index statistics
------------------------------------------------------------

SELECT
    OBJECT_SCHEMA_NAME(ps.object_id) AS schema_name,
    OBJECT_NAME(ps.object_id) AS table_name,
    i.name AS index_name,
    ps.index_type_desc,
    ps.page_count,
    ps.avg_fragmentation_in_percent

FROM sys.dm_db_index_physical_stats
(
    DB_ID(),
    NULL,
    NULL,
    NULL,
    'LIMITED'
) AS ps

JOIN sys.indexes AS i
    ON ps.object_id = i.object_id
   AND ps.index_id = i.index_id

WHERE OBJECT_SCHEMA_NAME(ps.object_id) = 'dw'
  AND i.name IS NOT NULL

ORDER BY
    ps.page_count DESC,
    table_name,
    index_name;
GO