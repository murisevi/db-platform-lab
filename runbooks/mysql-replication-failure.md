# Runbook: MySQL Replication Failure

## Purpose

Describe how MySQL replication would be investigated once implemented. MySQL
replication is currently documented as a future enhancement in this lab.

## Symptoms

- A future `mysql-replica` service is stopped or unhealthy.
- `SHOW REPLICA STATUS` reports SQL or IO thread errors.
- Replica data is stale compared with `mysql-primary`.

## Impact

There is no current runtime impact because MySQL replication is not implemented.
The primary MySQL service, health checks, backups, and restore validation remain
the supported workflows.

## Initial checks

Current supported checks:

```bash
make up
make health
docker compose ps mysql-primary
make backup-mysql
make restore-check-mysql
```

## Diagnosis commands

Future replica status command:

```bash
docker compose exec mysql-replica mysql -uroot -p"$MYSQL_ROOT_PASSWORD" -e "SHOW REPLICA STATUS\G"
```

Primary binary log state:

```bash
docker compose exec mysql-primary mysql -uroot -p"$MYSQL_ROOT_PASSWORD" -e "SHOW MASTER STATUS\G"
```

## Log investigation

If a future replica exists, inspect:

```bash
docker compose logs --tail=100 mysql-replica
```

If ELK is running, search for:

```text
message : "replication" and message : "mysql"
message : "Replica_IO_Running"
message : "Replica_SQL_Running"
```

## Mitigation

Not applicable until the MySQL replica profile is implemented.

## Recovery

Future recovery should recreate the replica from a known primary snapshot or
dump, then configure replication from an explicit binary log position or GTID
state.

## Validation

Future validation should prove:

- `Replica_IO_Running` is `Yes`;
- `Replica_SQL_Running` is `Yes`;
- lag is within the lab threshold;
- a known seed row is visible on the replica.

## Prevention

- Keep replication bootstrap scripted and idempotent.
- Avoid manual replica changes.
- Record binlog position or GTID state during bootstrap.

## Related metrics/alerts

Future work can add MySQL replica exporter queries and a `ReplicationLagHigh`
alert.

## Known limitations

- MySQL replication is not implemented in the current Docker Compose profile.
- This runbook is conceptual until a clean MySQL replica bootstrap is added.
