# Runbook: PostgreSQL Replica Lag

## Purpose

Investigate lag or streaming failure in the optional PostgreSQL replication
profile.

## Symptoms

- `bash scripts/check_replication.sh` fails.
- `postgres-replica` is unhealthy or not running.
- Primary reports no active row in `pg_stat_replication`.

## Impact

Read-only replica demonstrations may be stale or unavailable. This does not
affect the core primary database workflow unless the primary itself is down.

## Initial checks

```bash
make up
make health
docker compose --profile replication ps
bash scripts/check_replication.sh
```

## Diagnosis commands

Primary sender state:

```bash
docker compose exec postgres-primary psql -U "$POSTGRES_USER" -d postgres -c "SELECT application_name, state, sync_state, sent_lsn, replay_lsn FROM pg_stat_replication;"
```

Replica recovery state:

```bash
docker compose exec postgres-replica psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -c "SELECT pg_is_in_recovery(), pg_last_wal_receive_lsn(), pg_last_wal_replay_lsn();"
```

Replica logs:

```bash
docker compose logs --tail=100 postgres-replica
```

## Log investigation

If ELK is running, search project logs for:

```text
component : "scripts" and message : "replication"
message : "postgres-replica"
```

Otherwise inspect:

```powershell
Get-ChildItem .\logs\replication -Filter *.log
```

## Mitigation

Restart the replica:

```bash
docker compose --profile replication restart postgres-replica
bash scripts/check_replication.sh
```

## Recovery

If the replica volume is stale, recreate only the replica:

```bash
docker compose --profile replication stop postgres-replica
docker volume rm db-platform-lab_postgres_replica_data
docker compose --profile replication up -d postgres-replica
bash scripts/check_replication.sh
```

## Validation

The check passes when:

```bash
bash scripts/check_replication.sh
```

reports the replica is streaming and `pg_is_in_recovery()` is true.

## Prevention

- Keep the primary healthy before starting the replica.
- Avoid manual writes to the replica.
- Recreate the replica volume after incompatible primary reset experiments.

## Related metrics/alerts

Replica-specific Prometheus metrics are future work. Use
`scripts/check_replication.sh` for the current lab validation.

## Known limitations

- No automatic failover.
- No replica backup target.
- This is a local lab replication concept, not a production HA design.
