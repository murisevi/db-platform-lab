# Runbook: Slow Queries

## Purpose

Provide a local-lab checklist for investigating suspected slow database queries.

## Symptoms

- Dashboard/API calls feel slow.
- Manual SQL commands take longer than expected.
- Grafana shows unusual database activity.

## Impact

Local operations such as health checks, backups, or restore validation may take
longer and make demos harder to interpret.

## Initial Checks

```bash
make health
docker compose ps
```

## Diagnosis Commands

PostgreSQL:

```bash
docker compose exec postgres-primary psql -U "$POSTGRES_ADMIN_USER" -d "$POSTGRES_DB" -c "SELECT pid, state, query FROM pg_stat_activity WHERE state <> 'idle';"
```

MySQL:

```bash
docker compose exec mysql-primary mysql -u root -p"$MYSQL_ROOT_PASSWORD" -e "SHOW FULL PROCESSLIST;"
```

## Log Investigation

Check database container logs and `./logs`. If ELK is running, search for
`slow`, `timeout`, the engine name, or the failing command.

## Mitigation

Stop repeated local commands that are creating load. Restart only the affected
service if it is stuck and no important local work is running.

## Recovery

Re-run the original workflow after the service is healthy:

```bash
make health
make backup
make restore-check
```

## Validation

Confirm the suspected query or workflow now completes within the expected local
demo time.

## Prevention

Keep seed data small and avoid adding heavy queries to health checks or
dashboard endpoints.

## Related Metrics And Alerts

Use Grafana database panels and exporter availability as context. Detailed query
performance dashboards are future work.

## Known Limitations

This is a local troubleshooting guide, not a full performance-tuning process.
