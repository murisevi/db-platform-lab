USE detector_logs;

CREATE TABLE IF NOT EXISTS detector_events (
  event_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  detector_name VARCHAR(128) NOT NULL,
  event_type VARCHAR(64) NOT NULL,
  event_timestamp TIMESTAMP NOT NULL,
  payload_size_bytes BIGINT NOT NULL,
  processing_status VARCHAR(32) NOT NULL,
  INDEX idx_detector_events_timestamp (event_timestamp),
  INDEX idx_detector_events_status (processing_status)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS calibration_records (
  calibration_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  detector_name VARCHAR(128) NOT NULL,
  calibration_profile VARCHAR(128) NOT NULL,
  calibrated_at TIMESTAMP NOT NULL,
  operator_name VARCHAR(128) NOT NULL,
  status VARCHAR(32) NOT NULL,
  INDEX idx_calibration_detector_time (detector_name, calibrated_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS alert_history (
  alert_id BIGINT AUTO_INCREMENT PRIMARY KEY,
  detector_name VARCHAR(128) NOT NULL,
  severity VARCHAR(32) NOT NULL,
  message VARCHAR(255) NOT NULL,
  raised_at TIMESTAMP NOT NULL,
  resolved_at TIMESTAMP NULL,
  INDEX idx_alert_history_severity (severity)
) ENGINE=InnoDB;

CREATE USER IF NOT EXISTS 'readonly_user'@'%' IDENTIFIED BY 'local_readonly_password';
GRANT SELECT ON detector_logs.* TO 'readonly_user'@'%';
