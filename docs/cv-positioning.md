# CV Positioning

Use this file to describe the project truthfully in a CV, README, or cover
letter. Keep the wording anchored in local-lab and prototype language.

## Project Summary

Built a local database platform operations lab inspired by DBaaS/DBOD concepts,
running PostgreSQL, MySQL, and InfluxDB with Docker Compose, Bash/Python
automation, Flask API, Angular dashboard, Prometheus/Grafana monitoring, Rundeck
job definitions, minimal ELK log collection configuration, GitLab CI checks, Puppet-style
configuration-management examples, basic PostgreSQL replication checks, and
operational runbooks.

## CV Bullets

- Built a local database platform operations lab running PostgreSQL, MySQL, and InfluxDB with Docker Compose.
- Automated database health checks, backup workflows, checksum generation, and PostgreSQL/MySQL restore validation using Bash scripts.
- Implemented a Python CLI named `dbctl` to expose health, status, backup, restore-check, and backup-list workflows.
- Built a minimal Flask API exposing health, database instance status, backup metadata, and fixed backup actions with allowlisted instance IDs.
- Built a minimal Angular dashboard connected to the Flask API to display API health, database instances, and backup metadata.
- Integrated Prometheus and Grafana with PostgreSQL and MySQL exporters for local database availability and operational visibility.
- Added Rundeck job definitions for health checks, backups, and restore validation by wrapping existing operational scripts.
- Configured a minimal local ELK stack using Filebeat, Elasticsearch, and Kibana to collect project log files from `./logs`.
- Added GitLab CI jobs for shell checks, Python tests, Docker Compose validation, integration smoke checks, and documentation consistency checks.
- Added lightweight Puppet manifests and templates to demonstrate configuration-management patterns for PostgreSQL, MySQL, and exporters.
- Added an optional PostgreSQL replication profile and status check script to demonstrate primary/replica concepts.
- Documented operational workflows, limitations, and log investigation steps for a local database platform prototype.

## Cover Letter Wording

Acceptable:

> I built a local database platform lab inspired by CERN's DBOD service to strengthen my practical understanding of database operations, monitoring, backup/recovery, and platform automation.

Avoid:

> I built CERN DBOD.
> I recreated CERN's DBOD.
> I implemented production-grade high availability.

## Honesty Rules

Use:

- local lab;
- prototype;
- basic;
- simulated;
- concepts;
- minimal;
- proof of concept.

Avoid:

- production-grade;
- enterprise-ready;
- complete DBaaS;
- real HA;
- CERN implementation.
