from __future__ import annotations

import os
from dataclasses import dataclass
from pathlib import Path


DEFAULTS: dict[str, str] = {
    "POSTGRES_DB": "research_runs",
    "MYSQL_DATABASE": "detector_logs",
    "INFLUXDB_DB": "beam_metrics",
    "BACKUP_DIR": "./backups",
    "LOG_DIR": "./logs",
}


@dataclass(frozen=True)
class AppConfig:
    repo_root: Path
    values: dict[str, str]

    @property
    def backup_dir(self) -> Path:
        backup_dir = Path(self.values["BACKUP_DIR"])
        if backup_dir.is_absolute():
            return backup_dir
        return self.repo_root / backup_dir


def discover_repo_root() -> Path:
    override = os.environ.get("DBLAB_REPO_ROOT")
    if override:
        return Path(override).resolve()

    # cli/src/dbctl/config.py -> cli/src/dbctl -> cli/src -> cli -> repo root
    return Path(__file__).resolve().parents[3]


def parse_env_file(path: Path) -> dict[str, str]:
    values: dict[str, str] = {}
    if not path.exists():
        return values

    for raw_line in path.read_text(encoding="utf-8").splitlines():
        line = raw_line.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, value = line.split("=", 1)
        values[key.strip()] = value.strip().strip('"').strip("'")
    return values


def load_config(repo_root: Path | None = None) -> AppConfig:
    root = (repo_root or discover_repo_root()).resolve()
    values = dict(DEFAULTS)
    values.update(parse_env_file(root / ".env"))

    for key in DEFAULTS:
        if key in os.environ:
            values[key] = os.environ[key]

    return AppConfig(repo_root=root, values=values)
