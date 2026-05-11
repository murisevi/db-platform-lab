# Database Services Spec

This document defines database engines, schemas, seed data, health checks, and Compose conventions.

Read this file when working on PostgreSQL, MySQL, InfluxDB, TimescaleDB, SQL seed files, or database health checks.

---

## 1. Required engines

Core engines:

1. PostgreSQL
2. MySQL
3. InfluxDB

Optional engine:

4. TimescaleDB as a PostgreSQL time-series profile

InfluxDB is core because the target service operates relational and time-series database instances. TimescaleDB is useful but secondary.

---

## 2. PostgreSQL

Implement:

- primary PostgreSQL instance;
- optional replica after the base instance is stable;
- initialization SQL for schema, seed data, and at least one read-only user;
- backup with `pg_dump` in custom format where possible;
- restore with `pg_restore` into a clean validation database or temporary container;
- basic replication-lag check when replica is enabled.

Recommended database name:

```text
research_runs
```

Recommended schema context:

- `experiment_runs`
- `data_quality_checks`
- `users`
- `teams`

Example tables:

```sql
CREATE TABLE experiment_runs (
  run_id BIGSERIAL PRIMARY KEY,
  experiment_name TEXT NOT NULL,
  started_at TIMESTAMPTZ NOT NULL,
  ended_at TIMESTAMPTZ,
  status TEXT NOT NULL CHECK (status IN ('scheduled', 'running', 'completed', 'failed')),
  parameters_json JSONB NOT NULL DEFAULT '{}'::jsonb
);

CREATE TABLE data_quality_checks (
  check_id BIGSERIAL PRIMARY KEY,
  run_id BIGINT NOT NULL REFERENCES experiment_runs(run_id),
  metric_name TEXT NOT NULL,
  value NUMERIC NOT NULL,
  threshold NUMERIC NOT NULL,
  passed BOOLEAN NOT NULL,
  checked_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
```

Health checks:

- container health status;
- TCP connectivity;
- `SELECT 1`;
- database size;
- active connections;
- expected tables exist;
- seed row count is greater than zero;
- replication status when enabled.

---

## 3. MySQL

Implement:

- primary MySQL 8.x instance;
- optional replica after basic backup/restore is stable;
- initialization SQL for schema, seed data, and at least one read-only user;
- backup with `mysqldump --single-transaction --routines --triggers --events`;
- restore into a clean validation database or temporary container;
- basic replica status check when replica is enabled.

Recommended database name:

```text
detector_logs
```

Recommended schema context:

- `detector_events`
- `calibration_records`
- `alert_history`

Example table:

```sql
CREATE TABLE detector_events (
  event_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  detector_name VARCHAR(128) NOT NULL,
  event_type VARCHAR(64) NOT NULL,
  event_timestamp TIMESTAMP NOT NULL,
  payload_size_bytes BIGINT NOT NULL,
  processing_status VARCHAR(32) NOT NULL
) ENGINE=InnoDB;
```

Rules:

- prefer InnoDB;
- avoid MyISAM;
- keep seed data deterministic;
- create a read-only user for operational checks where practical.

Health checks:

- container health status;
- TCP connectivity;
- `SELECT 1`;
- expected tables exist;
- seed row count is greater than zero;
- replica status when enabled.

---

## 4. InfluxDB

Implement InfluxDB as a required time-series database instance.

Version choice:

- InfluxDB 1.8.x is acceptable and simpler for classic `influxd backup`/`restore`;
- InfluxDB 2.x is acceptable if token/bucket/Flux differences are documented.

Recommended database/bucket:

```text
beam_metrics
```

Synthetic data context:

Measurements:

- `beam_intensity`
- `detector_temperature`
- `data_rate_mbps`
- `trigger_rate_hz`

Tags:

- `facility`
- `sector`
- `detector_name`

Seed data requirements:

- generate at least 24 hours of synthetic data;
- 1-minute interval is enough;
- use a deterministic Python seed script where practical;
- avoid real CERN data or real facility data.

Health checks:

- HTTP ping endpoint or CLI ping;
- expected database/bucket exists;
- expected measurements exist;
- expected tag keys exist;
- recent seeded points are queryable.

Backup requirements are defined in `docs/backup-recovery-spec.md`.

---

## 5. TimescaleDB optional profile

TimescaleDB is optional and lower priority.

Use it to demonstrate PostgreSQL extensibility for time-series workloads:

- create a metrics/events table;
- enable the TimescaleDB extension where supported;
- create a hypertable if the image supports it;
- seed synthetic operational metrics;
- document why TimescaleDB is relevant.

Do not let TimescaleDB block PostgreSQL, MySQL, or InfluxDB.

---

## 6. Compose conventions

Use Docker Compose for all local database services.

Guidelines:

- use named volumes for database state;
- use healthchecks;
- create a dedicated network `dblab_net`;
- expose ports to localhost only when practical;
- use clear service names:
  - `postgres-primary`
  - `postgres-replica`
  - `mysql-primary`
  - `mysql-replica`
  - `influxdb`
  - `timescaledb`

Split files or profiles:

- `docker-compose.yml`: core databases;
- `docker-compose.monitoring.yml`: Prometheus, Grafana, exporters;
- `docker-compose.rundeck.yml`: Rundeck;
- `docker-compose.elk.yml`: ELK stack.

Document all ports in `README.md`.

---

## 7. SQL and seed data standards

Rules:

- seed data must be deterministic and safe to recreate;
- no real personal data;
- no real institutional data;
- use synthetic research-inspired examples;
- include comments only where they clarify intent;
- keep schema small but operationally useful;
- include indexes where they support realistic queries.

Recommended seed checks:

- one known PostgreSQL `experiment_runs` row;
- one known MySQL `detector_events` row;
- one known InfluxDB measurement/tag combination.

These known records are used by restore validation scripts.
