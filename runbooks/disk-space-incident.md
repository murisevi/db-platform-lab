# Runbook: Disk Space Incident

## Purpose

Respond when local backups, logs, Docker images, or volumes consume too much
space.

## Symptoms

- Docker Desktop reports low disk space.
- Backups fail while writing under `./backups`.
- Elasticsearch or databases fail to start.

## Impact

Database services, backups, ELK, and CI-style local checks may fail.

## Initial Checks

```bash
docker system df
make ps
```

PowerShell:

```powershell
Get-ChildItem .\backups -Recurse | Sort-Object Length -Descending | Select-Object -First 20
Get-ChildItem .\logs -Recurse | Sort-Object Length -Descending | Select-Object -First 20
```

## Diagnosis Commands

```bash
docker volume ls
docker image ls
python -m dbctl list-backups
```

## Log Investigation

Check recent files in `./logs` for repeated failures that may be creating noisy
logs.

## Mitigation

Remove only disposable generated artifacts that you no longer need:

```powershell
Get-ChildItem .\logs -Recurse
Get-ChildItem .\backups -Recurse
```

Delete specific old files manually after confirming they are not needed for a
demo or restore validation.

## Recovery

Restart affected services after freeing space:

```bash
make up
make health
```

## Validation

```bash
make backup-postgres
make restore-check-postgres
```

Repeat for MySQL if the incident affected backup storage.

## Prevention

Do not commit generated backups or logs. Periodically remove old local artifacts
after recording any demo evidence you need.

## Related Metrics And Alerts

Disk-space metrics are not implemented in this local lab.

## Known Limitations

This runbook avoids destructive Docker prune commands. Use Docker Desktop UI or
manual cleanup when you need broader cleanup.
