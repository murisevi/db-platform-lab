USE detector_logs;

INSERT IGNORE INTO detector_events (
  event_id,
  detector_name,
  event_type,
  event_timestamp,
  payload_size_bytes,
  processing_status
) VALUES
  (1001, 'synthetic-tracker-a', 'beam_trigger', '2026-01-01 00:00:00', 2048, 'processed'),
  (1002, 'synthetic-calorimeter-b', 'temperature_sample', '2026-01-01 00:01:00', 512, 'processed'),
  (1003, 'synthetic-muon-c', 'alignment_sample', '2026-01-01 00:02:00', 1024, 'queued');

INSERT IGNORE INTO calibration_records (
  calibration_id,
  detector_name,
  calibration_profile,
  calibrated_at,
  operator_name,
  status
) VALUES
  (2001, 'synthetic-tracker-a', 'phase1-baseline', '2026-01-01 01:00:00', 'local_operator', 'completed'),
  (2002, 'synthetic-calorimeter-b', 'phase1-temperature', '2026-01-01 01:15:00', 'quality_analyst', 'completed');

INSERT IGNORE INTO alert_history (
  alert_id,
  detector_name,
  severity,
  message,
  raised_at,
  resolved_at
) VALUES
  (3001, 'synthetic-muon-c', 'warning', 'Synthetic queue depth exceeded local lab threshold', '2026-01-01 02:00:00', '2026-01-01 02:10:00');
