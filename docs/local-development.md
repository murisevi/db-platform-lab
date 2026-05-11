# Local Development

This project is developed locally on Windows with Docker Desktop, PowerShell,
Git Bash, Python, Node, and Make. It should also remain portable to Linux CI.

## Setup

For a Docker Desktop only demo, start `compose.yaml` from Docker Desktop and
open:

```text
http://localhost:4200
```

The full stack builds and starts the API, dashboard, monitoring, Rundeck, and
ELK services without requiring local Python or Node commands.

For the smaller core database workflow:

```powershell
cp .env.example .env
make up
make health
```

If `make` is unavailable, run the equivalent commands directly:

```powershell
docker compose -f docker-compose.yml up -d
docker compose -f docker-compose.yml ps
bash scripts/healthcheck.sh
```

## Python Tools

```powershell
python -m pip install -e ./cli
python -m pip install -e ./api
make test-python
```

Use `python`, not a hardcoded Linux-specific Python path.

## Frontend

The Docker Desktop stack serves the built dashboard from `dblab-frontend`.
For frontend development with live rebuilds:

```powershell
make frontend-install
make frontend-run
```

The Angular development proxy forwards `/health` and `/api/*` to
`http://127.0.0.1:5000`. If `API_PORT` is changed for the Flask API, update
`frontend/proxy.conf.json` before running the dashboard.

## Repository Hygiene

Before publishing or submitting the project:

```powershell
git rev-parse --show-toplevel
git status --ignored --short
```

The top-level path should be the `db-platform-lab` directory. Generated backups,
logs, `.env`, caches, virtual environments, and dependency folders should be
ignored.
