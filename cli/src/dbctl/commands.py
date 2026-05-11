from __future__ import annotations

import subprocess
import os
import shutil
from dataclasses import dataclass
from pathlib import Path


@dataclass(frozen=True)
class CommandResult:
    args: list[str]
    returncode: int
    stdout: str
    stderr: str

    @property
    def ok(self) -> bool:
        return self.returncode == 0


SCRIPT_BY_ACTION_ENGINE: dict[tuple[str, str], str] = {
    ("backup", "postgres"): "backup_postgres.sh",
    ("backup", "mysql"): "backup_mysql.sh",
    ("backup", "influxdb"): "backup_influxdb.sh",
    ("restore-check", "postgres"): "validate_postgres_restore.sh",
    ("restore-check", "mysql"): "validate_mysql_restore.sh",
    ("health", "all"): "healthcheck.sh",
    ("replication-status", "all"): "check_replication.sh",
}


def resolve_bash_executable() -> str:
    override = os.environ.get("DBLAB_BASH")
    if override:
        return override

    if os.name == "nt":
        for candidate in (
            Path("C:/Program Files/Git/bin/bash.exe"),
            Path("C:/Program Files/Git/usr/bin/bash.exe"),
        ):
            if candidate.exists():
                return str(candidate)

    return shutil.which("bash") or "bash"


def build_script_command(script_name: str, bash_executable: str | None = None) -> list[str]:
    return [bash_executable or resolve_bash_executable(), f"scripts/{script_name}"]


def script_for(action: str, engine: str) -> str:
    try:
        return SCRIPT_BY_ACTION_ENGINE[(action, engine)]
    except KeyError as exc:
        raise ValueError(f"Unsupported {action} engine: {engine}") from exc


def build_action_command(action: str, engine: str) -> list[str]:
    return build_script_command(script_for(action, engine))


def run_command(args: list[str], cwd: Path) -> CommandResult:
    completed = subprocess.run(
        args,
        cwd=cwd,
        check=False,
        capture_output=True,
        text=True,
    )
    return CommandResult(
        args=args,
        returncode=completed.returncode,
        stdout=completed.stdout,
        stderr=completed.stderr,
    )
