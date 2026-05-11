# Security

This repository is a local lab prototype. It is intentionally not hardened for
shared or production use.

## Local-Only Defaults

- Default credentials in `.env.example` are insecure local-lab values.
- Admin dashboards bind to `127.0.0.1` where practical.
- The Flask API binds to `127.0.0.1` by default.
- `.env` files must not be committed.

## Safe Automation Boundaries

- Bash scripts use fixed Docker Compose commands and relative paths.
- The Flask API validates known instance IDs and maps them to fixed scripts.
- The API does not accept arbitrary shell commands from HTTP requests.
- Rundeck job definitions wrap existing scripts rather than duplicating backup
  or restore logic.

## Known Simplifications

- Database users and passwords are simple local-lab values.
- PostgreSQL replication is a basic concept profile, not a failover system.
- ELK security is disabled for local development.
- Puppet files are illustrative examples, not the deployment mechanism.

Do not expose this stack on a shared network without redesigning credentials,
network access, secrets handling, and authorization.
