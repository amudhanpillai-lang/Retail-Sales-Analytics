-- Module 4: Basic SQL analysis
-- Run this while connected to retail_analytics.

-- 1. Preview a few transaction lines.
SELECT *
FROM analytics.retail_sales
ORDER BY row_id
LIMIT 10;


-- 2. Check the date range and number of transaction lines.
SELECT
    COUNT(*) AS transaction_lines,
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date,
    MIN(ship_date) AS first_ship_date,
    MAX(ship_date) AS last_ship_date
FROM analytics.retail_sales;


-- 3. Count distinct orders and customers.
SELECT
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers
FROM analytics.retail_sales;


-- 4. Find orders placed in 2017.
-- The upper date is exclusive, so this includes all of December 31.
SELECT
    order_id,
    order_date,
    customer_name,
    product_name,
    sales,
    profit
FROM analytics.retail_sales
WHERE order_date >= DATE '2017-01-01'
  AND order_date <  DATE '2018-01-01'
ORDER BY order_date, order_id
LIMIT 50;


-- 5. Show the 20 highest-sales transaction lines.
SELECT
    order_id,
    order_date,
    product_name,
    category,
    sales,
    profit
FROM analytics.retail_sales
ORDER BY sales DESC NULLS LAST
LIMIT 20;


-- 6. List the product categories and regions in the data.
SELECT DISTINCT category
FROM analytics.retail_sales
ORDER BY category;

SELECT DISTINCT region
FROM analytics.retail_sales
ORDER BY region;


-- 7. Sales and profit by product category.
SELECT
    category,
    COUNT(*) AS transaction_lines,
    SUM(quantity) AS units_sold,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM analytics.retail_sales
GROUP BY category
ORDER BY total_sales DESC;


-- 8. Regions with more than $100,000 in sales.
-- HAVING filters groups after aggregation.
SELECT
    region,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM analytics.retail_sales
GROUP BY region
HAVING SUM(sales) > 100000
ORDER BY total_sales DESC;


-- 9. Average shipping duration by ship mode.
SELECT
    ship_mode,
    ROUND(AVG(shipping_days), 2) AS average_shipping_days,
    COUNT(*) AS transaction_lines
FROM analytics.retail_sales
GROUP BY ship_mode
ORDER BY average_shipping_days;