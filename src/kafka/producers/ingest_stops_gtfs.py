from __future__ import annotations

from datetime import datetime, timezone
from typing import Any

from src.utils.db_manager import upsert_rows
from src.utils.gtfs_manager import download_gtfs_zip
from src.utils.gtfs_parser import normalize_text, read_gtfs_rows


STOPS_FILE = "stops.txt"


def _to_stop_record(row: dict[str, str | None]) -> dict[str, Any]:
    stop_id = normalize_text(row.get("stop_id"))
    stop_code = normalize_text(row.get("stop_code"))
    stop_name = normalize_text(row.get("stop_name"))
    stop_lat = normalize_text(row.get("stop_lat"))
    stop_lon = normalize_text(row.get("stop_lon"))
    zone_id = normalize_text(row.get("zone_id"))
    location_type = normalize_text(row.get("location_type"))
    parent_station = normalize_text(row.get("parent_station"))
    wheelchair_boarding = normalize_text(row.get("wheelchair_boarding"))

    if stop_id is None:
        raise ValueError("stops.txt row is missing stop_id")
    if stop_name is None:
        raise ValueError(f"stops.txt row {stop_id} is missing stop_name")
    if stop_lat is None:
        raise ValueError(f"stops.txt row {stop_id} is missing stop_lat")
    if stop_lon is None:
        raise ValueError(f"stops.txt row {stop_id} is missing stop_lon")

    return {
        "stop_id": stop_id,
        "stop_code": stop_code,
        "stop_name": stop_name,
        "stop_lat": stop_lat,
        "stop_lon": stop_lon,
        "zone_id": zone_id,
        "location_type": location_type,
        "parent_station": parent_station,
        "wheelchair_boarding": wheelchair_boarding,
        "created_at": datetime.now(timezone.utc),
        "ingested_at": datetime.now(timezone.utc),
    }


def ingest_stops() -> int:
    zip_path = download_gtfs_zip()
    rows = read_gtfs_rows(zip_path, STOPS_FILE)
    stop_records = [_to_stop_record(row) for row in rows]

    return upsert_rows(
        table_name="raw_stops",
        rows=stop_records,
        conflict_columns=["stop_id"],
        update_columns=[
            "stop_id",
            "stop_code",
            "stop_name",
            "stop_lat",
            "stop_lon",
            "zone_id",
            "location_type",
            "parent_station",
            "wheelchair_boarding",
            "created_at",
            "ingested_at",
        ],
    )


def main() -> None:
    inserted = ingest_stops()
    print(
        f"[{datetime.now(timezone.utc).isoformat()}] raw_stops upsert completed: {inserted} rows processed"
    )


if __name__ == "__main__":
    main()
