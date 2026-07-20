/*
============================================================
Enterprise Retail Data Warehouse
File: 10_business_queries.sql

Purpose:
Provide business-oriented analytical queries over the retail
data warehouse.

The queries demonstrate:
- Star-schema analysis
- Aggregations
- CTEs
- Window functions
- Ranking
- Running totals
- Period comparisons
- Conditional aggregation
- Relational division
- Gaps and islands
============================================================
*/

USE EnterpriseRetailDW;
GO


------------------------------------------------------------
-- Q1. Executive KPI summary
------------------------------------------------------------

SELECT
    COUNT(*) AS sales_lines,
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
-- Q2. Return KPI summary
------------------------------------------------------------

SELECT
    COUNT(*) AS return_lines,
    SUM(return_quantity) AS units_returned,
    SUM(return_amount) AS return_amount,

    CAST(
        100.0 * SUM(return_quantity)
        / NULLIF(
            (SELECT SUM(quantity) FROM dw.FactSales),
            0
        )
        AS DECIMAL(10,2)
    ) AS unit_return_rate_percentage

FROM dw.FactReturns;
GO


------------------------------------------------------------
-- Q3. Revenue and profit by year
------------------------------------------------------------

SELECT
    d.year_number,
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

GROUP BY d.year_number
ORDER BY d.year_number;
GO


------------------------------------------------------------
-- Q4. Monthly revenue and profit trend
------------------------------------------------------------

SELECT
    d.year_number,
    d.month_number,
    d.month_name,
    COUNT(DISTINCT f.transaction_id) AS transactions,
    SUM(f.quantity) AS units_sold,
    SUM(f.sales_amount) AS revenue,
    SUM(f.profit_amount) AS profit

FROM dw.FactSales AS f
JOIN dw.DimDate AS d
    ON f.date_key = d.date_key

GROUP BY
    d.year_number,
    d.month_number,
    d.month_name

ORDER BY
    d.year_number,
    d.month_number;
GO


------------------------------------------------------------
-- Q5. Revenue by store
------------------------------------------------------------

SELECT
    s.store_key,
    s.store_name,
    s.city,
    s.region,
    s.store_type,
    COUNT(DISTINCT f.transaction_id) AS transactions,
    SUM(f.quantity) AS units_sold,
    SUM(f.sales_amount) AS revenue,
    SUM(f.profit_amount) AS profit

FROM dw.FactSales AS f
JOIN dw.DimStore AS s
    ON f.store_key = s.store_key

GROUP BY
    s.store_key,
    s.store_name,
    s.city,
    s.region,
    s.store_type

ORDER BY revenue DESC;
GO


------------------------------------------------------------
-- Q6. Revenue by region
------------------------------------------------------------

SELECT
    s.region,
    COUNT(DISTINCT s.store_key) AS stores,
    COUNT(DISTINCT f.transaction_id) AS transactions,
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

GROUP BY s.region
ORDER BY revenue DESC;
GO


------------------------------------------------------------
-- Q7. Revenue by product category
------------------------------------------------------------

SELECT
    p.category,
    COUNT(DISTINCT p.product_key) AS products,
    COUNT(DISTINCT f.transaction_id) AS transactions,
    SUM(f.quantity) AS units_sold,
    SUM(f.sales_amount) AS revenue,
    SUM(f.profit_amount) AS profit

FROM dw.FactSales AS f
JOIN dw.DimProduct AS p
    ON f.product_key = p.product_key

GROUP BY p.category
ORDER BY revenue DESC;
GO


------------------------------------------------------------
-- Q8. Revenue by product subcategory
------------------------------------------------------------

SELECT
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

GROUP BY
    p.category,
    p.subcategory

ORDER BY
    p.category,
    revenue DESC;
GO


------------------------------------------------------------
-- Q9. Top 10 products by revenue
------------------------------------------------------------

SELECT TOP (10)
    p.product_key,
    p.product_name,
    p.brand,
    p.category,
    SUM(f.quantity) AS units_sold,
    SUM(f.sales_amount) AS revenue,
    SUM(f.profit_amount) AS profit

FROM dw.FactSales AS f
JOIN dw.DimProduct AS p
    ON f.product_key = p.product_key

GROUP BY
    p.product_key,
    p.product_name,
    p.brand,
    p.category

ORDER BY revenue DESC;
GO


------------------------------------------------------------
-- Q10. Top 10 products by profit
------------------------------------------------------------

SELECT TOP (10)
    p.product_name,
    p.brand,
    p.category,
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
    p.product_name,
    p.brand,
    p.category

ORDER BY profit DESC;
GO


------------------------------------------------------------
-- Q11. Products with the lowest profit margin
------------------------------------------------------------

SELECT
    p.product_name,
    p.category,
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

GROUP BY
    p.product_name,
    p.category

ORDER BY margin_percentage ASC;
GO


------------------------------------------------------------
-- Q12. Top customers by spending
------------------------------------------------------------

SELECT TOP (10)
    c.customer_key,
    c.customer_name,
    c.country,
    c.city,
    c.customer_segment,
    COUNT(DISTINCT f.transaction_id) AS transactions,
    SUM(f.quantity) AS units_purchased,
    SUM(f.sales_amount) AS total_spending,
    SUM(f.profit_amount) AS generated_profit

FROM dw.FactSales AS f
JOIN dw.DimCustomer AS c
    ON f.customer_key = c.customer_key

GROUP BY
    c.customer_key,
    c.customer_name,
    c.country,
    c.city,
    c.customer_segment

ORDER BY total_spending DESC;
GO


------------------------------------------------------------
-- Q13. Customer segment performance
------------------------------------------------------------

SELECT
    c.customer_segment,
    COUNT(DISTINCT c.customer_key) AS customers,
    COUNT(DISTINCT f.transaction_id) AS transactions,
    SUM(f.sales_amount) AS revenue,

    CAST(
        SUM(f.sales_amount)
        / NULLIF(COUNT(DISTINCT f.transaction_id), 0)
        AS DECIMAL(12,2)
    ) AS average_transaction_value

FROM dw.FactSales AS f
JOIN dw.DimCustomer AS c
    ON f.customer_key = c.customer_key

GROUP BY c.customer_segment
ORDER BY revenue DESC;
GO


------------------------------------------------------------
-- Q14. Sales performance by employee
------------------------------------------------------------

SELECT
    e.employee_key,
    e.employee_name,
    e.job_title,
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
    e.employee_name,
    e.job_title,
    s.store_name

ORDER BY revenue DESC;
GO


------------------------------------------------------------
-- Q15. Employee ranking within each store
------------------------------------------------------------

WITH EmployeeSales AS
(
    SELECT
        s.store_name,
        e.employee_name,
        SUM(f.sales_amount) AS revenue,
        SUM(f.profit_amount) AS profit

    FROM dw.FactSales AS f
    JOIN dw.DimEmployee AS e
        ON f.employee_key = e.employee_key
    JOIN dw.DimStore AS s
        ON f.store_key = s.store_key

    GROUP BY
        s.store_name,
        e.employee_name
)
SELECT
    store_name,
    employee_name,
    revenue,
    profit,

    DENSE_RANK() OVER
    (
        PARTITION BY store_name
        ORDER BY revenue DESC
    ) AS employee_rank

FROM EmployeeSales
ORDER BY
    store_name,
    employee_rank;
GO


------------------------------------------------------------
-- Q16. Promotion performance
------------------------------------------------------------

SELECT
    COALESCE(p.promotion_name, 'No Promotion')
        AS promotion_name,

    COUNT(*) AS sales_lines,
    COUNT(DISTINCT f.transaction_id) AS transactions,
    SUM(f.discount_amount) AS discounts,
    SUM(f.sales_amount) AS revenue,
    SUM(f.profit_amount) AS profit

FROM dw.FactSales AS f
LEFT JOIN dw.DimPromotion AS p
    ON f.promotion_key = p.promotion_key

GROUP BY
    COALESCE(p.promotion_name, 'No Promotion')

ORDER BY revenue DESC;
GO


------------------------------------------------------------
-- Q17. Return analysis by reason
------------------------------------------------------------

SELECT
    return_reason,
    COUNT(*) AS return_lines,
    SUM(return_quantity) AS units_returned,
    SUM(return_amount) AS return_amount,

    CAST(
        100.0 * COUNT(*)
        / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS percentage_of_returns

FROM dw.FactReturns
GROUP BY return_reason
ORDER BY return_amount DESC;
GO


------------------------------------------------------------
-- Q18. Returns by product category
------------------------------------------------------------

SELECT
    p.category,
    COUNT(fr.return_key) AS return_lines,
    SUM(fr.return_quantity) AS units_returned,
    SUM(fr.return_amount) AS return_amount

FROM dw.FactReturns AS fr
JOIN dw.DimProduct AS p
    ON fr.product_key = p.product_key

GROUP BY p.category
ORDER BY return_amount DESC;
GO


------------------------------------------------------------
-- Q19. Product return rate
------------------------------------------------------------

WITH ProductSales AS
(
    SELECT
        product_key,
        SUM(quantity) AS units_sold
    FROM dw.FactSales
    GROUP BY product_key
),
ProductReturns AS
(
    SELECT
        product_key,
        SUM(return_quantity) AS units_returned
    FROM dw.FactReturns
    GROUP BY product_key
)
SELECT
    p.product_name,
    p.category,
    ps.units_sold,
    COALESCE(pr.units_returned, 0) AS units_returned,

    CAST(
        100.0 * COALESCE(pr.units_returned, 0)
        / NULLIF(ps.units_sold, 0)
        AS DECIMAL(10,2)
    ) AS return_rate_percentage

FROM ProductSales AS ps
JOIN dw.DimProduct AS p
    ON ps.product_key = p.product_key
LEFT JOIN ProductReturns AS pr
    ON ps.product_key = pr.product_key

ORDER BY return_rate_percentage DESC;
GO


------------------------------------------------------------
-- Q20. Store return rate
------------------------------------------------------------

WITH StoreSales AS
(
    SELECT
        store_key,
        SUM(quantity) AS units_sold
    FROM dw.FactSales
    GROUP BY store_key
),
StoreReturns AS
(
    SELECT
        store_key,
        SUM(return_quantity) AS units_returned
    FROM dw.FactReturns
    GROUP BY store_key
)
SELECT
    s.store_name,
    ss.units_sold,
    COALESCE(sr.units_returned, 0) AS units_returned,

    CAST(
        100.0 * COALESCE(sr.units_returned, 0)
        / NULLIF(ss.units_sold, 0)
        AS DECIMAL(10,2)
    ) AS return_rate_percentage

FROM StoreSales AS ss
JOIN dw.DimStore AS s
    ON ss.store_key = s.store_key
LEFT JOIN StoreReturns AS sr
    ON ss.store_key = sr.store_key

ORDER BY return_rate_percentage DESC;
GO


------------------------------------------------------------
-- Q21. Running total of monthly revenue
------------------------------------------------------------

WITH MonthlyRevenue AS
(
    SELECT
        d.year_number,
        d.month_number,
        d.month_name,
        SUM(f.sales_amount) AS monthly_revenue

    FROM dw.FactSales AS f
    JOIN dw.DimDate AS d
        ON f.date_key = d.date_key

    GROUP BY
        d.year_number,
        d.month_number,
        d.month_name
)
SELECT
    year_number,
    month_number,
    month_name,
    monthly_revenue,

    SUM(monthly_revenue) OVER
    (
        ORDER BY
            year_number,
            month_number

        ROWS BETWEEN
            UNBOUNDED PRECEDING
            AND CURRENT ROW
    ) AS cumulative_revenue

FROM MonthlyRevenue
ORDER BY
    year_number,
    month_number;
GO


------------------------------------------------------------
-- Q22. Month-over-month revenue change
------------------------------------------------------------

WITH MonthlyRevenue AS
(
    SELECT
        d.year_number,
        d.month_number,
        d.month_name,
        SUM(f.sales_amount) AS monthly_revenue

    FROM dw.FactSales AS f
    JOIN dw.DimDate AS d
        ON f.date_key = d.date_key

    GROUP BY
        d.year_number,
        d.month_number,
        d.month_name
),
RevenueComparison AS
(
    SELECT
        *,
        LAG(monthly_revenue) OVER
        (
            ORDER BY
                year_number,
                month_number
        ) AS previous_month_revenue

    FROM MonthlyRevenue
)
SELECT
    year_number,
    month_number,
    month_name,
    monthly_revenue,
    previous_month_revenue,
    monthly_revenue - previous_month_revenue
        AS revenue_difference,

    CAST(
        100.0
        * (monthly_revenue - previous_month_revenue)
        / NULLIF(previous_month_revenue, 0)
        AS DECIMAL(10,2)
    ) AS growth_percentage

FROM RevenueComparison
ORDER BY
    year_number,
    month_number;
GO


------------------------------------------------------------
-- Q23. Three-month moving average of revenue
------------------------------------------------------------

WITH MonthlyRevenue AS
(
    SELECT
        d.year_number,
        d.month_number,
        d.month_name,
        SUM(f.sales_amount) AS monthly_revenue

    FROM dw.FactSales AS f
    JOIN dw.DimDate AS d
        ON f.date_key = d.date_key

    GROUP BY
        d.year_number,
        d.month_number,
        d.month_name
)
SELECT
    year_number,
    month_number,
    month_name,
    monthly_revenue,

    CAST(
        AVG(monthly_revenue) OVER
        (
            ORDER BY
                year_number,
                month_number

            ROWS BETWEEN
                2 PRECEDING
                AND CURRENT ROW
        )
        AS DECIMAL(12,2)
    ) AS three_month_moving_average

FROM MonthlyRevenue
ORDER BY
    year_number,
    month_number;
GO


------------------------------------------------------------
-- Q24. Rank stores by revenue
------------------------------------------------------------

WITH StoreRevenue AS
(
    SELECT
        s.store_name,
        s.region,
        SUM(f.sales_amount) AS revenue,
        SUM(f.profit_amount) AS profit

    FROM dw.FactSales AS f
    JOIN dw.DimStore AS s
        ON f.store_key = s.store_key

    GROUP BY
        s.store_name,
        s.region
)
SELECT
    store_name,
    region,
    revenue,
    profit,

    DENSE_RANK() OVER
    (
        ORDER BY revenue DESC
    ) AS revenue_rank,

    DENSE_RANK() OVER
    (
        ORDER BY profit DESC
    ) AS profit_rank

FROM StoreRevenue
ORDER BY revenue_rank;
GO


------------------------------------------------------------
-- Q25. Compare each category with average category revenue
------------------------------------------------------------

WITH CategoryRevenue AS
(
    SELECT
        p.category,
        SUM(f.sales_amount) AS revenue

    FROM dw.FactSales AS f
    JOIN dw.DimProduct AS p
        ON f.product_key = p.product_key

    GROUP BY p.category
)
SELECT
    category,
    revenue,

    AVG(revenue) OVER ()
        AS average_category_revenue,

    revenue - AVG(revenue) OVER ()
        AS difference_from_average

FROM CategoryRevenue
ORDER BY revenue DESC;
GO


------------------------------------------------------------
-- Q26. Contribution of each store to total revenue
------------------------------------------------------------

WITH StoreRevenue AS
(
    SELECT
        s.store_name,
        SUM(f.sales_amount) AS revenue

    FROM dw.FactSales AS f
    JOIN dw.DimStore AS s
        ON f.store_key = s.store_key

    GROUP BY s.store_name
)
SELECT
    store_name,
    revenue,

    CAST(
        100.0 * revenue
        / SUM(revenue) OVER ()
        AS DECIMAL(10,2)
    ) AS contribution_percentage

FROM StoreRevenue
ORDER BY revenue DESC;
GO


------------------------------------------------------------
-- Q27. Products sold in every store
-- Relational division
------------------------------------------------------------

SELECT
    p.product_key,
    p.product_name

FROM dw.DimProduct AS p

WHERE NOT EXISTS
(
    SELECT 1
    FROM dw.DimStore AS s

    WHERE NOT EXISTS
    (
        SELECT 1
        FROM dw.FactSales AS f

        WHERE f.product_key = p.product_key
          AND f.store_key = s.store_key
    )
)

ORDER BY p.product_name;
GO


------------------------------------------------------------
-- Q28. Customers who purchased from every category
-- Relational division
------------------------------------------------------------

SELECT
    c.customer_key,
    c.customer_name

FROM dw.DimCustomer AS c

WHERE NOT EXISTS
(
    SELECT 1
    FROM
    (
        SELECT DISTINCT category
        FROM dw.DimProduct
    ) AS Categories

    WHERE NOT EXISTS
    (
        SELECT 1

        FROM dw.FactSales AS f
        JOIN dw.DimProduct AS p
            ON f.product_key = p.product_key

        WHERE f.customer_key = c.customer_key
          AND p.category = Categories.category
    )
)

ORDER BY c.customer_name;
GO


------------------------------------------------------------
-- Q29. Consecutive sales dates by store
-- Gaps and islands
------------------------------------------------------------

WITH StoreDates AS
(
    SELECT DISTINCT
        f.store_key,
        d.full_date

    FROM dw.FactSales AS f
    JOIN dw.DimDate AS d
        ON f.date_key = d.date_key
),
NumberedDates AS
(
    SELECT
        store_key,
        full_date,

        DATEADD
        (
            DAY,
            -ROW_NUMBER() OVER
            (
                PARTITION BY store_key
                ORDER BY full_date
            ),
            full_date
        ) AS island_group

    FROM StoreDates
),
SalesIslands AS
(
    SELECT
        store_key,
        MIN(full_date) AS start_date,
        MAX(full_date) AS end_date,
        COUNT(*) AS consecutive_days

    FROM NumberedDates

    GROUP BY
        store_key,
        island_group
)
SELECT
    s.store_name,
    i.start_date,
    i.end_date,
    i.consecutive_days

FROM SalesIslands AS i
JOIN dw.DimStore AS s
    ON i.store_key = s.store_key

ORDER BY
    i.consecutive_days DESC,
    s.store_name;
GO


------------------------------------------------------------
-- Q30. Customers with above-average spending
------------------------------------------------------------

WITH CustomerSpending AS
(
    SELECT
        c.customer_key,
        c.customer_name,
        SUM(f.sales_amount) AS total_spending

    FROM dw.FactSales AS f
    JOIN dw.DimCustomer AS c
        ON f.customer_key = c.customer_key

    GROUP BY
        c.customer_key,
        c.customer_name
)
SELECT
    customer_key,
    customer_name,
    total_spending

FROM CustomerSpending

WHERE total_spending >
(
    SELECT AVG(total_spending)
    FROM CustomerSpending
)

ORDER BY total_spending DESC;
GO