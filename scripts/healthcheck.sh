#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

# shellcheck source=scripts/lib/common.sh
source "${SCRIPT_DIR}/lib/common.sh"

if [[ "${1:-}" == "--help" ]]; then
  cat <<'USAGE'
Usage: scripts/healthcheck.sh

Runs Phase 1 health checks for PostgreSQL, MySQL, and InfluxDB.
USAGE
  exit 0
fi

cd "${REPO_ROOT}"
load_env_file

POSTGRES_DB="${POSTGRES_DB:-research_runs}"
POSTGRES_USER="${POSTGRES_USER:-app_user}"
MYSQL_DATABASE="${MYSQL_DATABASE:-detector_logs}"
MYSQL_USER="${MYSQL_USER:-app_user}"
MYSQL_PASSWORD="${MYSQL_PASSWORD:-local_app_password}"
INFLUXDB_DB="${INFLUXDB_DB:-beam_metrics}"

require_command docker

log_info "Checking PostgreSQL readiness"
docker compose exec -T postgres-primary pg_isready -U "${POSTGRES_USER}" -d "${POSTGRES_DB}" >/dev/null

postgres_seed_count="$(
  docker compose exec -T postgres-primary psql \
    -U "${POSTGRES_USER}" \
    -d "${POSTGRES_DB}" \
    -tAc "SELECT COUNT(*) FROM experiment_runs WHERE experiment_name = 'synthetic-beamline-smoke-test';" \
    | tr -d '[:space:]'
)"

if [[ "${postgres_seed_count}" -lt 1 ]]; then
  log_error "PostgreSQL seed check failed"
  exit 1
fi

log_info "Checking MySQL readiness"
docker compose exec -T mysql-primary mysqladmin ping \
  -h 127.0.0.1 \
  -u"${MYSQL_USER}" \
  -p"${MYSQL_PASSWORD}" \
  --silent >/dev/null

mysql_seed_count="$(
  docker compose exec -T mysql-primary mysql \
    -u"${MYSQL_USER}" \
    -p"${MYSQL_PASSWORD}" \
    --batch \
    --skip-column-names \
    "${MYSQL_DATABASE}" \
    -e "SELECT COUNT(*) FROM detector_events WHERE detector_name = 'synthetic-tracker-a';" \
    | tr -d '[:space:]'
)"

if [[ "${mysql_seed_count}" -lt 1 ]]; then
  log_error "MySQL seed check failed"
  exit 1
fi

log_info "Checking InfluxDB readiness"
influx_measurements="$(
  docker compose exec -T influxdb influx \
    -database "${INFLUXDB_DB}" \
    -execute "SHOW MEASUREMENTS"
)"

if ! grep -q "beam_intensity" <<< "${influx_measurements}"; then
  log_error "InfluxDB measurement check failed"
  exit 1
fi

influx_tag_keys="$(
  docker compose exec -T influxdb influx \
    -database "${INFLUXDB_DB}" \
    -execute "SHOW TAG KEYS FROM beam_intensity"
)"

if ! grep -q "facility" <<< "${influx_tag_keys}"; then
  log_error "InfluxDB tag key check failed"
  exit 1
fi

log_info "Phase 1 health checks passed"
