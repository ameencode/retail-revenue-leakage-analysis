"""Database helpers: create a connection and run .sql files."""

from pathlib import Path

import pandas as pd
from sqlalchemy import create_engine, text

from revenue_leakage.config import DATABASE_URL


def get_engine():
    """Return a SQLAlchemy engine connected to the project database."""
    return create_engine(DATABASE_URL)


def run_sql_file(path):
    """Read a .sql file and run it against the database, exactly as written."""
    sql = Path(path).read_text(encoding="utf-8")
    connection = get_engine().raw_connection()
    try:
        cursor = connection.cursor()
        cursor.execute(sql)
        cursor.close()
        connection.commit()
    finally:
        connection.close()
    print(f"Ran {Path(path).name}")

def query(sql):
    """Run a SQL query and return the result as a pandas DataFrame (a table)."""
    with get_engine().connect() as connection:
        return pd.read_sql(text(sql), connection)