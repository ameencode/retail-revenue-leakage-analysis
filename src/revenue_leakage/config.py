"""Project settings: file paths and the database address, read from .env."""

import os
from pathlib import Path

from dotenv import load_dotenv

# The project root is two folders above this file:
# src/revenue_leakage/config.py -> src/revenue_leakage -> src -> project root
PROJECT_ROOT = Path(__file__).resolve().parents[2]

# Load the variables from .env (user, password, database name, port)
load_dotenv(PROJECT_ROOT / ".env")

# Folders used across the project
RAW_DATA_DIR = PROJECT_ROOT / "data" / "raw"
SQL_DIR = PROJECT_ROOT / "sql"

# Database settings
DB_USER = os.getenv("POSTGRES_USER")
DB_PASSWORD = os.getenv("POSTGRES_PASSWORD")
DB_NAME = os.getenv("POSTGRES_DB")
DB_PORT = os.getenv("POSTGRES_PORT", "5432")
DB_HOST = os.getenv("POSTGRES_HOST", "localhost")

# The full address SQLAlchemy uses to connect
DATABASE_URL = f"postgresql+psycopg://{DB_USER}:{DB_PASSWORD}@{DB_HOST}:{DB_PORT}/{DB_NAME}"
