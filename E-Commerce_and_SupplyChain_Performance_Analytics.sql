CREATE DATABASE ECommerce_BI_Analytics;

USE ECommerce_BI_Analytics;
GO


IF NOT EXISTS (
    SELECT 1
    FROM sys.schemas
    WHERE name = 'raw'
)
BEGIN
    EXEC('CREATE SCHEMA raw');
END;
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.schemas
    WHERE name = 'staging'
)
BEGIN
    EXEC('CREATE SCHEMA staging');
END;
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.schemas
    WHERE name = 'analytics'
)
BEGIN
    EXEC('CREATE SCHEMA analytics');
END;
GO

ALTER SCHEMA raw
TRANSFER dbo.DataCo_SupplyChain;
GO




SELECT
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'raw'
  AND TABLE_NAME = 'DataCo_SupplyChain'
ORDER BY ORDINAL_POSITION;



-- TOTAL ROW COUNT

SELECT COUNT(*) AS Total_Rows
FROM raw.DataCo_SupplyChain;


-- DUPLICATE ORDER ITEM CHECK

SELECT
    Order_Item_Id,
    COUNT(*) AS Duplicate_Count
FROM raw.DataCo_SupplyChain
GROUP BY Order_Item_Id
HAVING COUNT(*) > 1;


-- NULL CHECK FOR IMPORTANT BUSINESS COLUMNS

SELECT
    COUNT(*) AS Total_Rows,
    SUM(CASE WHEN Order_Id IS NULL THEN 1 ELSE 0 END) AS Null_Order_Id,
    SUM(CASE WHEN Customer_Id IS NULL THEN 1 ELSE 0 END) AS Null_Customer_Id,
    SUM(CASE WHEN Product_Card_Id IS NULL THEN 1 ELSE 0 END) AS Null_Product_Id,
    SUM(CASE WHEN Sales IS NULL THEN 1 ELSE 0 END) AS Null_Sales,
    SUM(CASE WHEN Order_Item_Quantity IS NULL THEN 1 ELSE 0 END) AS Null_Quantity,
    SUM(CASE WHEN order_date_DateOrders IS NULL THEN 1 ELSE 0 END) AS Null_Order_Date,
    SUM(CASE WHEN shipping_date_DateOrders IS NULL THEN 1 ELSE 0 END) AS Null_Shipping_Date,
    SUM(CASE WHEN Delivery_Status IS NULL THEN 1 ELSE 0 END) AS Null_Delivery_Status
FROM raw.DataCo_SupplyChain;


-- SHIPPING MODE DISTRIBUTION

SELECT
    Shipping_Mode,
    COUNT(*) AS Order_Items
FROM raw.DataCo_SupplyChain
GROUP BY Shipping_Mode
ORDER BY Order_Items DESC;


-- CUSTOMER SEGMENT DISTRIBUTION

SELECT
    Customer_Segment,
    COUNT(*) AS Order_Items
FROM raw.DataCo_SupplyChain
GROUP BY Customer_Segment
ORDER BY Order_Items DESC;


-- MARKET DISTRIBUTION

SELECT
    Market,
    COUNT(*) AS Order_Items
FROM raw.DataCo_SupplyChain
GROUP BY Market
ORDER BY Order_Items DESC;


-- DELIVERY STATUS DISTRIBUTION

SELECT
    Delivery_Status,
    COUNT(*) AS Order_Items
FROM raw.DataCo_SupplyChain
GROUP BY Delivery_Status
ORDER BY Order_Items DESC;


-- ORDER STATUS DISTRIBUTION

SELECT
    Order_Status,
    COUNT(*) AS Order_Items
FROM raw.DataCo_SupplyChain
GROUP BY Order_Status
ORDER BY Order_Items DESC;


-- SALES DATA QUALITY

SELECT
    MIN(Sales) AS Minimum_Sales,
    MAX(Sales) AS Maximum_Sales,
    AVG(Sales) AS Average_Sales,
    SUM(Sales) AS Total_Sales
FROM raw.DataCo_SupplyChain;


-- QUANTITY DATA QUALITY

SELECT
    MIN(Order_Item_Quantity) AS Minimum_Quantity,
    MAX(Order_Item_Quantity) AS Maximum_Quantity,
    AVG(Order_Item_Quantity) AS Average_Quantity
FROM raw.DataCo_SupplyChain;


-- SHIPPING DAYS DATA QUALITY

SELECT
    MIN(Days_for_shipping_real) AS Min_Actual_Shipping_Days,
    MAX(Days_for_shipping_real) AS Max_Actual_Shipping_Days,
    AVG(Days_for_shipping_real) AS Avg_Actual_Shipping_Days,
    MIN(Days_for_shipment_scheduled) AS Min_Scheduled_Shipping_Days,
    MAX(Days_for_shipment_scheduled) AS Max_Scheduled_Shipping_Days,
    AVG(Days_for_shipment_scheduled) AS Avg_Scheduled_Shipping_Days
FROM raw.DataCo_SupplyChain;


-- DATE RANGE

SELECT
    MIN(order_date_DateOrders) AS First_Order_Date,
    MAX(order_date_DateOrders) AS Last_Order_Date,
    MIN(shipping_date_DateOrders) AS First_Shipping_Date,
    MAX(shipping_date_DateOrders) AS Last_Shipping_Date
FROM raw.DataCo_SupplyChain;


-- CREATING CLEAN STAGING TABLE

IF OBJECT_ID('staging.DataCo_Cleaned', 'U') IS NOT NULL
    DROP TABLE staging.DataCo_Cleaned;


SELECT
    -- ORDER INFORMATION
    Order_Id,
    Order_Item_Id,
    Order_Status,
    Order_Region,
    Order_State,
    Order_City,
    Order_Country,
    Order_Zipcode,
    -- CUSTOMER INFORMATION
    Customer_Id,
    Customer_Segment,
    Customer_City,
    Customer_State,
    Customer_Country,
    -- PRODUCT INFORMATION
    Product_Card_Id,
    Product_Category_Id,
    Category_Id,
    Category_Name,
    Product_Name,
    Product_Price,
    Product_Status,
    -- ORGANIZATION
    Department_Id,
    Department_Name,
    Market,
    -- SALES
    Sales,
    Order_Item_Total,
    Order_Item_Quantity,
    Order_Item_Discount,
    Order_Item_Discount_Rate,
    Order_Item_Product_Price,
    Order_Item_Profit_Ratio,
    -- DELIVERY / SHIPPING
    Shipping_Mode,
    Delivery_Status,
    Late_delivery_risk,
    Days_for_shipping_real,
    Days_for_shipment_scheduled,
    -- DATES
    CAST(order_date_DateOrders AS DATE) AS Order_Date,
    CAST(shipping_date_DateOrders AS DATE) AS Shipping_Date,
    -- DERIVED DATE FIELDS
    YEAR(order_date_DateOrders) AS Order_Year,
    MONTH(order_date_DateOrders) AS Order_Month_Number,
    DATENAME(MONTH, order_date_DateOrders) AS Order_Month,
    -- DERIVED DELIVERY METRICS
    DATEDIFF(
        DAY,
        order_date_DateOrders,
        shipping_date_DateOrders
    ) AS Actual_Delivery_Days,
    CAST(Days_for_shipping_real AS INT)
        - CAST(Days_for_shipment_scheduled AS INT) AS Delivery_Variance_Days,
    -- DERIVED PROFIT
    Sales * Order_Item_Profit_Ratio AS Estimated_Item_Profit
INTO staging.DataCo_Cleaned
FROM raw.DataCo_SupplyChain;


SELECT COUNT(*) AS Staging_Rows
FROM staging.DataCo_Cleaned;


SELECT TOP 10
    Order_Id,
    Order_Date,
    Shipping_Date,
    Actual_Delivery_Days,
    Days_for_shipping_real,
    Days_for_shipment_scheduled,
    Delivery_Variance_Days,
    Estimated_Item_Profit
FROM staging.DataCo_Cleaned;


-- KPI Summary

SELECT
    COUNT(*) AS Total_Order_Items,
    COUNT(DISTINCT Order_Id) AS Total_Orders,
    COUNT(DISTINCT Customer_Id) AS Total_Customers,
    COUNT(DISTINCT Product_Card_Id) AS Total_Products,
    SUM(Order_Item_Quantity) AS Total_Units_Sold,
    SUM(Sales) AS Total_Sales,
    SUM(Estimated_Item_Profit) AS Total_Estimated_Profit,
    AVG(Sales) AS Average_Item_Sales,
    SUM(Sales) / NULLIF(COUNT(DISTINCT Order_Id), 0)
        AS Average_Order_Value,
    SUM(Estimated_Item_Profit) / NULLIF(SUM(Sales), 0) * 100
        AS Estimated_Profit_Margin_Percent
FROM staging.DataCo_Cleaned;


-- Monthly Sales Trend

SELECT
    Order_Year,
    Order_Month_Number,
    Order_Month,
    COUNT(DISTINCT Order_Id) AS Total_Orders,
    SUM(Order_Item_Quantity) AS Units_Sold,
    SUM(Sales) AS Total_Sales,
    SUM(Estimated_Item_Profit) AS Estimated_Profit
FROM staging.DataCo_Cleaned
GROUP BY
    Order_Year,
    Order_Month_Number,
    Order_Month
ORDER BY
    Order_Year,
    Order_Month_Number;


-- Sales by Market

SELECT
    Market,
    COUNT(DISTINCT Order_Id) AS Total_Orders,
    COUNT(DISTINCT Customer_Id) AS Total_Customers,
    SUM(Order_Item_Quantity) AS Units_Sold,
    SUM(Sales) AS Total_Sales,
    SUM(Estimated_Item_Profit) AS Estimated_Profit,
    SUM(Estimated_Item_Profit) / NULLIF(SUM(Sales), 0) * 100 AS Profit_Margin_Percent
FROM staging.DataCo_Cleaned
GROUP BY Market
ORDER BY Total_Sales DESC;


-- Sales by Customer Segment

SELECT
    Customer_Segment,
    COUNT(DISTINCT Customer_Id) AS Customers,
    COUNT(DISTINCT Order_Id) AS Orders,
    SUM(Order_Item_Quantity) AS Units_Sold,
    SUM(Sales) AS Total_Sales,
    SUM(Estimated_Item_Profit) AS Estimated_Profit
FROM staging.DataCo_Cleaned
GROUP BY Customer_Segment
ORDER BY Total_Sales DESC;



-- Slaes by Department

SELECT
    Department_Name,
    COUNT(DISTINCT Order_Id) AS Orders,
    SUM(Order_Item_Quantity) AS Units_Sold,
    SUM(Sales) AS Total_Sales,
    SUM(Estimated_Item_Profit) AS Estimated_Profit
FROM staging.DataCo_Cleaned
GROUP BY Department_Name
ORDER BY Total_Sales DESC;


-- Category Performance

SELECT
    Category_Name,
    COUNT(DISTINCT Order_Id) AS Orders,
    SUM(Order_Item_Quantity) AS Units_Sold,
    SUM(Sales) AS Total_Sales,
    SUM(Estimated_Item_Profit) AS Estimated_Profit,
    SUM(Estimated_Item_Profit) / NULLIF(SUM(Sales), 0) * 100 AS Profit_Margin_Percent
FROM staging.DataCo_Cleaned
GROUP BY Category_Name
ORDER BY Total_Sales DESC;


-- Top 10 Products by Sales

SELECT TOP 10
    Product_Name,
    Category_Name,
    COUNT(DISTINCT Order_Id) AS Orders,
    SUM(Order_Item_Quantity) AS Units_Sold,
    SUM(Sales) AS Total_Sales,
    SUM(Estimated_Item_Profit) AS Estimated_Profit
FROM staging.DataCo_Cleaned
GROUP BY
    Product_Name,
    Category_Name
ORDER BY Total_Sales DESC;


-- Top 10 Customers

WITH CustomerSales AS
(
    SELECT
        Customer_Id,
        Customer_Segment,
        COUNT(DISTINCT Order_Id) AS Total_Orders,
        SUM(Sales) AS Total_Sales,
        SUM(Estimated_Item_Profit) AS Estimated_Profit
    FROM staging.DataCo_Cleaned
    GROUP BY
        Customer_Id,
        Customer_Segment
),
RankedCustomers AS
(
    SELECT
        *,
        RANK() OVER (
            ORDER BY Total_Sales DESC
        ) AS Sales_Rank
    FROM CustomerSales
)
SELECT
    Customer_Id,
    Customer_Segment,
    Total_Orders,
    Total_Sales,
    Estimated_Profit,
    Sales_Rank
FROM RankedCustomers
WHERE Sales_Rank <= 10
ORDER BY Sales_Rank;

-- Shipping Mode Performance

SELECT
    Shipping_Mode,
    COUNT(DISTINCT Order_Id) AS Orders,
    SUM(Order_Item_Quantity) AS Units_Shipped,
    AVG(Actual_Delivery_Days) AS Avg_Delivery_Days,
    AVG(Days_for_shipment_scheduled) AS Avg_Scheduled_Days,
    AVG(Delivery_Variance_Days) AS Avg_Delivery_Variance,
    SUM(CASE
        WHEN Late_delivery_risk = 1 THEN 1
        ELSE 0
    END) AS Late_Risk_Items,
    SUM(Sales) AS Total_Sales
FROM staging.DataCo_Cleaned
GROUP BY Shipping_Mode
ORDER BY Avg_Delivery_Days;


-- Delivery Performance

SELECT
    Delivery_Status,
    COUNT(*) AS Order_Items,
    COUNT(DISTINCT Order_Id) AS Orders,
    AVG(Actual_Delivery_Days) AS Avg_Delivery_Days,
    AVG(Delivery_Variance_Days) AS Avg_Delivery_Variance,
    SUM(Sales) AS Total_Sales
FROM staging.DataCo_Cleaned
GROUP BY Delivery_Status
ORDER BY Order_Items DESC;


SELECT
    MIN(Order_Item_Profit_Ratio) AS Min_Profit_Ratio,
    MAX(Order_Item_Profit_Ratio) AS Max_Profit_Ratio,
    AVG(Order_Item_Profit_Ratio) AS Avg_Profit_Ratio,
    MIN(Sales) AS Min_Sales,
    MAX(Sales) AS Max_Sales
FROM staging.DataCo_Cleaned;


-- Sales and Order Distribution by Order Status

SELECT
    Order_Status,
    COUNT(*) AS Order_Items,
    COUNT(DISTINCT Order_Id) AS Orders,
    SUM(Sales) AS Total_Sales
FROM staging.DataCo_Cleaned
GROUP BY Order_Status
ORDER BY Total_Sales DESC;


-- Finding which markets have the highest late delivery rate

SELECT
    Market,
    COUNT(*) AS Order_Items,
    SUM(CASE WHEN Late_delivery_risk = 1 THEN 1 ELSE 0 END) AS Late_Items,
    SUM(CASE WHEN Late_delivery_risk = 1 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS Late_Delivery_Rate
FROM staging.DataCo_Cleaned
GROUP BY Market
ORDER BY Late_Delivery_Rate DESC;


-- Product having high sales but low profit

SELECT TOP 10
    Product_Name,
    Category_Name,
    SUM(Sales) AS Total_Sales,
    SUM(Estimated_Item_Profit) AS Estimated_Profit
FROM staging.DataCo_Cleaned
GROUP BY Product_Name, Category_Name
ORDER BY Total_Sales DESC;


-- High Sales Products with relatively low profit margin

SELECT TOP 10
    Product_Name,
    Category_Name,
    SUM(Sales) AS Total_Sales,
    SUM(Estimated_Item_Profit) AS Estimated_Profit,
    SUM(Estimated_Item_Profit) / NULLIF(SUM(Sales), 0) * 100 AS Profit_Margin
FROM staging.DataCo_Cleaned
GROUP BY Product_Name, Category_Name
HAVING SUM(Sales) > 500000
ORDER BY Profit_Margin ASC;


SELECT TOP 10
    c.Customer_Id,
    c.Customer_Segment,
    COUNT(DISTINCT s.Order_Id) AS Total_Orders,
    SUM(s.Sales) AS Total_Sales
FROM staging.DataCo_Cleaned s
INNER JOIN
(
    SELECT DISTINCT
        Customer_Id,
        Customer_Segment
    FROM staging.DataCo_Cleaned
) c
    ON s.Customer_Id = c.Customer_Id
GROUP BY
    c.Customer_Id,
    c.Customer_Segment
ORDER BY Total_Sales DESC;


GO
CREATE OR ALTER VIEW analytics.vw_Executive_KPI
AS
SELECT
    COUNT(*) AS Total_Order_Items,
    COUNT(DISTINCT Order_Id) AS Total_Orders,
    COUNT(DISTINCT Customer_Id) AS Total_Customers,
    COUNT(DISTINCT Product_Card_Id) AS Total_Products,
    SUM(Order_Item_Quantity) AS Total_Units_Sold,
    SUM(Sales) AS Total_Sales,
    SUM(Estimated_Item_Profit) AS Total_Estimated_Profit,
    SUM(Sales) / NULLIF(COUNT(DISTINCT Order_Id), 0) AS Average_Order_Value,
    SUM(Estimated_Item_Profit) / NULLIF(SUM(Sales), 0) * 100 AS Profit_Margin
FROM staging.DataCo_Cleaned;


SELECT *
FROM analytics.vw_Executive_KPI;


-- view for monthly sales

GO
CREATE OR ALTER VIEW analytics.vw_Monthly_Sales
AS
SELECT
    Order_Year,
    Order_Month_Number,
    Order_Month,
    COUNT(DISTINCT Order_Id) AS Total_Orders,
    SUM(Order_Item_Quantity) AS Units_Sold,
    SUM(Sales) AS Total_Sales,
    SUM(Estimated_Item_Profit) AS Estimated_Profit
FROM staging.DataCo_Cleaned
GROUP BY
    Order_Year,
    Order_Month_Number,
    Order_Month;


-- Creating Market Performance View

GO
CREATE OR ALTER VIEW analytics.vw_Market_Performance
AS
SELECT
    Market,
    COUNT(DISTINCT Order_Id) AS Total_Orders,
    COUNT(DISTINCT Customer_Id) AS Total_Customers,
    SUM(Order_Item_Quantity) AS Units_Sold,
    SUM(Sales) AS Total_Sales,
    SUM(Estimated_Item_Profit) AS Estimated_Profit,
    SUM(Estimated_Item_Profit)
        / NULLIF(SUM(Sales), 0) * 100 AS Profit_Margin
FROM staging.DataCo_Cleaned
GROUP BY Market;


-- Creating Customer Performance View

GO
CREATE OR ALTER VIEW analytics.vw_Customer_Performance
AS
SELECT
    Customer_Id,
    Customer_Segment,
    COUNT(DISTINCT Order_Id) AS Total_Orders,
    SUM(Order_Item_Quantity) AS Units_Sold,
    SUM(Sales) AS Total_Sales,
    SUM(Estimated_Item_Profit) AS Estimated_Profit
FROM staging.DataCo_Cleaned
GROUP BY
    Customer_Id,
    Customer_Segment;


-- Creating Product Performance View

GO
CREATE OR ALTER VIEW analytics.vw_Product_Performance
AS
SELECT
    Product_Card_Id,
    Product_Name,
    Category_Name,
    COUNT(DISTINCT Order_Id) AS Total_Orders,
    SUM(Order_Item_Quantity) AS Units_Sold,
    SUM(Sales) AS Total_Sales,
    SUM(Estimated_Item_Profit) AS Estimated_Profit,
    SUM(Estimated_Item_Profit)
        / NULLIF(SUM(Sales), 0) * 100 AS Profit_Margin
FROM staging.DataCo_Cleaned
GROUP BY
    Product_Card_Id,
    Product_Name,
    Category_Name;



-- Creating Shipping Performance View

GO
CREATE OR ALTER VIEW analytics.vw_Shipping_Performance
AS
SELECT
    Shipping_Mode,
    COUNT(DISTINCT Order_Id) AS Total_Orders,
    SUM(Order_Item_Quantity) AS Units_Shipped,
    AVG(Days_for_shipping_real) AS Avg_Shipping_Days,
    AVG(Days_for_shipment_scheduled) AS Avg_Scheduled_Days,
    AVG(Delivery_Variance_Days) AS Avg_Delivery_Variance,
    SUM(CASE
        WHEN Late_delivery_risk = 1 THEN 1
        ELSE 0
    END) AS Late_Risk_Items,
    SUM(Sales) AS Total_Sales
FROM staging.DataCo_Cleaned
GROUP BY Shipping_Mode;


-- Creating Delivery Performance View

GO
CREATE OR ALTER VIEW analytics.vw_Delivery_Performance
AS
SELECT
    Delivery_Status,
    COUNT(*) AS Order_Items,
    COUNT(DISTINCT Order_Id) AS Total_Orders,
    AVG(Days_for_shipping_real) AS Avg_Shipping_Days,
    AVG(Delivery_Variance_Days) AS Avg_Delivery_Variance,
    SUM(Sales) AS Total_Sales
FROM staging.DataCo_Cleaned
GROUP BY Delivery_Status;