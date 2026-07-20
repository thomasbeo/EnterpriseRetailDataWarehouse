/*
============================================================
Enterprise Retail Data Warehouse
File: 13_indexes.sql

Purpose:
Create indexes that support common fact-table filters, joins,
aggregations, and reporting workloads.
============================================================
*/

USE EnterpriseRetailDW;
GO

------------------------------------------------------------
-- FactSales foreign-key indexes
------------------------------------------------------------

IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IX_FactSales_Date'
      AND object_id = OBJECT_ID('dw.FactSales')
)
BEGIN
    CREATE INDEX IX_FactSales_Date
    ON dw.FactSales(date_key)
    INCLUDE
    (
        quantity,
        sales_amount,
        profit_amount
    );
END;
GO


IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IX_FactSales_Product'
      AND object_id = OBJECT_ID('dw.FactSales')
)
BEGIN
    CREATE INDEX IX_FactSales_Product
    ON dw.FactSales(product_key)
    INCLUDE
    (
        date_key,
        quantity,
        sales_amount,
        cost_amount,
        profit_amount
    );
END;
GO


IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IX_FactSales_Store'
      AND object_id = OBJECT_ID('dw.FactSales')
)
BEGIN
    CREATE INDEX IX_FactSales_Store
    ON dw.FactSales(store_key)
    INCLUDE
    (
        date_key,
        transaction_id,
        quantity,
        sales_amount,
        profit_amount
    );
END;
GO


IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IX_FactSales_Customer'
      AND object_id = OBJECT_ID('dw.FactSales')
)
BEGIN
    CREATE INDEX IX_FactSales_Customer
    ON dw.FactSales(customer_key)
    INCLUDE
    (
        date_key,
        transaction_id,
        quantity,
        sales_amount,
        profit_amount
    );
END;
GO


IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IX_FactSales_Employee'
      AND object_id = OBJECT_ID('dw.FactSales')
)
BEGIN
    CREATE INDEX IX_FactSales_Employee
    ON dw.FactSales(employee_key)
    INCLUDE
    (
        store_key,
        date_key,
        sales_amount,
        profit_amount
    );
END;
GO


IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IX_FactSales_Promotion'
      AND object_id = OBJECT_ID('dw.FactSales')
)
BEGIN
    CREATE INDEX IX_FactSales_Promotion
    ON dw.FactSales(promotion_key)
    INCLUDE
    (
        date_key,
        discount_amount,
        sales_amount,
        profit_amount
    );
END;
GO


------------------------------------------------------------
-- FactReturns indexes
------------------------------------------------------------

IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IX_FactReturns_Product'
      AND object_id = OBJECT_ID('dw.FactReturns')
)
BEGIN
    CREATE INDEX IX_FactReturns_Product
    ON dw.FactReturns(product_key)
    INCLUDE
    (
        date_key,
        return_quantity,
        return_amount,
        return_reason
    );
END;
GO


IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IX_FactReturns_Store'
      AND object_id = OBJECT_ID('dw.FactReturns')
)
BEGIN
    CREATE INDEX IX_FactReturns_Store
    ON dw.FactReturns(store_key)
    INCLUDE
    (
        date_key,
        return_quantity,
        return_amount
    );
END;
GO


IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IX_FactReturns_Sales'
      AND object_id = OBJECT_ID('dw.FactReturns')
)
BEGIN
    CREATE INDEX IX_FactReturns_Sales
    ON dw.FactReturns(sales_key);
END;
GO


------------------------------------------------------------
-- Dimension business-attribute indexes
------------------------------------------------------------

IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IX_DimDate_YearMonth'
      AND object_id = OBJECT_ID('dw.DimDate')
)
BEGIN
    CREATE INDEX IX_DimDate_YearMonth
    ON dw.DimDate(year_number, month_number)
    INCLUDE
    (
        date_key,
        full_date,
        month_name
    );
END;
GO


IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IX_DimProduct_Category'
      AND object_id = OBJECT_ID('dw.DimProduct')
)
BEGIN
    CREATE INDEX IX_DimProduct_Category
    ON dw.DimProduct(category, subcategory)
    INCLUDE
    (
        product_key,
        product_name,
        brand
    );
END;
GO


IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IX_DimStore_Region'
      AND object_id = OBJECT_ID('dw.DimStore')
)
BEGIN
    CREATE INDEX IX_DimStore_Region
    ON dw.DimStore(region)
    INCLUDE
    (
        store_key,
        store_name,
        city,
        store_type
    );
END;
GO


IF NOT EXISTS
(
    SELECT 1
    FROM sys.indexes
    WHERE name = 'IX_DimCustomer_Segment'
      AND object_id = OBJECT_ID('dw.DimCustomer')
)
BEGIN
    CREATE INDEX IX_DimCustomer_Segment
    ON dw.DimCustomer(customer_segment)
    INCLUDE
    (
        customer_key,
        customer_name,
        country,
        city
    );
END;
GO


------------------------------------------------------------
-- Display project indexes
------------------------------------------------------------

SELECT
    OBJECT_SCHEMA_NAME(i.object_id) AS schema_name,
    OBJECT_NAME(i.object_id) AS table_name,
    i.name AS index_name,
    i.type_desc,
    i.is_unique

FROM sys.indexes AS i

WHERE OBJECT_SCHEMA_NAME(i.object_id) = 'dw'
  AND i.name IS NOT NULL

ORDER BY
    table_name,
    index_name;
GO