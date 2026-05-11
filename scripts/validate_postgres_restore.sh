#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

# shellcheck source=scripts/lib/common.sh
source "${SCRIPT_DIR}/lib/common.sh"

usage() {
  cat <<'USAGE'
Usage: bash scripts/validate_postgres_restore.sh [BACKUP_FILE] [--keep]

Restores a PostgreSQL backup into a validation database and runs SQL assertions.
USAGE
}

backup_file=""
keep_validation_db="${DBLAB_KEEP_VALIDATION_DB:-false}"

for arg in "$@"; do
  case "${arg}" in
    --help)
      usage
      exit 0
      ;;
    --keep)
      keep_validation_db="true"
      ;;
    *)
      if [[ -z "${backup_file}" ]]; then
        backup_file="${arg}"
      else
        log_error "Unexpected argument: ${arg}"
        usage
        exit 1
      fi
      ;;
  esac
done

cd "${REPO_ROOT}"
load_env_file

POSTGRES_DB="${POSTGRES_DB:-research_runs}"
POSTGRES_USER="${POSTGRES_USER:-app_user}"
BACKUP_DIR="${BACKUP_DIR:-./backups}"
LOG_DIR="${LOG_DIR:-./logs}"

require_command docker
require_safe_identifier "${POSTGRES_DB}" "POSTGRES_DB"

log_dir="${LOG_DIR}/restore-validation"
mkdir -p "${log_dir}"
LOG_FILE="${log_dir}/postgres_validate_$(utc_timestamp_compact).log"

if [[ -z "${backup_file}" ]]; then
  for candidate in "${BACKUP_DIR}/postgres/postgres_${POSTGRES_DB}_"*.dump; do
    [[ -e "${candidate}" ]] || continue
    backup_file="${candidate}"
  done
fi

if [[ -z "${backup_file}" || ! -f "${backup_file}" ]]; then
  log_error "No PostgreSQL backup found. Run make backup-postgres first."
  exit 1
fi

validation_db="${POSTGRES_DB}_restore_validation"
require_safe_identifier "${validation_db}" "validation database"

cleanup_validation_db() {
  if [[ "${keep_validation_db}" == "true" ]]; then
    log_warn "Keeping PostgreSQL validation database ${validation_db}"
    return 0
  fi

  set +e
  docker compose exec -T postgres-primary psql \
    -U "${POSTGRES_USER}" \
    -d postgres \
    -v ON_ERROR_STOP=1 \
    -c "DROP DATABASE IF EXISTS \"${validation_db}\" WITH (FORCE);" >/dev/null 2>&1
  set -e
}
trap cleanup_validation_db EXIT

log_info "Validating PostgreSQL backup checksum"
verify_sha256_file "${backup_file}" "${backup_file}.sha256"

bash "${SCRIPT_DIR}/restore_postgres.sh" "${backup_file}" "${validation_db}"

query_scalar() {
  docker compose exec -T postgres-primary psql \
    -U "${POSTGRES_USER}" \
    -d "${validation_db}" \
    -tAc "$1" | tr -d '[:space:]'
}

log_info "Running PostgreSQL restore assertions"

if [[ "$(query_scalar "SELECT 1;")" != "1" ]]; then
  log_error "PostgreSQL SELECT 1 assertion failed"
  exit 1
fi

if [[ "$(query_scalar "SELECT EXISTS (SELECT 1 FROM information_schema.tables WHERE table_name = 'experiment_runs');")" != "t" ]]; then
  log_error "PostgreSQL experiment_runs table assertion failed"
  exit 1
fi

if [[ "$(query_scalar "SELECT COUNT(*) FROM experiment_runs;")" -lt 1 ]]; then
  log_error "PostgreSQL experiment_runs row count assertion failed"
  exit 1
fi

if [[ "$(query_scalar "SELECT COUNT(*) FROM data_quality_checks;")" -lt 1 ]]; then
  log_error "PostgreSQL data_quality_checks row count assertion failed"
  exit 1
fi

if [[ "$(query_scalar "SELECT COUNT(*) FROM experiment_runs WHERE experiment_name = 'synthetic-beamline-smoke-test';")" -lt 1 ]]; then
  log_error "PostgreSQL known seed row assertion failed"
  exit 1
fi

log_info "PostgreSQL restore validation passed for ${backup_file}"
