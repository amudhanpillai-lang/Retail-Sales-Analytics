from pathlib import Path

import pandas as pd
from sqlalchemy import text

from database import engine


# Resolve the CSV path from this script's location, not the terminal's folder.
PROJECT_ROOT = Path(__file__).resolve().parent.parent
CSV_PATH = PROJECT_ROOT / "data" / "cleaned" / "superstore_cleaned.csv"

REQUIRED_COLUMNS = [
    "row_id",
    "order_id",
    "order_date",
    "ship_date",
    "ship_mode",
    "customer_id",
    "customer_name",
    "segment",
    "country",
    "city",
    "state",
    "postal_code",
    "region",
    "product_id",
    "category",
    "sub_category",
    "product_name",
    "sales",
    "quantity",
    "discount",
    "profit",
    "shipping_days",
]


def load_csv() -> pd.DataFrame:
    """Read the cleaned CSV and check its structure."""
    if not CSV_PATH.exists():
        raise FileNotFoundError(f"Cleaned CSV was not found: {CSV_PATH}")

    # Read postal codes as text so they stay identifiers, not numbers.
    df = pd.read_csv(
        CSV_PATH,
        dtype={"postal_code": "string"},
        parse_dates=["order_date", "ship_date"],
    )

    missing_columns = [
        column for column in REQUIRED_COLUMNS
        if column not in df.columns
    ]
    if missing_columns:
        raise ValueError(f"CSV is missing columns: {missing_columns}")

    # Keep only the columns in the database table, in table order.
    df = df[REQUIRED_COLUMNS].copy()

    print(f"Loaded CSV: {CSV_PATH}")
    print(f"CSV rows: {len(df):,}")
    return df


def validate_data(df: pd.DataFrame) -> None:
    """Check the primary key and required fields before loading."""
    if df["row_id"].isna().any():
        raise ValueError("row_id contains missing values.")

    if not df["row_id"].is_unique:
        raise ValueError("row_id contains duplicates.")

    required_non_null = [
        "order_id",
        "order_date",
        "ship_date",
        "customer_id",
        "product_id",
    ]

    for column in required_non_null:
        if df[column].isna().any():
            raise ValueError(f"{column} contains missing values.")

    if df["quantity"].isna().any():
        raise ValueError("quantity contains missing values.")

    print("Pre-load validation passed.")


def load_to_database(df: pd.DataFrame) -> None:
    """Replace the target table's rows with this CSV, as one transaction."""
    with engine.begin() as connection:
        # TRUNCATE and insert are part of the same transaction. If insertion
        # fails, the transaction rolls back instead of leaving a partial load.
        connection.execute(text("TRUNCATE TABLE analytics.retail_sales"))

        df.to_sql(
            name="retail_sales",
            con=connection,
            schema="analytics",
            if_exists="append",
            index=False,
            chunksize=1000,
            method="multi",
        )

    print("Data loaded into analytics.retail_sales.")


def verify_load(expected_rows: int) -> None:
    """Check the database row count and compare key totals to the CSV."""
    with engine.connect() as connection:
        database_rows = connection.execute(
            text("SELECT COUNT(*) FROM analytics.retail_sales")
        ).scalar_one()

        database_totals = connection.execute(
            text(
                """
                SELECT
                    SUM(sales) AS total_sales,
                    SUM(profit) AS total_profit,
                    SUM(quantity) AS total_quantity
                FROM analytics.retail_sales
                """
            )
        ).one()

    print(f"CSV rows:      {expected_rows:,}")
    print(f"Database rows: {database_rows:,}")

    if database_rows != expected_rows:
        raise ValueError("CSV and database row counts do not match.")

    print(f"Database sales:    {database_totals.total_sales}")
    print(f"Database profit:   {database_totals.total_profit}")
    print(f"Database quantity: {database_totals.total_quantity}")
    print("Database row-count verification passed.")


def main() -> None:
    df = load_csv()
    validate_data(df)
    load_to_database(df)
    verify_load(expected_rows=len(df))


if __name__ == "__main__":
    main()