# Prometheus and Grafana Monitoring Spec

This file defines monitoring requirements.

Read this file when working on Prometheus, Grafana, exporters, alert rules, dashboards, or monitoring docs.

---

## 1. Purpose

Monitoring is a first-class part of this project. It should show database availability, operational health, backup status, restore validation status, and basic performance indicators.

---

## 2. Required components

- Prometheus;
- Grafana;
- PostgreSQL exporter;
- MySQL exporter;
- optional node/container exporter;
- optional custom script metrics.

Locations:

```text
monitoring/prometheus/prometheus.yml
monitoring/prometheus/alert_rules.yml
monitoring/grafana/provisioning/
monitoring/grafana/dashboards/
```

---

## 3. Required dashboards

At minimum:

1. Database availability
   - PostgreSQL up/down;
   - MySQL up/down;
   - InfluxDB up/down if exposed.

2. Database performance indicators
   - active connections;
   - transaction/query indicators where available;
   - database size or table counts where practical.

3. Backup and restore validation
   - latest backup timestamp;
   - latest backup status;
   - latest restore validation status;
   - backup age by engine.

4. Replication, if enabled
   - PostgreSQL replica status;
   - MySQL replica status;
   - lag indicator.

---

## 4. Required alerts

Implement alert rules for:

- database instance down;
- backup older than expected;
- restore validation failure;
- high connection usage;
- replica not running or replication lag above threshold;
- low disk/free space indicator if available.

Name alerts clearly:

```text
DatabaseInstanceDown
BackupTooOld
RestoreValidationFailed
HighDatabaseConnections
ReplicationLagHigh
```

---

## 5. Backup metrics

Backup and restore scripts should emit metrics if practical.

Suggested textfile metrics:

```text
dblab_backup_last_success_timestamp{engine="postgresql"} 1778157600
dblab_backup_last_status{engine="postgresql"} 1
dblab_restore_validation_last_success_timestamp{engine="postgresql"} 1778157900
dblab_restore_validation_last_status{engine="postgresql"} 1
```

Status convention:

- `1` success;
- `0` failure.

---

## 6. Prometheus config

Prometheus must scrape:

- Prometheus itself;
- PostgreSQL exporter;
- MySQL exporter;
- optional node/container exporter;
- optional Flask API metrics if added.

Keep scrape intervals reasonable for a local lab.

---

## 7. Grafana provisioning

Dashboards must be reproducible.

Use provisioning files and dashboard JSON files. Do not require manual dashboard creation for the main demo.

Document:

- Grafana URL;
- default lab credentials;
- dashboard names;
- expected panels.

---

## 8. Documentation

Update:

- `docs/monitoring.md`;
- README monitoring section;
- relevant runbooks with metric names and dashboard references.

Include commands:

```bash
make up-monitoring
make health
make backup
make restore-check
```
