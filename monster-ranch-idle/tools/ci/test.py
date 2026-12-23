"""Runs the test suite in several Lune processes at once.

    python tools/ci/test.py                  the whole suite
    python tools/ci/test.py Fishing Kitchen  only spec files whose name contains one of the words
    python tools/ci/test.py -j 4             at most 4 processes (default: half the cores)

The same specs as `lune run tests`, which stays the plain one-process way to run them. Longest
files start first (measured on the last run, cached in tools/ci/.test_times.json, ignored by
git). Prints every failure, then one total line; exits 1 when anything failed.
"""

import argparse
import json
import os
import re
import subprocess
import sys
import threading
import time

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SPECS = os.path.join(ROOT, "tests", "specs")
TIMES = os.path.join(ROOT, "tools", "ci", ".test_times.json")
SUMMARY = re.compile(r"^(\d+) passed, (\d+) failed, (\d+) skipped", re.M)
NOISE = re.compile(r"^\[Kernel\] started: ")


def main() -> int:
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    parser = argparse.ArgumentParser()
    parser.add_argument("words", nargs="*")
    parser.add_argument("-j", type=int, default=max(2, (os.cpu_count() or 4) // 2))
    args = parser.parse_args()

    files = sorted(f for f in os.listdir(SPECS) if f.endswith(".spec.luau"))
    if args.words:
        words = [w.lower() for w in args.words]
        files = [f for f in files if any(w in f.lower() for w in words)]
    if not files:
        print("no spec file matches " + " ".join(args.words))
        return 1

    try:
        with open(TIMES, encoding="utf-8") as handle:
            times = json.load(handle)
    except (OSError, ValueError):
        times = {}

    # An unmeasured file is guessed from its size; client specs cost about ten times more.
    def cost(name: str) -> float:
        size = os.path.getsize(os.path.join(SPECS, name)) / 4000
        return times.get(name, size * (6 if "Client" in name else 1))

    files.sort(key=cost, reverse=True)
    jobs = max(1, min(args.j, len(files)))
    # Start-up costs a few seconds, so small files travel together.
    budget = max(6.0, sum(cost(f) for f in files) / jobs / 4)
    batches, batch, load = [], [], 0.0
    for name in files:
        batch.append(name)
        load += cost(name)
        if load >= budget:
            batches.append(batch)
            batch, load = [], 0.0
    if batch:
        batches.append(batch)

    lock = threading.Lock()
    totals = [0, 0, 0]
    failures = []
    started = time.time()

    def worker() -> None:
        while True:
            with lock:
                if not batches:
                    return
                mine = batches.pop(0)
            env = dict(os.environ, TEST_FILES=",".join(mine))
            env.pop("TEST_PROGRESS", None)
            run = subprocess.run(["lune", "run", "tests"], cwd=ROOT, env=env, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
            out = run.stdout.decode("utf-8", "replace")
            found = SUMMARY.search(out)
            with lock:
                for line in re.findall(r"^#time (\S+) ([\d.]+)", out, re.M):
                    times[line[0]] = float(line[1])
                if found:
                    for i in range(3):
                        totals[i] += int(found.group(i + 1))
                if run.returncode != 0:
                    text = "\n".join(l for l in out.splitlines() if not NOISE.match(l) and not l.startswith("#time"))
                    at = text.find("\u2717")
                    failures.append(text[at:] if at >= 0 else ", ".join(mine) + " stopped early:\n" + text[-3000:])
                    if not found:
                        totals[1] += 1

    threads = [threading.Thread(target=worker) for _ in range(jobs)]
    for thread in threads:
        thread.start()
    for thread in threads:
        thread.join()

    try:
        with open(TIMES, "w", encoding="utf-8") as handle:
            json.dump(dict(sorted(times.items())), handle, indent=1)
    except OSError:
        pass
    for text in failures:
        print(text.strip() + "\n")
    print(
        "%d passed, %d failed, %d skipped (%d spec files, %d processes, %.0f s)"
        % (totals[0], totals[1], totals[2], len(files), jobs, time.time() - started)
    )
    return 1 if totals[1] or failures else 0


if __name__ == "__main__":
    sys.exit(main())
