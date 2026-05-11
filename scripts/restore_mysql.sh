#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

# shellcheck source=scripts/lib/common.sh
source "${SCRIPT_DIR}/lib/common.sh"

usage() {
  cat <<'USAGE'
Usage: bash scripts/restore_mysql.sh BACKUP_FILE [VALIDATION_DATABASE]

Restores a compressed MySQL backup into an isolated validation database.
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

MYSQL_DATABASE="${MYSQL_DATABASE:-detector_logs}"
LOG_DIR="${LOG_DIR:-./logs}"

backup_file="$1"
validation_db="${2:-${MYSQL_DATABASE}_restore_validation}"
container_backup="/tmp/dblab_mysql_restore.sql.gz"

require_command docker
require_safe_identifier "${validation_db}" "validation database"

if [[ ! -f "${backup_file}" ]]; then
  log_error "Backup file not found: ${backup_file}"
  exit 1
fi

log_dir="${LOG_DIR}/restore-validation"
mkdir -p "${log_dir}"
LOG_FILE="${log_dir}/mysql_restore_$(utc_timestamp_compact).log"

log_info "Recreating MySQL validation database ${validation_db}"
docker compose exec -T mysql-primary sh -c \
  'MYSQL_PWD="${MYSQL_ROOT_PASSWORD}" mysql -uroot -e "DROP DATABASE IF EXISTS '"${validation_db}"'; CREATE DATABASE '"${validation_db}"';"'

log_info "Copying ${backup_file} into mysql-primary for restore"
if ! MSYS_NO_PATHCONV=1 docker compose cp "${backup_file}" "mysql-primary:${container_backup}" >/dev/null 2>&1; then
  log_error "Failed to copy backup into mysql-primary"
  exit 1
fi

cleanup_container_backup() {
  set +e
  MSYS_NO_PATHCONV=1 docker compose exec -T mysql-primary rm -f "${container_backup}" >/dev/null 2>&1
  set -e
}
trap cleanup_container_backup EXIT

log_info "Restoring ${backup_file} into ${validation_db}"
MSYS_NO_PATHCONV=1 docker compose exec -T mysql-primary sh -c \
  'gzip -dc "$1" | MYSQL_PWD="${MYSQL_ROOT_PASSWORD}" mysql -uroot "$2"' \
  sh "${container_backup}" "${validation_db}"

log_info "MySQL restore complete: ${validation_db}"
