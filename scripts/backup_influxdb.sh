#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

# shellcheck source=scripts/lib/common.sh
source "${SCRIPT_DIR}/lib/common.sh"

if [[ "${1:-}" == "--help" ]]; then
  cat <<'USAGE'
Usage: bash scripts/backup_influxdb.sh

Creates an InfluxDB 1.8 portable backup directory under ./backups/influxdb.
USAGE
  exit 0
fi

cd "${REPO_ROOT}"
load_env_file

INFLUXDB_DB="${INFLUXDB_DB:-beam_metrics}"
INFLUXDB_HOST="${INFLUXDB_HOST:-influxdb}"
BACKUP_DIR="${BACKUP_DIR:-./backups}"
LOG_DIR="${LOG_DIR:-./logs}"

require_command docker
require_safe_identifier "${INFLUXDB_DB}" "INFLUXDB_DB"

backup_root="${BACKUP_DIR}/influxdb"
log_dir="${LOG_DIR}/backups"
mkdir -p "${backup_root}" "${log_dir}"

timestamp="$(utc_timestamp_compact)"
created_at="$(utc_timestamp_iso)"
backup_name="influxdb_${INFLUXDB_DB}_${timestamp}"
backup_rel="backups/influxdb/${backup_name}"
backup_path="${backup_root}/${backup_name}"
metadata_file="${backup_path}.metadata.json"
checksum_file="${backup_path}.sha256"
container_backup="/tmp/${backup_name}"
LOG_FILE="${log_dir}/influxdb_backup_${timestamp}.log"

cleanup_container_backup() {
  set +e
  MSYS_NO_PATHCONV=1 docker compose exec -T influxdb rm -rf "${container_backup}" >/dev/null 2>&1
  set -e
}
trap cleanup_container_backup EXIT

start_epoch="$(date +%s)"

if [[ -e "${backup_path}" ]]; then
  log_error "Backup path already exists: ${backup_path}"
  exit 1
fi

log_info "Detected InfluxDB image version from docker-compose.yml: influxdb:1.8"
log_info "Checking InfluxDB connectivity for ${INFLUXDB_DB}"
docker compose exec -T influxdb influx -database "${INFLUXDB_DB}" -execute "SHOW MEASUREMENTS" >/dev/null

log_info "Creating InfluxDB portable backup in container at ${container_backup}"
cleanup_container_backup
MSYS_NO_PATHCONV=1 docker compose exec -T influxdb influxd backup \
  -portable \
  -database "${INFLUXDB_DB}" \
  "${container_backup}" >/dev/null

log_info "Copying InfluxDB backup to ${backup_rel}"
MSYS_NO_PATHCONV=1 docker compose cp "influxdb:${container_backup}" "${backup_root}" >/dev/null 2>&1

if [[ ! -d "${backup_path}" ]]; then
  log_error "InfluxDB backup copy failed: ${backup_path}"
  exit 1
fi

write_sha256_directory_file "${backup_path}" "${checksum_file}" "${backup_rel}"
checksum_sha256="$(sha256_hash_directory "${backup_path}")"
duration_seconds="$(( $(date +%s) - start_epoch ))"

cat > "${metadata_file}" <<JSON
{
  "engine": "influxdb",
  "database": "${INFLUXDB_DB}",
  "created_at": "${created_at}",
  "tool": "influxd backup -portable",
  "backup_file": "${backup_rel}",
  "checksum_sha256": "${checksum_sha256}",
  "status": "success",
  "host": "${INFLUXDB_HOST}",
  "container": "influxdb",
  "duration_seconds": ${duration_seconds},
  "restore_validation": "not_implemented",
  "restore_validation_reason": "InfluxDB 1.8 portable restore is safest against a stopped or separate validation data directory; this lab does not yet run a dedicated InfluxDB validation container."
}
JSON

log_info "InfluxDB backup complete: ${backup_rel}"
log_info "Metadata: ${metadata_file}"
log_info "Checksum: ${checksum_file}"
