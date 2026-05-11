# Runbook: Database Down

## Purpose

Diagnose and recover a local PostgreSQL, MySQL, or InfluxDB service that is not
running or not healthy.

## Symptoms

- `make health` fails.
- `docker compose ps` shows an exited or unhealthy database container.
- API or dashboard instance health reports degraded or down.

## Impact

Backups, restore validation, monitoring exporters, and dashboard/API status can
fail for the affected engine.

## Initial Checks

```bash
make ps
make health
docker compose ps
python -m dbctl status --format json
```

## Diagnosis Commands

```bash
docker compose logs --tail=100 postgres-primary
docker compose logs --tail=100 mysql-primary
docker compose logs --tail=100 influxdb
docker compose config --quiet
```

## Log Investigation

Check `./logs` for script failures. If ELK is running, search Kibana for the
affected service name and `ERROR`.

## Mitigation

Restart only the affected service first:

```bash
docker compose up -d postgres-primary
docker compose up -d mysql-primary
docker compose up -d influxdb
```

## Recovery

If the service still fails, stop and restart the core stack:

```bash
make down
make up
```

Do not remove named volumes unless you intentionally want to discard local lab
data.

## Validation

```bash
make ps
make health
python -m dbctl status --format json
```

## Prevention

Keep Docker Desktop running, avoid host port conflicts, and keep `.env` values
consistent with the documented service ports.

## Related Metrics And Alerts

- Prometheus `up` targets.
- Database exporter availability alerts.

## Known Limitations

This runbook covers local lab recovery only. It does not provide failover or
production incident handling.
