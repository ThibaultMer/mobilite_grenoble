"""PostgreSQL helpers for batch ingestion."""

from __future__ import annotations

from collections.abc import Iterable
from typing import Any

import psycopg2
from psycopg2.extras import execute_values

from src.utils.config import DB_BATCH_SIZE, get_database_url


def _connect():
    return psycopg2.connect(get_database_url())


def chunked(
    items: list[dict[str, Any]], size: int = DB_BATCH_SIZE
) -> Iterable[list[dict[str, Any]]]:
    for start in range(0, len(items), size):
        yield items[start : start + size]


def upsert_rows(
    table_name: str,
    rows: list[dict[str, Any]],
    conflict_columns: list[str],
    update_columns: list[str],
) -> int:
    """Insert rows with ON CONFLICT DO UPDATE semantics."""

    if not rows:
        return 0

    columns = list(rows[0].keys())
    conflict_target = ", ".join(conflict_columns)
    set_clause = ", ".join(f"{column} = EXCLUDED.{column}" for column in update_columns)

    query = (
        f"INSERT INTO {table_name} ({', '.join(columns)}) VALUES %s "
        f"ON CONFLICT ({conflict_target}) DO UPDATE SET {set_clause}"
    )

    inserted = 0
    with _connect() as connection:
        with connection.cursor() as cursor:
            for batch in chunked(rows):
                values = [tuple(row[column] for column in columns) for row in batch]
                execute_values(cursor, query, values)
                inserted += len(batch)
        connection.commit()

    return inserted
