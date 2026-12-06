# Methodology

## Workflow

1. Preserve the original CSV in `data/raw/`.
2. Inspect data types, missing values, duplicates, and distributions in
   `notebooks/01_Data_Inspection.ipynb`.
3. Clean a working copy and save the processed data to
   `data/cleaned/superstore_cleaned.csv`.
4. Record cleaning decisions and data quality outputs under `reports/`.
5. Analyze the cleaned data in
   `notebooks/03_Exploratory_Data_Analysis.ipynb`.
6. Use PostgreSQL scripts in `sql/` for validation, KPI queries, and business
   questions.
7. Build a Power BI model and dashboard from the cleaned data or PostgreSQL.
8. Compare dashboard totals with the EDA summary before sharing results.

## Cleaning rules

- Standardize column names and trim text fields.
- Parse order and ship dates and convert measures to numeric types.
- Preserve valid negative profits and missing postal codes.
- Remove exact duplicate rows only when identified as duplicates.
- Flag outliers for review; do not discard them automatically.
- Calculate shipping duration from ship date and order date.

## KPI definitions

- Total sales: sum of transaction-line sales.
- Total profit: sum of transaction-line profit.
- Profit margin: total profit divided by total sales.
- Total orders: distinct order IDs.
- Average order value: average of per-order sales totals.
- Units sold: sum of quantity.
- Average discount: mean transaction-line discount.

## Caveats

The data is historical and descriptive. Associations between discount and
profit do not demonstrate causation. Results depend on the dataset's scope,
cleaning decisions, and metric definitions.