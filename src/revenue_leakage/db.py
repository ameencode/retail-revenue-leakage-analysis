"""Database helpers: create a connection and run .sql files."""

from pathlib import Path

from sqlalchemy import create_engine

from revenue_leakage.config import DATABASE_URL


def get_engine():
    """Return a SQLAlchemy engine connected to the project database."""
    return create_engine(DATABASE_URL)


def run_sql_file(path):
    """Read a .sql file and run it against the database."""
    sql = Path(path).read_text(encoding="utf-8")
    engine = get_engine()
    # engine.begin() opens a transaction: if anything fails, nothing is saved
    with engine.begin() as connection:
        connection.exec_driver_sql(sql)
    print(f"Ran {Path(path).name}")
    