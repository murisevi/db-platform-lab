# Runbook: Log Investigation

## Purpose

Use this runbook to investigate local lab errors through project log files and
the optional ELK stack.

## Symptoms

- `make health`, backup, or restore validation reports an error.
- The Flask API or dashboard shows a failed request.
- A script writes `ERROR`, `WARN`, `failed`, or `timeout` messages.

## Impact

Operators may lose visibility into why a local workflow failed. Database
services can still be running while scripts, API calls, or validation checks
fail.

## Initial checks

```bash
make ps
make health
docker compose ps
```

```powershell
Get-ChildItem .\logs -Recurse -Filter *.log
```

## Diagnosis commands

Check recent project logs from PowerShell:

```powershell
Get-ChildItem .\logs -Recurse -Filter *.log |
  Sort-Object LastWriteTime -Descending |
  Select-Object -First 10 FullName,LastWriteTime
```

Search for errors:

```powershell
Select-String -Path .\logs\*.log -Pattern "ERROR","failed","timeout" -CaseSensitive:$false
```

Check container status:

```bash
docker compose ps
docker compose logs --tail=100 postgres-primary mysql-primary influxdb
```

## Log investigation

Start ELK if it is not running:

```bash
make up-elk
```

Create a Kibana data view:

```text
filebeat-*
```

Useful Kibana searches:

```text
environment : "local" and message : "ERROR"
component : "scripts" and message : "backup"
message : "restore" and message : "failed"
```

Elasticsearch API checks:

```powershell
curl.exe http://localhost:9200/_cat/indices?v
curl.exe "http://localhost:9200/filebeat-*/_search?q=ERROR&pretty"
```

## Mitigation

- If a database is down, run `make up` and then `make health`.
- If a backup failed, rerun the specific backup target after checking the log.
- If ELK is unavailable, continue with direct `Get-ChildItem` and
  `Select-String` searches in `./logs`.

## Recovery

After fixing the failing service or script input, rerun the failed workflow:

```bash
make health
make backup
make restore-check
```

Restart ELK only if Kibana or Filebeat is stale:

```bash
docker compose -f docker-compose.yml -f docker-compose.elk.yml up -d
```

## Validation

Confirm services and logs are visible:

```bash
docker compose ps
```

Confirm Filebeat indexed data:

```powershell
curl.exe http://localhost:9200
curl.exe http://localhost:5601
Add-Content -Path .\logs\elk-smoke.log -Value "INFO log investigation validation"
curl.exe "http://localhost:9200/filebeat-*/_search?q=investigation&pretty"
```

## Prevention

- Keep scripts writing clear `INFO`, `WARN`, and `ERROR` messages.
- Keep generated logs under `./logs` so Filebeat can collect them.
- Use Grafana for metrics and Kibana for detailed log context.

## Related metrics/alerts

- Grafana database availability panels.
- Prometheus database/exporter up alerts.
- Future backup/restore validation metrics when implemented.

## Known limitations

- This local ELK stack disables Elasticsearch security.
- Docker container JSON logs are not collected on Windows because Docker Desktop
  does not provide a portable host path for them.
- This runbook does not replace database-specific diagnostics for slow queries,
  replication, or disk pressure.
