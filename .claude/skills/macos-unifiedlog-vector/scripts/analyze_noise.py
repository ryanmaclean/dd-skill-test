#!/usr/bin/env python3
"""
Metadata-only analyzer for the Vector-produced macOS unified log JSONL files.

It prints top processes/subsystems by count without dumping message bodies.
"""

from __future__ import annotations

import argparse
import collections
import glob
import json
import os
import sys


def latest_unifiedlog_file() -> str | None:
    files = glob.glob("/tmp/macos-unifiedlog-*.jsonl")
    if not files:
        return None
    files.sort(key=lambda p: os.path.getmtime(p), reverse=True)
    return files[0]


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--path", default="", help="Explicit JSONL file path (defaults to latest /tmp/macos-unifiedlog-*.jsonl).")
    ap.add_argument("--limit", type=int, default=15, help="Top-N to print.")
    ap.add_argument("--max-lines", type=int, default=200000, help="Max lines to scan (safety cap).")
    args = ap.parse_args()

    path = args.path or latest_unifiedlog_file()
    if not path:
        print("No unified log JSONL files found at /tmp/macos-unifiedlog-*.jsonl", file=sys.stderr)
        return 2

    proc = collections.Counter()
    sub = collections.Counter()
    levels = collections.Counter()

    total = 0
    parsed = 0

    with open(path, "r", errors="ignore") as f:
        for line in f:
            total += 1
            if total > args.max_lines:
                break
            line = line.strip()
            if not line:
                continue
            try:
                o = json.loads(line)
            except Exception:
                continue
            parsed += 1

            p = o.get("process") or o.get("service") or "unknown"
            s = o.get("subsystem") or "unknown"
            st = o.get("status") or "unknown"

            proc[p] += 1
            sub[s] += 1
            levels[st] += 1

    print(f"file: {path}")
    print(f"lines_scanned: {min(total, args.max_lines)}")
    print(f"json_parsed: {parsed}")
    print("")

    print("top_processes:")
    for k, v in proc.most_common(args.limit):
        print(f"{v:8d}  {k}")
    print("")

    print("top_subsystems:")
    for k, v in sub.most_common(args.limit):
        print(f"{v:8d}  {k}")
    print("")

    print("levels:")
    for k, v in levels.most_common():
        print(f"{v:8d}  {k}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())

