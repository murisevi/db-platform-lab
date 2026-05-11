#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

log_info() {
  printf '[INFO] %s\n' "$*"
  if [[ -n "${LOG_FILE:-}" ]]; then
    printf '[INFO] %s\n' "$*" >> "${LOG_FILE}"
  fi
}

log_warn() {
  printf '[WARN] %s\n' "$*"
  if [[ -n "${LOG_FILE:-}" ]]; then
    printf '[WARN] %s\n' "$*" >> "${LOG_FILE}"
  fi
}

log_error() {
  printf '[ERROR] %s\n' "$*" >&2
  if [[ -n "${LOG_FILE:-}" ]]; then
    printf '[ERROR] %s\n' "$*" >> "${LOG_FILE}"
  fi
}

require_command() {
  if ! command -v "$1" >/dev/null 2>&1; then
    log_error "Required command not found: $1"
    return 1
  fi
}

load_env_file() {
  if [[ -f ".env" ]]; then
    set -a
    # shellcheck disable=SC1091
    source ".env"
    set +a
  fi

  export COMPOSE_FILE="${COMPOSE_FILE:-docker-compose.yml}"
}

utc_timestamp_compact() {
  date -u +"%Y%m%dT%H%M%SZ"
}

utc_timestamp_iso() {
  date -u +"%Y-%m-%dT%H:%M:%SZ"
}

require_safe_identifier() {
  local value="$1"
  local label="$2"

  if [[ ! "${value}" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]; then
    log_error "${label} must be a simple SQL identifier: ${value}"
    return 1
  fi
}

sha256_hash_file() {
  local file_path="$1"
  local hash_line
  local hash_value

  if command -v sha256sum >/dev/null 2>&1; then
    hash_line="$(sha256sum "${file_path}")"
    hash_value="${hash_line%% *}"
    printf '%s\n' "${hash_value}"
    return 0
  fi

  if command -v shasum >/dev/null 2>&1; then
    hash_line="$(shasum -a 256 "${file_path}")"
    hash_value="${hash_line%% *}"
    printf '%s\n' "${hash_value}"
    return 0
  fi

  if command -v certutil.exe >/dev/null 2>&1; then
    while IFS= read -r hash_line; do
      hash_line="${hash_line//$'\r'/}"
      if [[ -z "${hash_line}" || "${hash_line}" == SHA256* || "${hash_line}" == CertUtil* ]]; then
        continue
      fi
      hash_value="${hash_line// /}"
      printf '%s\n' "${hash_value,,}"
      return 0
    done < <(certutil.exe -hashfile "${file_path}" SHA256)
  fi

  log_error "No SHA-256 tool found. Install Git Bash sha256sum, shasum, or use Windows certutil.exe."
  return 1
}

sha256_hash_directory() {
  local directory_path="$1"
  local manifest_file
  local hash_value

  if [[ ! -d "${directory_path}" ]]; then
    log_error "Directory not found for checksum: ${directory_path}"
    return 1
  fi

  manifest_file="$(mktemp)"
  find "${directory_path}" -type f -print | sort | while IFS= read -r file_path; do
    hash_value="$(sha256_hash_file "${file_path}")"
    printf '%s  %s\n' "${hash_value}" "${file_path#"${directory_path}"/}"
  done > "${manifest_file}"

  hash_value="$(sha256_hash_file "${manifest_file}")"
  rm -f "${manifest_file}"
  printf '%s\n' "${hash_value}"
}

write_sha256_directory_file() {
  local directory_path="$1"
  local checksum_path="$2"
  local display_path="$3"
  local hash_value

  hash_value="$(sha256_hash_directory "${directory_path}")"
  printf '%s  %s\n' "${hash_value}" "${display_path}" > "${checksum_path}"
}

write_sha256_file() {
  local file_path="$1"
  local checksum_path="$2"
  local display_path="$3"
  local hash_value

  hash_value="$(sha256_hash_file "${file_path}")"
  printf '%s  %s\n' "${hash_value}" "${display_path}" > "${checksum_path}"
}

verify_sha256_file() {
  local file_path="$1"
  local checksum_path="$2"
  local expected_hash
  local actual_hash
  local checksum_line

  if [[ ! -f "${checksum_path}" ]]; then
    log_error "Checksum file not found: ${checksum_path}"
    return 1
  fi

  checksum_line="$(<"${checksum_path}")"
  expected_hash="${checksum_line%% *}"
  actual_hash="$(sha256_hash_file "${file_path}")"

  if [[ "${actual_hash}" != "${expected_hash}" ]]; then
    log_error "Checksum mismatch for ${file_path}"
    return 1
  fi
}
