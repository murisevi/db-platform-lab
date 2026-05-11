#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

db_name="${INFLUXDB_DB:-beam_metrics}"
seed_file="/tmp/beam_metrics_seed.lp"
base_timestamp_ns=1767225600000000000
minute_ns=60000000000

influx -execute "CREATE DATABASE ${db_name}"

{
  echo "# DML"
  echo "# CONTEXT-DATABASE: ${db_name}"
  echo "# CONTEXT-RETENTION-POLICY: autogen"

  for minute in $(seq 0 1439); do
    timestamp_ns=$((base_timestamp_ns + (minute * minute_ns)))
    sector_index=$((minute % 4))
    intensity=$((1000 + (minute % 120)))
    temperature=$((18 + (minute % 7)))
    data_rate=$((250 + (minute % 50)))
    trigger_rate=$((800 + (minute % 90)))

    case "${sector_index}" in
      0) sector="north" ;;
      1) sector="east" ;;
      2) sector="south" ;;
      *) sector="west" ;;
    esac

    echo "beam_intensity,facility=local_lab,sector=${sector},detector_name=synthetic_tracker value=${intensity} ${timestamp_ns}"
    echo "detector_temperature,facility=local_lab,sector=${sector},detector_name=synthetic_calorimeter value=${temperature} ${timestamp_ns}"
    echo "data_rate_mbps,facility=local_lab,sector=${sector},detector_name=synthetic_data_acq value=${data_rate} ${timestamp_ns}"
    echo "trigger_rate_hz,facility=local_lab,sector=${sector},detector_name=synthetic_trigger value=${trigger_rate} ${timestamp_ns}"
  done
} > "${seed_file}"

influx -import -path="${seed_file}" -precision=ns
