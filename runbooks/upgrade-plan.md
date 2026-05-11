# Runbook: Upgrade Plan

## Purpose

Plan a safe local upgrade of a container image, Python package, Node package, or
Compose configuration.

## Symptoms

Use this runbook before planned maintenance, dependency refreshes, or image tag
updates.

## Impact

Upgrades can break health checks, backup/restore validation, monitoring targets,
or API/frontend compatibility.

## Initial Checks

```bash
docker compose config --quiet
make health
make backup
make restore-check
make test
```

## Diagnosis Commands

Record current image tags and package versions:

```bash
docker compose images
python -m pip list
npm --prefix frontend list --depth=0
```

## Log Investigation

Review `./logs` before and after the upgrade. If ELK is running, search for new
errors after the change.

## Mitigation

Upgrade one component at a time and keep the diff small. Do not combine image
upgrades with unrelated feature work.

## Recovery

If validation fails, revert the specific upgrade commit or restore the previous
image/package version in the changed file.

## Validation

```bash
docker compose config --quiet
make up
make health
make backup
make restore-check
make test
```

For frontend changes:

```bash
npm --prefix frontend run build
```

## Prevention

Document any changed command, port, image version, or limitation in README and
the relevant `docs/` file.

## Related Metrics And Alerts

After service upgrades, check Prometheus targets and Grafana dashboards.

## Known Limitations

This runbook is for local lab upgrades. It does not cover production rolling
upgrades or database major-version migration planning.
