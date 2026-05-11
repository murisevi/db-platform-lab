from __future__ import annotations

import json
from typing import Any

from dbctl.commands import CommandResult, run_command
from dbctl.config import AppConfig


ENGINE_BY_SERVICE: dict[str, str] = {
    "postgres-primary": "postgresql",
    "mysql-primary": "mysql",
    "influxdb": "influxdb",
}


def _parse_compose_json(stdout: str) -> list[dict[str, Any]]:
    stripped = stdout.strip()
    if not stripped:
        return []

    try:
        parsed = json.loads(stripped)
    except json.JSONDecodeError:
        return [json.loads(line) for line in stripped.splitlines() if line.strip()]

    if isinstance(parsed, list):
        return [item for item in parsed if isinstance(item, dict)]
    if isinstance(parsed, dict):
        return [parsed]
    return []


def _instance_from_compose(item: dict[str, Any]) -> dict[str, str]:
    service = str(item.get("Service") or item.get("Name") or "")
    state = str(item.get("State") or item.get("Status") or "unknown")
    health = str(item.get("Health") or "unknown")

    if health == "unknown" and "healthy" in state.lower():
        health = "healthy"

    return {
        "instance_id": service,
        "engine": ENGINE_BY_SERVICE.get(service, "unknown"),
        "role": "primary" if service.endswith("primary") else "single",
        "status": state,
        "health": health,
    }


def get_instances(config: AppConfig) -> tuple[list[dict[str, str]], CommandResult]:
    result = run_command(["docker", "compose", "ps", "--format", "json"], config.repo_root)
    if not result.ok:
        return [], result

    instances = [
        _instance_from_compose(item)
        for item in _parse_compose_json(result.stdout)
        if str(item.get("Service") or item.get("Name") or "") in ENGINE_BY_SERVICE
    ]
    return instances, result


def status_payload(config: AppConfig) -> tuple[dict[str, Any], CommandResult]:
    instances, result = get_instances(config)
    payload: dict[str, Any] = {"instances": instances}
    if not result.ok:
        payload["status"] = "error"
        payload["error"] = result.stderr.strip() or result.stdout.strip()
    return payload, result
