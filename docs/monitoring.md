# Monitoring

Phase 5 adds a minimal local Prometheus and Grafana stack.

## Services

Start the monitoring stack with:

```bash
make up-monitoring
```

This uses `docker-compose.yml` plus `docker-compose.monitoring.yml` and starts:

- `prometheus` on `http://localhost:9090`;
- `grafana` on `http://localhost:3000`;
- `postgres-exporter` on `http://localhost:9187`;
- `mysql-exporter` on `http://localhost:9104`.

Grafana default local credentials come from `.env.example`:

```text
admin / local_grafana_password
```

These credentials are local-lab only and not suitable for production.

## Prometheus

Prometheus config lives in:

```text
monitoring/prometheus/prometheus.yml
monitoring/prometheus/alert_rules.yml
```

Configured scrape jobs:

- `prometheus`;
- `postgres-exporter`;
- `mysql-exporter`.
- `influxdb`.

Configured alerts:

- `DatabaseInstanceDown` using `pg_up` and `mysql_up`;
- `InfluxDBMetricsDown` using Prometheus scrape `up`;
- `PostgreSQLExporterDown` using Prometheus scrape `up`;
- `MySQLExporterDown` using Prometheus scrape `up`.

## Grafana

Grafana provisioning lives in:

```text
monitoring/grafana/provisioning/
monitoring/grafana/dashboards/
```

The provisioned dashboard is:

```text
Database Platform Lab - Overview
```

It shows PostgreSQL exporter reachability, MySQL exporter reachability, database
availability, PostgreSQL active connections, and MySQL connected threads.

## Current Limitations

Backup age/status and restore-validation alerts are not implemented yet because
the backup scripts do not currently publish Prometheus textfile or HTTP metrics.
The backup metadata files are available under `./backups`, but this phase avoids
adding a custom metrics exporter. PostgreSQL replication is currently checked by
`bash scripts/check_replication.sh`; replica-specific Prometheus metrics and
`ReplicationLagHigh` alerts are future work. Disk-space alerts are also out of
scope until a host/container metrics source is added.

On Windows, if Docker reports that `127.0.0.1:3306` is unavailable when starting
the combined stack, set `MYSQL_PORT=3307` in your local `.env` and rerun
`make up-monitoring`.
