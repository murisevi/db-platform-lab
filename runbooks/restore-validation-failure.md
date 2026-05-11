# Runbook: Restore Validation Failure

## Purpose

Diagnose PostgreSQL or MySQL restore-check failures.

## Symptoms

- `make restore-check` exits non-zero.
- `validate_postgres_restore.sh` or `validate_mysql_restore.sh` reports checksum,
  restore, or SQL assertion failures.

## Impact

The affected backup cannot be trusted until validation succeeds.

## Initial Checks

```bash
make ps
make health
python -m dbctl list-backups
make restore-check-postgres
make restore-check-mysql
```

## Diagnosis Commands

```bash
ls -la backups/postgres
ls -la backups/mysql
ls -la logs/restore-validation
docker compose logs --tail=100 postgres-primary
docker compose logs --tail=100 mysql-primary
```

PowerShell equivalents:

```powershell
Get-ChildItem .\backups\postgres
Get-ChildItem .\backups\mysql
Get-ChildItem .\logs\restore-validation
```

## Log Investigation

Read the newest validation log under `./logs/restore-validation`. If ELK is
running, search for `restore validation`, `checksum`, or `assertion`.

## Mitigation

Do not publish or rely on the failing backup. Create a fresh backup and validate
it:

```bash
make backup-postgres
make restore-check-postgres
make backup-mysql
make restore-check-mysql
```

## Recovery

If fresh validation still fails, inspect seed data assumptions and validation SQL
in the relevant script. Fix only the broken Phase 2 validation path and rerun the
engine-specific check.

## Validation

```bash
make restore-check
python -m dbctl list-backups
```

The latest PostgreSQL and MySQL validation logs should end successfully.

## Prevention

Keep seed SQL and validation assertions aligned when changing schemas or sample
data.

## Related Metrics And Alerts

Restore-validation metrics are future work; use script exit codes and logs.

## Known Limitations

This lab validates PostgreSQL and MySQL restores only.
