CREATE TABLE IF NOT EXISTS teams (
  team_id BIGSERIAL PRIMARY KEY,
  team_name TEXT NOT NULL UNIQUE,
  support_contact TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS users (
  user_id BIGSERIAL PRIMARY KEY,
  username TEXT NOT NULL UNIQUE,
  team_id BIGINT NOT NULL REFERENCES teams(team_id),
  role_name TEXT NOT NULL CHECK (role_name IN ('operator', 'analyst', 'platform_engineer'))
);

CREATE TABLE IF NOT EXISTS experiment_runs (
  run_id BIGSERIAL PRIMARY KEY,
  experiment_name TEXT NOT NULL,
  started_at TIMESTAMPTZ NOT NULL,
  ended_at TIMESTAMPTZ,
  status TEXT NOT NULL CHECK (status IN ('scheduled', 'running', 'completed', 'failed')),
  parameters_json JSONB NOT NULL DEFAULT '{}'::jsonb
);

CREATE TABLE IF NOT EXISTS data_quality_checks (
  check_id BIGSERIAL PRIMARY KEY,
  run_id BIGINT NOT NULL REFERENCES experiment_runs(run_id),
  metric_name TEXT NOT NULL,
  value NUMERIC NOT NULL,
  threshold NUMERIC NOT NULL,
  passed BOOLEAN NOT NULL,
  checked_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_experiment_runs_status ON experiment_runs(status);
CREATE INDEX IF NOT EXISTS idx_data_quality_checks_run_id ON data_quality_checks(run_id);

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'readonly_user') THEN
    CREATE ROLE readonly_user LOGIN PASSWORD 'local_readonly_password';
  END IF;
END
$$;

GRANT CONNECT ON DATABASE research_runs TO readonly_user;
GRANT USAGE ON SCHEMA public TO readonly_user;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO readonly_user;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT ON TABLES TO readonly_user;
