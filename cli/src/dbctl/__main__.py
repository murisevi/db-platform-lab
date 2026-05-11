from __future__ import annotations

import argparse
import json
import sys
from typing import Any

from dbctl.backups import backups_payload
from dbctl.commands import build_action_command, run_command
from dbctl.config import load_config
from dbctl.instances import status_payload


BACKUP_ENGINES = ("postgres", "mysql", "influxdb")
RESTORE_CHECK_ENGINES = ("postgres", "mysql")


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(prog="dbctl")
    subparsers = parser.add_subparsers(dest="command", required=True)

    status_parser = subparsers.add_parser("status", help="Show database service status")
    status_parser.add_argument("--format", choices=("text", "json"), default="text")

    subparsers.add_parser("health", help="Run database health checks")

    backup_parser = subparsers.add_parser("backup", help="Run a database backup")
    backup_parser.add_argument("--engine", choices=BACKUP_ENGINES, required=True)

    restore_parser = subparsers.add_parser("restore-check", help="Validate a restored backup")
    restore_parser.add_argument("--engine", choices=RESTORE_CHECK_ENGINES, required=True)

    subparsers.add_parser("list-backups", help="List backup metadata")
    subparsers.add_parser("replication-status", help="Check optional replication profile status")

    return parser


def _print_json(payload: dict[str, Any]) -> None:
    print(json.dumps(payload, indent=2, sort_keys=True))


def _print_status_text(instances: list[dict[str, str]]) -> None:
    if not instances:
        print("No core database services found.")
        return

    for item in instances:
        print(
            f"{item['instance_id']}: "
            f"engine={item['engine']} role={item['role']} "
            f"status={item['status']} health={item['health']}"
        )


def _run_script_action(action: str, engine: str) -> int:
    config = load_config()
    args = build_action_command(action, engine)
    result = run_command(args, config.repo_root)

    if result.stdout:
        print(result.stdout, end="")
    if result.stderr:
        print(result.stderr, end="", file=sys.stderr)
    return result.returncode


def main(argv: list[str] | None = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)
    config = load_config()

    if args.command == "status":
        payload, result = status_payload(config)
        if args.format == "json":
            _print_json(payload)
        else:
            if result.ok:
                _print_status_text(payload["instances"])
            else:
                print(payload.get("error", "Unable to read service status."), file=sys.stderr)
        return result.returncode

    if args.command == "health":
        return _run_script_action("health", "all")

    if args.command == "backup":
        return _run_script_action("backup", args.engine)

    if args.command == "restore-check":
        return _run_script_action("restore-check", args.engine)

    if args.command == "list-backups":
        _print_json(backups_payload(config))
        return 0

    if args.command == "replication-status":
        return _run_script_action("replication-status", "all")

    parser.error(f"Unsupported command: {args.command}")
    return 2


if __name__ == "__main__":
    raise SystemExit(main())
