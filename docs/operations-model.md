# Operations Model

The lab models a small database platform team workflow without claiming to be a
production service.

## Daily Commands

```powershell
make up
make ps
make health
python -m dbctl status --format json
```

## Backup And Restore Validation

```powershell
make backup
make restore-check
```

PostgreSQL and MySQL backups are restored into isolated validation databases and
checked against known seed data. InfluxDB backup exists for the local InfluxDB
1.8 setup; restore validation is documented as a limitation.

## Observability And Orchestration

- `make up-monitoring` starts Prometheus, Grafana, and database exporters.
- `make up-rundeck` starts a local Rundeck UI with importable jobs wrapping the
  existing scripts.
- `make up-elk` starts the configured ELK stack for project log files under
  `./logs`.

## Incident Response

Use the runbooks in `runbooks/` for database availability, backup failures,
restore validation failures, slow queries, disk pressure, replication concepts,
and log investigation.
