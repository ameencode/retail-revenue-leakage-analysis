"""Load the Online Retail II Excel file into raw.online_retail, unchanged."""

import pandas as pd
from sqlalchemy import text

from revenue_leakage.config import RAW_DATA_DIR, SQL_DIR
from revenue_leakage.db import get_engine, run_sql_file

EXCEL_FILE = RAW_DATA_DIR / "online_retail_II.xlsx"

# Excel column name -> database column name (only the names change, not the values)
COLUMN_NAMES = {
    "Invoice": "invoice",
    "StockCode": "stock_code",
    "Description": "description",
    "Quantity": "quantity",
    "InvoiceDate": "invoice_date",
    "Price": "price",
    "Customer ID": "customer_id",
    "Country": "country",
}


def load_online_retail():
    engine = get_engine()

    # 1. Make sure the raw table exists
    run_sql_file(SQL_DIR / "raw" / "01_raw_online_retail.sql")

    # 2. Empty the table first, so running this script twice doesn't duplicate rows
    with engine.begin() as connection:
        connection.execute(text("TRUNCATE TABLE raw.online_retail"))

    # 3. Read both sheets. dtype=str keeps every value as text, exactly as in raw.
    print("Reading Excel file (1-2 minutes)...")
    sheets = pd.read_excel(EXCEL_FILE, sheet_name=None, dtype=str)

    # 4. Load each sheet, tagging every row with the sheet it came from
    for sheet_name, table in sheets.items():
        table = table.rename(columns=COLUMN_NAMES)
        table["source_sheet"] = sheet_name

        print(f"Loading {sheet_name}: {len(table):,} rows...")
        table.to_sql(
            name="online_retail",
            schema="raw",
            con=engine,
            if_exists="append",  # add to the existing table, don't replace it
            index=False,         # don't write pandas' row numbers as a column
            chunksize=5000,      # send 5,000 rows at a time
            method="multi",      # many rows per INSERT, much faster
        )

    print("Done.")


if __name__ == "__main__":
    load_online_retail()
    