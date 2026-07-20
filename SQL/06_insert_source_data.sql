/*
============================================================
Enterprise Retail Data Warehouse
File: 06_insert_source_data.sql

Purpose:
Populate the staging layer with deterministic synthetic retail
source data.

The dataset is synthetic and contains no real customer data.
============================================================
*/

USE EnterpriseRetailDW;
GO

------------------------------------------------------------
-- Reset staging tables
------------------------------------------------------------

TRUNCATE TABLE stg.Returns;
TRUNCATE TABLE stg.Sales;
TRUNCATE TABLE stg.Promotion;
TRUNCATE TABLE stg.Employee;
TRUNCATE TABLE stg.Store;
TRUNCATE TABLE stg.Product;
TRUNCATE TABLE stg.Customer;
GO

------------------------------------------------------------
-- Customers
------------------------------------------------------------

INSERT INTO stg.Customer
(
    customer_id,
    customer_name,
    country,
    city,
    customer_segment,
    registration_date
)
VALUES
(1,  'Alice Johnson',      'Greece',  'Athens',       'Consumer',       '2023-01-15'),
(2,  'George Papadopoulos','Greece',  'Patras',       'Consumer',       '2023-02-10'),
(3,  'Anna Schmidt',       'Germany', 'Berlin',       'Corporate',      '2023-03-05'),
(4,  'Marco Rossi',        'Italy',   'Rome',         'Small Business', '2023-04-12'),
(5,  'Sophie Martin',      'France',  'Paris',        'Consumer',       '2023-05-18'),
(6,  'Carlos Garcia',      'Spain',   'Madrid',       'Corporate',      '2023-06-20'),
(7,  'Emma Wilson',        'UK',      'London',       'Consumer',       '2023-07-08'),
(8,  'Lucas Muller',       'Germany', 'Munich',       'Small Business', '2023-08-14'),
(9,  'Olivia Smith',       'Canada',  'Toronto',      'Corporate',      '2023-09-01'),
(10, 'Nikos Konstantinou', 'Greece',  'Thessaloniki', 'Consumer',       '2023-10-11'),
(11, 'Maria Rossi',        'Italy',   'Milan',        'Consumer',       '2023-11-03'),
(12, 'Daniel Brown',       'USA',     'Chicago',      'Corporate',      '2023-12-17'),
(13, 'Laura Dubois',       'France',  'Lyon',         'Small Business', '2024-01-09'),
(14, 'Peter Taylor',       'UK',      'Manchester',   'Consumer',       '2024-02-21'),
(15, 'Isabella Lopez',     'Spain',   'Barcelona',    'Corporate',      '2024-03-16'),
(16, 'Thomas Anderson',    'USA',     'Boston',       'Consumer',       '2024-04-07'),
(17, 'Eva Fischer',        'Germany', 'Hamburg',      'Small Business', '2024-05-19'),
(18, 'Andreas Nikolaou',   'Cyprus',  'Nicosia',      'Corporate',      '2024-06-25'),
(19, 'Emily Davis',        'Canada',  'Vancouver',    'Consumer',       '2024-07-13'),
(20, 'Giovanni Bianchi',   'Italy',   'Naples',       'Small Business', '2024-08-29');
GO

------------------------------------------------------------
-- Products
------------------------------------------------------------

INSERT INTO stg.Product
(
    product_id,
    product_name,
    brand,
    category,
    subcategory,
    unit_cost,
    unit_price
)
VALUES
(1,  'Laptop Pro 15',        'TechCore',    'Electronics', 'Computers',       720.00, 1099.00),
(2,  'Laptop Air 13',        'TechCore',    'Electronics', 'Computers',       540.00,  799.00),
(3,  'Smartphone X',         'NovaMobile',  'Electronics', 'Phones',          410.00,  699.00),
(4,  'Wireless Headphones',  'SoundPeak',   'Electronics', 'Audio',            75.00,  149.00),
(5,  'Smart Watch',          'NovaMobile',  'Electronics', 'Wearables',       120.00,  249.00),
(6,  'Office Chair',         'WorkSpace',   'Furniture',   'Office',          110.00,  229.00),
(7,  'Standing Desk',        'WorkSpace',   'Furniture',   'Office',          240.00,  449.00),
(8,  'Dining Table',         'HomeCraft',   'Furniture',   'Dining',          300.00,  599.00),
(9,  'Bookshelf',            'HomeCraft',   'Furniture',   'Storage',          95.00,  189.00),
(10, 'Coffee Maker',         'KitchenPro',  'Appliances',  'Kitchen',          65.00,  139.00),
(11, 'Air Fryer',            'KitchenPro',  'Appliances',  'Kitchen',          80.00,  169.00),
(12, 'Vacuum Cleaner',       'CleanHome',   'Appliances',  'Cleaning',        130.00,  279.00),
(13, 'Running Shoes',        'ActiveStep',  'Sports',      'Footwear',         45.00,  109.00),
(14, 'Yoga Mat',             'ActiveStep',  'Sports',      'Fitness',          18.00,   49.00),
(15, 'Mountain Bike',        'TrailMaster', 'Sports',      'Cycling',         310.00,  649.00),
(16, 'Winter Jacket',        'UrbanWear',   'Clothing',    'Outerwear',        70.00,  159.00),
(17, 'Casual Shirt',         'UrbanWear',   'Clothing',    'Tops',             24.00,   59.00),
(18, 'Travel Backpack',      'Voyager',     'Accessories', 'Bags',             38.00,   89.00),
(19, 'Leather Wallet',       'Voyager',     'Accessories', 'Wallets',          20.00,   55.00),
(20, 'Digital Camera',       'VisionPro',   'Electronics', 'Photography',     330.00,  579.00);
GO

------------------------------------------------------------
-- Stores
------------------------------------------------------------

INSERT INTO stg.Store
(
    store_id,
    store_name,
    city,
    region,
    store_type,
    opening_date
)
VALUES
(1, 'Athens Central Store',      'Athens',       'Southern Europe', 'Flagship', '2018-03-15'),
(2, 'Thessaloniki Retail Hub',   'Thessaloniki', 'Southern Europe', 'Urban',    '2019-05-20'),
(3, 'Berlin City Store',         'Berlin',       'Central Europe',  'Urban',    '2020-02-10'),
(4, 'Paris Outlet Center',       'Paris',        'Western Europe',  'Outlet',   '2021-06-01'),
(5, 'Milan Suburban Store',      'Milan',        'Southern Europe', 'Suburban', '2022-09-12');
GO

------------------------------------------------------------
-- Employees
-- Two employees per store
------------------------------------------------------------

INSERT INTO stg.Employee
(
    employee_id,
    employee_name,
    job_title,
    store_id,
    hire_date
)
VALUES
(1,  'John Smith',       'Store Manager',       1, '2018-03-01'),
(2,  'Maria Jones',      'Sales Associate',     1, '2020-04-15'),
(3,  'Nick Brown',       'Store Manager',       2, '2019-05-01'),
(4,  'Elena Georgiou',   'Sales Associate',     2, '2021-02-18'),
(5,  'Hans Becker',      'Store Manager',       3, '2020-01-15'),
(6,  'Clara Wagner',     'Sales Associate',     3, '2022-03-10'),
(7,  'Pierre Laurent',   'Store Manager',       4, '2021-05-15'),
(8,  'Camille Bernard',  'Sales Associate',     4, '2022-08-22'),
(9,  'Luca Romano',      'Store Manager',       5, '2022-09-01'),
(10, 'Giulia Conti',     'Sales Associate',     5, '2023-01-12');
GO

------------------------------------------------------------
-- Promotions
------------------------------------------------------------

INSERT INTO stg.Promotion
(
    promotion_id,
    promotion_name,
    discount_percentage,
    start_date,
    end_date
)
VALUES
(1, 'Winter Sale',       10.00, '2025-01-01', '2025-02-28'),
(2, 'Spring Promotion',  15.00, '2025-03-01', '2025-05-31'),
(3, 'Summer Deals',      12.50, '2025-06-01', '2025-08-31'),
(4, 'Autumn Campaign',    8.00, '2025-09-01', '2025-10-31'),
(5, 'Holiday Sale',      20.00, '2025-11-01', '2025-12-31');
GO

------------------------------------------------------------
-- Generate 600 deterministic sales lines
--
-- 200 transactions
-- 3 product lines per transaction
------------------------------------------------------------

;WITH Numbers AS
(
    SELECT TOP (600)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects AS a
    CROSS JOIN sys.all_objects AS b
),
DerivedValues AS
(
    SELECT
        n,
        ((n - 1) / 3) + 1 AS transaction_number,
        ((n - 1) % 3) + 1 AS sales_line_number,
        DATEADD(
            DAY,
            (n * 7) % 365,
            CONVERT(DATE, '2025-01-01')
        ) AS sale_date,
        ((n * 7 - 1) % 20) + 1 AS customer_id,
        ((n * 11 - 1) % 20) + 1 AS product_id,
        ((n * 3 - 1) % 5) + 1 AS store_id,
        ((n - 1) % 5) + 1 AS quantity,
        CASE
            WHEN n % 4 = 0
                THEN ((n - 1) % 5) + 1
            ELSE NULL
        END AS promotion_id
    FROM Numbers
)
INSERT INTO stg.Sales
(
    transaction_id,
    sales_line_number,
    sale_date,
    customer_id,
    product_id,
    store_id,
    employee_id,
    promotion_id,
    quantity,
    unit_price,
    unit_cost,
    discount_amount
)
SELECT
    CONCAT(
        'TX',
        RIGHT(
            '000000' + CAST(d.transaction_number AS VARCHAR(6)),
            6
        )
    ),
    d.sales_line_number,
    d.sale_date,
    d.customer_id,
    d.product_id,
    d.store_id,

    ((d.store_id - 1) * 2)
        + CASE WHEN d.n % 2 = 0 THEN 2 ELSE 1 END,

    d.promotion_id,
    d.quantity,
    p.unit_price,
    p.unit_cost,

    CAST(
        ROUND(
            d.quantity
            * p.unit_price
            * COALESCE(pr.discount_percentage, 0)
            / 100.0,
            2
        )
        AS DECIMAL(10,2)
    )
FROM DerivedValues AS d
JOIN stg.Product AS p
    ON d.product_id = p.product_id
LEFT JOIN stg.Promotion AS pr
    ON d.promotion_id = pr.promotion_id;
GO

------------------------------------------------------------
-- Generate one return for every twelfth sales line
------------------------------------------------------------

;WITH ReturnCandidates AS
(
    SELECT
        ROW_NUMBER() OVER
        (
            ORDER BY transaction_id, sales_line_number
        ) AS return_id,

        transaction_id,
        sales_line_number,
        sale_date,
        customer_id,
        product_id,
        store_id,
        quantity,
        unit_price,
        discount_amount,

        ROW_NUMBER() OVER
        (
            ORDER BY transaction_id, sales_line_number
        ) AS sequence_number
    FROM stg.Sales
),
SelectedReturns AS
(
    SELECT *
    FROM ReturnCandidates
    WHERE sequence_number % 12 = 0
)
INSERT INTO stg.Returns
(
    return_id,
    return_date,
    transaction_id,
    sales_line_number,
    customer_id,
    product_id,
    store_id,
    return_quantity,
    return_amount,
    return_reason
)
SELECT
    ROW_NUMBER() OVER
    (
        ORDER BY transaction_id, sales_line_number
    ),
    DATEADD(
        DAY,
        5 + (sequence_number % 20),
        sale_date
    ),
    transaction_id,
    sales_line_number,
    customer_id,
    product_id,
    store_id,
    1,

    CAST(
        ROUND(
            unit_price
            - (discount_amount / NULLIF(quantity, 0)),
            2
        )
        AS DECIMAL(12,2)
    ),

    CASE sequence_number % 6
        WHEN 0 THEN 'Damaged'
        WHEN 1 THEN 'Defective'
        WHEN 2 THEN 'Wrong Item'
        WHEN 3 THEN 'Customer Changed Mind'
        WHEN 4 THEN 'Late Delivery'
        ELSE 'Other'
    END
FROM SelectedReturns;
GO

------------------------------------------------------------
-- Staging validation
------------------------------------------------------------

SELECT 'Customer' AS staging_table, COUNT(*) AS row_count
FROM stg.Customer

UNION ALL
SELECT 'Product', COUNT(*) FROM stg.Product

UNION ALL
SELECT 'Store', COUNT(*) FROM stg.Store

UNION ALL
SELECT 'Employee', COUNT(*) FROM stg.Employee

UNION ALL
SELECT 'Promotion', COUNT(*) FROM stg.Promotion

UNION ALL
SELECT 'Sales', COUNT(*) FROM stg.Sales

UNION ALL
SELECT 'Returns', COUNT(*) FROM stg.Returns;
GO