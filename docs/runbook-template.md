# Runbook Template and Standards

Use this template for all operational runbooks.

Runbooks must be practical, command-oriented, and honest about limitations.

---

## Required template

```markdown
# Runbook: <incident/task>

## Purpose

Explain what this runbook is for.

## Symptoms

List observable symptoms.

## Impact

Explain user/service impact.

## Initial checks

Commands to run first.

## Diagnosis commands

Concrete terminal commands, SQL queries, API calls, or dashboard checks.

## Log investigation

How to use local logs or Kibana if ELK is enabled.

## Mitigation

Short-term action to reduce impact.

## Recovery

Steps to restore normal service.

## Validation

How to prove the issue is resolved.

## Prevention

How to reduce recurrence.

## Related metrics/alerts

Prometheus/Grafana metrics or alerts.

## Known limitations

What this runbook does not solve.
```

---

## Command examples

Use commands that work in this repository:

```bash
make ps
make health
docker compose ps
python -m dbctl status
python -m dbctl status --format json
python -m dbctl list-backups
python -m dbctl restore-check --engine postgres
```

PostgreSQL examples:

```bash
docker compose exec postgres-primary psql -U "$POSTGRES_ADMIN_USER" -d "$POSTGRES_DB" -c "SELECT 1;"
```

MySQL examples:

```bash
docker compose exec mysql-primary mysql -u root -p"$MYSQL_ROOT_PASSWORD" -e "SELECT 1;"
```

InfluxDB examples depend on version and must be documented accordingly.

---

## Required runbooks

Create:

```text
runbooks/database-down.md
runbooks/backup-failure.md
runbooks/restore-validation-failure.md
runbooks/postgres-replica-lag.md
runbooks/mysql-replication-failure.md
runbooks/slow-queries.md
runbooks/disk-space-incident.md
runbooks/upgrade-plan.md
runbooks/log-investigation.md
```

If replication is not implemented, the replica-related runbooks should be marked as planned or conceptual.

---

## Quality rules

- no vague advice without commands;
- no production claims;
- include validation steps;
- include limitations;
- include log investigation section where relevant;
- keep runbooks concise enough to be usable during an incident.
