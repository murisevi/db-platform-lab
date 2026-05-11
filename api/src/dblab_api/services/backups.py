from __future__ import annotations

import json
from pathlib import Path
from typing import Any

from dblab_api.config import AppConfig
from dblab_api.services.commands import CommandResult, build_script_command, run_command
from dblab_api.services.instances import engine_for_instance


BACKUP_SCRIPT_BY_ENGINE: dict[str, str] = {
    "postgres": "backup_postgres.sh",
    "mysql": "backup_mysql.sh",
    "influxdb": "backup_influxdb.sh",
}


def load_backup_metadata(config: AppConfig) -> list[dict[str, Any]]:
    backup_dir = config.backup_dir
    backups: list[dict[str, Any]] = []

    if not backup_dir.exists():
        return backups

    for metadata_path in sorted(backup_dir.glob("*/*.metadata.json")):
        try:
            item = json.loads(metadata_path.read_text(encoding="utf-8"))
        except json.JSONDecodeError:
            item = {
                "status": "invalid_metadata",
                "metadata_file": metadata_path.relative_to(config.repo_root).as_posix(),
            }
        else:
            item.setdefault("metadata_file", metadata_path.relative_to(config.repo_root).as_posix())
        backups.append(item)

    backups.sort(key=lambda item: str(item.get("created_at", "")), reverse=True)
    return backups


def run_instance_backup(config: AppConfig, instance_id: str) -> tuple[str, CommandResult]:
    engine = engine_for_instance(instance_id)
    script_name = BACKUP_SCRIPT_BY_ENGINE[engine]
    result = run_command(build_script_command(script_name), config.repo_root)
    return engine, result
