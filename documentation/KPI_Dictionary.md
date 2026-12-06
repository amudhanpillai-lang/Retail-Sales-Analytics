# KPI Dictionary

| KPI | Definition | Business question |
|---|---|---|
| Total sales | Sum of sales across transaction lines | How much sales revenue did the business record? |
| Total profit | Sum of profit across transaction lines | How much profit or loss did the business record? |
| Profit margin | Total profit divided by total sales, multiplied by 100 | What share of sales remained as profit? |
| Total orders | Count of distinct order IDs | How many orders were placed? |
| Average order value | Average of each order's summed sales | How much sales did an order generate on average? |
| Total customers | Count of distinct customer IDs | How many customers purchased? |
| Units sold | Sum of quantity | How many units were sold? |
| Average discount | Average discount across transaction lines, multiplied by 100 | What discount was applied on average per line? |
| Sales growth | Current month's sales change versus the previous calendar month's sales, as a percentage | Are sales increasing or decreasing month over month? |
| Product performance | Product sales, profit, units, and rankings | Which products contribute the most sales or profit? |
| Regional performance | Regional orders, customers, sales, profit, and margin | Which regions perform best or need review? |
| Segment performance | Segment-level customer, order, sales, profit, and discount measures | Which customer segment contributes most? |

## Counting rules

- Each row represents one product line in an order.
- `COUNT(*)` counts transaction lines, not orders.
- Count orders using `COUNT(DISTINCT order_id)`.
- Calculate average order value from per-order totals, not from transaction-line sales.
- Profit margin is calculated as total profit divided by total sales, not as the average of line-level margins.
- Discounts are stored as proportions, such as `0.20` for 20%. Multiply by 100 for display.
- A zero-sales period has no defined profit margin; the SQL returns NULL for that measure.
- Monthly sales growth is undefined when the previous month's sales are zero; the SQL returns NULL.
- Discount comparisons describe patterns in this dataset. They do not establish that discounts caused a change in profit.