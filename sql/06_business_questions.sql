-- Module 4: Answering the project's business questions


-- 1. Which categories generate the most revenue and profit?
SELECT
    category,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(
        100.0 * SUM(profit) / NULLIF(SUM(sales), 0),
        2
    ) AS profit_margin_percent
FROM analytics.retail_sales
GROUP BY category
ORDER BY total_sales DESC;


-- 2. Which subcategories have a total loss?
SELECT
    category,
    sub_category,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM analytics.retail_sales
GROUP BY category, sub_category
HAVING SUM(profit) < 0
ORDER BY total_profit;


-- 3. Which products have high sales but low or negative profit?
WITH product_results AS (
    SELECT
        product_id,
        product_name,
        category,
        sub_category,
        SUM(sales) AS total_sales,
        SUM(profit) AS total_profit
    FROM analytics.retail_sales
    GROUP BY product_id, product_name, category, sub_category
)
SELECT
    product_id,
    product_name,
    category,
    sub_category,
    ROUND(total_sales, 2) AS total_sales,
    ROUND(total_profit, 2) AS total_profit
FROM product_results
WHERE total_sales >= 1000
  AND total_profit <= 0
ORDER BY total_sales DESC;


-- 4. Which states have the highest and lowest profit?
SELECT
    state,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    COUNT(DISTINCT order_id) AS total_orders
FROM analytics.retail_sales
GROUP BY state
ORDER BY total_profit;


-- 5. How do customer segments compare?
SELECT
    segment,
    COUNT(DISTINCT customer_id) AS customers,
    COUNT(DISTINCT order_id) AS orders,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND(
        100.0 * SUM(profit) / NULLIF(SUM(sales), 0),
        2
    ) AS profit_margin_percent
FROM analytics.retail_sales
GROUP BY segment
ORDER BY total_sales DESC;


-- 6. What is the relationship between discount and profit by category?
SELECT
    category,
    ROUND(AVG(discount) * 100, 2) AS average_discount_percent,
    ROUND(AVG(profit), 2) AS average_line_profit,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM analytics.retail_sales
GROUP BY category
ORDER BY average_discount_percent DESC;


-- 7. Which months have the highest sales?
SELECT
    EXTRACT(MONTH FROM order_date)::int AS month_number,
    TO_CHAR(order_date, 'Month') AS month_name,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM analytics.retail_sales
GROUP BY
    EXTRACT(MONTH FROM order_date)::int,
    TO_CHAR(order_date, 'Month')
ORDER BY total_sales DESC;


-- 8. How do yearly and monthly sales change?
WITH monthly_sales AS (
    SELECT
        DATE_TRUNC('month', order_date)::date AS sales_month,
        SUM(sales) AS total_sales
    FROM analytics.retail_sales
    GROUP BY DATE_TRUNC('month', order_date)::date
)
SELECT
    sales_month,
    ROUND(total_sales, 2) AS total_sales,
    ROUND(
        100.0 * (
            total_sales
            - LAG(total_sales) OVER (ORDER BY sales_month)
        )
        / NULLIF(
            LAG(total_sales) OVER (ORDER BY sales_month),
            0
        ),
        2
    ) AS month_over_month_growth_percent
FROM monthly_sales
ORDER BY sales_month;


-- 9. Which customers generate the most profit?
SELECT
    customer_id,
    customer_name,
    segment,
    COUNT(DISTINCT order_id) AS order_count,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit
FROM analytics.retail_sales
GROUP BY customer_id, customer_name, segment
ORDER BY total_profit DESC
LIMIT 20;