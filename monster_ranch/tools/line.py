"""One waiting program for each lane, however much it wants to run.

  python tools/line.py <lane> + test <words of specs> [--limit 420 ...]      puts a run at the end of the lane's line, comes back at once
  python tools/line.py <lane> + shot <scene> [--strip 2 --size 568x320 ...]  the same for a picture (tools/shot.py)
  python tools/line.py <lane> + view|look|heavy|test ! <any command>         the same for any other command
  python tools/line.py <lane>            works through the line: start it once, in the background or under a Monitor. One line of text for each
                                         run that ends (with the end of its output when it is red); it ends when nothing is left
  python tools/line.py <lane> --show     what waits         python tools/line.py <lane> --drop <words>     takes out what has these words in it

Lanes of the first goal (AHEAD) stand some minutes further in front than the others. A run that was going when the worker died is taken up again.
One run for specs and one for pictures go at the same time, the next of each when the one before has ended; more can be put in while it works.
The whole output of a run lies in build/line/<lane>/. What is already waiting word for word is not put in twice.

Why: on 24 Dec 2026 there were 85 runs in the queue, each with four shells, a console and a Python that only waited: 6.4 GB, more than all the
runs that ran. The queue itself is tools/slot.py; a lane now stands in it with one run for each kind, so every lane gets its turn.
"""
import importlib, json, msvcrt, os, re, subprocess, sys, threading, time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import slot

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LINES = os.path.join(ROOT, "build", "line")
GROUPS = [("test", "view", "heavy"), ("shot", "look")]
# goal one goes first (design/wild/BUILD.md 6): so many seconds a lane counts as having come earlier; the lead changes this with the goals
FAST = {"start", "lead", "engine", "ring", "body", "home"}  # one run of each at a time goes before the crowd (slot._first)
AHEAD = {"start": 900, "ring": 900, "body": 900, "engine": 900, "wild": 700, "home": 700, "hud": 700, "hero": 400, "hills": 400, "land": 400, "tools": 300, "games": 300, "folk": 300, "stuff": 700, "pics": 900, "saves": 900,
         "pets-original": 900, "pets-last": 900, "lead": 900}  # few and large: small ones had passed them for half an hour
RED = re.compile(r"fail|error|not ok|✗|expected|slot: ENDED|Traceback|:\d+:", re.I)
say_lock = threading.Lock()


def patient(do, tries=60):
    """Windows says no for a moment to whoever replaces or opens a file a scanner looks at (WinError 5 and 32): ask again, for three seconds."""
    for n in range(tries):
        try:
            return do()
        except PermissionError:
            if n == tries - 1:
                raise
            time.sleep(0.05)


class Line:
    """The list of one lane in a file; open it only for a moment, two programs may write into it."""

    def __init__(self, lane):
        self.folder = os.path.join(LINES, lane)
        self.path = os.path.join(LINES, lane + ".json")
        os.makedirs(self.folder, exist_ok=True)

    def change(self, what):
        with open(self.path + ".lock", "a+") as gate:
            for _ in range(200):
                try:
                    gate.seek(0)
                    msvcrt.locking(gate.fileno(), msvcrt.LK_NBLCK, 1)
                    break
                except OSError:
                    time.sleep(0.05)
            try:
                jobs = patient(self._read)
                answer = what(jobs)
                text = json.dumps(jobs, ensure_ascii=False, indent=0)
                with open(self.path + ".new", "w", encoding="utf-8") as f:
                    f.write(text)
                try:
                    patient(lambda: os.replace(self.path + ".new", self.path), 6)
                except PermissionError:  # somebody reads it without a pause: into it, then; .new stays beside it as the spare
                    with open(self.path, "w", encoding="utf-8") as f:
                        f.write(text)
            finally:
                gate.seek(0)
                msvcrt.locking(gate.fileno(), msvcrt.LK_UNLCK, 1)
            return answer

    def _read(self):
        for path in (self.path, self.path + ".new"):
            try:
                with open(path, encoding="utf-8") as f:
                    return json.load(f)
            except (FileNotFoundError, ValueError):
                continue
        return []

    def jobs(self):
        return self.change(lambda jobs: list(jobs))

    def add(self, kind, words):
        job = {"kind": kind, "words": words}

        def put(jobs):
            if any(j["kind"] == kind and j["words"] == words and not j.get("runs") for j in jobs):
                return False
            jobs.append(job)
            return True

        return self.change(put)

    def next(self, kinds):
        def take(jobs):
            for job in jobs:
                if job["kind"] in kinds and not job.get("runs"):
                    job["runs"] = round(time.time(), 2)
                    return dict(job)

        return self.change(take)

    def done(self, job, again=None):
        def out(jobs):
            jobs[:] = [j for j in jobs if not (j.get("runs") == job["runs"] and j["words"] == job["words"])] + ([again] if again else [])

        self.change(out)

    def forget(self):
        """The worker is new: nothing of this lane runs."""

        def out(jobs):
            for j in jobs:
                j.pop("runs", None)

        self.change(out)

    def drop(self, words):
        def out(jobs):
            gone = [j for j in jobs if all(w in " ".join(j["words"]) for w in words)]
            jobs[:] = [j for j in jobs if j not in gone]
            return gone

        return self.change(out)


def command(kind, words):
    if words[0] == "!":
        return list(words[1:])
    if kind == "shot":
        return [sys.executable, os.path.join(ROOT, "tools", "shot.py"), *words]
    limit = [] if any(w.startswith("--limit") for w in words) else ["--limit", "420"]
    jobs = [] if any(w.startswith("--jobs") for w in words) else ["--jobs", "1"]
    return ["lune", "run", "scripts/test", "--", *words, *jobs, *limit]


def tell(text):
    with say_lock:
        print(text, flush=True)


def end_of(path, red):
    with open(path, encoding="utf-8", errors="replace") as f:
        lines = [x.rstrip() for x in f if x.strip() and not x.startswith("slot: ")]
    if not red:
        return (lines or [""])[-1][:160]
    marked = [x for x in lines if RED.search(x)]
    return "\n    ".join([""] + [x[:220] for x in (marked[-10:] + lines[-2:] if marked else lines[-10:])])


rules = {"when": os.path.getmtime(slot.__file__)}


def newest():
    """A worker lives for hours: before each run it takes up the rules of the queue as they are now."""
    try:
        when = os.path.getmtime(slot.__file__)
        if when != rules["when"]:
            rules["when"] = when
            importlib.reload(slot)
    except Exception as e:  # half written: the old ones will do until the next run
        print(f"line: goes on with the old rules of the queue ({e})", file=sys.stderr, flush=True)


def one(line, job):
    newest()
    kind, words = job["kind"], job["words"]
    name = re.sub(r"[^\w]+", "_", " ".join(w for w in words if not w.startswith("-") and w != "!"))[:60].strip("_")
    path = os.path.join(line.folder, f"{time.strftime('%H%M%S')}_{name}.txt")
    run = command(kind, words)
    with open(path, "w", encoding="utf-8") as out:
        if kind == "shot" and words[0] != "!":  # it stands in the queue by itself
            began = time.time()
            code = subprocess.Popen(run, cwd=ROOT, stdout=out, stderr=subprocess.STDOUT).wait()
        else:
            with slot.take(kind, say=False, needs=slot.usual(kind, run)) as place:
                began = time.time()
                child = subprocess.Popen(run, cwd=ROOT, stdout=out, stderr=subprocess.STDOUT, env={**os.environ, "SLOT_HELD": kind})
                code = slot.watch(child, place=place, say=False)
                slot.remember(kind, run, child, began)
    word = {0: "ok", 75: "AGAIN LATER (memory)"}.get(code, f"RED {code}")
    again = None
    if code == 75 and job.get("again", 0) < 2:  # not its fault: it goes to the end of the line by itself, twice
        again = {"kind": kind, "words": words, "again": job.get("again", 0) + 1}
        word += ", put in again"
    line.done(job, again)
    text = " ".join(w for w in words)[:110]
    tell(f"{time.strftime('%H:%M')} {word} {time.time() - began:.0f} s {kind} {text} | {os.path.relpath(path, ROOT)} | {end_of(path, code not in (0, 75))}")


def work(lane):
    line = Line(lane)
    busy = slot._lock(f"lane_{lane}.lock") if os.path.isdir(slot.HOME) else None
    if not busy:
        sys.exit(f"line: somebody works through the line of {lane} already; just put runs in with +")
    slot.polite()
    line.forget()
    os.environ["SLOT_AHEAD"] = str(AHEAD.get(lane, 0))
    os.environ["SLOT_FAST"] = "1" if lane in FAST else "0"

    def hand(kinds):
        idle = 0
        while idle < 6:  # what is put in while the last one ends is still taken
            job = line.next(kinds)
            if not job:
                idle += 1
                time.sleep(1)
                continue
            idle = 0
            try:
                one(line, job)
            except Exception as fault:  # one broken command must not stop the others
                line.done(job)
                tell(f"{time.strftime('%H:%M')} RED {job['kind']} {' '.join(job['words'])[:110]} | {type(fault).__name__}: {fault}")

    hands = [threading.Thread(target=hand, args=(kinds,)) for kinds in GROUPS]
    for h in hands:
        h.start()
    while any(h.is_alive() for h in hands):
        for i, h in enumerate(hands):
            if not h.is_alive() and any(j["kind"] in GROUPS[i] and not j.get("runs") for j in line.jobs()):  # its own was empty, the other works
                hands[i] = threading.Thread(target=hand, args=(GROUPS[i],))
                hands[i].start()
        time.sleep(2)
    busy.close()
    tell(f"{time.strftime('%H:%M')} line of {lane}: empty")


def main(args):
    if not args or args[0].startswith("-"):
        sys.exit(__doc__)
    lane, rest = args[0], args[1:]
    line = Line(lane)
    if not rest:
        work(lane)
    elif rest[0] == "--show":
        for i, job in enumerate(line.jobs(), 1):
            print(i, "runs" if job.get("runs") else "    ", job["kind"], " ".join(job["words"])[:150])
    elif rest[0] == "--drop" and len(rest) > 1:
        print("taken out:", len(line.drop(rest[1:])))
    elif rest[0] == "+" and len(rest) > 2 and rest[1] in slot.KINDS:
        new = line.add(rest[1], rest[2:])
        print(("put in, " if new else "it waits already, ") + f"{len(line.jobs())} in the line of {lane}")
    else:
        sys.exit(__doc__)


if __name__ == "__main__":
    main(sys.argv[1:])
