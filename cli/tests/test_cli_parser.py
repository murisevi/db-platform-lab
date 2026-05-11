from __future__ import annotations

import pytest

from dbctl.__main__ import build_parser


def test_status_json_parse() -> None:
    args = build_parser().parse_args(["status", "--format", "json"])

    assert args.command == "status"
    assert args.format == "json"


def test_backup_engine_parse() -> None:
    args = build_parser().parse_args(["backup", "--engine", "influxdb"])

    assert args.command == "backup"
    assert args.engine == "influxdb"


def test_restore_check_rejects_influxdb() -> None:
    with pytest.raises(SystemExit):
        build_parser().parse_args(["restore-check", "--engine", "influxdb"])


def test_replication_status_parse() -> None:
    args = build_parser().parse_args(["replication-status"])

    assert args.command == "replication-status"
