-- Module 4: Business KPI queries

-- 1. Overall KPIs.
SELECT
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(
        100.0 * SUM(profit) / NULLIF(SUM(sales), 0),
        2
    ) AS profit_margin_percent,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,
    SUM(quantity) AS units_sold,
    ROUND(AVG(discount) * 100, 2) AS average_discount_percent
FROM analytics.retail_sales;


-- 2. Average order value.
-- First calculate each order's total, then average those totals.
WITH order_totals AS (
    SELECT
        order_id,
        SUM(sales) AS order_sales
    FROM analytics.retail_sales
    GROUP BY order_id
)
SELECT
    COUNT(*) AS total_orders,
    ROUND(AVG(order_sales), 2) AS average_order_value,
    ROUND(MIN(order_sales), 2) AS smallest_order_value,
    ROUND(MAX(order_sales), 2) AS largest_order_value
FROM order_totals;


-- 3. KPIs by year.
SELECT
    EXTRACT(YEAR FROM order_date)::int AS sales_year,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(
        100.0 * SUM(profit) / NULLIF(SUM(sales), 0),
        2
    ) AS profit_margin_percent,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(quantity) AS units_sold
FROM analytics.retail_sales
GROUP BY EXTRACT(YEAR FROM order_date)::int
ORDER BY sales_year;


-- 4. KPIs by category and subcategory.
SELECT
    category,
    sub_category,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(
        100.0 * SUM(profit) / NULLIF(SUM(sales), 0),
        2
    ) AS profit_margin_percent,
    SUM(quantity) AS units_sold
FROM analytics.retail_sales
GROUP BY category, sub_category
ORDER BY total_sales DESC;


-- 5. Monthly sales and profit KPIs.
SELECT
    DATE_TRUNC('month', order_date)::date AS sales_month,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(quantity) AS units_sold
FROM analytics.retail_sales
GROUP BY DATE_TRUNC('month', order_date)::date
ORDER BY sales_month;