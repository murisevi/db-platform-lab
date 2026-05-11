# Orchestration

Phase 6 adds minimal local Rundeck orchestration for fixed database operations.

## Start

```bash
make up-rundeck
```

Rundeck runs at:

```text
http://localhost:4440
```

Default local-lab credentials:

```text
admin / local_rundeck_password
```

These credentials are intentionally insecure and are only for local use.

## Architecture

The stack uses `docker-compose.yml` plus `docker-compose.rundeck.yml`.
The Docker Desktop full-stack path includes both through `compose.yaml`.

The repository is mounted inside the Rundeck container at:

```text
/workspace
```

Jobs call existing scripts from that path, for example:

```bash
cd /workspace && bash scripts/healthcheck.sh
```

This keeps Rundeck as an orchestration wrapper. It does not duplicate backup,
restore, or health-check logic.

## Versioned Jobs

Job definitions are stored under `rundeck/jobs/`:

- `healthcheck-all`;
- `backup-postgres`;
- `backup-mysql`;
- `backup-influxdb`;
- `restore-check-postgres`;
- `restore-check-mysql`.

The stack includes a one-shot importer container that creates the
`db-platform-lab` project and imports these YAML definitions through the Rundeck
API.

## Docker Desktop Execution

The local Rundeck image includes Docker CLI tooling and mounts the Docker socket
so imported jobs can run the same `docker compose` based scripts used by the CLI
and API. This is a local-lab convenience for Docker Desktop, not a production
security pattern.

On Linux hosts where `/var/run/docker.sock` is not group-owned by `0`, set
`DOCKER_GID` in `.env` to that socket group ID before starting Rundeck.

## Manual Verification

1. Run `make up-rundeck`.
2. Open `http://localhost:4440`.
3. Log in as `admin`.
4. Select the `db-platform-lab` project.
5. Confirm the jobs listed above are present.
6. Open a job to confirm it calls the expected `bash scripts/...` command.
