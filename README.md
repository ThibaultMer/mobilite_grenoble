# Mobilite Grenoble

Projet Data Engineer local-first pour travailler sur des donnees de mobilite Grenoble.

Statut actuel: infrastructure locale et schemas PostgreSQL raw en place.
Prochaine etape: implementation ingestion (producers + jobs).

## Stack

- Kafka (local, KRaft)
- PostgreSQL (local)
- PySpark (preparation)
- dbt Core (preparation)
- Prefect (preparation)

## Quick Start

1. Installer les dependances Python

```bash
make install-deps
```

2. Demarrer les services Docker

```bash
make docker-up
```

3. Initialiser le schema PostgreSQL

```bash
make db-init
```

4. Creer les topics Kafka

```bash
make kafka
```

Commande combinee:

```bash
make setup
```

## Services locaux

- Kafka 7.5.0 (KRaft): localhost:9092
- PostgreSQL 15: localhost:5432
- Kafka UI: localhost:8080

Fichier de reference: docker-compose.yml

## Base de donnees Raw (Bronze)

Script SQL: infra/init-db/01_raw_layer.sql

Tables statiques GTFS:
- raw_routes
- raw_stops
- raw_trips
- raw_stop_times
- raw_shapes
- raw_lines_stops

Tables temps reel:
- raw_rt_patterns
- raw_rt_stop_times

Table metadata:
- ingestion_metadata

Indexes:
- indexes de jointure/filtrage sur trips, stop_times, patterns, rt_stop_times
- index composite metier sur raw_rt_stop_times(stop_id, service_day, scheduled_arrival)

## Variables d environnement

Modele: .env.example

Principales variables:
- Kafka: KAFKA_BOOTSTRAP, KAFKA_STATIC_TOPIC, KAFKA_RT_TOPIC, KAFKA_CONTAINER_NAME, KAFKA_UI_CONTAINER_NAME, KAFKA_VOLUME_NAME, KAFKA_PORT, KAFKA_INTERNAL_PORT, KAFKA_CONTROLLER_PORT, KAFKA_HOST, KAFKA_BROKER_ID, KAFKA_NODE_ID, KAFKA_OFFSETS_TOPIC_REPLICATION_FACTOR, KAFKA_CLUSTER_ID, KAFKA_UI_PORT, KAFKA_UI_METRICS_PORT
- PostgreSQL: POSTGRES_HOST, POSTGRES_PORT, POSTGRES_NAME, POSTGRES_USER, POSTGRES_PASSWORD, POSTGRES_DB, POSTGRES_CONTAINER_NAME, POSTGRES_VOLUME_NAME
- Docker network: MOBILITE_NETWORK_NAME
- Spark: SPARK_MASTER, SPARK_LOG_LEVEL, CHECKPOINT_BASE
- APIs: GTFS_URL, RT_API_URL, API_ORIGIN_HEADER
- Polling: GTFS_DOWNLOAD_INTERVAL, RT_POLLING_INTERVAL
- Prefect: PREFECT_API_URL

## Commandes utiles

- make help
- make docker-logs
- make test
- make clean
- make docker-down

## Arborescence

```text
mobilite_grenoble/
├── README.md
├── Makefile
├── docker-compose.yml
├── requirements.txt
├── infra/
│   └── init-db/
│       └── 01_raw_layer.sql
├── src/
├── dbt/
├── orchestration/
├── tests/
└── data/
```

## Etat d avancement

Fait:
- socle local Docker (Kafka + PostgreSQL + Kafka UI)
- schema SQL raw statique + temps reel
- indexation initiale pour performance

A venir:
- ingestion GTFS statique
- ingestion passages temps reel
- transformations dbt
- orchestration Prefect

## Notes

Ce projet est volontairement local-first pour une execution reproductible et simple a presenter.
