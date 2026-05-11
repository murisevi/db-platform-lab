# Implementation Roadmap

This roadmap is ordered by role impact and implementation dependency.

---

## Phase 0 — Project skeleton

Deliver:

- repository structure;
- README draft;
- Makefile skeleton;
- `.env.example`;
- `.gitignore`;
- base docs;
- optional local assistant instructions, kept out of published commits when used;
- detailed specs.

Acceptance:

- `make help` works;
- README clearly explains the project;
- docs distinguish implemented/planned work.

---

## Phase 1 — Core databases

Deliver:

- PostgreSQL primary with research-context seed data;
- MySQL primary with detector-context seed data;
- InfluxDB with synthetic time-series metrics;
- Docker health checks;
- `make up`, `make down`, `make ps`.

Acceptance:

- `make up` starts PostgreSQL, MySQL, and InfluxDB;
- seed data is queryable;
- health checks pass.

---

## Phase 2 — Health checks, backup, restore validation

Deliver:

- `scripts/lib/common.sh`;
- healthcheck script;
- PostgreSQL backup/restore scripts;
- MySQL backup/restore scripts;
- InfluxDB backup script;
- restore validation scripts for PostgreSQL and MySQL;
- metadata JSON and checksums;
- backup/recovery docs.

Acceptance:

- `make health` passes;
- `make backup` creates backups;
- `make restore-check` validates PostgreSQL and MySQL backups.

---

## Phase 3 — Python CLI

Deliver:

- `dbctl` CLI;
- status, health, backup, restore-check, list-backups commands;
- JSON output;
- tests.

Acceptance:

- `python -m dbctl status --format json` works;
- CLI wraps core workflows safely.

---

## Phase 4 — Flask API

Deliver:

- Flask app;
- `/health`;
- `/api/instances`;
- `/api/backups`;
- tests;
- local-only configuration.

Acceptance:

- API starts locally;
- required endpoints return JSON;
- invalid inputs are handled safely.

---

## Phase 5 — Monitoring

Deliver:

- Prometheus;
- Grafana;
- PostgreSQL exporter;
- MySQL exporter;
- basic dashboards;
- alert rules;
- monitoring docs.

Acceptance:

- `make up-monitoring` starts monitoring stack;
- Prometheus targets are up;
- Grafana dashboard is provisioned.

---

## Phase 6 — Rundeck orchestration

Deliver:

- Rundeck Compose file;
- Rundeck README;
- job definitions for healthcheck, backup, restore-check, and incident simulation;
- orchestration docs.

Acceptance:

- `make up-rundeck` starts Rundeck;
- healthcheck and backup jobs are importable;
- at least one job runs successfully.

---

## Phase 7 — GitLab CI and quality gates

Deliver:

- `.gitlab-ci.yml`;
- Python lint/test jobs;
- shell checks;
- Compose config validation;
- integration smoke test if practical.

Acceptance:

- CI file is syntactically plausible;
- local commands match CI commands.

---

## Phase 8 — Angular dashboard

Deliver:

- Angular app skeleton;
- service calls to Flask API;
- instance list;
- backup summary;
- health summary.

Acceptance:

- frontend starts locally;
- dashboard displays API data.

---

## Phase 9 — ELK logging

Deliver:

- Elasticsearch;
- Filebeat;
- Kibana;
- log collection from containers and scripts;
- logging docs;
- log-investigation runbook.

Acceptance:

- `make up-elk` starts stack;
- logs are searchable in Kibana.

---

## Phase 10 — Replication and HA concepts

Deliver:

- PostgreSQL replica or detailed architecture first;
- MySQL replica or detailed architecture first;
- replication checks;
- replication runbooks.

Acceptance:

- replication status visible through CLI/API, or documentation clearly marks it as conceptual;
- limitations are explicit.

---

## Phase 11 — Polish and application readiness

Deliver:

- README screenshots or textual demo;
- architecture diagram;
- completed runbooks;
- security and limitations docs;
- CV bullets;
- demo script.

Acceptance:

- project can be cloned and run from README;
- claims match implemented features;
- CV bullets are truthful and strong.
