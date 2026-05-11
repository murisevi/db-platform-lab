#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

# shellcheck source=scripts/lib/common.sh
source "${SCRIPT_DIR}/lib/common.sh"

if [[ "${1:-}" == "--help" ]]; then
  cat <<'USAGE'
Usage: bash scripts/backup_mysql.sh

Creates a compressed MySQL backup under ./backups/mysql.
USAGE
  exit 0
fi

cd "${REPO_ROOT}"
load_env_file

MYSQL_DATABASE="${MYSQL_DATABASE:-detector_logs}"
MYSQL_HOST="${MYSQL_HOST:-mysql-primary}"
BACKUP_DIR="${BACKUP_DIR:-./backups}"
LOG_DIR="${LOG_DIR:-./logs}"

require_command docker
require_safe_identifier "${MYSQL_DATABASE}" "MYSQL_DATABASE"

backup_dir="${BACKUP_DIR}/mysql"
log_dir="${LOG_DIR}/backups"
mkdir -p "${backup_dir}" "${log_dir}"

timestamp="$(utc_timestamp_compact)"
created_at="$(utc_timestamp_iso)"
backup_rel="backups/mysql/mysql_${MYSQL_DATABASE}_${timestamp}.sql.gz"
backup_file="${backup_dir}/mysql_${MYSQL_DATABASE}_${timestamp}.sql.gz"
tmp_file="${backup_file}.tmp"
metadata_file="${backup_file}.metadata.json"
checksum_file="${backup_file}.sha256"
LOG_FILE="${log_dir}/mysql_backup_${timestamp}.log"

cleanup_tmp() {
  rm -f "${tmp_file}"
}
trap cleanup_tmp EXIT

start_epoch="$(date +%s)"

log_info "Checking MySQL connectivity for ${MYSQL_DATABASE}"
docker compose exec -T mysql-primary sh -c 'MYSQL_PWD="${MYSQL_ROOT_PASSWORD}" mysqladmin ping -h 127.0.0.1 -uroot --silent' >/dev/null

log_info "Creating MySQL backup ${backup_rel}"
docker compose exec -T mysql-primary sh -c \
  'MYSQL_PWD="${MYSQL_ROOT_PASSWORD}" mysqldump -uroot --single-transaction --routines --triggers --events "${MYSQL_DATABASE}" | gzip -c' > "${tmp_file}"

mv "${tmp_file}" "${backup_file}"

write_sha256_file "${backup_file}" "${checksum_file}" "${backup_rel}"
checksum_sha256="$(sha256_hash_file "${backup_file}")"
duration_seconds="$(( $(date +%s) - start_epoch ))"

cat > "${metadata_file}" <<JSON
{
  "engine": "mysql",
  "database": "${MYSQL_DATABASE}",
  "created_at": "${created_at}",
  "tool": "mysqldump+gzip",
  "backup_file": "${backup_rel}",
  "checksum_sha256": "${checksum_sha256}",
  "status": "success",
  "host": "${MYSQL_HOST}",
  "container": "mysql-primary",
  "duration_seconds": ${duration_seconds}
}
JSON

log_info "MySQL backup complete: ${backup_rel}"
log_info "Metadata: ${metadata_file}"
log_info "Checksum: ${checksum_file}"
