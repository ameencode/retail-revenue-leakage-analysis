"""Rebuild every SQL model in order, run every SQL test, and export the marts.

Usage (after loading the raw data with `python -m revenue_leakage.ingest`):
    python -m revenue_leakage.build
"""

import sys
import time

from sqlalchemy import text

from revenue_leakage.config import PROJECT_ROOT, SQL_DIR
from revenue_leakage.db import get_engine, query, run_sql_file

# Build order: each model only reads from models listed above it
MODELS = [
    "staging/uk_online_retail/stg_transactions.sql",
    "intermediate/int_list_price.sql",
    "intermediate/int_product_category.sql",
    "marts/fct_transaction_lines.sql",
    "marts/mart_price_waterfall.sql",
    "marts/dim_customer.sql",
    "marts/mart_cohort_retention.sql",
    "marts/mart_vat_weekly.sql",
]

# Marts exported to CSV for the app and dashboards
EXPORTS = [
    "mart_price_waterfall",
    "dim_customer",
    "mart_cohort_retention",
    "mart_vat_weekly",
]

EXPORT_DIR = PROJECT_ROOT / "data" / "exports"


def build_models():
    """Run every model file in build order."""
    for model in MODELS:
        start = time.time()
        run_sql_file(SQL_DIR / model)
        print(f"    took {time.time() - start:.1f}s")


def run_tests():
    """Run every file in sql/tests. A test passes when it returns zero rows."""
    failures = []
    engine = get_engine()
    for test_file in sorted((SQL_DIR / "tests").glob("*.sql")):
        sql = test_file.read_text(encoding="utf-8")
        with engine.connect() as connection:
            rows = connection.execute(text(sql)).fetchall()
        status = "PASS" if not rows else f"FAIL ({len(rows)} rows)"
        print(f"  {status:<16} {test_file.name}")
        if rows:
            failures.append(test_file.name)
    return failures


def export_marts():
    """Save each exported mart as a CSV file in data/exports."""
    EXPORT_DIR.mkdir(parents=True, exist_ok=True)
    for table in EXPORTS:
        df = query(f"SELECT * FROM marts.{table}")
        df.to_csv(EXPORT_DIR / f"{table}.csv", index=False)
        print(f"  Exported {table}: {len(df):,} rows")


def main():
    pipeline_start = time.time()

    print("1/3 Building models")
    build_models()

    print("2/3 Running tests")
    failures = run_tests()
    if failures:
        print(f"\n{len(failures)} test(s) failed. Exports skipped.")
        sys.exit(1)

    print("3/3 Exporting marts")
    export_marts()

    print(f"\nPipeline complete in {time.time() - pipeline_start:.0f}s.")


if __name__ == "__main__":
    main()