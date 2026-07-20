# Enterprise Retail Data Warehouse & Business Intelligence Solution

> End-to-End SQL Server Data Warehouse, ETL Pipeline and Power BI Analytics Platform

![Architecture](Screenshots/12_project_architecture.png.png)

---

## Project Overview

This project demonstrates the complete development of an enterprise retail analytics platform following modern Data Warehouse principles.

The solution integrates operational retail data into a centralized SQL Server Data Warehouse using a multi-layer architecture consisting of:

- Staging Layer
- Dimensional Data Warehouse
- ETL Processing
- Business Intelligence
- Power BI Dashboards

The implementation follows the Kimball dimensional modeling methodology using a Star Schema and demonstrates SQL development, ETL design, performance optimization, analytical querying, and executive reporting.

---

# Business Problem

Retail companies collect large volumes of operational data from multiple business processes.

Without a centralized analytical database it becomes difficult to answer questions such as:

- Which products generate the highest revenue?
- Which stores are the most profitable?
- Which customer segments purchase the most?
- Which promotions are effective?
- How are monthly sales evolving?
- What is the return rate by product category?

This project addresses these challenges by implementing an analytical Data Warehouse.

---

# Solution Architecture

The solution follows the classic enterprise BI architecture.

```
Operational Data
        │
        ▼
 Staging Layer (stg)
        │
        ▼
 ETL Processing
        │
        ▼
Data Warehouse (dw)
        │
        ▼
Business Views
        │
        ▼
Power BI Dashboards
```

---

# Star Schema

The warehouse consists of:

### Fact Tables

- FactSales
- FactReturns

### Dimension Tables

- DimCustomer
- DimProduct
- DimStore
- DimEmployee
- DimPromotion
- DimDate

The dimensional model enables fast aggregation and simplified analytical reporting.

---

# Technologies

| Technology | Purpose |
|------------|---------|
| SQL Server | Database |
| T-SQL | ETL & Analytics |
| SSMS | Development |
| Power BI Desktop | Dashboards |
| Git | Version Control |
| GitHub | Portfolio |
| DrawSQL | Star Schema Design |

---

# Project Structure

```
EnterpriseRetailDataWarehouse
│
├── SQL
│
├── Screenshots
│
├── Schema
│
├── Documentation
│
├── PowerBI
│      RetailExecutiveDashboard.pbix
│
├── README.md
│
└── .gitignore
```

---

# ETL Pipeline

The ETL process performs:

- Loading operational data into staging tables
- Data cleansing
- Dimension loading
- Fact loading
- Warehouse validation

---

# Power BI Dashboards

The project contains three interactive dashboards.

## Executive Dashboard

Provides executive KPIs including

- Total Revenue
- Gross Profit
- Gross Margin
- Units Sold
- Transactions
- Returns

---

## Customer Analytics

Analyzes

- Customer Segments
- Customer Countries
- Customer Registrations
- Top Customers

---

## Store Performance

Analyzes

- Revenue by Store
- Revenue by Region
- Revenue by Promotion
- Product Performance
- Returns

---

# Performance Optimization

Performance tuning includes:

- Nonclustered Indexes
- Query Optimization
- Execution Plan Analysis
- SET STATISTICS IO
- SET STATISTICS TIME

---

# Business Insights

Example analyses include:

- Revenue by Region
- Revenue by Category
- Monthly Revenue Trends
- Product Profitability
- Customer Segmentation
- Return Analysis

---

# Skills Demonstrated

- SQL Server Development
- Data Warehouse Design
- Star Schema Modeling
- ETL Development
- T-SQL Programming
- Performance Tuning
- Business Intelligence
- Power BI
- Analytical SQL
- Data Modeling

---

# Screenshots

## Architecture

![Architecture](Screenshots/12_project_architecture.png)

---

## Star Schema

![Schema](Schema/star_schema.png)

---

## Executive Dashboard

![Dashboard](Screenshots/09_dashboard_executive.png)

---

## Customer Dashboard

![Customer](Screenshots/10_customer_dashboard.png)

---

## Store Dashboard

![Store](Screenshots/11_store_performance_dashboard.png)

---

# Future Improvements

Possible future enhancements include:

- SQL Server Integration Services (SSIS)
- Incremental ETL
- Slowly Changing Dimensions
- Azure SQL Database
- Azure Data Factory
- Azure Synapse Analytics
- Microsoft Fabric
- Power BI Service Deployment

---

# Author

Thomas Beopoulos

Electrical & Computer Engineer

University of Patras

GitHub:

https://github.com/thomasbeo
