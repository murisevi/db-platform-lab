# Limitations

- This is a local database platform lab and prototype, not a production DBaaS.
- The project is inspired by CERN DBOD concepts but is not an official CERN implementation.
- PostgreSQL replication is implemented as an optional local profile; it does not provide automatic failover.
- MySQL replication is documented as a future enhancement and is not implemented.
- Default credentials are intentionally insecure local-lab values from `.env.example`.
- Admin UIs bind to localhost by default and are not hardened for shared environments.
- InfluxDB backup exists for the InfluxDB 1.8 local setup, but restore validation is not implemented.
- Rundeck and the API use the local Docker socket for lab automation; this is convenient for Docker Desktop but not a production security pattern.
- ELK is configured to collect project log files from `./logs`; Docker container JSON logs are not collected because Docker Desktop on Windows does not expose a stable, portable host path for `/var/lib/docker/containers`.
- Prometheus/Grafana cover basic availability and exporter visibility; backup age/status and restore-validation metrics are future work.
- Puppet files are illustrative configuration-management samples and are not the primary deployment mechanism.
