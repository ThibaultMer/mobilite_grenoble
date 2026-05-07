-- ============================================================================
-- Raw Layer (Bronze) — Static GTFS Data
-- Based on GTFS Standard Specification
-- Column order matches GTFS files exactly
-- ============================================================================

-- Routes (lignes de bus/tram) — from routes.txt
CREATE TABLE IF NOT EXISTS raw_routes (
    id_ligne VARCHAR(255) NOT NULL, -- agency_id:route_short_name
    agency_id VARCHAR(255),
    route_id VARCHAR(255) NOT NULL,
    network_id VARCHAR(255),
    route_short_name VARCHAR(255),
    route_long_name VARCHAR(255),
    route_type INTEGER NOT NULL,
    route_color VARCHAR(6),
    route_text_color VARCHAR(6),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ingested_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (route_id)
);

-- Stops (arrêts) — from stops.txt
CREATE TABLE IF NOT EXISTS raw_stops (
    stop_id VARCHAR(255) NOT NULL,
    stop_code VARCHAR(255),
    stop_name VARCHAR(255) NOT NULL,
    stop_lat NUMERIC(11, 8) NOT NULL,
    stop_lon NUMERIC(11, 8) NOT NULL,
    zone_id VARCHAR(255),
    location_type INTEGER,
    parent_station VARCHAR(255),
    wheelchair_boarding INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ingested_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (stop_id)
);

-- Trips (courses) — from trips.txt
CREATE TABLE IF NOT EXISTS raw_trips (
    route_id VARCHAR(255) NOT NULL,
    trip_id VARCHAR(255) NOT NULL,
    trip_headsign VARCHAR(255),
    service_id VARCHAR(255) NOT NULL,
    direction_id INTEGER,
    shape_id VARCHAR(255),
    wheelchair_accessible INTEGER,
    bikes_allowed INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ingested_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (trip_id),
    FOREIGN KEY (route_id) REFERENCES raw_routes(route_id)
);

-- Stop Times (horaires théoriques aux arrêts) — from stop_times.txt
CREATE TABLE IF NOT EXISTS raw_stop_times (
    trip_id VARCHAR(255) NOT NULL,
    stop_id VARCHAR(255) NOT NULL,
    arrival_time VARCHAR(8),
    departure_time VARCHAR(8),
    stop_sequence INTEGER NOT NULL,
    pickup_type INTEGER,
    drop_off_type INTEGER,
    pickup_booking_rule_id VARCHAR(255),
    drop_off_booking_rule_id VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ingested_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (trip_id, stop_sequence),
    FOREIGN KEY (trip_id) REFERENCES raw_trips(trip_id),
    FOREIGN KEY (stop_id) REFERENCES raw_stops(stop_id)
);
-- Shapes (traces GPS des itinéraires) — from shapes.txt
CREATE TABLE IF NOT EXISTS raw_shapes (
    shape_id VARCHAR(255) NOT NULL,
    shape_pt_lat NUMERIC(10, 8) NOT NULL,
    shape_pt_lon NUMERIC(11, 8) NOT NULL,
    shape_pt_sequence INTEGER NOT NULL,
    shape_dist_traveled NUMERIC,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ingested_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (shape_id, shape_pt_sequence)
);

-- Liste tous les stops pour une ligne en particulier - from https://data.mobilites-m.fr/api/routers/default/index/routes/{id_ligne}/stops
CREATE TABLE IF NOT EXISTS raw_lines_stops (
    id_ligne VARCHAR(255) NOT NULL, --from table routes.txt
    gtfsId VARCHAR(255) NOT NULL,
    id VARCHAR(255) NOT NULL,
    code VARCHAR(255) NOT NULL,
    city VARCHAR(255) NOT NULL,
    stop_name VARCHAR(255) NOT NULL,
    lat NUMERIC(11, 8) NOT NULL,
    lon NUMERIC(11, 8) NOT NULL,
    clusterGtfsId VARCHAR(255),
    cluster VARCHAR(255),
    PRIMARY KEY (id_ligne, gtfsId)
);



-- ============================================================================
-- Raw Layer (Bronze) — Real-time Data
-- ============================================================================

-- Real-time stop times (délais, annulations, mises à jour)
-- Permet d’avoir les 3 prochains passage à un arrêt pour l’ensemble des lignes où une ligne en particulier.
-- Dans les deux directions
-- From https://data.mobilites-m.fr/api/routers/default/index/clusters/{cluster}/stoptimes?route={id_ligne}&showCancelledTrips=true
CREATE TABLE IF NOT EXISTS raw_rt_patterns (
    pattern_id VARCHAR(255) NOT NULL,
    pattern_desc VARCHAR(255) NOT NULL,
    pattern_dir INTEGER NOT NULL,
    pattern_short_desc VARCHAR(255) NOT NULL,
    pattern_last_stop VARCHAR(255) NOT NULL,
    pattern_last_stop_name VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ingested_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (pattern_id)
);

CREATE TABLE IF NOT EXISTS raw_rt_stop_times (
    id BIGSERIAL PRIMARY KEY,
    pattern_id VARCHAR(255) NOT NULL,
    next_passage_rank SMALLINT NOT NULL CHECK (next_passage_rank BETWEEN 1 AND 3),
    stop_id VARCHAR(255) NOT NULL,
    stop_name VARCHAR(255) NOT NULL,
    scheduled_arrival INTEGER NOT NULL, -- seconds since midnight
    scheduled_departure INTEGER NOT NULL, -- seconds since midnight
    realtime_arrival INTEGER, -- seconds since midnight
    realtime_departure INTEGER, -- seconds since midnight
    arrival_delay INTEGER, -- delay in seconds
    departure_delay INTEGER, -- delay in seconds
    timepoint BOOLEAN,
    realtime BOOLEAN,
    realtime_state VARCHAR(255),
    service_day INTEGER,
    trip_id VARCHAR(255),
    pickup_type VARCHAR(255), -- 0 = regular, 1 = no pickup, 2 = phone agency, 3 = coordinate with driver
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ingested_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (pattern_id) REFERENCES raw_rt_patterns(pattern_id)
);

-- ============================================================================
-- Indices pour Performances
-- ============================================================================

CREATE INDEX idx_stops_location ON raw_stops(stop_lat, stop_lon);
CREATE INDEX idx_trips_route ON raw_trips(route_id);
CREATE INDEX idx_trips_service ON raw_trips(service_id);
CREATE INDEX idx_stop_times_stop ON raw_stop_times(stop_id);
CREATE INDEX idx_rt_patterns_last_stop ON raw_rt_patterns(pattern_last_stop);
CREATE INDEX idx_rt_stop_times_pattern ON raw_rt_stop_times(pattern_id);
CREATE INDEX idx_rt_stop_times_stop ON raw_rt_stop_times(stop_id);
CREATE INDEX idx_rt_stop_times_service_day ON raw_rt_stop_times(service_day);
CREATE INDEX idx_rt_stop_times_ingested ON raw_rt_stop_times(ingested_at);
CREATE INDEX idx_rt_stop_times_stop_day_arrival ON raw_rt_stop_times(stop_id, service_day, scheduled_arrival);

-- ============================================================================
-- Metadata Tables (optional, for tracking ingestion state)
-- ============================================================================

CREATE TABLE IF NOT EXISTS ingestion_metadata (
    id SERIAL PRIMARY KEY,
    source_name VARCHAR(255),
    data_type VARCHAR(50),
    last_ingested_at TIMESTAMP,
    record_count BIGINT,
    file_hash VARCHAR(64),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(source_name, data_type)
);
