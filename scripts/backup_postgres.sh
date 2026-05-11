#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

# shellcheck source=scripts/lib/common.sh
source "${SCRIPT_DIR}/lib/common.sh"

if [[ "${1:-}" == "--help" ]]; then
  cat <<'USAGE'
Usage: bash scripts/backup_postgres.sh

Creates a PostgreSQL custom-format backup under ./backups/postgres.
USAGE
  exit 0
fi

cd "${REPO_ROOT}"
load_env_file

POSTGRES_DB="${POSTGRES_DB:-research_runs}"
POSTGRES_USER="${POSTGRES_USER:-app_user}"
POSTGRES_HOST="${POSTGRES_HOST:-postgres-primary}"
BACKUP_DIR="${BACKUP_DIR:-./backups}"
LOG_DIR="${LOG_DIR:-./logs}"

require_command docker
require_safe_identifier "${POSTGRES_DB}" "POSTGRES_DB"

backup_dir="${BACKUP_DIR}/postgres"
log_dir="${LOG_DIR}/backups"
mkdir -p "${backup_dir}" "${log_dir}"

timestamp="$(utc_timestamp_compact)"
created_at="$(utc_timestamp_iso)"
backup_rel="backups/postgres/postgres_${POSTGRES_DB}_${timestamp}.dump"
backup_file="${backup_dir}/postgres_${POSTGRES_DB}_${timestamp}.dump"
tmp_file="${backup_file}.tmp"
metadata_file="${backup_file}.metadata.json"
checksum_file="${backup_file}.sha256"
LOG_FILE="${log_dir}/postgres_backup_${timestamp}.log"

cleanup_tmp() {
  rm -f "${tmp_file}"
}
trap cleanup_tmp EXIT

start_epoch="$(date +%s)"

log_info "Checking PostgreSQL connectivity for ${POSTGRES_DB}"
docker compose exec -T postgres-primary pg_isready -U "${POSTGRES_USER}" -d "${POSTGRES_DB}" >/dev/null

log_info "Creating PostgreSQL backup ${backup_rel}"
docker compose exec -T postgres-primary pg_dump \
  -U "${POSTGRES_USER}" \
  -d "${POSTGRES_DB}" \
  --format=custom \
  --no-owner \
  --no-privileges > "${tmp_file}"

mv "${tmp_file}" "${backup_file}"

write_sha256_file "${backup_file}" "${checksum_file}" "${backup_rel}"
checksum_sha256="$(sha256_hash_file "${backup_file}")"
duration_seconds="$(( $(date +%s) - start_epoch ))"

cat > "${metadata_file}" <<JSON
{
  "engine": "postgresql",
  "database": "${POSTGRES_DB}",
  "created_at": "${created_at}",
  "tool": "pg_dump",
  "backup_file": "${backup_rel}",
  "checksum_sha256": "${checksum_sha256}",
  "status": "success",
  "host": "${POSTGRES_HOST}",
  "container": "postgres-primary",
  "duration_seconds": ${duration_seconds}
}
JSON

log_info "PostgreSQL backup complete: ${backup_rel}"
log_info "Metadata: ${metadata_file}"
log_info "Checksum: ${checksum_file}"
