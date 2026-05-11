# Runbook: Backup Failure

## Purpose

Diagnose failed PostgreSQL, MySQL, or InfluxDB backup commands.

## Symptoms

- `make backup` or an engine-specific backup target exits non-zero.
- No new timestamped backup appears under `./backups/<engine>`.
- Metadata or checksum files are missing.

## Impact

The lab cannot prove recent recoverability for the affected engine.

## Initial Checks

```bash
make ps
make health
make backup-postgres
make backup-mysql
make backup-influxdb
```

## Diagnosis Commands

```bash
docker compose ps
docker compose logs --tail=100 postgres-primary
docker compose logs --tail=100 mysql-primary
docker compose logs --tail=100 influxdb
ls -la backups
ls -la logs/backups
```

On PowerShell without Unix `ls`:

```powershell
Get-ChildItem .\backups -Recurse
Get-ChildItem .\logs\backups -Recurse
```

## Log Investigation

Open the newest log in `./logs/backups`. If ELK is running, search for
`backup` and the engine name.

## Mitigation

Run the failing engine backup directly so the error is isolated:

```bash
bash scripts/backup_postgres.sh
bash scripts/backup_mysql.sh
bash scripts/backup_influxdb.sh
```

## Recovery

Fix the root cause, then rerun the failed backup. Common local causes are Docker
Desktop not running, unhealthy containers, changed `.env` credentials, or a
missing `./backups` directory.

## Validation

Confirm a new backup, metadata JSON, and checksum file exist:

```bash
python -m dbctl list-backups
```

For PostgreSQL/MySQL, also run:

```bash
make restore-check-postgres
make restore-check-mysql
```

## Prevention

Run `make health` before scheduled/demo backups and avoid manual edits to
generated backup metadata.

## Related Metrics And Alerts

Backup age/status metrics are future work; use logs and metadata for now.

## Known Limitations

InfluxDB backup validation is not implemented in this lab.
