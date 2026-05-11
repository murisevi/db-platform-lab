# Architecture

`db-platform-lab` is a local database platform operations prototype inspired by
DBaaS/DBOD concepts. It is not an official CERN implementation and does not
claim production-grade high availability.

## Runtime Layers

- Core data services run in Docker Compose: PostgreSQL, MySQL, and InfluxDB.
- Bash scripts provide health checks, backup, restore validation, and optional
  PostgreSQL replication checks.
- The Python CLI `dbctl` wraps the operational scripts for terminal and CI use.
- The Flask API exposes local JSON endpoints for health, instances, backups,
  fixed backup actions, and optional replication status.
- The Angular dashboard consumes the Flask API for a compact operator view.
- Prometheus, Grafana, Rundeck, and ELK are optional Compose stacks layered on
  top of the core services.
- `compose.yaml` combines those layers for Docker Desktop demos and adds
  containerized API/dashboard services with direct links to the local tools.

## Data And Artifacts

- Database state uses Docker named volumes.
- Generated backups are written under `./backups`.
- Script and smoke-test logs are written under `./logs`.
- Local `.env`, backups, logs, caches, and dependency folders are ignored and
  should not be committed.

## Portability

The repository is developed on Windows with Docker Desktop, PowerShell, and Git
Bash. Commands use relative paths and Bash scripts are invoked as
`bash scripts/name.sh`. The same Compose and test commands are intended to run
on Linux CI runners.
