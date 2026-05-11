#!/usr/bin/env sh
set -eu

: "${RUNDECK_URL:=http://rundeck:4440}"
: "${RUNDECK_USER:=admin}"
: "${RUNDECK_PASSWORD:=local_rundeck_password}"
: "${RUNDECK_API_VERSION:=41}"

cookie_file="/tmp/rundeck-cookies.txt"

for _ in $(seq 1 60); do
  if curl -fsS "${RUNDECK_URL}/user/login" >/dev/null; then
    if curl -fsS \
      -c "${cookie_file}" \
      -d "j_username=${RUNDECK_USER}" \
      -d "j_password=${RUNDECK_PASSWORD}" \
      "${RUNDECK_URL}/j_security_check" >/dev/null; then
      if curl -fsS -b "${cookie_file}" -c "${cookie_file}" "${RUNDECK_URL}/api/${RUNDECK_API_VERSION}/system/info" >/dev/null; then
        break
      fi
    fi
  fi
  sleep 5
done

curl -fsS -b "${cookie_file}" -c "${cookie_file}" "${RUNDECK_URL}/api/${RUNDECK_API_VERSION}/system/info" >/dev/null

project_status="$(
  curl -s \
    -o /dev/null \
    -w "%{http_code}" \
    -b "${cookie_file}" \
    -c "${cookie_file}" \
    -H "Content-Type: application/json" \
    -X POST "${RUNDECK_URL}/api/${RUNDECK_API_VERSION}/projects" \
    --data-binary @/rundeck/project.json
)"

case "${project_status}" in
  200|201|409) ;;
  *)
    echo "ERROR: Rundeck project import failed with HTTP ${project_status}" >&2
    exit 1
    ;;
esac

for job in /rundeck/jobs/*.yaml; do
  curl -fsS \
    -b "${cookie_file}" \
    -c "${cookie_file}" \
    -H "Content-Type: application/yaml" \
    -X POST "${RUNDECK_URL}/api/${RUNDECK_API_VERSION}/project/db-platform-lab/jobs/import?format=yaml&dupeOption=update" \
    --data-binary "@${job}" >/dev/null
done

echo "Rundeck project and jobs imported."
