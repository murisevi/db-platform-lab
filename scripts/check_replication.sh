#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

# shellcheck source=scripts/lib/common.sh
source "${SCRIPT_DIR}/lib/common.sh"

if [[ "${1:-}" == "--help" ]]; then
  cat <<'USAGE'
Usage: bash scripts/check_replication.sh

Checks the optional PostgreSQL replication profile.

Start it first with:
  docker compose -f docker-compose.yml --profile replication up -d
USAGE
  exit 0
fi

cd "${REPO_ROOT}"
load_env_file

POSTGRES_DB="${POSTGRES_DB:-research_runs}"
POSTGRES_USER="${POSTGRES_USER:-app_user}"
LOG_DIR="${LOG_DIR:-./logs}"

require_command docker

compose_replication=(docker compose -f docker-compose.yml --profile replication)

log_dir="${LOG_DIR}/replication"
mkdir -p "${log_dir}"
LOG_FILE="${log_dir}/replication_check_$(utc_timestamp_compact).log"

if ! "${compose_replication[@]}" ps --services --filter status=running | grep -Fxq "postgres-replica"; then
  log_error "postgres-replica is not running. Start it with: docker compose -f docker-compose.yml --profile replication up -d"
  exit 1
fi

log_info "Checking PostgreSQL primary replication sender state"
replication_rows="$(
  "${compose_replication[@]}" exec -T postgres-primary psql \
    -U "${POSTGRES_USER}" \
    -d postgres \
    -tAc "SELECT COUNT(*) FROM pg_stat_replication WHERE application_name IS NOT NULL;" \
    | tr -d '[:space:]'
)"

if [[ "${replication_rows}" -lt 1 ]]; then
  log_error "PostgreSQL primary does not report an active replica connection"
  exit 1
fi

log_info "Checking PostgreSQL replica recovery state"
in_recovery="$(
  "${compose_replication[@]}" exec -T postgres-replica psql \
    -U "${POSTGRES_USER}" \
    -d "${POSTGRES_DB}" \
    -tAc "SELECT pg_is_in_recovery();" \
    | tr -d '[:space:]'
)"

if [[ "${in_recovery}" != "t" ]]; then
  log_error "postgres-replica is not in recovery mode"
  exit 1
fi

lag_bytes="$(
  "${compose_replication[@]}" exec -T postgres-replica psql \
    -U "${POSTGRES_USER}" \
    -d "${POSTGRES_DB}" \
    -tAc "SELECT COALESCE(pg_wal_lsn_diff(pg_last_wal_receive_lsn(), pg_last_wal_replay_lsn()), 0)::bigint;" \
    | tr -d '[:space:]'
)"

log_info "PostgreSQL replica is streaming; replay lag is ${lag_bytes} bytes"
log_warn "MySQL replication is documented as a future enhancement and is not started by this profile."
