# Power BI dashboard build notes

## Data model

Load the cleaned `data/cleaned/superstore_cleaned.csv` or connect to
`analytics.retail_sales` in PostgreSQL.

Create the `DimDate` table from `DateTable.dax`, mark its Date column as the
date table, then relate `DimDate[Date]` to `retail_sales[order_date]` with a
one-to-many, single-direction relationship.

Create measures from `measures.dax`. Set currency and percentage formats.

## Report pages

1. Executive Overview: KPI cards for sales, profit, margin, orders, customers,
   and units; monthly sales trend; sales by category and region.
2. Sales Trends: monthly sales and profit, YoY and MoM change, year and date
   slicers.
3. Product Performance: category/subcategory sales and profit; ranked products;
   highlight loss-making products.
4. Regional Performance: sales and margin by region/state; region slicer.
5. Customer Analysis: sales and profit by segment and customer; customer and
   segment slicers.

Add date, region, category, and segment slicers where they help answer the
page's questions. Save the report as `Retail_Sales_Dashboard.pbix` in this
folder and export review screenshots to `reports/Dashboard_Screenshots/`.