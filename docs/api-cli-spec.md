# Python CLI and Flask API Spec

This file defines the Python operational tooling.

Read this file when working on `cli/`, `api/`, Python services, API endpoints, or command wrappers.

---

## 1. Priority

The Flask API is high priority.

A minimal API with `/health`, `/api/instances`, and `/api/backups` is small effort and high value because the target role combines database operations with Python/Flask platform development.

The Python CLI is also high priority because it demonstrates operational automation and gives Rundeck, CI, and the API a reusable control layer.

---

## 2. CLI package

Package name:

```text
dbctl
```

Location:

```text
cli/src/dbctl/
```

Invocation:

```bash
python -m dbctl
```

Preferred implementation:

- Python 3.12+;
- `argparse`;
- `ruff`;
- `pytest`;
- standard library where practical.

Avoid adding heavy third-party CLI frameworks unless they clearly improve maintainability.

---

## 3. Required CLI commands

Implement:

```bash
python -m dbctl status
python -m dbctl status --format json
python -m dbctl health
python -m dbctl backup --engine postgres
python -m dbctl backup --engine mysql
python -m dbctl backup --engine influxdb
python -m dbctl restore-check --engine postgres
python -m dbctl restore-check --engine mysql
python -m dbctl restore-check --engine influxdb
python -m dbctl replication-status
python -m dbctl list-backups
```

Initial implementation may wrap existing scripts safely. Over time, share service logic directly.

---

## 4. CLI output

Human output should be concise and operational.

JSON output should be stable enough for API/Rundeck/CI use.

Example:

```json
{
  "instances": [
    {
      "instance_id": "postgres-primary",
      "engine": "postgresql",
      "role": "primary",
      "status": "running",
      "health": "healthy"
    }
  ]
}
```

Rules:

- no fabricated success;
- non-zero exit on critical failures;
- clear error messages;
- structured JSON for automation.

---

## 5. CLI code standards

Rules:

- type hints for public functions;
- small functions with explicit inputs/outputs;
- no hidden global state except configuration loading;
- validate engine names with allowlists;
- avoid arbitrary shell command execution;
- use `subprocess.run(..., check=False, capture_output=True, text=True)` and inspect return codes where wrapping scripts;
- keep shell command arguments as arrays, not interpolated strings;
- unit-test config parsing, command construction, and result parsing.

Suggested modules:

```text
config.py
instances.py
backups.py
health.py
replication.py
commands.py
```

---

## 6. Flask API package

Package name:

```text
dblab_api
```

Location:

```text
api/src/dblab_api/
```

Run locally:

```bash
make api-run
```

or:

```bash
python -m dblab_api
```

The local API runner reads `API_PORT` from `.env` or the process environment
and binds to `127.0.0.1`.

---

## 7. Required API endpoints

Minimum high-priority endpoints:

```text
GET /health
GET /api/instances
GET /api/backups
```

Next endpoints:

```text
GET  /api/instances/<instance_id>
GET  /api/instances/<instance_id>/status
POST /api/instances/<instance_id>/backup
POST /api/instances/<instance_id>/restore-check
GET  /api/replication
GET  /api/alerts
```

The first implementation may expose read-only endpoints. Action endpoints can be added after script and CLI workflows are reliable.

---

## 8. API response examples

`GET /health`:

```json
{
  "status": "ok",
  "service": "dblab-api"
}
```

`GET /api/instances`:

```json
{
  "instances": [
    {
      "instance_id": "postgres-primary",
      "engine": "postgresql",
      "role": "primary",
      "status": "running",
      "health": "healthy",
      "last_backup_at": "2026-05-07T10:00:00Z"
    }
  ]
}
```

`GET /api/backups`:

```json
{
  "backups": [
    {
      "engine": "postgresql",
      "database": "research_runs",
      "created_at": "2026-05-07T10:00:00Z",
      "status": "success",
      "backup_file": "backups/postgres/postgres_research_runs_20260507T100000Z.dump"
    }
  ]
}
```

---

## 9. API safety rules

The API is a local lab interface, not a production admin plane.

Rules:

- bind to localhost by default;
- return JSON consistently;
- use appropriate HTTP status codes;
- validate `instance_id` and `engine` against allowlists;
- never accept arbitrary shell commands;
- do not expose secrets;
- do not expose full local filesystem paths unnecessarily;
- action endpoints must call safe Python service functions or fixed scripts;
- include Flask test-client tests.

---

## 10. API tests

Use Flask test client.

Minimum tests:

- `/health` returns 200;
- `/api/instances` returns JSON with `instances`;
- `/api/backups` returns JSON with `backups`;
- invalid instance returns 404;
- invalid engine/action returns 400;
- action endpoint does not execute arbitrary command input.

---

## 11. Documentation

Update:

- README endpoint overview;
- `docs/api.md` if created;
- `docs/local-development.md`;
- Angular environment config if API URL changes.
