#!/usr/bin/env python3
"""reap_never_started.py -- close Windows processes that were created but never ran.

Some launches on this machine stall between "process created" and "first thread
resumed". If the launcher dies in that gap, nothing is left to resume the child:
it stays suspended forever, and since none of its code ever ran, no timeout
inside it can fire. On 2027-01-01 hundreds of processes were stuck like this.

A process is closed only when ALL of these hold, in two samples a few seconds apart:
  - exactly one thread, and it is suspended
  - zero CPU time (it never executed)
  - its parent is gone (or the parent pid now belongs to a newer process)
  - it is older than --older minutes (default 60)
  - it does not belong to an antivirus (owner's rule: leave ESET and Malwarebytes alone)
A program that is running, idle, or waiting has CPU time or an unsuspended
thread, so it never matches.

  python reap_never_started.py          list only (dry-run)
  python reap_never_started.py --yes    close them, and log each one

Log: ~/.claude/logs/reap_never_started.jsonl
Runs hourly as the scheduled task "ClaudeReapNeverStarted" (see
install_reap_task.ps1).
Kill switch: powershell -Command "Disable-ScheduledTask ClaudeReapNeverStarted"
(or Unregister-ScheduledTask), or the user env var REAP_NEVER_STARTED_DISABLE=1.
"""
from __future__ import annotations

import argparse
import json
import os
import re
import sys
import time
from datetime import datetime
from pathlib import Path

import psutil

LOG = Path.home() / ".claude" / "logs" / "reap_never_started.jsonl"
LOG_MAX = 1_000_000
ANTIVIRUS = re.compile(r"[\\/](malwarebytes|eset)[\\/]", re.I)


def never_started(p: psutil.Process, older_min: float) -> bool:
    """True only if every condition is positively confirmed; any doubt -> False."""
    try:
        if p.pid <= 4 or time.time() - p.create_time() < older_min * 60:
            return False
        if p.num_threads() != 1 or p.status() != psutil.STATUS_STOPPED:
            return False
        t = p.cpu_times()
        if t.user + t.system != 0:
            return False
        if ANTIVIRUS.search(p.exe()):  # unreadable path raises -> spared
            return False
        try:
            parent = psutil.Process(p.ppid())
        except psutil.NoSuchProcess:
            return True
        return parent.create_time() > p.create_time()  # pid reused by a newer process
    except (psutil.Error, OSError):
        return False


def find(older_min: float, settle: float = 3.0) -> list[psutil.Process]:
    first = [p for p in psutil.process_iter() if never_started(p, older_min)]
    if first and settle:
        time.sleep(settle)
    return [p for p in first if never_started(p, older_min)]


def describe(p: psutil.Process) -> dict:
    row = {"pid": p.pid}
    try:
        row["name"] = p.name()
        row["started"] = datetime.fromtimestamp(p.create_time()).isoformat(timespec="seconds")
        row["cmd"] = " ".join(p.cmdline())[:300]
    except (psutil.Error, OSError):
        pass
    return row


def close(p: psutil.Process) -> str:
    try:
        p.kill()  # psutil refuses if the pid was reused since we looked
        p.wait(timeout=5)
        return "closed"
    except psutil.NoSuchProcess:
        return "already gone"
    except psutil.AccessDenied:
        return "access denied"
    except psutil.TimeoutExpired:
        return "did not exit"


def log(rows: list[dict]) -> None:
    LOG.parent.mkdir(parents=True, exist_ok=True)
    if LOG.exists() and LOG.stat().st_size > LOG_MAX:
        os.replace(LOG, LOG.with_suffix(".jsonl.old"))
    with LOG.open("a", encoding="utf-8") as f:
        for r in rows:
            f.write(json.dumps(r, ensure_ascii=True) + "\n")


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description="close processes that were created but never ran")
    ap.add_argument("--yes", action="store_true", help="actually close (default: list only)")
    ap.add_argument("--older", type=float, default=60, help="minimum age in minutes")
    args = ap.parse_args(argv)
    if os.name != "nt" or os.environ.get("REAP_NEVER_STARTED_DISABLE") == "1":
        return 0
    now = datetime.now().isoformat(timespec="seconds")
    rows, counts = [], {}
    for p in find(args.older):
        row = describe(p)
        row["result"] = close(p) if args.yes else "listed"
        row["t"] = now
        counts[row["result"]] = counts.get(row["result"], 0) + 1
        rows.append(row)
    if args.yes:
        log(rows + [{"t": now, "summary": counts}])
    if sys.stdout:  # None under pythonw
        for r in rows:
            print(f"{r['result']:13} {r['pid']:>6} {r.get('started', '?')} "
                  f"{r.get('name', '?')} | {ascii(r.get('cmd', ''))[:110]}")
        print(json.dumps({"dry_run": not args.yes, **counts}))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
