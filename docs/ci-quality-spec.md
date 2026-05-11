# CI, Testing, and Quality Spec

This file defines GitLab CI, testing, linting, and quality requirements.

Read this file when working on `.gitlab-ci.yml`, tests, linting, Makefile targets, or quality gates.

---

## 1. GitLab CI priority

GitLab CI is high value for the target role. Include it even if the repository is hosted elsewhere.

The GitLab pipeline is the canonical CI spec. GitHub Actions may be added only as an optional mirror.

---

## 2. Pipeline stages

Use:

```yaml
stages:
  - lint
  - test
  - integration
  - docs
```

Expected jobs:

- Python lint/test for CLI and API;
- shell syntax checks;
- ShellCheck if available;
- Docker Compose config validation;
- database smoke test;
- backup job for PostgreSQL/MySQL/InfluxDB where practical;
- restore validation job for PostgreSQL/MySQL;
- docs formatting or link check if practical.

CI must not require real secrets.

---

## 3. Local Make targets

Useful targets:

```bash
make test-python
make test-api
make test-shell
make test-compose
make test-integration
make restore-check
make lint
```

Keep Make targets as simple wrappers around scripts/package commands.

---

## 4. Python tests

Use `pytest`.

Minimum tests:

- config parsing;
- engine allowlist validation;
- backup metadata parsing;
- CLI output formatting;
- Flask `/health`;
- Flask `/api/instances`;
- Flask `/api/backups`;
- invalid request handling.

---

## 5. Shell tests

Minimum:

- `bash -n scripts/*.sh`;
- ShellCheck if available;
- scripts return non-zero on invalid config;
- common helpers are sourceable.

---

## 6. Compose tests

Minimum:

```bash
docker compose config
```

Optional integration smoke test:

1. start core DB services;
2. wait for health;
3. run `make health`;
4. run one backup;
5. run restore validation;
6. stop services.

Keep integration jobs time-bounded.

---

## 7. Documentation quality

Whenever behavior changes, update docs in the same change.

Docs must not claim features that are not implemented. Use these labels where needed:

- Implemented
- Partially implemented
- Planned
- Future work

---

## 8. Completion checklist per task

Before saying a task is complete:

- relevant command was run or the reason it could not run is stated;
- lint/test status is known;
- docs updated if needed;
- `.env.example` updated if config changed;
- generated files ignored;
- no secrets committed;
- limitations documented.

---

## 9. No fabricated results

Never claim that a command passed unless it was actually run and passed.

If a command cannot run because Docker, Node, Python packages, or another dependency is unavailable, state that explicitly and provide the next command the user should run.
