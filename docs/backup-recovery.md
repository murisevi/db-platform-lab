# Backup And Recovery

Phase 2 implements local backup and restore validation for PostgreSQL and MySQL.
It also includes minimal InfluxDB backup support for the InfluxDB 1.8 service
defined in `docker-compose.yml`.

## Commands

```bash
make backup-postgres
make restore-check-postgres
make backup-mysql
make restore-check-mysql
make backup-influxdb
make backup
make restore-check
```

All Bash scripts are invoked through `bash scripts/name.sh`, so they work from
PowerShell when Git Bash is installed and Docker Desktop is running.

## Backup Locations

PostgreSQL backups are written to:

```text
backups/postgres/postgres_research_runs_YYYYmmddTHHMMSSZ.dump
```

MySQL backups are written to:

```text
backups/mysql/mysql_detector_logs_YYYYmmddTHHMMSSZ.sql.gz
```

InfluxDB 1.8 portable backups are written to:

```text
backups/influxdb/influxdb_beam_metrics_YYYYmmddTHHMMSSZ/
```

Each backup has adjacent files:

```text
<backup-file>.metadata.json
<backup-file>.sha256
```

Logs are written under:

```text
logs/backups/
logs/restore-validation/
```

These generated files are ignored by Git.

## Restore Validation

Restore checks select the latest matching backup unless a backup path is passed
directly to the validation script.

PostgreSQL restore validation:

```bash
bash scripts/validate_postgres_restore.sh
bash scripts/validate_postgres_restore.sh backups/postgres/postgres_research_runs_YYYYmmddTHHMMSSZ.dump
```

MySQL restore validation:

```bash
bash scripts/validate_mysql_restore.sh
bash scripts/validate_mysql_restore.sh backups/mysql/mysql_detector_logs_YYYYmmddTHHMMSSZ.sql.gz
```

InfluxDB restore validation is not implemented yet. The lab currently uses
`influxdb:1.8`, whose native `influxd restore -portable` workflow is safest
against a stopped server or a separate validation data directory. This project
does not yet run a dedicated InfluxDB validation container, so it provides
backup metadata and checksums without pretending to validate a restore.

The scripts restore into isolated validation databases:

```text
research_runs_restore_validation
detector_logs_restore_validation
```

Validation databases are dropped after the check. Set
`DBLAB_KEEP_VALIDATION_DB=true` or pass `--keep` to inspect them after a run.

## Validation Assertions

PostgreSQL checks:

- backup checksum matches the generated `.sha256` file;
- `SELECT 1` succeeds;
- `experiment_runs` exists;
- `experiment_runs` has rows;
- `data_quality_checks` has rows;
- known seed run `synthetic-beamline-smoke-test` exists.

MySQL checks:

- backup checksum matches the generated `.sha256` file;
- `SELECT 1` succeeds;
- `detector_events` has rows;
- `calibration_records` has rows;
- `alert_history` has rows;
- known seed detector `synthetic-tracker-a` exists.

InfluxDB backup checks:

- `influx -execute "SHOW MEASUREMENTS"` succeeds before backup;
- `influxd backup -portable -database beam_metrics` runs inside the container;
- backup files are copied to `./backups/influxdb`;
- a directory-level checksum sidecar is generated from per-file SHA-256 values;
- metadata records the InfluxDB 1.8 backup tool and restore-validation limitation.

## Windows Notes

The host does not need PostgreSQL, MySQL, or InfluxDB client tools. Backups and
restores use database tools inside the Docker containers through
`docker compose exec` and `docker compose cp`.

Checksum generation uses the first available local tool in this order:
`sha256sum`, `shasum`, then Windows `certutil.exe`. Git Bash normally provides
`sha256sum`.
