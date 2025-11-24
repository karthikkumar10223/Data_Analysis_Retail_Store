-- Database Setup and Data Inspection
--------------------------------------------------------------------------------

-- Recommended: Drop database if it exists to ensure a clean run
-- DROP DATABASE IF EXISTS retail_sales; 

CREATE DATABASE retail_sales;
USE retail_sales;

-- Assuming you have already loaded your data into a table named 'retail_sales_dataset'

-- Data type correction (as you specified in your last command)
-- NOTE: This line requires your 'Date' column to be in a standard format (e.g., 'YYYY-MM-DD')
-- before alteration, or it may fail.
ALTER TABLE retail_sales_dataset MODIFY `Date` DATE;

SELECT * FROM retail_sales_dataset;


-- Analytical Queries
--------------------------------------------------------------------------------

#1. Category-wise Total Sales:
SELECT
    `Product Category`,
    SUM(`Total Amount`) AS Total_Sales
FROM
    retail_sales_dataset
GROUP BY
    `Product Category`
ORDER BY
    Total_Sales DESC;


#2. Monthly Sales Trend (Including MoM Growth Rate):
WITH MonthlySales AS (
    -- Subquery to calculate monthly totals first
    SELECT
        DATE_FORMAT(`Date`, '%Y-%m') AS Month,
        SUM(`Total Amount`) AS Monthly_Sales
    FROM
        retail_sales_dataset
    GROUP BY
        Month
)
SELECT
    Month,
    Monthly_Sales,
    -- Get the sales from the previous month using LAG()
    LAG(Monthly_Sales, 1) OVER (ORDER BY Month) AS Previous_Month_Sales,
    
    -- Calculate MoM Growth: (Current Sales - Previous Sales) / Previous Sales
    -- NULLIF prevents division by zero in the first month
    (Monthly_Sales - LAG(Monthly_Sales, 1) OVER (ORDER BY Month)) /
     NULLIF(LAG(Monthly_Sales, 1) OVER (ORDER BY Month), 0) AS MoM_Growth_Rate
FROM
    MonthlySales
ORDER BY
    Month;


#3. Top 10 Customers by Spending:
SELECT
    `Customer ID`,
    SUM(`Total Amount`) AS Total_Spent
FROM
    retail_sales_dataset
GROUP BY
    `Customer ID`
ORDER BY
    Total_Spent DESC
LIMIT 10;


#4. Orders and Sales by Gender:
SELECT
    `Gender`,
    COUNT(*) AS Total_Orders,
    SUM(`Total Amount`) AS Total_Sales
FROM
    retail_sales_dataset
GROUP BY
    `Gender`;


#5. Age Group-wise Sales (Below/Above 40 years):
SELECT
    CASE 
        WHEN `Age` < 40 THEN 'Below 40' 
        ELSE '40 and Above' 
    END AS Age_Group,
    SUM(`Total Amount`) AS Total_Sales
FROM
    retail_sales_dataset
GROUP BY
    Age_Group;


#6. Category-wise Average Price per Unit:
SELECT
    `Product Category`,
    AVG(`Price per Unit`) AS Avg_Price
FROM
    retail_sales_dataset
GROUP BY
    `Product Category`;


#7 Total Orders per Month:
SELECT
    DATE_FORMAT(`Date`, '%Y-%m') AS Month,
    COUNT(`Transaction ID`) AS Orders
FROM
    retail_sales_dataset
GROUP BY
    Month
ORDER BY
    Month;


#8. Best Selling Product Category (by Quantity):
SELECT
    `Product Category`,
    SUM(`Quantity`) AS Total_Quantity
FROM
    retail_sales_dataset
GROUP BY
    `Product Category`
ORDER BY
    Total_Quantity DESC;


#9. Sales Trend by Year:
SELECT
    YEAR(`Date`) AS Year,
    SUM(`Total Amount`) AS Yearly_Sales
FROM
    retail_sales_dataset
GROUP BY
    Year
ORDER BY
    Year;