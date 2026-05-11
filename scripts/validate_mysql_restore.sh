#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

# shellcheck source=scripts/lib/common.sh
source "${SCRIPT_DIR}/lib/common.sh"

usage() {
  cat <<'USAGE'
Usage: bash scripts/validate_mysql_restore.sh [BACKUP_FILE] [--keep]

Restores a MySQL backup into a validation database and runs SQL assertions.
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

MYSQL_DATABASE="${MYSQL_DATABASE:-detector_logs}"
BACKUP_DIR="${BACKUP_DIR:-./backups}"
LOG_DIR="${LOG_DIR:-./logs}"

require_command docker
require_safe_identifier "${MYSQL_DATABASE}" "MYSQL_DATABASE"

log_dir="${LOG_DIR}/restore-validation"
mkdir -p "${log_dir}"
LOG_FILE="${log_dir}/mysql_validate_$(utc_timestamp_compact).log"

if [[ -z "${backup_file}" ]]; then
  for candidate in "${BACKUP_DIR}/mysql/mysql_${MYSQL_DATABASE}_"*.sql.gz; do
    [[ -e "${candidate}" ]] || continue
    backup_file="${candidate}"
  done
fi

if [[ -z "${backup_file}" || ! -f "${backup_file}" ]]; then
  log_error "No MySQL backup found. Run make backup-mysql first."
  exit 1
fi

validation_db="${MYSQL_DATABASE}_restore_validation"
require_safe_identifier "${validation_db}" "validation database"

cleanup_validation_db() {
  if [[ "${keep_validation_db}" == "true" ]]; then
    log_warn "Keeping MySQL validation database ${validation_db}"
    return 0
  fi

  set +e
  docker compose exec -T mysql-primary sh -c \
    'MYSQL_PWD="${MYSQL_ROOT_PASSWORD}" mysql -uroot -e "DROP DATABASE IF EXISTS '"${validation_db}"';"' >/dev/null 2>&1
  set -e
}
trap cleanup_validation_db EXIT

log_info "Validating MySQL backup checksum"
verify_sha256_file "${backup_file}" "${backup_file}.sha256"

bash "${SCRIPT_DIR}/restore_mysql.sh" "${backup_file}" "${validation_db}"

query_scalar() {
  docker compose exec -T mysql-primary sh -c \
    'MYSQL_PWD="${MYSQL_ROOT_PASSWORD}" mysql -uroot --batch --skip-column-names "$1" -e "$2"' \
    sh "${validation_db}" "$1" | tr -d '[:space:]'
}

log_info "Running MySQL restore assertions"

if [[ "$(query_scalar "SELECT 1;")" != "1" ]]; then
  log_error "MySQL SELECT 1 assertion failed"
  exit 1
fi

if [[ "$(query_scalar "SELECT COUNT(*) FROM detector_events;")" -lt 1 ]]; then
  log_error "MySQL detector_events row count assertion failed"
  exit 1
fi

if [[ "$(query_scalar "SELECT COUNT(*) FROM calibration_records;")" -lt 1 ]]; then
  log_error "MySQL calibration_records row count assertion failed"
  exit 1
fi

if [[ "$(query_scalar "SELECT COUNT(*) FROM alert_history;")" -lt 1 ]]; then
  log_error "MySQL alert_history row count assertion failed"
  exit 1
fi

if [[ "$(query_scalar "SELECT COUNT(*) FROM detector_events WHERE detector_name = 'synthetic-tracker-a';")" -lt 1 ]]; then
  log_error "MySQL known seed row assertion failed"
  exit 1
fi

log_info "MySQL restore validation passed for ${backup_file}"
