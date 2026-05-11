# Puppet Samples

This directory contains lightweight Puppet examples for configuration-management
awareness. Docker Compose remains the primary runtime for the local
`db-platform-lab` prototype.

These manifests are not a production deployment method and are not wired into
the local Docker workflow. They model the kinds of resources a database platform
team might manage declaratively:

- `manifests/postgres.pp`: PostgreSQL package, config file, and service
  relationships.
- `manifests/mysql.pp`: MySQL package, config file, and service relationships.
- `manifests/exporters.pp`: Prometheus exporter packages/services as examples.
- `templates/postgresql.conf.erb`: conservative PostgreSQL settings.
- `templates/my.cnf.erb`: conservative MySQL settings.

No real credentials are included. Values are deliberately small and local-lab
oriented.

## Example Validation

If Puppet is installed, syntax-check the samples with:

```bash
puppet parser validate puppet/manifests/*.pp
```

The templates are illustrative ERB files and should be reviewed before adapting
them to any real host.
