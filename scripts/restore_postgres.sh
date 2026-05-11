#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

# shellcheck source=scripts/lib/common.sh
source "${SCRIPT_DIR}/lib/common.sh"

usage() {
  cat <<'USAGE'
Usage: bash scripts/restore_postgres.sh BACKUP_FILE [VALIDATION_DATABASE]

Restores a PostgreSQL custom-format backup into an isolated validation database.
USAGE
}

if [[ "${1:-}" == "--help" || $# -lt 1 ]]; then
  usage
  if [[ "${1:-}" == "--help" ]]; then
    exit 0
  fi
  exit 1
fi

cd "${REPO_ROOT}"
load_env_file

POSTGRES_DB="${POSTGRES_DB:-research_runs}"
POSTGRES_USER="${POSTGRES_USER:-app_user}"
LOG_DIR="${LOG_DIR:-./logs}"

backup_file="$1"
validation_db="${2:-${POSTGRES_DB}_restore_validation}"

require_command docker
require_safe_identifier "${validation_db}" "validation database"

if [[ ! -f "${backup_file}" ]]; then
  log_error "Backup file not found: ${backup_file}"
  exit 1
fi

log_dir="${LOG_DIR}/restore-validation"
mkdir -p "${log_dir}"
LOG_FILE="${log_dir}/postgres_restore_$(utc_timestamp_compact).log"

log_info "Recreating PostgreSQL validation database ${validation_db}"
docker compose exec -T postgres-primary psql \
  -U "${POSTGRES_USER}" \
  -d postgres \
  -v ON_ERROR_STOP=1 \
  -c "DROP DATABASE IF EXISTS \"${validation_db}\" WITH (FORCE);" \
  -c "CREATE DATABASE \"${validation_db}\" WITH TEMPLATE template0;"

log_info "Restoring ${backup_file} into ${validation_db}"
docker compose exec -T postgres-primary pg_restore \
  -U "${POSTGRES_USER}" \
  -d "${validation_db}" \
  --no-owner \
  --no-privileges < "${backup_file}"

log_info "PostgreSQL restore complete: ${validation_db}"
