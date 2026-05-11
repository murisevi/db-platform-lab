from __future__ import annotations

from typing import Any

from flask import Flask, jsonify
from werkzeug import Response

from dblab_api.config import AppConfig, load_config
from dblab_api.services.backups import load_backup_metadata, run_instance_backup
from dblab_api.services.instances import get_instance_status, is_known_instance, list_instances
from dblab_api.services.replication import check_replication


def json_response(payload: dict[str, Any], status: int = 200) -> tuple[Response, int]:
    return jsonify(payload), status


def create_app(config: AppConfig | None = None) -> Flask:
    app = Flask(__name__)
    app.config["DBLAB_CONFIG"] = config or load_config()

    @app.get("/health")
    def health() -> tuple[Response, int]:
        return json_response({"status": "ok", "service": "dblab-api"})

    @app.get("/api/instances")
    def instances() -> tuple[Response, int]:
        app_config: AppConfig = app.config["DBLAB_CONFIG"]
        items, result = list_instances(app_config)
        if not result.ok:
            return json_response(
                {
                    "status": "error",
                    "error": result.stderr.strip() or result.stdout.strip() or "docker compose ps failed",
                    "instances": [],
                },
                503,
            )
        return json_response({"instances": items})

    @app.get("/api/instances/<instance_id>/status")
    def instance_status(instance_id: str) -> tuple[Response, int]:
        if not is_known_instance(instance_id):
            return json_response({"status": "error", "error": "unknown instance_id"}, 404)

        app_config: AppConfig = app.config["DBLAB_CONFIG"]
        item, result = get_instance_status(app_config, instance_id)
        if not result.ok:
            return json_response(
                {
                    "status": "error",
                    "error": result.stderr.strip() or result.stdout.strip() or "docker compose ps failed",
                },
                503,
            )
        if item is None:
            return json_response({"status": "error", "error": "instance is not running"}, 404)
        return json_response({"instance": item})

    @app.get("/api/backups")
    def backups() -> tuple[Response, int]:
        app_config: AppConfig = app.config["DBLAB_CONFIG"]
        return json_response({"backups": load_backup_metadata(app_config)})

    @app.get("/api/replication")
    def replication() -> tuple[Response, int]:
        app_config: AppConfig = app.config["DBLAB_CONFIG"]
        result = check_replication(app_config)
        return json_response(
            {
                "status": "success" if result.ok else "error",
                "command": result.args,
                "stdout": result.stdout,
                "stderr": result.stderr,
            },
            200 if result.ok else 503,
        )

    @app.post("/api/instances/<instance_id>/backup")
    def backup_instance(instance_id: str) -> tuple[Response, int]:
        if not is_known_instance(instance_id):
            return json_response({"status": "error", "error": "unknown instance_id"}, 404)

        app_config: AppConfig = app.config["DBLAB_CONFIG"]
        engine, result = run_instance_backup(app_config, instance_id)
        payload = {
            "status": "success" if result.ok else "error",
            "instance_id": instance_id,
            "engine": engine,
            "command": result.args,
            "stdout": result.stdout,
            "stderr": result.stderr,
        }
        return json_response(payload, 200 if result.ok else 500)

    @app.errorhandler(404)
    def not_found(_: Exception) -> tuple[Response, int]:
        return json_response({"status": "error", "error": "not found"}, 404)

    @app.errorhandler(405)
    def method_not_allowed(_: Exception) -> tuple[Response, int]:
        return json_response({"status": "error", "error": "method not allowed"}, 405)

    return app
