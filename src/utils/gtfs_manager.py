"""Helpers for downloading and caching the GTFS archive."""

from __future__ import annotations

from pathlib import Path

import requests

from src.utils.config import (
    GTFS_CACHE_PATH,
    GTFS_DOWNLOAD_TIMEOUT,
    GTFS_URL,
    ensure_directories,
)


def download_gtfs_zip(force: bool = False) -> Path:
    """Download the GTFS ZIP once and reuse the local cache."""

    ensure_directories()

    if GTFS_CACHE_PATH.exists() and not force:
        return GTFS_CACHE_PATH

    response = requests.get(GTFS_URL, timeout=GTFS_DOWNLOAD_TIMEOUT)
    response.raise_for_status()

    GTFS_CACHE_PATH.write_bytes(response.content)
    return GTFS_CACHE_PATH
