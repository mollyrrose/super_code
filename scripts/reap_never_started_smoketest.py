#!/usr/bin/env python3
"""Smoketest for reap_never_started.py: uses real suspended processes, and only
ever closes the ones it created itself."""
import os
import subprocess
import sys
import time
from pathlib import Path

import psutil

sys.path.insert(0, str(Path(__file__).resolve().parent))
import reap_never_started as r  # noqa: E402

SUSPENDED, NO_WINDOW = 0x4, 0x08000000
SLEEP = [sys.executable, "-c", "import time; time.sleep(120)"]
# An intermediate parent that starts a child and exits, so the child is orphaned.
ORPHANER = ("import subprocess,sys; p=subprocess.Popen([sys.executable,'-c',"
            "'import time; time.sleep(120)'], creationflags=int(sys.argv[1]),"
            "stdin=-3, stdout=-3, stderr=-3); print(p.pid)")

mine: list[psutil.Process] = []
fails = 0


def check(name: str, ok: bool) -> None:
    global fails
    fails += not ok
    print(("[ok]   " if ok else "[fail] ") + name)


def orphan(flags: int) -> psutil.Process:
    out = subprocess.run([sys.executable, "-c", ORPHANER, str(flags)], timeout=60,
                         capture_output=True, text=True, creationflags=NO_WINDOW)
    p = psutil.Process(int(out.stdout))
    mine.append(p)
    return p


def main() -> int:
    if os.name != "nt":
        print("skip: Windows only")
        return 0
    try:
        stuck = orphan(SUSPENDED | NO_WINDOW)
        running = orphan(NO_WINDOW)
        child = subprocess.Popen(SLEEP, creationflags=SUSPENDED | NO_WINDOW)
        parented = psutil.Process(child.pid)
        mine.append(parented)
        time.sleep(2)

        check("suspended orphan matches", r.never_started(stuck, 0))
        check("same orphan is spared while younger than the limit", not r.never_started(stuck, 60))
        check("running orphan is spared", not r.never_started(running, 0))
        check("suspended child of a live parent is spared", not r.never_started(parented, 0))
        check("this process is spared", not r.never_started(psutil.Process(), 0))

        check("antivirus paths are recognised", all(map(r.ANTIVIRUS.search, (
            r"C:\Program Files\Malwarebytes\Anti-Malware\mbambgnativemsg.exe",
            r"C:\Program Files\ESET\ESET Security\ekrn.exe"))))
        normal = r.ANTIVIRUS
        r.ANTIVIRUS = r.re.compile("python", r.re.I)  # pretend our stuck one is antivirus
        check("a stuck antivirus process is spared", not r.never_started(stuck, 0))
        r.ANTIVIRUS = normal

        pids = {p.pid for p in r.find(0, settle=1)}
        check("find() returns the stuck one", stuck.pid in pids)
        check("find() returns neither spared one", not pids & {running.pid, parented.pid})

        check("close() closes it", r.close(stuck) == "closed" and not stuck.is_running())
        check("close() on a gone process is harmless", r.close(stuck) == "already gone")
        check("spared ones are still alive", running.is_running() and parented.is_running())

        env = {**os.environ, "REAP_NEVER_STARTED_DISABLE": "1"}
        out = subprocess.run([sys.executable, r.__file__], env=env, capture_output=True,
                             text=True, timeout=60, creationflags=NO_WINDOW)
        check("kill switch makes it a no-op", out.returncode == 0 and out.stdout == "")
    finally:
        for p in mine:
            try:
                p.kill()
            except psutil.Error:
                pass
    print("FAILED" if fails else "all passed")
    return 1 if fails else 0


if __name__ == "__main__":
    raise SystemExit(main())
