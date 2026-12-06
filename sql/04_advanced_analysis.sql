-- Module 4: Advanced SQL analysis

-- 1. Classify transaction lines by profit.
SELECT
    order_id,
    product_name,
    sales,
    profit,
    CASE
        WHEN profit < 0 THEN 'Loss'
        WHEN profit = 0 THEN 'Break-even'
        WHEN profit > 0 THEN 'Profitable'
        ELSE 'Missing profit'
    END AS profit_status
FROM analytics.retail_sales
ORDER BY profit ASC NULLS LAST
LIMIT 50;


-- 2. Monthly sales, profit, and month-over-month sales change.
WITH monthly_results AS (
    SELECT
        DATE_TRUNC('month', order_date)::date AS sales_month,
        SUM(sales) AS monthly_sales,
        SUM(profit) AS monthly_profit
    FROM analytics.retail_sales
    GROUP BY DATE_TRUNC('month', order_date)::date
),
with_previous_month AS (
    SELECT
        sales_month,
        monthly_sales,
        monthly_profit,
        LAG(monthly_sales) OVER (ORDER BY sales_month) AS previous_month_sales
    FROM monthly_results
)
SELECT
    sales_month,
    ROUND(monthly_sales, 2) AS monthly_sales,
    ROUND(monthly_profit, 2) AS monthly_profit,
    ROUND(
        monthly_sales - previous_month_sales,
        2
    ) AS sales_change_from_previous_month,
    ROUND(
        100.0 * (monthly_sales - previous_month_sales)
        / NULLIF(previous_month_sales, 0),
        2
    ) AS sales_change_percent
FROM with_previous_month
ORDER BY sales_month;


-- 3. Rank products by total sales within their category.
WITH product_results AS (
    SELECT
        category,
        product_id,
        product_name,
        SUM(sales) AS total_sales,
        SUM(profit) AS total_profit
    FROM analytics.retail_sales
    GROUP BY category, product_id, product_name
)
SELECT
    category,
    product_id,
    product_name,
    ROUND(total_sales, 2) AS total_sales,
    ROUND(total_profit, 2) AS total_profit,
    RANK() OVER (
        PARTITION BY category
        ORDER BY total_sales DESC
    ) AS sales_rank_in_category
FROM product_results
ORDER BY category, sales_rank_in_category
LIMIT 100;


-- 4. Compare discount levels with average sales and profit.
SELECT
    CASE
        WHEN discount = 0 THEN 'No discount'
        WHEN discount <= 0.10 THEN 'Up to 10%'
        WHEN discount <= 0.20 THEN '10% to 20%'
        WHEN discount <= 0.30 THEN '20% to 30%'
        ELSE 'Above 30%'
    END AS discount_band,
    COUNT(*) AS transaction_lines,
    ROUND(AVG(discount) * 100, 2) AS average_discount_percent,
    ROUND(AVG(sales), 2) AS average_line_sales,
    ROUND(AVG(profit), 2) AS average_line_profit,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM analytics.retail_sales
GROUP BY
    CASE
        WHEN discount = 0 THEN 'No discount'
        WHEN discount <= 0.10 THEN 'Up to 10%'
        WHEN discount <= 0.20 THEN '10% to 20%'
        WHEN discount <= 0.30 THEN '20% to 30%'
        ELSE 'Above 30%'
    END
ORDER BY MIN(discount);


-- 5. Yearly sales and year-over-year change.
WITH yearly_results AS (
    SELECT
        EXTRACT(YEAR FROM order_date)::int AS sales_year,
        SUM(sales) AS yearly_sales,
        SUM(profit) AS yearly_profit
    FROM analytics.retail_sales
    GROUP BY EXTRACT(YEAR FROM order_date)::int
),
with_previous_year AS (
    SELECT
        sales_year,
        yearly_sales,
        yearly_profit,
        LAG(yearly_sales) OVER (ORDER BY sales_year) AS previous_year_sales
    FROM yearly_results
)
SELECT
    sales_year,
    ROUND(yearly_sales, 2) AS yearly_sales,
    ROUND(yearly_profit, 2) AS yearly_profit,
    ROUND(
        100.0 * (yearly_sales - previous_year_sales)
        / NULLIF(previous_year_sales, 0),
        2
    ) AS sales_growth_percent
FROM with_previous_year
ORDER BY sales_year;


-- 6. Rank regions by profit.
WITH region_results AS (
    SELECT
        region,
        SUM(sales) AS total_sales,
        SUM(profit) AS total_profit
    FROM analytics.retail_sales
    GROUP BY region
)
SELECT
    region,
    ROUND(total_sales, 2) AS total_sales,
    ROUND(total_profit, 2) AS total_profit,
    RANK() OVER (ORDER BY total_profit DESC) AS profit_rank
FROM region_results
ORDER BY profit_rank;


-- 7. Customer sales and profit.
-- First aggregate each customer's transaction lines.
WITH customer_results AS (
    SELECT
        customer_id,
        customer_name,
        segment,
        COUNT(DISTINCT order_id) AS order_count,
        SUM(sales) AS total_sales,
        SUM(profit) AS total_profit
    FROM analytics.retail_sales
    GROUP BY customer_id, customer_name, segment
)
SELECT
    customer_id,
    customer_name,
    segment,
    order_count,
    ROUND(total_sales, 2) AS total_sales,
    ROUND(total_profit, 2) AS total_profit,
    RANK() OVER (ORDER BY total_sales DESC) AS customer_sales_rank
FROM customer_results
ORDER BY customer_sales_rank
LIMIT 20;