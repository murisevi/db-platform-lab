CORE_COMPOSE = docker compose -f docker-compose.yml
MONITORING_COMPOSE = docker compose -f docker-compose.yml -f docker-compose.monitoring.yml
RUNDECK_COMPOSE = docker compose -f docker-compose.yml -f docker-compose.rundeck.yml
ELK_COMPOSE = docker compose -f docker-compose.yml -f docker-compose.elk.yml
DESKTOP_COMPOSE = docker compose -f compose.yaml

.PHONY: help bootstrap status up down ps health logs backup backup-postgres backup-mysql backup-influxdb restore-check restore-check-postgres restore-check-mysql replication-status cli-status test-cli api-run test-api test-python test-shell test-compose test-integration test lint frontend-install frontend-run frontend-build up-monitoring up-rundeck up-elk up-all down-all

help: ## Show available commands
	@echo db-platform-lab commands:
	@echo   make help       Show this help message
	@echo   make bootstrap  Prepare local placeholder directories for Phase 0
	@echo   make status     Show current implementation phase
	@echo   make up         Start PostgreSQL, MySQL, and InfluxDB
	@echo   make up-all     Build and start the Docker Desktop full stack
	@echo   make down       Stop core database services
	@echo   make down-all   Stop the Docker Desktop full stack
	@echo   make ps         Show Docker Compose service status
	@echo   make health     Run Phase 1 database health checks
	@echo   make backup     Create PostgreSQL, MySQL, and InfluxDB backups
	@echo   make backup-postgres Create a PostgreSQL backup
	@echo   make backup-mysql    Create a MySQL backup
	@echo   make backup-influxdb Create an InfluxDB backup
	@echo   make restore-check   Validate PostgreSQL and MySQL restores
	@echo   make restore-check-postgres Validate the latest PostgreSQL backup
	@echo   make restore-check-mysql    Validate the latest MySQL backup
	@echo   make replication-status Check optional PostgreSQL replication profile
	@echo   make cli-status Run dbctl status --format json
	@echo   make test-cli   Run Python CLI tests
	@echo   make api-run    Run the Flask API locally on 127.0.0.1
	@echo   make test-api   Run Flask API tests
	@echo   make test-python Run CLI and API tests
	@echo   make test-shell Check Bash syntax and ShellCheck if available
	@echo   make test-compose Validate Docker Compose files
	@echo   make test-integration Run core DB health, backup, and restore checks
	@echo   make test       Run available local tests
	@echo   make lint       Run syntax/config lint checks
	@echo   make frontend-install Install Angular dashboard dependencies
	@echo   make frontend-run Start Angular dashboard on 127.0.0.1:4200
	@echo   make frontend-build Build Angular dashboard
	@echo   make up-monitoring Start databases, Prometheus, Grafana, and DB exporters
	@echo   make up-rundeck Start databases and local Rundeck orchestration
	@echo   make up-elk     Start local Elasticsearch, Filebeat, and Kibana
	@echo   make logs       Follow core database logs
	@echo.
	@echo Future optional work: replication concepts, deeper runbooks, and polish.

bootstrap: ## Prepare local placeholder directories for Phase 0
	@echo Phase 0 bootstrap complete. Copy .env.example to .env for local values.

status: ## Show current implementation phase
	@echo Final polish: CI, Puppet examples, and portfolio documentation.

up: ## Start core database services
	$(CORE_COMPOSE) up -d

up-all: ## Build and start the Docker Desktop full stack
	$(DESKTOP_COMPOSE) up -d --build

down: ## Stop core database services
	$(CORE_COMPOSE) down

down-all: ## Stop the Docker Desktop full stack
	$(DESKTOP_COMPOSE) down

ps: ## Show core database service status
	$(CORE_COMPOSE) ps

health: ## Run Phase 1 database health checks
	bash scripts/healthcheck.sh

backup: backup-postgres backup-mysql backup-influxdb ## Create PostgreSQL, MySQL, and InfluxDB backups

backup-postgres: ## Create a PostgreSQL backup
	bash scripts/backup_postgres.sh

backup-mysql: ## Create a MySQL backup
	bash scripts/backup_mysql.sh

backup-influxdb: ## Create an InfluxDB backup
	bash scripts/backup_influxdb.sh

restore-check: restore-check-postgres restore-check-mysql ## Validate PostgreSQL and MySQL restores

restore-check-postgres: ## Validate the latest PostgreSQL backup
	bash scripts/validate_postgres_restore.sh

restore-check-mysql: ## Validate the latest MySQL backup
	bash scripts/validate_mysql_restore.sh

cli-status: ## Run dbctl status as JSON
	python -m dbctl status --format json

test-cli: ## Run Python CLI tests
	python -m pytest cli/tests

api-run: ## Run the Flask API locally
	python -m dblab_api

test-api: ## Run Flask API tests
	python -m pytest api/tests

test-python: test-cli test-api ## Run CLI and API tests

test-shell: ## Check Bash syntax and ShellCheck if available
	bash -lc 'find scripts -name "*.sh" -print0 | xargs -0 -n1 bash -n'
	bash -lc 'if command -v shellcheck >/dev/null 2>&1; then find scripts -name "*.sh" -print0 | xargs -0 shellcheck -x; else echo "ShellCheck not found; skipped."; fi'

test-compose: ## Validate Docker Compose files
	$(CORE_COMPOSE) config --quiet
	docker compose -f docker-compose.yml --profile replication config --quiet
	docker compose -f docker-compose.yml -f docker-compose.app.yml config --quiet
	$(MONITORING_COMPOSE) config --quiet
	$(RUNDECK_COMPOSE) config --quiet
	$(ELK_COMPOSE) config --quiet
	$(DESKTOP_COMPOSE) config --quiet

test-integration: up health backup restore-check ## Run core integration workflow

test: test-python test-shell test-compose ## Run available local tests

lint: test-shell test-compose ## Run syntax/config lint checks

replication-status: ## Check optional PostgreSQL replication profile
	bash scripts/check_replication.sh

frontend-install: ## Install Angular dashboard dependencies
	npm --prefix frontend install

frontend-run: ## Start Angular dashboard locally
	npm --prefix frontend start

frontend-build: ## Build Angular dashboard
	npm --prefix frontend run build

up-monitoring: ## Start databases, Prometheus, Grafana, and DB exporters
	$(MONITORING_COMPOSE) up -d

up-rundeck: ## Start databases and local Rundeck orchestration
	$(RUNDECK_COMPOSE) up -d --build

up-elk: ## Start local Elasticsearch, Filebeat, and Kibana
	$(ELK_COMPOSE) up -d

logs: ## Follow core database logs
	$(CORE_COMPOSE) logs --tail=100 -f postgres-primary mysql-primary influxdb
