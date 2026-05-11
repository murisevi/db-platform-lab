# Backup, Recovery, and Restore Validation Spec

This project must demonstrate recovery confidence, not just backup creation.

Read this file when working on backup scripts, restore scripts, validation logic, metadata files, checksums, retention, or recovery runbooks.

---

## 1. Design principle

A backup is not considered valid until it has been restored and verified.

The project must include:

- backup creation;
- backup metadata;
- checksums;
- restore into isolated validation targets;
- query-based validation;
- logs and non-zero exits on failure.

---

## 2. Directory conventions

Use:

```text
backups/
  postgres/
  mysql/
  influxdb/

logs/
  backups/
  restore-validation/
```

Generated backups and logs must not be committed. Keep `.gitkeep` files only.

---

## 3. Backup filename format

Use timestamped names.

PostgreSQL:

```text
backups/postgres/postgres_research_runs_YYYYmmddTHHMMSSZ.dump
```

MySQL:

```text
backups/mysql/mysql_detector_logs_YYYYmmddTHHMMSSZ.sql.gz
```

InfluxDB:

```text
backups/influxdb/influxdb_beam_metrics_YYYYmmddTHHMMSSZ/
```

Each backup must have metadata next to it:

```text
<backup-name>.metadata.json
<backup-name>.sha256
```

---

## 4. Metadata schema

Use JSON metadata:

```json
{
  "engine": "postgresql",
  "database": "research_runs",
  "created_at": "2026-05-07T10:00:00Z",
  "tool": "pg_dump",
  "backup_file": "backups/postgres/postgres_research_runs_20260507T100000Z.dump",
  "checksum_sha256": "abc123",
  "status": "success",
  "host": "postgres-primary",
  "container": "postgres-primary",
  "duration_seconds": 3.42
}
```

Required keys:

- `engine`
- `database`
- `created_at`
- `tool`
- `backup_file`
- `checksum_sha256`
- `status`

---

## 5. PostgreSQL backup

Use:

```bash
pg_dump --format=custom --no-owner --no-privileges
```

Run from a container or a local client consistently.

Recommended script:

```text
scripts/backup_postgres.sh
```

Requirements:

- validate environment variables;
- check database connectivity before backup;
- write logs;
- create checksum;
- create metadata;
- exit non-zero on failure.

---

## 6. PostgreSQL restore validation

Recommended script:

```text
scripts/validate_postgres_restore.sh
```

Required flow:

1. select latest or specified backup;
2. create isolated validation database or temporary validation container;
3. restore using `pg_restore`;
4. run SQL assertions;
5. write validation log;
6. optionally emit a Prometheus textfile metric;
7. clean up validation resources unless a debug flag is set;
8. exit non-zero on failure.

Minimum SQL assertions:

```sql
SELECT 1;
SELECT COUNT(*) > 0 FROM experiment_runs;
SELECT COUNT(*) > 0 FROM data_quality_checks;
SELECT EXISTS (
  SELECT 1
  FROM information_schema.tables
  WHERE table_name = 'experiment_runs'
);
```

---

## 7. MySQL backup

Use:

```bash
mysqldump --single-transaction --routines --triggers --events
```

Compress output with gzip.

Recommended script:

```text
scripts/backup_mysql.sh
```

Requirements:

- validate environment variables;
- check database connectivity before backup;
- write logs;
- create checksum;
- create metadata;
- exit non-zero on failure.

---

## 8. MySQL restore validation

Recommended script:

```text
scripts/validate_mysql_restore.sh
```

Required flow:

1. select latest or specified backup;
2. create isolated validation database or temporary validation container;
3. restore using `mysql`;
4. run SQL assertions;
5. write validation log;
6. optionally emit a Prometheus textfile metric;
7. clean up validation resources unless a debug flag is set;
8. exit non-zero on failure.

Minimum SQL assertions:

```sql
SELECT 1;
SELECT COUNT(*) > 0 FROM detector_events;
SELECT COUNT(*) > 0 FROM calibration_records;
SELECT COUNT(*) > 0 FROM alert_history;
```

---

## 9. InfluxDB backup and restore

InfluxDB backup/restore is valuable but may be implemented after relational restore validation.

For InfluxDB 1.8.x:

- use `influxd backup`;
- use `influxd restore`;
- document any container-specific requirements.

For InfluxDB 2.x:

- use `influx backup`;
- use `influx restore`;
- document token, org, bucket, and Flux differences.

Recommended scripts:

```text
scripts/backup_influxdb.sh
scripts/restore_influxdb.sh
scripts/validate_influxdb_restore.sh
```

Current implemented scope: `scripts/backup_influxdb.sh` exists for the local
InfluxDB 1.8 service. Restore and validation scripts remain future work because
reliable isolated restore validation has not been added yet.

Validation assertions:

- expected database/bucket exists;
- expected measurement names exist;
- at least one recent seeded data point exists;
- expected tag keys exist.

---

## 10. Retention policy

Document a simple retention policy even if local cleanup is basic.

Example:

- keep last 7 daily backups per engine;
- keep validation logs for 14 days;
- never delete backups automatically unless `--apply` is passed;
- default cleanup mode should be dry-run.

---

## 11. Metrics integration

Backup and restore validation should feed monitoring where practical.

Options:

- write Prometheus textfile metrics;
- expose latest backup status through Flask API;
- have `dbctl` produce JSON consumed by monitoring scripts.

Suggested metrics:

```text
dblab_backup_last_success_timestamp{engine="postgresql"}
dblab_backup_last_status{engine="postgresql"}
dblab_restore_validation_last_success_timestamp{engine="postgresql"}
dblab_restore_validation_last_status{engine="postgresql"}
```

---

## 12. Documentation requirements

Update:

- `docs/backup-recovery.md`;
- `runbooks/backup-failure.md`;
- `runbooks/restore-validation-failure.md`;
- README demo commands.

Include actual commands:

```bash
make backup
make restore-check
python -m dbctl list-backups
python -m dbctl restore-check --engine postgres
```
