from __future__ import annotations

import pytest

from dbctl.commands import build_action_command, build_script_command, script_for


def test_build_script_command_uses_bash_relative_path() -> None:
    assert build_script_command("healthcheck.sh", bash_executable="bash") == [
        "bash",
        "scripts/healthcheck.sh",
    ]


def test_backup_command_construction(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setenv("DBLAB_BASH", "bash")

    assert build_action_command("backup", "postgres") == [
        "bash",
        "scripts/backup_postgres.sh",
    ]


def test_restore_check_command_construction(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setenv("DBLAB_BASH", "bash")

    assert build_action_command("restore-check", "mysql") == [
        "bash",
        "scripts/validate_mysql_restore.sh",
    ]


def test_replication_status_command_construction(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setenv("DBLAB_BASH", "bash")

    assert build_action_command("replication-status", "all") == [
        "bash",
        "scripts/check_replication.sh",
    ]


def test_unknown_script_mapping_raises() -> None:
    with pytest.raises(ValueError):
        script_for("restore-check", "influxdb")
