# E-Commerce Sales & Supply Chain Performance Analytics – SQL Server

## Project Overview

**What I Achieved**

Developed an end-to-end SQL-based analytics solution to evaluate e-commerce sales, customer, product, market, shipping, and delivery performance using the DataCo SMART Supply Chain dataset.

Organized raw data into structured analytical layers and created seven reusable SQL views to generate business insights and support data-driven decision-making.

**Measurable Impact**

- Analyzed **180,519 order-item records** across **65,752 orders**.
- Evaluated business performance across **20,652 customers**, **118 products**, and five markets.
- Identified **36.78M in total sales value** and **4.42M in estimated profit**.
- Calculated an average order value of **559.45** and estimated profit margin of **12.01%**.
- Identified Europe as the market with the highest late-delivery risk at approximately **55.21%**.
- Created **7 reusable SQL views** for business performance reporting and future Power BI integration.

**How I Achieved It**

- Imported and organized the dataset in Microsoft SQL Server using `raw`, `staging`, and `analytics` schemas.
- Performed data profiling, validation, cleaning, and transformation.
- Created calculated fields such as order year, order month, delivery variance, and estimated item profit.
- Used SQL queries, joins, CTEs, subqueries, aggregate functions, CASE statements, and window functions for business analysis.
- Developed seven analytical views to organize KPIs and business performance metrics.

---

## Business Context

E-commerce businesses generate large amounts of data related to orders, customers, products, sales, shipping, and deliveries.

Without proper analysis, it becomes difficult to understand sales performance, identify profitable products, evaluate customer contributions, and recognize potential delivery challenges.

The objective of this project was to transform raw supply chain data into meaningful business insights and help stakeholders:

- Monitor overall sales and estimated profitability.
- Identify high-performing markets, products, and customer segments.
- Understand shipping and delivery performance.
- Identify markets with higher late-delivery risk.
- Support better sales, inventory, and operational planning.

## Solution

An SQL-based business analytics solution built using **180,519 order-item records** from the DataCo SMART Supply Chain dataset.

The analysis covers seven business areas:

1. Executive KPI Analysis
2. Monthly Sales Analysis
3. Market Performance Analysis
4. Customer Performance Analysis
5. Product Performance Analysis
6. Shipping Performance Analysis
7. Delivery Performance Analysis

## Key KPIs and Business Metrics

| Metric | Result |
|---|---:|
| Total Order Items | 180,519 |
| Total Orders | 65,752 |
| Total Customers | 20,652 |
| Total Products | 118 |
| Units Sold | 384,079 |
| Total Sales Value | 36.78M |
| Estimated Profit | 4.42M |
| Average Order Value | 559.45 |
| Estimated Profit Margin | 12.01% |

*Note: The dataset currency is unspecified. Estimated profit is calculated using Sales × Order Item Profit Ratio and should not be interpreted as verified net profit.*

---

## Key Insights Generated

### 1. Market Performance

- Analyzed sales, orders, customers, and estimated profitability across five markets.
- Identified Europe as having the highest late-delivery risk at approximately **55.21%**.
- This highlights a potential operational concern requiring further investigation.

**Business Recommendation:** Review shipping performance, carrier operations, scheduled shipping durations, and delivery patterns across European markets.

### 2. Customer Performance

- Analyzed customer purchasing behavior across Consumer, Corporate, and Home Office segments.
- Identified Consumer as the largest customer segment.
- Evaluated sales, order volumes, and estimated profit contributions across segments.

**Business Recommendation:** Develop segment-specific marketing and customer retention strategies based on purchasing patterns and sales contribution.

### 3. Product Performance and Profitability

- Evaluated product-level sales, units sold, estimated profit, and profit margins.
- Identified products generating high sales but relatively lower estimated profit margins.
- Demonstrated why sales revenue alone is not sufficient to evaluate product performance.

**Business Recommendation:** Review pricing, discounting, and product-level profitability to identify opportunities to improve estimated margins.

### 4. Shipping Performance

- Compared shipping modes based on order volume and recorded shipping duration.
- Identified Standard Class as the highest-volume shipping mode, with **107,752 order-item records**.
- Analyzed delivery variance to understand differences between recorded and scheduled shipping durations.

**Business Recommendation:** Monitor shipping duration and delivery variance across shipping modes to identify potential operational inefficiencies.

### 5. Delivery Performance

- Analyzed delivery statuses and late-delivery risk indicators.
- Identified **98,977 order-item records** classified as Late delivery.
- Evaluated delivery patterns across markets and shipping operations.

**Business Recommendation:** Investigate markets and shipping patterns associated with late deliveries and prioritize operational improvements.

### 6. Monthly Sales Performance

- Analyzed monthly sales, order volumes, units sold, and estimated profit.
- Examined changes in business performance over time.
- Created monthly analytical outputs to support trend monitoring.

**Business Recommendation:** Use historical sales trends to support demand planning, inventory preparation, and marketing activities.

*Note: These recommendations are potential business actions derived from historical data, not changes already implemented.*

---

## Database Architecture

Organized the database into three schemas:

| Schema | Purpose |
|---|---|
| `raw` | Stores the original imported dataset |
| `staging` | Stores cleaned and transformed analytical data |
| `analytics` | Contains reusable business analysis views |

## Analytical SQL Views

Created seven reusable SQL views:

| SQL View | Purpose |
|---|---|
| `vw_Executive_KPI` | Overall business performance metrics |
| `vw_Monthly_Sales` | Monthly sales and order trends |
| `vw_Market_Performance` | Market-level sales and profitability |
| `vw_Customer_Performance` | Customer and segment analysis |
| `vw_Product_Performance` | Product sales and estimated profitability |
| `vw_Shipping_Performance` | Shipping mode and duration analysis |
| `vw_Delivery_Performance` | Delivery status and performance analysis |

## SQL Concepts Applied

- Data Cleaning and Transformation
- SELECT, WHERE, GROUP BY, ORDER BY
- Aggregate Functions (SUM, COUNT, AVG, MIN, MAX)
- DISTINCT
- JOINs
- CASE Statements
- Subqueries
- Common Table Expressions (CTEs)
- Window Functions (RANK)
- Calculated Fields
- SQL Views

## Tech Stack

- Microsoft SQL Server
- SQL Server Management Studio (SSMS)
- SQL

## Dataset

This project uses the DataCo SMART Supply Chain Dataset.

The complete dataset can be downloaded from Kaggle:

[Download DataCo SMART Supply Chain Dataset](https://www.kaggle.com/datasets/shashwatwork/dataco-smart-supply-chain-for-big-data-analysis)

Note: The dataset is not included in this repository due to its file size.

## Future Enhancement

Develop an interactive Power BI dashboard using the analytical SQL views to visualize executive KPIs, monthly sales trends, customer and product performance, and shipping and delivery insights.

## Project Outcome

Successfully transformed raw e-commerce supply chain data into a structured SQL analytics solution, generated measurable business insights, and developed reusable analytical views to support business reporting and decision-making.

## Author

Vemu Lakshmi Anuhya
