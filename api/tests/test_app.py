from __future__ import annotations

from pathlib import Path

import pytest

from dblab_api.app import create_app
from dblab_api.config import AppConfig
from dblab_api.services.commands import CommandResult


@pytest.fixture()
def app(tmp_path: Path):
    config = AppConfig(repo_root=tmp_path, values={"BACKUP_DIR": "./backups", "API_PORT": "5000"})
    flask_app = create_app(config)
    flask_app.config.update(TESTING=True)
    return flask_app


def test_health_returns_json(app) -> None:
    response = app.test_client().get("/health")

    assert response.status_code == 200
    assert response.get_json() == {"service": "dblab-api", "status": "ok"}


def test_instances_returns_json(app, monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(
        "dblab_api.app.list_instances",
        lambda _config: (
            [
                {
                    "instance_id": "postgres-primary",
                    "engine": "postgresql",
                    "role": "primary",
                    "status": "running",
                    "health": "healthy",
                }
            ],
            CommandResult(["docker", "compose", "ps"], 0, "", ""),
        ),
    )

    response = app.test_client().get("/api/instances")

    assert response.status_code == 200
    assert response.get_json()["instances"][0]["instance_id"] == "postgres-primary"


def test_backups_returns_json(app, tmp_path: Path) -> None:
    metadata_dir = tmp_path / "backups" / "postgres"
    metadata_dir.mkdir(parents=True)
    (metadata_dir / "postgres_test.dump.metadata.json").write_text(
        '{"engine":"postgresql","status":"success","created_at":"2026-05-08T00:00:00Z"}',
        encoding="utf-8",
    )

    response = app.test_client().get("/api/backups")

    assert response.status_code == 200
    payload = response.get_json()
    assert payload["backups"][0]["engine"] == "postgresql"
    assert payload["backups"][0]["metadata_file"] == "backups/postgres/postgres_test.dump.metadata.json"


def test_invalid_instance_status_returns_404(app) -> None:
    response = app.test_client().get("/api/instances/not-real/status")

    assert response.status_code == 404
    assert response.get_json()["status"] == "error"


def test_backup_rejects_unknown_instance(app) -> None:
    response = app.test_client().post("/api/instances/not-real/backup")

    assert response.status_code == 404
    assert response.get_json()["error"] == "unknown instance_id"


def test_backup_uses_fixed_script_for_instance(app, monkeypatch: pytest.MonkeyPatch) -> None:
    calls: list[str] = []

    def fake_backup(_config: AppConfig, instance_id: str):
        calls.append(instance_id)
        return "postgres", CommandResult(
            ["bash", "scripts/backup_postgres.sh"],
            0,
            "[INFO] ok\n",
            "",
        )

    monkeypatch.setattr("dblab_api.app.run_instance_backup", fake_backup)

    response = app.test_client().post(
        "/api/instances/postgres-primary/backup",
        json={"command": "rm -rf should-not-run"},
    )

    assert response.status_code == 200
    payload = response.get_json()
    assert calls == ["postgres-primary"]
    assert payload["command"] == ["bash", "scripts/backup_postgres.sh"]
    assert payload["status"] == "success"


def test_replication_status_uses_fixed_script(app, monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(
        "dblab_api.app.check_replication",
        lambda _config: CommandResult(
            ["bash", "scripts/check_replication.sh"],
            0,
            "[INFO] PostgreSQL replica is streaming\n",
            "",
        ),
    )

    response = app.test_client().get("/api/replication")

    assert response.status_code == 200
    payload = response.get_json()
    assert payload["command"] == ["bash", "scripts/check_replication.sh"]
    assert payload["status"] == "success"
