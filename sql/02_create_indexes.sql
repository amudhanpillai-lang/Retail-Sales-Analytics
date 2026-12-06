-- Index fields used often for filtering and grouping.
CREATE INDEX IF NOT EXISTS idx_retail_sales_order_date
    ON analytics.retail_sales (order_date);

CREATE INDEX IF NOT EXISTS idx_retail_sales_order_id
    ON analytics.retail_sales (order_id);

CREATE INDEX IF NOT EXISTS idx_retail_sales_customer_id
    ON analytics.retail_sales (customer_id);

CREATE INDEX IF NOT EXISTS idx_retail_sales_product_id
    ON analytics.retail_sales (product_id);

CREATE INDEX IF NOT EXISTS idx_retail_sales_category
    ON analytics.retail_sales (category);

CREATE INDEX IF NOT EXISTS idx_retail_sales_region
    ON analytics.retail_sales (region);

-- Confirm the indexes exist.
SELECT indexname, indexdef
FROM pg_indexes
WHERE schemaname = 'analytics'
  AND tablename = 'retail_sales'
ORDER BY indexname;