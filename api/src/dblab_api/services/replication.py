from __future__ import annotations

from dblab_api.config import AppConfig
from dblab_api.services.commands import CommandResult, build_script_command, run_command


def check_replication(config: AppConfig) -> CommandResult:
    return run_command(build_script_command("check_replication.sh"), config.repo_root)
