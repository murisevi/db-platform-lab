# Replication Concepts

This lab includes a basic PostgreSQL primary/replica setup behind the optional
Docker Compose `replication` profile. It is intended to demonstrate replication
concepts and operational checks, not production-grade high availability.

## PostgreSQL

Start the core services:

```bash
make up
make health
```

Start the optional replica:

```bash
docker compose -f docker-compose.yml --profile replication up -d
```

Check replication:

```bash
bash scripts/check_replication.sh
python -m dbctl replication-status
```

The `postgres-replica` service:

- uses the same `postgres:16` image as the primary;
- bootstraps from `postgres-primary` with `pg_basebackup`;
- stores data in the named volume `postgres_replica_data`;
- publishes `127.0.0.1:${POSTGRES_REPLICA_PORT:-5433}`;
- remains disabled unless the `replication` profile is selected.

The check script verifies:

- `postgres-replica` is running;
- `postgres-primary` reports an active `pg_stat_replication` connection;
- the replica reports `pg_is_in_recovery() = true`;
- byte lag between receive and replay LSNs.

## MySQL

MySQL replication is documented as future work. A clean MySQL replica needs a
repeatable bootstrap flow for:

- replication user creation;
- initial data copy or clone;
- binary log coordinates or GTID setup;
- `CHANGE REPLICATION SOURCE TO ...`;
- status checks through `SHOW REPLICA STATUS`.

That is intentionally not forced into this phase because a fragile replica would
destabilize the working backup/restore and health-check workflows.

## Monitoring

Prometheus/Grafana do not yet include replica-specific panels or alerts. The
current reliable replication check is:

```bash
bash scripts/check_replication.sh
```

Future monitoring work can expose script-generated metrics such as:

```text
dblab_replication_up{engine="postgresql"} 1
dblab_replication_lag_bytes{engine="postgresql"} 0
```

## Limitations

- This is a local lab primary/replica concept, not automatic failover.
- No production HA manager is included.
- MySQL replication is not implemented.
- PostgreSQL replica data is stored in a local Docker named volume; remove that
  volume to force a fresh `pg_basebackup`.
- Existing backup/restore scripts continue to target the primary only.
