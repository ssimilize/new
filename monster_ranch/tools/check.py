#!/usr/bin/env python3
"""Everything CI runs, at once. From the game root:

    python tools/check.py                 all of it
    python tools/check.py seesaw core     the specs of these systems only; everything else in full
    python tools/check.py --jobs 3        how many spec files run at once (default half the cores)

Steps: format (stylua), lint (selene), project (default.project.json fits the folders), test (specs),
build (rojo) and census (the built place against budgets.json). They run at the same time, the census after
the build. One line per step, details only for what failed, exit code 1 on any failure.
"""

from __future__ import annotations

import argparse
import json
import os
import re
import shutil
import subprocess
import sys
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PLACE = "build/check.rbxl"  # its own file: `yard check` builds build/game.rbxl
SUMMARY = "YARD_TEST_SUMMARY "


def tool(name: str) -> str:
    """The version rokit.toml pins when rokit is there, else whatever PATH has."""
    shim = Path.home() / ".rokit" / "bin" / (name + (".exe" if os.name == "nt" else ""))
    found = str(shim) if shim.is_file() else shutil.which(name)
    if not found:
        raise RuntimeError(f"{name} is not installed: run `rokit install`")
    return found


def run(args: list[str], timeout: int = 300) -> tuple[bool, str]:
    try:
        done = subprocess.run([tool(args[0]), *args[1:]], cwd=ROOT, capture_output=True, text=True,
                              encoding="utf-8", errors="replace", timeout=timeout)
    except subprocess.TimeoutExpired:
        return False, f"no answer after {timeout} seconds"
    except (OSError, RuntimeError) as err:
        return False, str(err)
    return done.returncode == 0, (done.stdout + done.stderr).strip()


def tail(text: str, lines: int = 40) -> str:
    kept = text.splitlines()
    more = [f"... {len(kept) - lines} lines before this"] if len(kept) > lines else []
    return "\n".join(more + kept[-lines:])


# Every step returns (ok, one line about it, details when it failed).
Result = tuple[bool, str, str]


def check_format() -> Result:
    ok, out = run(["stylua", "--check", "--output-format=Summary", "."])
    return ok, "", tail(out) + "\nfix: stylua ."


def check_lint() -> Result:
    ok, out = run(["selene", "--display-style=quiet", "."])
    return ok, "", tail(out)


def check_project() -> Result:
    ok, out = run(["lune", "run", "scripts/project", "--", "--check"])
    return ok, out if ok else "", out


def check_test(ids: list[str], jobs: int | None) -> Result:
    args = ["lune", "run", "scripts/test", "--", *ids]
    if jobs:
        args += ["--jobs", str(jobs)]
    ok, out = run(args, timeout=1200)
    line = next((x for x in reversed(out.splitlines()) if x.startswith(SUMMARY)), None)
    if line is None:
        return False, "", "the runner did not finish\n" + tail(out)
    data = json.loads(line[len(SUMMARY):])
    note = f"{data['passed']} passed, {data['failed']} failed, {data['files']} files"
    details = "\n".join(f"{x['file']} :: {x['name']}\n    {x['message']}" for x in data["failures"][:40])
    return ok and data["failed"] == 0, note, details


def check_build() -> Result:
    (ROOT / "build").mkdir(exist_ok=True)
    ok, out = run(["rojo", "build", "-o", PLACE])
    return ok, "", tail(out)


def check_census() -> Result:
    ok, out = run(["lune", "run", "scripts/census", "--", PLACE])
    found = re.search(r"^\{.*\}\s*$", out, re.M | re.S)
    if not ok or not found:
        return False, "", tail(out)
    counts = json.loads(found.group(0))
    counts["place_mb"] = round((ROOT / PLACE).stat().st_size / 1e6, 2)
    budgets = json.loads((ROOT / "budgets.json").read_text(encoding="utf-8")).get("static", {})
    over = [f"{key}: {counts[key]} is over the budget of {limit}" for key, limit in budgets.items()
            if isinstance(limit, (int, float)) and isinstance(counts.get(key), (int, float)) and counts[key] > limit]
    unknown = [key for key in budgets if key not in counts]
    if unknown:
        over.append("budgets.json limits what the census does not count: " + ", ".join(unknown))
    note = f"{counts.get('instances', '?')} instances, {counts.get('script_bytes', 0) // 1000} kB of scripts"
    return not over, note, "\n".join(over)


def main() -> int:
    for stream in (sys.stdout, sys.stderr):  # Windows consoles default to a code page without arrows and dashes
        stream.reconfigure(encoding="utf-8", errors="replace")
    parser = argparse.ArgumentParser(description="Format, lint, project file, specs, build, budgets.")
    parser.add_argument("ids", nargs="*", help="system folder ids, or core")
    parser.add_argument("--jobs", type=int, help="spec files at once")
    options = parser.parse_args()

    failed = 0
    began = time.time()

    def timed(step, *args) -> tuple[Result, float]:
        start = time.time()
        try:
            return step(*args), time.time() - start
        except Exception as err:  # a broken step is a failure, not a crash of the others
            return (False, "", f"{type(err).__name__}: {err}"), time.time() - start

    def report(name: str, future) -> bool:
        nonlocal failed
        (ok, note, details), seconds = future.result()
        print(f"{'ok  ' if ok else 'FAIL'} {name:<8} {seconds:5.1f} s  {note}".rstrip(), flush=True)
        if not ok:
            failed += 1
            print("     " + details.strip().replace("\n", "\n     "), flush=True)
        return ok

    with ThreadPoolExecutor() as pool:
        steps = [
            ("format", pool.submit(timed, check_format)),
            ("lint", pool.submit(timed, check_lint)),
            ("project", pool.submit(timed, check_project)),
            ("build", pool.submit(timed, check_build)),
        ]
        test = pool.submit(timed, check_test, options.ids, options.jobs)
        built = False
        for name, future in steps:
            built = report(name, future)
        if built:
            report("census", pool.submit(timed, check_census))
        report("test", test)

    print(f"{'FAILED: ' + str(failed) + ' steps' if failed else 'all green'} in {time.time() - began:.1f} s")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
