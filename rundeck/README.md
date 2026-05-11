# Rundeck Orchestration

This directory contains the local-lab Rundeck configuration and versioned job
definitions for `db-platform-lab`.

## Start

```bash
make up-rundeck
```

Rundeck is available at:

```text
http://localhost:4440
```

Default local-only credentials:

```text
admin / local_rundeck_password
```

These credentials are intentionally insecure and must not be used for production.
The password is fixed in `rundeck/realm.properties` for this local lab. If you
change it there, update `docker-compose.rundeck.yml` for the job importer too.

## Jobs

The job definitions live under `rundeck/jobs/` and map directly to existing
repository scripts:

| Job | Script |
|---|---|
| `healthcheck-all` | `bash scripts/healthcheck.sh` |
| `backup-postgres` | `bash scripts/backup_postgres.sh` |
| `backup-mysql` | `bash scripts/backup_mysql.sh` |
| `backup-influxdb` | `bash scripts/backup_influxdb.sh` |
| `restore-check-postgres` | `bash scripts/validate_postgres_restore.sh` |
| `restore-check-mysql` | `bash scripts/validate_mysql_restore.sh` |

The Compose stack includes a small importer container that creates the
`db-platform-lab` project and imports the YAML jobs through the Rundeck API.

## Manual Import Fallback

If automatic import fails, open the UI and import the files from `rundeck/jobs/`
into the `db-platform-lab` project.

The jobs run from `/workspace` inside the Rundeck container, where the repository
is mounted. They intentionally wrap existing scripts rather than duplicating
backup or restore logic.

## Docker Desktop Execution

The local lab builds a small Rundeck image with Docker CLI tooling and mounts the
Docker socket. That lets imported jobs run the same `docker compose` based
scripts used by the CLI and API. This is intentionally a local-lab convenience,
not a production security pattern.
