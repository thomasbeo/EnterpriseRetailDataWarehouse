/*
============================================================
Enterprise Retail Data Warehouse
File: 03_create_dimensions.sql

Purpose:
Create warehouse dimension tables with surrogate keys.
============================================================
*/

USE EnterpriseRetailDW;
GO

CREATE TABLE dw.DimDate
(
    date_key INT NOT NULL
        CONSTRAINT PK_DimDate PRIMARY KEY,

    full_date DATE NOT NULL
        CONSTRAINT UQ_DimDate_FullDate UNIQUE,

    day_number INT NOT NULL,
    day_name VARCHAR(20) NOT NULL,
    month_number INT NOT NULL,
    month_name VARCHAR(20) NOT NULL,
    quarter_number INT NOT NULL,
    year_number INT NOT NULL,
    is_weekend BIT NOT NULL,

    CONSTRAINT CK_DimDate_Month
        CHECK (month_number BETWEEN 1 AND 12),

    CONSTRAINT CK_DimDate_Quarter
        CHECK (quarter_number BETWEEN 1 AND 4)
);
GO

CREATE TABLE dw.DimCustomer
(
    customer_key INT IDENTITY(1,1)
        CONSTRAINT PK_DimCustomer PRIMARY KEY,

    customer_id INT NOT NULL,
    customer_name VARCHAR(100) NOT NULL,
    country VARCHAR(50) NOT NULL,
    city VARCHAR(50) NOT NULL,
    customer_segment VARCHAR(30) NOT NULL,
    registration_date DATE NOT NULL,

    CONSTRAINT UQ_DimCustomer_BusinessKey
        UNIQUE (customer_id),

    CONSTRAINT CK_DimCustomer_Segment
        CHECK (
            customer_segment IN
            (
                'Consumer',
                'Corporate',
                'Small Business'
            )
        )
);
GO

CREATE TABLE dw.DimProduct
(
    product_key INT IDENTITY(1,1)
        CONSTRAINT PK_DimProduct PRIMARY KEY,

    product_id INT NOT NULL,
    product_name VARCHAR(100) NOT NULL,
    brand VARCHAR(60) NOT NULL,
    category VARCHAR(60) NOT NULL,
    subcategory VARCHAR(60) NOT NULL,
    unit_cost DECIMAL(10,2) NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,

    CONSTRAINT UQ_DimProduct_BusinessKey
        UNIQUE (product_id),

    CONSTRAINT CK_DimProduct_Cost
        CHECK (unit_cost >= 0),

    CONSTRAINT CK_DimProduct_Price
        CHECK (unit_price >= 0),

    CONSTRAINT CK_DimProduct_Margin
        CHECK (unit_price >= unit_cost)
);
GO

CREATE TABLE dw.DimStore
(
    store_key INT IDENTITY(1,1)
        CONSTRAINT PK_DimStore PRIMARY KEY,

    store_id INT NOT NULL,
    store_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    region VARCHAR(50) NOT NULL,
    store_type VARCHAR(30) NOT NULL,
    opening_date DATE NOT NULL,

    CONSTRAINT UQ_DimStore_BusinessKey
        UNIQUE (store_id),

    CONSTRAINT CK_DimStore_Type
        CHECK (
            store_type IN
            (
                'Urban',
                'Suburban',
                'Outlet',
                'Flagship'
            )
        )
);
GO

CREATE TABLE dw.DimEmployee
(
    employee_key INT IDENTITY(1,1)
        CONSTRAINT PK_DimEmployee PRIMARY KEY,

    employee_id INT NOT NULL,
    employee_name VARCHAR(100) NOT NULL,
    job_title VARCHAR(50) NOT NULL,
    store_id INT NOT NULL,
    hire_date DATE NOT NULL,

    CONSTRAINT UQ_DimEmployee_BusinessKey
        UNIQUE (employee_id)
);
GO

CREATE TABLE dw.DimPromotion
(
    promotion_key INT IDENTITY(1,1)
        CONSTRAINT PK_DimPromotion PRIMARY KEY,

    promotion_id INT NOT NULL,
    promotion_name VARCHAR(100) NOT NULL,
    discount_percentage DECIMAL(5,2) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,

    CONSTRAINT UQ_DimPromotion_BusinessKey
        UNIQUE (promotion_id),

    CONSTRAINT CK_DimPromotion_Discount
        CHECK (
            discount_percentage BETWEEN 0 AND 100
        ),

    CONSTRAINT CK_DimPromotion_Dates
        CHECK (end_date >= start_date)
);
GO