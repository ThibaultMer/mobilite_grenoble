"""Helpers for reading GTFS CSV files."""

from __future__ import annotations

import csv
import zipfile
from pathlib import Path


def read_gtfs_rows(zip_path: Path, member_name: str) -> list[dict[str, str | None]]:
    """Read one CSV file from the GTFS archive and return dictionaries."""

    with zipfile.ZipFile(zip_path) as archive:
        with archive.open(member_name) as raw_file:
            text = raw_file.read().decode("utf-8-sig").splitlines()
            reader = csv.DictReader(text)
            return [
                {key: normalize_text(value) for key, value in row.items()}
                for row in reader
            ]


def normalize_text(value: str | None) -> str | None:
    """Normalize empty strings to None."""

    if value is None:
        return None
    cleaned = value.strip()
    return cleaned or None
