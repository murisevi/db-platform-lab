# db-platform-lab

`db-platform-lab` is a local database platform operations lab inspired by DBaaS platforms and database-as-a-service operational patterns. 
It is a neutral portfolio prototype for
practicing database lifecycle operations, health checks, backup and restore
validation, monitoring, orchestration, API/dashboard integration, centralized
logging concepts, CI checks, and configuration-management examples.

This is a local lab, not an official CERN implementation and not a
production-grade high-availability platform.

## Architecture

```mermaid
flowchart LR
  operator[Operator / PowerShell / Git Bash] --> make[Make targets]
  make --> compose[Docker Compose]
  compose --> pg[(PostgreSQL)]
  compose -. replication profile .-> pgrep[(PostgreSQL replica)]
  compose --> mysql[(MySQL)]
  compose --> influx[(InfluxDB)]
  make --> scripts[Bash operations scripts]
  scripts --> backups[(./backups)]
  scripts --> logs[(./logs)]
  cli[dbctl Python CLI] --> scripts
  api[Flask API] --> scripts
  frontend[Angular dashboard] --> api
  prometheus[Prometheus] --> pg
  prometheus --> mysql
  grafana[Grafana] --> prometheus
  rundeck[Rundeck jobs] --> scripts
  filebeat[Filebeat] --> logs
  filebeat --> elastic[(Elasticsearch)]
  kibana[Kibana] --> elastic
```

## Implemented Features

- PostgreSQL, MySQL, and InfluxDB local services with Docker Compose.
- Deterministic seed data and health checks.
- Bash backup scripts with metadata and checksums.
- PostgreSQL and MySQL restore validation against isolated validation databases.
- Minimal InfluxDB 1.8 backup support; restore validation is documented as a limitation.
- Python CLI named `dbctl`.
- Flask API for health, instances, backup metadata, and fixed backup actions.
- Angular dashboard connected to the Flask API.
- Prometheus and Grafana monitoring with PostgreSQL and MySQL exporters.
- Rundeck job definitions that wrap existing scripts.
- Minimal ELK stack configured to collect project log files from `./logs`.
- GitLab CI definition for lint, tests, integration smoke checks, and docs checks.
- Lightweight Puppet samples for PostgreSQL, MySQL, and exporters.
- Optional PostgreSQL replication profile with a basic status check.

## Quickstart

### Docker Desktop Full Stack

Open Docker Desktop, select this project as a Compose stack, and start
`compose.yaml`. The first start builds the Flask API, Angular dashboard, and
Rundeck helper image, so it can take a few minutes.

Then open the operational dashboard:

```text
http://localhost:4200
```

The dashboard includes direct links to the local API, Prometheus, Grafana,
Rundeck, Kibana, and Elasticsearch. No local Python, Node, Bash, or `make`
process is needed for this Docker Desktop path.

Terminal fallback for the same full stack:

```powershell
docker compose -f compose.yaml up -d --build
```

Stop the full stack from Docker Desktop, or with:

```powershell
make down-all
```

### Core Database Stack

From PowerShell on Windows, with Docker Desktop running:

```powershell
cp .env.example .env
make up
make ps
make health
```

If `make` is unavailable:

```powershell
docker compose -f docker-compose.yml up -d
docker compose -f docker-compose.yml ps
bash scripts/healthcheck.sh
```

Stop the core database services:

```powershell
make down
```

## Windows Notes

- Bash scripts are invoked as `bash scripts/name.sh`; Git Bash is expected on Windows.
- Docker Compose commands are intended to run from PowerShell without WSL.
- Paths are relative, such as `./logs` and `./backups`.
- If Docker reports that `127.0.0.1:3306` is unavailable, set `MYSQL_PORT=3307`
  in your local `.env` and rerun `make up`.
- `.env`, generated backups, logs, dependency folders, and Docker volumes should
  not be committed.
- Before publishing, confirm the project folder is its own Git repository root
  and that generated artifacts are ignored with `git status --ignored --short`.

## Services And Ports

| Component | Command | URL or port |
|---|---|---|
| PostgreSQL | `make up` | `127.0.0.1:${POSTGRES_PORT:-5432}` |
| PostgreSQL replica | `docker compose -f docker-compose.yml --profile replication up -d` | `127.0.0.1:${POSTGRES_REPLICA_PORT:-5433}` |
| MySQL | `make up` | `127.0.0.1:${MYSQL_PORT:-3306}` |
| InfluxDB | `make up` | `http://localhost:${INFLUXDB_PORT:-8086}` |
| Flask API | `make up-all` or `make api-run` | `http://localhost:${API_PORT:-5000}` |
| Angular dashboard | `make up-all` or `make frontend-run` | `http://localhost:${FRONTEND_PORT:-4200}` |
| Prometheus | `make up-monitoring` | `http://localhost:${PROMETHEUS_PORT:-9090}` |
| Grafana | `make up-monitoring` | `http://localhost:${GRAFANA_PORT:-3000}` |
| Rundeck | `make up-rundeck` | `http://localhost:${RUNDECK_PORT:-4440}` |
| Elasticsearch | `make up-elk` | `http://localhost:${ELASTICSEARCH_PORT:-9200}` |
| Kibana | `make up-elk` | `http://localhost:${KIBANA_PORT:-5601}` |

Default dashboard credentials are intentionally insecure local-lab values:

- Grafana: `admin / local_grafana_password`
- Rundeck: `admin / local_rundeck_password`

## Backup And Restore Validation

```powershell
make backup-postgres
make restore-check-postgres
make backup-mysql
make restore-check-mysql
make backup-influxdb
make backup
make restore-check
```

Backups are generated under:

- `./backups/postgres`
- `./backups/mysql`
- `./backups/influxdb`

PostgreSQL and MySQL restore checks validate checksums, restore into isolated
validation databases, and run SQL assertions against seed data. InfluxDB backup
is implemented for InfluxDB 1.8, but restore validation is not implemented yet.

## Python CLI

```powershell
python -m pip install -e ./cli
python -m dbctl status
python -m dbctl status --format json
python -m dbctl health
python -m dbctl backup --engine postgres
python -m dbctl backup --engine mysql
python -m dbctl backup --engine influxdb
python -m dbctl restore-check --engine postgres
python -m dbctl restore-check --engine mysql
python -m dbctl list-backups
make test-cli
```

## Flask API

Docker Desktop starts the API as the `dblab-api` service through `compose.yaml`.
For local development outside containers:

```powershell
python -m pip install -e ./api
make api-run
```

Implemented endpoints:

```text
GET  /health
GET  /api/instances
GET  /api/instances/<instance_id>/status
GET  /api/backups
GET  /api/replication
POST /api/instances/<instance_id>/backup
```

The API maps known instance IDs to fixed scripts and does not accept arbitrary
shell commands from HTTP requests.

## Angular Dashboard

Docker Desktop serves the dashboard as the `dblab-frontend` service at
`http://localhost:4200`. For local development outside containers:

Start the API in one PowerShell session:

```powershell
python -m pip install -e ./api
make api-run
```

Start the dashboard in another:

```powershell
make frontend-install
make frontend-run
```

The dev server proxies `/health` and `/api/*` to `http://127.0.0.1:5000`.
If you change `API_PORT`, update `frontend/proxy.conf.json` to match.

## Monitoring

```powershell
make up-monitoring
```

Prometheus and Grafana provide a basic local view of database/exporter
availability. Backup age/status and restore-validation metrics are future work.

## Replication Concepts

Start the optional PostgreSQL replica:

```powershell
docker compose -f docker-compose.yml --profile replication up -d
bash scripts/check_replication.sh
python -m dbctl replication-status
```

The profile adds `postgres-replica`, bootstrapped with `pg_basebackup` from
`postgres-primary`. MySQL replication is documented as future work rather than
forced into a fragile setup.

## Rundeck

```powershell
make up-rundeck
```

Rundeck imports version-controlled jobs from `rundeck/jobs/` for health checks,
PostgreSQL/MySQL backups, InfluxDB backup, and PostgreSQL/MySQL restore checks.
The local lab image includes Docker CLI access through the mounted Docker socket
so jobs can wrap the existing repository scripts from `/workspace`.
On Linux hosts, if the socket group is not `0`, set `DOCKER_GID` in `.env` to
the group ID that owns `/var/run/docker.sock`.

## ELK Logging

```powershell
make up-elk
```

Filebeat collects:

- `./logs/*.log`
- `./logs/**/*.log`

Docker container JSON log collection is not enabled because Docker Desktop on
Windows does not expose a stable, portable host path like
`/var/lib/docker/containers`.

## CI And Quality

Local wrappers:

```powershell
make lint
make test
make test-python
make test-shell
make test-compose
make test-integration
```

`.gitlab-ci.yml` defines `lint`, `test`, `integration`, and `docs` stages for
Linux runners. It uses local lab credentials from `.env.example` and does not
require real secrets.

## Puppet Samples

The `puppet/` directory contains illustrative manifests and templates for
PostgreSQL, MySQL, and exporters. Docker Compose remains the runtime for this
lab; Puppet is included to demonstrate configuration-management awareness.

## Limitations

- This is a local lab prototype, not a production DBaaS or HA platform.
- It is inspired by DBOD concepts but is not an official CERN implementation.
- InfluxDB restore validation is not implemented.
- MySQL replication is documented but not implemented.
- Rundeck and the API use the local Docker socket for lab automation; this is
  convenient for Docker Desktop but not a production security pattern.
- ELK Docker container log collection is intentionally omitted for Windows
  portability.
- PostgreSQL replication is implemented as a basic optional profile; automatic
  failover and MySQL replication remain future concepts.

## CV-Ready Summary

Built a local database platform operations lab running PostgreSQL, MySQL, and
InfluxDB with Docker Compose; automated health checks, backups, restore
validation, and basic PostgreSQL replication checks with Bash and Python;
exposed operational state through a Flask API and Angular dashboard; added
Prometheus/Grafana monitoring, Rundeck job definitions, ELK log-search concepts,
GitLab CI checks, Puppet samples, and operator-focused documentation.
