-- Module 6: Reusable business KPI views
-- Run while connected to the retail_analytics database.

-- 1. Overall business KPI snapshot.
-- AOV is calculated by totaling each order's line items first.
CREATE OR REPLACE VIEW analytics.vw_module6_overview AS
WITH order_totals AS (
    SELECT
        order_id,
        SUM(sales) AS order_sales
    FROM analytics.retail_sales
    GROUP BY order_id
)
SELECT
    SUM(rs.sales) AS total_sales,
    SUM(rs.profit) AS total_profit,
    100.0 * SUM(rs.profit) / NULLIF(SUM(rs.sales), 0)
        AS profit_margin_percent,
    COUNT(DISTINCT rs.order_id) AS total_orders,
    COUNT(DISTINCT rs.customer_id) AS total_customers,
    SUM(rs.quantity) AS units_sold,
    AVG(rs.discount) * 100 AS average_discount_percent,
    (SELECT AVG(order_sales) FROM order_totals) AS average_order_value
FROM analytics.retail_sales AS rs;


-- 2. Monthly KPIs and growth versus the previous calendar month.
-- A date series includes months with no transactions as zero-sales months.
CREATE OR REPLACE VIEW analytics.vw_module6_monthly_kpis AS
WITH date_bounds AS (
    SELECT
        DATE_TRUNC('month', MIN(order_date))::date AS first_month,
        DATE_TRUNC('month', MAX(order_date))::date AS last_month
    FROM analytics.retail_sales
),
month_series AS (
    SELECT generate_series(
        first_month,
        last_month,
        INTERVAL '1 month'
    )::date AS sales_month
    FROM date_bounds
    WHERE first_month IS NOT NULL
),
monthly_totals AS (
    SELECT
        DATE_TRUNC('month', order_date)::date AS sales_month,
        SUM(sales) AS total_sales,
        SUM(profit) AS total_profit,
        COUNT(DISTINCT order_id) AS total_orders,
        SUM(quantity) AS units_sold,
        AVG(discount) * 100 AS average_discount_percent
    FROM analytics.retail_sales
    GROUP BY DATE_TRUNC('month', order_date)::date
),
filled_months AS (
    SELECT
        ms.sales_month,
        COALESCE(mt.total_sales, 0) AS total_sales,
        COALESCE(mt.total_profit, 0) AS total_profit,
        COALESCE(mt.total_orders, 0) AS total_orders,
        COALESCE(mt.units_sold, 0) AS units_sold,
        mt.average_discount_percent
    FROM month_series AS ms
    LEFT JOIN monthly_totals AS mt USING (sales_month)
),
with_previous_month AS (
    SELECT
        *,
        LAG(total_sales) OVER (ORDER BY sales_month) AS previous_month_sales
    FROM filled_months
)
SELECT
    sales_month,
    total_sales,
    total_profit,
    100.0 * total_profit / NULLIF(total_sales, 0)
        AS profit_margin_percent,
    total_orders,
    units_sold,
    average_discount_percent,
    previous_month_sales,
    total_sales - previous_month_sales AS sales_change,
    100.0 * (total_sales - previous_month_sales)
        / NULLIF(previous_month_sales, 0) AS sales_growth_percent
FROM with_previous_month;


-- 3. Product performance and ranking.
CREATE OR REPLACE VIEW analytics.vw_module6_product_kpis AS
WITH product_totals AS (
    SELECT
        product_id,
        product_name,
        category,
        sub_category,
        SUM(sales) AS total_sales,
        SUM(profit) AS total_profit,
        SUM(quantity) AS units_sold,
        COUNT(DISTINCT order_id) AS orders,
        AVG(discount) * 100 AS average_discount_percent
    FROM analytics.retail_sales
    GROUP BY product_id, product_name, category, sub_category
)
SELECT
    *,
    100.0 * total_profit / NULLIF(total_sales, 0)
        AS profit_margin_percent,
    RANK() OVER (ORDER BY total_sales DESC) AS sales_rank,
    RANK() OVER (ORDER BY total_profit DESC) AS profit_rank
FROM product_totals;


-- 4. Regional performance.
CREATE OR REPLACE VIEW analytics.vw_module6_region_kpis AS
SELECT
    region,
    COUNT(DISTINCT state) AS states,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,
    SUM(quantity) AS units_sold,
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit,
    100.0 * SUM(profit) / NULLIF(SUM(sales), 0)
        AS profit_margin_percent
FROM analytics.retail_sales
GROUP BY region;


-- 5. Customer segment performance.
CREATE OR REPLACE VIEW analytics.vw_module6_segment_kpis AS
SELECT
    segment,
    COUNT(DISTINCT customer_id) AS total_customers,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(quantity) AS units_sold,
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit,
    100.0 * SUM(profit) / NULLIF(SUM(sales), 0)
        AS profit_margin_percent,
    AVG(discount) * 100 AS average_discount_percent
FROM analytics.retail_sales
GROUP BY segment;


-- 6. Customer purchasing and contribution.
CREATE OR REPLACE VIEW analytics.vw_module6_customer_kpis AS
SELECT
    customer_id,
    MAX(customer_name) AS customer_name,
    MAX(segment) AS segment,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(quantity) AS units_sold,
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit,
    100.0 * SUM(profit) / NULLIF(SUM(sales), 0)
        AS profit_margin_percent
FROM analytics.retail_sales
GROUP BY customer_id;


-- Confirm the views exist.
SELECT table_name
FROM information_schema.views
WHERE table_schema = 'analytics'
  AND table_name LIKE 'vw_module6_%'
ORDER BY table_name;


-- Preview the overall KPI view.
SELECT
    ROUND(total_sales, 2) AS total_sales,
    ROUND(total_profit, 2) AS total_profit,
    ROUND(profit_margin_percent, 2) AS profit_margin_percent,
    total_orders,
    total_customers,
    units_sold,
    ROUND(average_discount_percent, 2) AS average_discount_percent,
    ROUND(average_order_value, 2) AS average_order_value
FROM analytics.vw_module6_overview;