/*
============================================================
Enterprise Retail Data Warehouse
File: 04_create_fact_tables.sql

Purpose:
Create sales and returns fact tables.
============================================================
*/

USE EnterpriseRetailDW;
GO

CREATE TABLE dw.FactSales
(
    sales_key BIGINT IDENTITY(1,1)
        CONSTRAINT PK_FactSales PRIMARY KEY,

    date_key INT NOT NULL,
    customer_key INT NOT NULL,
    product_key INT NOT NULL,
    store_key INT NOT NULL,
    employee_key INT NOT NULL,
    promotion_key INT NULL,

    transaction_id VARCHAR(30) NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    unit_cost DECIMAL(10,2) NOT NULL,
    discount_amount DECIMAL(10,2) NOT NULL,
    sales_amount DECIMAL(12,2) NOT NULL,
    cost_amount DECIMAL(12,2) NOT NULL,
    profit_amount DECIMAL(12,2) NOT NULL,

    CONSTRAINT FK_FactSales_Date
        FOREIGN KEY (date_key)
        REFERENCES dw.DimDate(date_key),

    CONSTRAINT FK_FactSales_Customer
        FOREIGN KEY (customer_key)
        REFERENCES dw.DimCustomer(customer_key),

    CONSTRAINT FK_FactSales_Product
        FOREIGN KEY (product_key)
        REFERENCES dw.DimProduct(product_key),

    CONSTRAINT FK_FactSales_Store
        FOREIGN KEY (store_key)
        REFERENCES dw.DimStore(store_key),

    CONSTRAINT FK_FactSales_Employee
        FOREIGN KEY (employee_key)
        REFERENCES dw.DimEmployee(employee_key),

    CONSTRAINT FK_FactSales_Promotion
        FOREIGN KEY (promotion_key)
        REFERENCES dw.DimPromotion(promotion_key),

    CONSTRAINT CK_FactSales_Quantity
        CHECK (quantity > 0),

    CONSTRAINT CK_FactSales_UnitPrice
        CHECK (unit_price >= 0),

    CONSTRAINT CK_FactSales_UnitCost
        CHECK (unit_cost >= 0),

    CONSTRAINT CK_FactSales_Discount
        CHECK (discount_amount >= 0),

    CONSTRAINT CK_FactSales_SalesAmount
        CHECK (sales_amount >= 0),

    CONSTRAINT CK_FactSales_CostAmount
        CHECK (cost_amount >= 0)
);
GO

CREATE TABLE dw.FactReturns
(
    return_key BIGINT IDENTITY(1,1)
        CONSTRAINT PK_FactReturns PRIMARY KEY,

    date_key INT NOT NULL,
    customer_key INT NOT NULL,
    product_key INT NOT NULL,
    store_key INT NOT NULL,
    sales_key BIGINT NOT NULL,

    return_quantity INT NOT NULL,
    return_amount DECIMAL(12,2) NOT NULL,
    return_reason VARCHAR(100) NOT NULL,

    CONSTRAINT FK_FactReturns_Date
        FOREIGN KEY (date_key)
        REFERENCES dw.DimDate(date_key),

    CONSTRAINT FK_FactReturns_Customer
        FOREIGN KEY (customer_key)
        REFERENCES dw.DimCustomer(customer_key),

    CONSTRAINT FK_FactReturns_Product
        FOREIGN KEY (product_key)
        REFERENCES dw.DimProduct(product_key),

    CONSTRAINT FK_FactReturns_Store
        FOREIGN KEY (store_key)
        REFERENCES dw.DimStore(store_key),

    CONSTRAINT FK_FactReturns_Sales
        FOREIGN KEY (sales_key)
        REFERENCES dw.FactSales(sales_key),

    CONSTRAINT CK_FactReturns_Quantity
        CHECK (return_quantity > 0),

    CONSTRAINT CK_FactReturns_Amount
        CHECK (return_amount >= 0),

    CONSTRAINT CK_FactReturns_Reason
        CHECK (
            return_reason IN
            (
                'Damaged',
                'Defective',
                'Wrong Item',
                'Customer Changed Mind',
                'Late Delivery',
                'Other'
            )
        )
);
GO