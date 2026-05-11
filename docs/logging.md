# Logging

Phase 9 adds a minimal local ELK stack configured for centralized log search in
this prototype. It is intentionally lightweight and local-only.

## Start

```bash
make up-elk
docker compose -f docker-compose.yml -f docker-compose.elk.yml ps
```

Local URLs:

- Elasticsearch: `http://localhost:9200`
- Kibana: `http://localhost:5601`

Security is disabled for this local lab stack. Do not use this configuration for
shared or production environments.

## Services

- `elasticsearch`: single-node Elasticsearch with a named data volume.
- `kibana`: local UI for searching indexed logs.
- `filebeat`: ships project log files from `./logs`.

## Log Sources

Collected now:

- `./logs/*.log`
- `./logs/**/*.log`

Filebeat mounts `./logs` into the container at `/var/log/db-platform-lab`, which
keeps the path relative and portable from PowerShell on Windows.

Not collected yet:

- Docker container JSON logs.

Docker Desktop on Windows does not expose a stable, portable host path equivalent
to `/var/lib/docker/containers`. Container log collection is therefore documented
as a limitation instead of adding a fragile host-specific bind mount.

## Smoke Test

Run this once before claiming end-to-end ingestion in a demo. Docker image pulls
can fail on restricted networks even when the repository configuration is valid.

Create a local test log:

```powershell
Add-Content -Path .\logs\elk-smoke.log -Value "INFO local ELK smoke test"
```

Check Elasticsearch:

```powershell
curl.exe http://localhost:9200/_cat/indices?v
curl.exe "http://localhost:9200/filebeat-*/_search?q=elk-smoke&pretty"
```

In Kibana, open Discover and create a data view for:

```text
filebeat-*
```

Useful filters:

```text
environment : "local"
component : "scripts"
message : "ERROR"
message : "backup"
```

## Grafana vs Kibana

- Use Grafana for metrics, trends, health state, and alert status.
- Use Kibana for detailed log messages and investigation context.

## Resource Notes

Elasticsearch uses `ES_JAVA_OPTS=-Xms512m -Xmx512m`. Docker Desktop should have
enough memory allocated for the database containers plus ELK before running the
full stack.
