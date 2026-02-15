#!/usr/bin/env python3
"""
Install a Vector-based macOS Unified Log pipeline:
- write Vector config: ~/.config/vector/macos-unifiedlog.toml
- write LaunchAgent: ~/Library/LaunchAgents/com.vector.macos-unifiedlog.plist
- optionally write a Datadog Agent log tail config template to ~/.config/datadog/

This is intended for local dev workstations.
"""

from __future__ import annotations

import argparse
import os
import pathlib
import subprocess
import sys


def find_repo_root(start: pathlib.Path) -> pathlib.Path:
    for p in [start, *start.parents]:
        if (p / ".git").exists():
            return p
    # Fallback: assume we are in <repo>/.claude/skills/<skill>/scripts/
    return start.parents[5]


REPO_ROOT = find_repo_root(pathlib.Path(__file__).resolve())
ASSETS = REPO_ROOT / ".claude" / "skills" / "macos-unifiedlog-vector" / "assets"


def run(cmd: list[str]) -> None:
    subprocess.run(cmd, check=True)


def write_text(path: pathlib.Path, content: str, *, mode: int | None = None) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content, encoding="utf-8")
    if mode is not None:
        os.chmod(path, mode)


def load_asset(name: str) -> str:
    return (ASSETS / name).read_text(encoding="utf-8")


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument(
        "--vector-bin",
        default="/opt/homebrew/bin/vector",
        help="Path to the Vector binary (Homebrew default on Apple Silicon).",
    )
    ap.add_argument(
        "--config-dir",
        default=str(pathlib.Path.home() / ".config" / "vector"),
        help="Vector config directory (Vector is started with --config-dir).",
    )
    ap.add_argument(
        "--plist-path",
        default=str(pathlib.Path.home() / "Library" / "LaunchAgents" / "com.vector.macos-unifiedlog.plist"),
        help="LaunchAgent plist path.",
    )
    ap.add_argument(
        "--apply",
        action="store_true",
        default=True,
        help="Write files and (re)load the LaunchAgent (default: true).",
    )
    ap.add_argument(
        "--no-apply",
        dest="apply",
        action="store_false",
        help="Only print what would be done, do not write/load.",
    )
    ap.add_argument(
        "--print-datadog-conf",
        action="store_true",
        help="Write Datadog tail config template to ~/.config/datadog and print sudo copy instructions.",
    )
    args = ap.parse_args()

    vector_bin = pathlib.Path(args.vector_bin)
    config_dir = pathlib.Path(args.config_dir)
    plist_path = pathlib.Path(args.plist_path)

    # Render assets with absolute paths to avoid LaunchAgent surprises.
    vector_conf = load_asset("macos-unifiedlog.toml")
    vector_conf = vector_conf.replace("__VECTOR_DATA_DIR__", str(pathlib.Path.home() / ".local" / "share" / "vector"))

    plist = load_asset("com.vector.macos-unifiedlog.plist")
    plist = plist.replace("__VECTOR_BIN__", str(vector_bin))
    plist = plist.replace("__VECTOR_CONFIG_DIR__", str(config_dir))

    if not args.apply:
        print(f"Would write: {config_dir / 'macos-unifiedlog.toml'}")
        print(f"Would write: {plist_path}")
        print("Would load LaunchAgent: com.vector.macos-unifiedlog")
        if args.print_datadog_conf:
            dd_path = pathlib.Path.home() / ".config" / "datadog" / "macos_unifiedlog.d_conf.yaml"
            print(f"Would write: {dd_path}")
        return 0

    write_text(config_dir / "macos-unifiedlog.toml", vector_conf)
    write_text(plist_path, plist)

    uid = str(os.getuid())
    label = "com.vector.macos-unifiedlog"

    # Reload the LaunchAgent deterministically.
    # If it isn't loaded, bootout will fail; we ignore that.
    subprocess.run(["launchctl", "bootout", f"gui/{uid}/{label}"], check=False)
    run(["launchctl", "bootstrap", f"gui/{uid}", str(plist_path)])
    run(["launchctl", "kickstart", "-k", f"gui/{uid}/{label}"])

    if args.print_datadog_conf:
        dd_conf = load_asset("datadog-macos_unifiedlog-conf.yaml")
        dd_out = pathlib.Path.home() / ".config" / "datadog" / "macos_unifiedlog.d_conf.yaml"
        write_text(dd_out, dd_conf)
        print(f"Wrote Datadog tail config template: {dd_out}")
        print("Install it with:")
        print("  sudo mkdir -p /opt/datadog-agent/etc/conf.d/macos_unifiedlog.d")
        print("  sudo cp ~/.config/datadog/macos_unifiedlog.d_conf.yaml /opt/datadog-agent/etc/conf.d/macos_unifiedlog.d/conf.yaml")
        print("  sudo launchctl kickstart -k system/com.datadoghq.agent")

    print("Vector unified-log pipeline installed and LaunchAgent started.")
    print("Output: /tmp/macos-unifiedlog-%F-%H.jsonl")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
