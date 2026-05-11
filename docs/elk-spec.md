# ELK Logging Spec

This file defines centralized logging requirements.

Read this file when working on Elasticsearch, Filebeat, Kibana, API logs, script logs, or log investigation runbooks.

---

## 1. Priority

ELK is valuable but lower priority than core database operations, monitoring, Flask API, and Rundeck.

Implement a minimal version first:

- containers start;
- Filebeat collects useful logs;
- Kibana can search them;
- documentation explains how to investigate an error.

---

## 2. Components

Use:

- Elasticsearch single-node;
- Filebeat as log shipper;
- Kibana as UI.

Logstash is optional and should be avoided unless necessary.

Required files:

```text
docker-compose.elk.yml
elk/filebeat/filebeat.yml
elk/elasticsearch/elasticsearch.yml
elk/kibana/kibana.yml
docs/logging.md
runbooks/log-investigation.md
```

---

## 3. Log sources

Collect:

- PostgreSQL container logs;
- MySQL container logs;
- InfluxDB container logs;
- Flask API logs;
- script logs from `logs/`;
- backup and restore validation logs.

Prefer structured logs for scripts and API where practical.

---

## 4. Filebeat configuration

Filebeat should collect:

- Docker container logs;
- files under `logs/**/*.log`.

Attach useful fields:

- `service`;
- `engine`;
- `environment=local`;
- `component`.

---

## 5. Kibana usage

Document:

- Kibana URL;
- index pattern, for example `filebeat-*`;
- how to filter by container name;
- how to filter by severity;
- how to search backup failures;
- how to search database errors in the last 24 hours.

Example searches:

```text
container.name : "postgres-primary" and message : "error"
service : "backup" and message : "failed"
engine : "mysql" and log.level : "ERROR"
```

---

## 6. Resource limits

Keep the ELK stack light enough for a laptop.

Guidelines:

- single-node Elasticsearch;
- security disabled only for local lab;
- memory limits documented;
- optional profile or separate Compose file.

Document that this is not a production Elasticsearch cluster.

---

## 7. Acceptance criteria

ELK is implemented when:

- `make up-elk` starts the stack;
- database or script logs are visible in Kibana;
- README or `docs/logging.md` explains how to search logs;
- `runbooks/log-investigation.md` includes a working investigation flow.

---

## 8. Documentation

Update:

- README service/port table;
- `docs/logging.md`;
- `runbooks/log-investigation.md`;
- `docs/limitations.md`.

Explain when to use:

- Grafana: metrics, trends, alert state;
- Kibana: detailed logs, error messages, execution traces.
