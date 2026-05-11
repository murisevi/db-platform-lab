from __future__ import annotations

import json
import os
import socket
from pathlib import Path
from typing import Any

from dblab_api.config import AppConfig
from dblab_api.services.commands import CommandResult, run_command


INSTANCE_TO_ENGINE: dict[str, str] = {
    "postgres-primary": "postgres",
    "mysql-primary": "mysql",
    "influxdb": "influxdb",
}

ENGINE_LABELS: dict[str, str] = {
    "postgres": "postgresql",
    "mysql": "mysql",
    "influxdb": "influxdb",
}

CONTAINER_NAME_TO_SERVICE: dict[str, str] = {
    "dblab-postgres-primary": "postgres-primary",
    "dblab-mysql-primary": "mysql-primary",
    "dblab-influxdb": "influxdb",
}


def is_known_instance(instance_id: str) -> bool:
    return instance_id in INSTANCE_TO_ENGINE


def engine_for_instance(instance_id: str) -> str:
    return INSTANCE_TO_ENGINE[instance_id]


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
    instance_id = str(item.get("Service") or item.get("Name") or "")
    state = str(item.get("State") or item.get("Status") or "unknown")
    health = str(item.get("Health") or "unknown")

    if health == "unknown" and "healthy" in state.lower():
        health = "healthy"

    engine = INSTANCE_TO_ENGINE.get(instance_id, "unknown")
    return {
        "instance_id": instance_id,
        "engine": ENGINE_LABELS.get(engine, "unknown"),
        "role": "primary" if instance_id.endswith("primary") else "single",
        "status": state,
        "health": health,
    }


def _decode_chunked(body: bytes) -> bytes:
    decoded = bytearray()
    position = 0

    while position < len(body):
        line_end = body.find(b"\r\n", position)
        if line_end == -1:
            return bytes(decoded)
        size_line = body[position:line_end].split(b";", 1)[0]
        chunk_size = int(size_line, 16)
        position = line_end + 2
        if chunk_size == 0:
            return bytes(decoded)
        decoded.extend(body[position : position + chunk_size])
        position += chunk_size + 2

    return bytes(decoded)


def _docker_socket_get(socket_path: Path, path: str) -> tuple[int, bytes]:
    request = f"GET {path} HTTP/1.1\r\nHost: docker\r\nConnection: close\r\n\r\n".encode("ascii")

    with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as client:
        client.settimeout(5)
        client.connect(str(socket_path))
        client.sendall(request)
        response_parts: list[bytes] = []
        while True:
            chunk = client.recv(65536)
            if not chunk:
                break
            response_parts.append(chunk)

    raw_response = b"".join(response_parts)
    header_bytes, _, body = raw_response.partition(b"\r\n\r\n")
    header_lines = header_bytes.decode("iso-8859-1").splitlines()
    if not header_lines:
        raise RuntimeError("empty Docker API response")

    status_code = int(header_lines[0].split()[1])
    headers: dict[str, str] = {}
    for line in header_lines[1:]:
        if ":" not in line:
            continue
        key, value = line.split(":", 1)
        headers[key.strip().lower()] = value.strip().lower()

    if headers.get("transfer-encoding") == "chunked":
        body = _decode_chunked(body)

    return status_code, body


def _docker_socket_path(config: AppConfig) -> Path | None:
    configured = os.environ.get("DBLAB_DOCKER_SOCKET") or config.values.get("DBLAB_DOCKER_SOCKET", "")
    if not configured:
        return None

    socket_path = Path(configured)
    if socket_path.exists():
        return socket_path
    return None


def _service_from_container(item: dict[str, Any]) -> str:
    labels = item.get("Labels") if isinstance(item.get("Labels"), dict) else {}
    service = str(labels.get("com.docker.compose.service") or "")
    if service in INSTANCE_TO_ENGINE:
        return service

    for raw_name in item.get("Names", []):
        name = str(raw_name).lstrip("/")
        service = CONTAINER_NAME_TO_SERVICE.get(name, "")
        if service:
            return service

    return ""


def _instance_from_container(item: dict[str, Any]) -> dict[str, str]:
    instance_id = _service_from_container(item)
    state = str(item.get("State") or "unknown")
    status_text = str(item.get("Status") or "")
    health = "unknown"

    lower_status = status_text.lower()
    if "(healthy)" in lower_status:
        health = "healthy"
    elif "(unhealthy)" in lower_status:
        health = "unhealthy"
    elif "(health: starting)" in lower_status:
        health = "starting"

    engine = INSTANCE_TO_ENGINE.get(instance_id, "unknown")
    return {
        "instance_id": instance_id,
        "engine": ENGINE_LABELS.get(engine, "unknown"),
        "role": "primary" if instance_id.endswith("primary") else "single",
        "status": state,
        "health": health,
    }


def _list_instances_from_socket(config: AppConfig) -> tuple[list[dict[str, str]], CommandResult] | None:
    socket_path = _docker_socket_path(config)
    if socket_path is None:
        return None

    args = ["docker-socket", "GET", "/containers/json?all=true"]
    try:
        status_code, body = _docker_socket_get(socket_path, "/containers/json?all=true")
        if status_code >= 400:
            return [], CommandResult(args, 1, "", f"Docker API returned HTTP {status_code}")
        containers = json.loads(body.decode("utf-8"))
    except (OSError, RuntimeError, ValueError, json.JSONDecodeError) as exc:
        return [], CommandResult(args, 1, "", str(exc))

    instances = [
        _instance_from_container(item)
        for item in containers
        if isinstance(item, dict) and _service_from_container(item) in INSTANCE_TO_ENGINE
    ]
    return instances, CommandResult(args, 0, json.dumps(containers), "")


def list_instances(config: AppConfig) -> tuple[list[dict[str, str]], CommandResult]:
    socket_result = _list_instances_from_socket(config)
    if socket_result is not None and socket_result[1].ok:
        return socket_result

    result = run_command(["docker", "compose", "ps", "--format", "json"], config.repo_root)
    if not result.ok:
        if socket_result is not None:
            socket_error = socket_result[1].stderr.strip()
            compose_error = result.stderr.strip() or result.stdout.strip()
            combined_error = "; ".join(part for part in (socket_error, compose_error) if part)
            return [], CommandResult(result.args, result.returncode, result.stdout, combined_error)
        return [], result

    instances = [
        _instance_from_compose(item)
        for item in _parse_compose_json(result.stdout)
        if str(item.get("Service") or item.get("Name") or "") in INSTANCE_TO_ENGINE
    ]
    return instances, result


def get_instance_status(config: AppConfig, instance_id: str) -> tuple[dict[str, str] | None, CommandResult]:
    instances, result = list_instances(config)
    for item in instances:
        if item["instance_id"] == instance_id:
            return item, result
    return None, result
