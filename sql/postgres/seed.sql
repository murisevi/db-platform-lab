INSERT INTO teams (team_id, team_name, support_contact) VALUES
  (1, 'beam-operations', 'beam-ops-local@example.invalid'),
  (2, 'detector-quality', 'detector-quality-local@example.invalid')
ON CONFLICT (team_id) DO NOTHING;

INSERT INTO users (user_id, username, team_id, role_name) VALUES
  (1, 'local_operator', 1, 'operator'),
  (2, 'quality_analyst', 2, 'analyst')
ON CONFLICT (user_id) DO NOTHING;

INSERT INTO experiment_runs (
  run_id,
  experiment_name,
  started_at,
  ended_at,
  status,
  parameters_json
) VALUES
  (
    1001,
    'synthetic-beamline-smoke-test',
    '2026-01-01T00:00:00Z',
    '2026-01-01T00:42:00Z',
    'completed',
    '{"beam_energy_gev": 6500, "sample": "phase1-seed"}'::jsonb
  ),
  (
    1002,
    'synthetic-detector-calibration',
    '2026-01-01T02:00:00Z',
    NULL,
    'running',
    '{"calibration_profile": "local-lab"}'::jsonb
  )
ON CONFLICT (run_id) DO NOTHING;

INSERT INTO data_quality_checks (
  check_id,
  run_id,
  metric_name,
  value,
  threshold,
  passed,
  checked_at
) VALUES
  (5001, 1001, 'event_completeness_percent', 99.7, 98.0, true, '2026-01-01T00:45:00Z'),
  (5002, 1001, 'processing_latency_ms', 42.0, 100.0, true, '2026-01-01T00:46:00Z'),
  (5003, 1002, 'temperature_stability_percent', 97.5, 98.0, false, '2026-01-01T02:15:00Z')
ON CONFLICT (check_id) DO NOTHING;

SELECT setval('teams_team_id_seq', 100, true);
SELECT setval('users_user_id_seq', 100, true);
SELECT setval('experiment_runs_run_id_seq', 2000, true);
SELECT setval('data_quality_checks_check_id_seq', 6000, true);
