-- Retail Sales Analytics: Module 3
-- Run this while connected to the retail_analytics database.

CREATE SCHEMA IF NOT EXISTS analytics;

CREATE TABLE IF NOT EXISTS analytics.retail_sales
(
    row_id BIGINT PRIMARY KEY,

    order_id VARCHAR(30) NOT NULL,
    order_date DATE NOT NULL,
    ship_date DATE NOT NULL,
    ship_mode VARCHAR(50),

    customer_id VARCHAR(30) NOT NULL,
    customer_name VARCHAR(150),
    segment VARCHAR(50),

    country VARCHAR(100),
    city VARCHAR(100),
    state VARCHAR(100),
    postal_code VARCHAR(20),
    region VARCHAR(50),

    product_id VARCHAR(50) NOT NULL,
    category VARCHAR(100),
    sub_category VARCHAR(100),
    product_name TEXT,

    sales NUMERIC(14, 4),
    quantity INTEGER,
    discount NUMERIC(7, 4),
    profit NUMERIC(14, 4),

    shipping_days INTEGER
);

-- Confirm the table exists.
SELECT table_schema, table_name
FROM information_schema.tables
WHERE table_schema = 'analytics'
  AND table_name = 'retail_sales';