from __future__ import annotations

from datetime import datetime, timezone
from typing import Any

from src.utils.db_manager import upsert_rows
from src.utils.gtfs_manager import download_gtfs_zip
from src.utils.gtfs_parser import normalize_text, read_gtfs_rows


ROUTES_FILE = "routes.txt"


def _build_id_ligne(agency_id: str | None, route_short_name: str | None) -> str | None:
    if agency_id and route_short_name:
        return f"{agency_id}:{route_short_name}"
    return None


def _to_route_record(row: dict[str, str | None]) -> dict[str, Any]:
    route_id = normalize_text(row.get("route_id"))
    route_type = normalize_text(row.get("route_type"))
    agency_id = normalize_text(row.get("agency_id"))
    route_short_name = normalize_text(row.get("route_short_name"))
    network_id = normalize_text(row.get("network_id"))
    route_long_name = normalize_text(row.get("route_long_name"))
    route_color = normalize_text(row.get("route_color"))
    route_text_color = normalize_text(row.get("route_text_color"))

    if route_id is None:
        raise ValueError("routes.txt row is missing route_id")
    if route_type is None:
        raise ValueError(f"routes.txt row {route_id} is missing route_type")

    return {
        "id_ligne": _build_id_ligne(agency_id, route_short_name),
        "agency_id": agency_id,
        "route_id": route_id,
        "network_id": network_id,
        "route_short_name": route_short_name,
        "route_long_name": route_long_name,
        "route_type": int(route_type),
        "route_color": route_color,
        "route_text_color": route_text_color,
        "created_at": datetime.now(timezone.utc),
        "ingested_at": datetime.now(timezone.utc),
    }


def ingest_routes() -> int:
    zip_path = download_gtfs_zip()
    rows = read_gtfs_rows(zip_path, ROUTES_FILE)
    route_records = [_to_route_record(row) for row in rows]

    return upsert_rows(
        table_name="raw_routes",
        rows=route_records,
        conflict_columns=["route_id"],
        update_columns=[
            "id_ligne",
            "agency_id",
            "network_id",
            "route_short_name",
            "route_long_name",
            "route_type",
            "route_color",
            "route_text_color",
            "created_at",
            "ingested_at",
        ],
    )


def main() -> None:
    inserted = ingest_routes()
    print(
        f"[{datetime.now(timezone.utc).isoformat()}] raw_routes upsert completed: {inserted} rows processed"
    )


if __name__ == "__main__":
    main()
