/*
============================================================
Enterprise Retail Data Warehouse
File: 02_create_staging_tables.sql

Purpose:
Create staging tables that receive operational source data
before it is transformed into dimensions and fact tables.
============================================================
*/

USE EnterpriseRetailDW;
GO

------------------------------------------------------------
-- Customer staging
------------------------------------------------------------

CREATE TABLE stg.Customer
(
    customer_id INT NOT NULL,
    customer_name VARCHAR(100) NOT NULL,
    country VARCHAR(50) NOT NULL,
    city VARCHAR(50) NOT NULL,
    customer_segment VARCHAR(30) NOT NULL,
    registration_date DATE NOT NULL
);
GO

------------------------------------------------------------
-- Product staging
------------------------------------------------------------

CREATE TABLE stg.Product
(
    product_id INT NOT NULL,
    product_name VARCHAR(100) NOT NULL,
    brand VARCHAR(60) NOT NULL,
    category VARCHAR(60) NOT NULL,
    subcategory VARCHAR(60) NOT NULL,
    unit_cost DECIMAL(10,2) NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL
);
GO

------------------------------------------------------------
-- Store staging
------------------------------------------------------------

CREATE TABLE stg.Store
(
    store_id INT NOT NULL,
    store_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    region VARCHAR(50) NOT NULL,
    store_type VARCHAR(30) NOT NULL,
    opening_date DATE NOT NULL
);
GO

------------------------------------------------------------
-- Employee staging
------------------------------------------------------------

CREATE TABLE stg.Employee
(
    employee_id INT NOT NULL,
    employee_name VARCHAR(100) NOT NULL,
    job_title VARCHAR(50) NOT NULL,
    store_id INT NOT NULL,
    hire_date DATE NOT NULL
);
GO

------------------------------------------------------------
-- Promotion staging
------------------------------------------------------------

CREATE TABLE stg.Promotion
(
    promotion_id INT NOT NULL,
    promotion_name VARCHAR(100) NOT NULL,
    discount_percentage DECIMAL(5,2) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL
);
GO

------------------------------------------------------------
-- Sales staging
--
-- Grain:
-- One row represents one product line in one transaction.
------------------------------------------------------------

CREATE TABLE stg.Sales
(
    transaction_id VARCHAR(30) NOT NULL,
    sale_date DATE NOT NULL,
    customer_id INT NOT NULL,
    product_id INT NOT NULL,
    store_id INT NOT NULL,
    employee_id INT NOT NULL,
    promotion_id INT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    unit_cost DECIMAL(10,2) NOT NULL,
    discount_amount DECIMAL(10,2) NOT NULL
);
GO

------------------------------------------------------------
-- Returns staging
--
-- source_sales_key will initially reference a business-side
-- sales line identifier that we resolve during fact loading.
------------------------------------------------------------

CREATE TABLE stg.Returns
(
    return_id INT NOT NULL,
    return_date DATE NOT NULL,
    transaction_id VARCHAR(30) NOT NULL,
    customer_id INT NOT NULL,
    product_id INT NOT NULL,
    store_id INT NOT NULL,
    return_quantity INT NOT NULL,
    return_amount DECIMAL(12,2) NOT NULL,
    return_reason VARCHAR(100) NOT NULL
);
GO