from __future__ import annotations

from pathlib import Path

from dbctl.config import load_config, parse_env_file


def test_parse_env_file_ignores_comments(tmp_path: Path) -> None:
    env_file = tmp_path / ".env"
    env_file.write_text(
        "# comment\nPOSTGRES_DB=custom_runs\nMYSQL_DATABASE='detector_test'\n",
        encoding="utf-8",
    )

    assert parse_env_file(env_file) == {
        "POSTGRES_DB": "custom_runs",
        "MYSQL_DATABASE": "detector_test",
    }


def test_load_config_uses_defaults(tmp_path: Path) -> None:
    config = load_config(tmp_path)

    assert config.values["POSTGRES_DB"] == "research_runs"
    assert config.values["MYSQL_DATABASE"] == "detector_logs"
    assert config.backup_dir == tmp_path / "backups"
