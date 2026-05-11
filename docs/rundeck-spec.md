# Rundeck Orchestration Spec

This file defines the Rundeck orchestration layer.

Read this file when working on Rundeck, job definitions, job import/export, scheduled jobs, or orchestration docs.

---

## 1. Priority

Rundeck is more important than ELK for this project because it directly demonstrates automation/orchestration experience.

Keep Rundeck scope focused. It should wrap existing scripts and CLI commands, not become a complex workflow platform.

---

## 2. Architecture

Rundeck Community Edition runs locally in Docker and provides a web UI for running, scheduling, and auditing operational tasks.

It should execute fixed jobs that call existing repository scripts or `dbctl` commands.

Do not let Rundeck become the only way to operate the lab. All jobs should map to commands that also work from the terminal.

---

## 3. Required files

```text
docker-compose.rundeck.yml
rundeck/README.md
rundeck/resources.yaml
rundeck/jobs/
  healthcheck-all.yaml
  backup-postgres.yaml
  backup-mysql.yaml
  backup-influxdb.yaml
  restore-check-postgres.yaml
  restore-check-mysql.yaml
```

---

## 4. Required jobs

| Job | Purpose | Command |
|---|---|---|
| `healthcheck-all` | Run health checks on all database instances | `scripts/healthcheck.sh` or `python -m dbctl health` |
| `backup-postgres` | Create PostgreSQL backup | `scripts/backup_postgres.sh` |
| `backup-mysql` | Create MySQL backup | `scripts/backup_mysql.sh` |
| `backup-influxdb` | Create InfluxDB backup | `scripts/backup_influxdb.sh` |
| `restore-check-postgres` | Restore and validate PostgreSQL backup | `scripts/validate_postgres_restore.sh` |
| `restore-check-mysql` | Restore and validate MySQL backup | `scripts/validate_mysql_restore.sh` |

Optional:

- scheduled daily backup;
- scheduled restore validation;
- replication status check.
- simulated incident drills, only when backed by a real script.

---

## 5. Configuration rules

- bind Rundeck UI to localhost;
- use documented local-only credentials;
- export job definitions as YAML;
- keep jobs version-controlled;
- avoid secrets in job definitions;
- jobs should fail visibly when scripts fail;
- job logs should help troubleshooting.

---

## 6. Execution model

Acceptable approaches:

1. Rundeck runs commands on the Docker host volume-mounted into the container.
2. Rundeck uses SSH to localhost.
3. Rundeck calls Docker commands through a controlled wrapper.

Choose the simplest reliable model. Document limitations.

---

## 7. Documentation

Update:

- `docs/orchestration.md`;
- `rundeck/README.md`;
- README service/port table;
- relevant runbooks.

Include:

- how to start Rundeck;
- how to log in;
- how to import jobs;
- how to run a healthcheck job;
- how to run a backup job;
- how scheduled jobs would be configured.

Example:

```bash
make up-rundeck
```

---

## 8. Acceptance criteria

Rundeck is considered implemented when:

- the container starts reliably;
- at least healthcheck and backup jobs are importable;
- at least one healthcheck job runs successfully;
- job failures are visible;
- documentation explains how jobs map to scripts.
