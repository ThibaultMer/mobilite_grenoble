"""Central configuration for the GTFS ingestion phase."""

from __future__ import annotations

import os
from pathlib import Path

from dotenv import load_dotenv

load_dotenv()

PROJECT_ROOT = Path(__file__).resolve().parents[2]
DATA_DIR = PROJECT_ROOT / "data"
RAW_DIR = DATA_DIR / "raw"
LOG_DIR = DATA_DIR / "ingestion_logs"

GTFS_URL = os.getenv("GTFS_URL", "https://data.mobilites-m.fr/api/gtfs/SEM")
GTFS_CACHE_PATH = RAW_DIR / "gtfs_sem.zip"

POSTGRES_HOST = os.getenv("POSTGRES_HOST")
POSTGRES_PORT = os.getenv("POSTGRES_PORT")
POSTGRES_DB = os.getenv("POSTGRES_DB")
POSTGRES_USER = os.getenv("POSTGRES_USER")
POSTGRES_PASS = os.getenv("POSTGRES_PASSWORD")

DB_BATCH_SIZE = int(os.getenv("BATCH_SIZE", "1000"))
GTFS_DOWNLOAD_TIMEOUT = int(os.getenv("GTFS_DOWNLOAD_TIMEOUT", "60"))


def ensure_directories() -> None:
    """Create the local directories used by the ingestion code."""

    RAW_DIR.mkdir(parents=True, exist_ok=True)
    LOG_DIR.mkdir(parents=True, exist_ok=True)


def get_database_url() -> str:
    """Build a PostgreSQL connection URL from environment variables."""

    return f"postgresql://{POSTGRES_USER}:{POSTGRES_PASS}@{POSTGRES_HOST}:{POSTGRES_PORT}/{POSTGRES_DB}"
