"""One machine, many sessions: heavy commands take a slot first, so the PC never drowns.

  python tools/slot.py <kind> <command ...>     waits for a free slot of this kind and for memory, runs the command, gives the slot back
  python tools/slot.py --show                   who holds what
  python tools/slot.py --sizes                  how much memory the last commands took
  python tools/slot.py --quiet <minutes>        for a film in Studio (the lead): what runs ends, nothing new starts for at most 10 minutes; stop
                                                it when the film is taken. Nobody loses his place in the line

Kinds: test (lune test runs), shot (a scene for a picture; tools/shot.py takes it by itself), codex (painting), heavy (anything else
that takes all cores), look (one quick look at one form: under a minute and under 2 GB, one at a time in a lane), view (a light
program: some seconds, 0.3 GB), draw (taken by shot.py itself for the browser), film (Studio; taken by labs/play/play.py --open).
Blender has its own queue in atelier.py, Studio its lease in the Foundry bridge. A slot is a locked file in the temp folder:
when a process dies, Windows frees it.
Whoever takes a slot leaves two cores free, with everything it starts: the desktop app froze on 23 Dec 2026 with all cores busy.

Memory: that evening the whole PC stood still for two hours and had to be switched off, because whoever had waited 15 minutes
started anyway. The night after, 20 programs that had each started with "3 GB free" grew to 1 or 2 GB each, and with 1 GB free the PC
spent five cores on moving memory about. So a program starts only when it fits beside what the others will still grow to: everyone
writes down how much he needs (what this very command took the last time, else NEEDS) and how much he has. First come, first served,
over all kinds: who came first and waits for memory gets it as soon as those who ran before him have ended; a later one may slip past
him only when it fits beside him as well (24 Dec: two that wanted 2.5 GB held up ninety small ones for half an hour).
When the PC is nearly full all the same (LAST), a program that was started through this tool is ended with exit code 75 and a line
that says so, the largest first. Run it again later or in smaller parts.
"""
import ctypes, msvcrt, os, re, shutil, subprocess, sys, tempfile, threading, time

# test 7 and shot 4 until 25 Dec 2026: with Studio closed the cores were half idle and 8 GB free, while forty runs waited for a slot. Memory is
# watched by fits(), so a few more slots cost nothing when it is short
KINDS = {"test": 9, "shot": 6, "codex": 4, "heavy": 2, "draw": 4, "look": 3, "view": 4, "film": 1}
NEEDS = {"test": 0.4, "shot": 0.8, "codex": 0.4, "heavy": 1.6, "draw": 0.7, "look": 1.5, "view": 0.35, "film": 7.0}  # GB; a test run needs this for each of its jobs
# heavy: 2.5 until 24 Dec 2026, but the largest since that morning took 1.40, and the pet builds stood still for it. A Blender build of 3 GB is known by
# its words after its first run
KEEP = 1.8  # GB that stay free when everything that runs has grown to its size
LEFT = 3.0  # GB Windows must still be able to hand out, page file included; half of it for a small one (needs below SMALL)
DISK = 7.0  # GB of the drive that stay free for files. What is free above that counts as left to hand out: Windows makes the page file larger
# by itself. On 24 Dec 2026 it grew until the drive was full; an hour later 95 programs stood still because only its size of the moment counted
SMALL = 0.5
LAST = (float(os.environ.get("SLOT_LAST", "0.9")), 1.0)  # GB free, GB left to hand out: below either the PC is about to stand still
HOME = os.path.join(tempfile.gettempdir(), "monster_ranch_slots")
OWN = ("draw", "film")  # --quiet leaves these slots alone, and they stand behind nobody
YOUNG = 60  # seconds after which a program that never says how large it is counts as grown
STAYS = 5.0  # GB: only Studio has as much, and it stays open for an hour. What it has does not come back soon, so nobody waits for it: on
# 24 Dec 2026 one that wanted 4.7 GB held up sixteen small ones for 45 minutes, because it "would fit when those who run have ended"


class _Memory(ctypes.Structure):
    _fields_ = [("size", ctypes.c_ulong), ("load", ctypes.c_ulong)] + [
        (n, ctypes.c_ulonglong) for n in ("total", "free", "page", "pagefree", "virtual", "virtualfree", "extended")
    ]


def memory():
    """GB of memory that are free, and GB Windows can still hand out: with the page file as it is, and as large as the drive lets it become."""
    m = _Memory()
    m.size = ctypes.sizeof(m)
    ctypes.windll.kernel32.GlobalMemoryStatusEx(ctypes.byref(m))
    grows = max(0.0, shutil.disk_usage(os.environ.get("SystemDrive", "C:") + "\\").free / 2**30 - DISK)
    return m.free / 2**30, m.pagefree / 2**30 + grows


def free_gb():
    return memory()[0]


def room():
    """Both numbers in words: with the page file full nothing starts although RAM is free (24 Dec, the disk was 99 % full)."""
    free, left = memory()
    return f"{free:.1f} GB free, {left:.1f} left to hand out"


def polite():
    """Two cores (0, a fast one, and 2) stay free for the desktop app; everything this process starts inherits that.
    Never lower the priority instead: Windows then throttles a program to 1 to 5 % of a core even while cores are idle (measured 23 Dec 2026)."""
    k = ctypes.windll.kernel32
    k.GetCurrentProcess.restype = ctypes.c_void_p
    if (os.cpu_count() or 1) >= 8:
        k.SetProcessAffinityMask(ctypes.c_void_p(k.GetCurrentProcess()), ctypes.c_size_t(((1 << os.cpu_count()) - 1) & ~0b101))


OWNER = "Monster Ranch to play"  # the place the owner opens (build/studio/<OWNER>.rbxl): while its window is open nothing new starts here


def owner_plays():
    """Is the owner's own game open in Studio? Read from the titles of the windows (3 ms)."""
    user, found = ctypes.windll.user32, []

    @ctypes.WINFUNCTYPE(ctypes.c_bool, ctypes.c_void_p, ctypes.c_void_p)
    def look(window, _):
        title = ctypes.create_unicode_buffer(200)
        user.GetWindowTextW(ctypes.c_void_p(window), title, 200)
        if OWNER in title.value and "Roblox Studio" in title.value:
            found.append(title.value)
        return True

    user.EnumWindows(look, None)
    return bool(found)


def _lock(name):
    f = open(os.path.join(HOME, name), "a+")
    try:
        f.seek(0)
        msvcrt.locking(f.fileno(), msvcrt.LK_NBLCK, 1)
        return f
    except OSError:
        f.close()


class Place:
    """A slot that is taken, with a note for the others: GB it needs, GB it had at most, GB it has, and whether it still waits for memory.
    close() gives it back."""

    def __init__(self, lock, name, needs):
        self.lock, self.name, self.needs = lock, name, needs
        os.makedirs(os.path.join(HOME, "use"), exist_ok=True)
        self.path = os.path.join(HOME, "use", name)
        self.note = open(self.path, "w")
        self.told, self.when = "", 0
        self.tell(0, 0, True)

    def tell(self, peak, now, waits=False):
        note = f"{min(self.needs, 99):5.2f} {min(peak, 99):5.2f} {min(now, 99):5.2f} {int(waits)}\n"
        if note == self.told and time.time() - self.when < YOUNG / 2:
            return
        self.told, self.when = note, time.time()
        self.note.seek(0)
        self.note.write(note)
        self.note.flush()

    def close(self):
        self.note.close()
        try:
            os.remove(self.path)
        except OSError:
            pass  # somebody reads it just now; the next who looks takes it away
        self.lock.close()

    def __enter__(self):
        return self

    def __exit__(self, *_):
        self.close()


def _notes(me):
    """What the others wrote down: (name, needs, peak, now, waits). Windows refuses to delete a file that a living process holds open,
    so the notes of the dead go here."""
    folder, notes = os.path.join(HOME, "use"), []
    for name in sorted(os.listdir(folder)):
        path = os.path.join(folder, name)
        if name == me:
            continue
        try:
            os.remove(path)
            continue
        except FileNotFoundError:
            continue
        except OSError:
            pass
        try:
            with open(path) as f:
                needs, peak, now, waits = (float(v) for v in f.read().split())
            if not peak and not waits and time.time() - os.path.getmtime(path) > YOUNG:
                peak = needs
            notes.append((name, needs, peak, now, waits))
        except (OSError, ValueError):
            pass
    return notes


def fits(mine, name, free, left, notes, first=False):
    """May a program that needs `mine` GB start now? `name`: its place in the line (they sort by the time they came); `notes` as of _notes."""
    running = [n for n in notes if not n[4]]
    grow = sum(max(0.0, needs - peak) for _, needs, peak, _, _ in running)
    if free - grow - mine < (KEEP / 2 if first else KEEP) or left - grow - mine < (LEFT / 2 if mine < SMALL else LEFT):
        return False
    back = sum(now for _, _, _, now, _ in running if now < STAYS)  # comes back when they end
    # the first who waits for memory; one who would not fit into an empty PC, or beside Studio, holds up nobody. Studio itself holds up nobody
    # either: it opens under --quiet, at an hour the lead gives (25 Dec 2026: a film that waited stopped eight others for a quarter of an hour)
    ahead = next((n for n in sorted(notes) if n[4] and n[0] < name and n[1] < STAYS and free + back - n[1] >= KEEP), None)
    if first or not ahead:
        return True
    old = sum(now for other, _, _, now, _ in running if other < ahead[0] and now < STAYS)
    grow = sum(max(0.0, needs - peak) for other, needs, peak, _, _ in running if other > ahead[0])
    return free + old - grow - ahead[1] - mine >= KEEP


def _starts(place, first):
    """True when the PC has room for this program; then it counts as running."""
    gate = _lock("gate.lock")  # one looks at a time, or two would count on the same memory
    if not gate:
        return False
    try:
        still = _lock("quiet.lock")  # held while a film is taken (--quiet)
        if still:
            still.close()
        elif not first:
            return False
        if not fits(place.needs, place.name, *memory(), _notes(place.name), first):
            return False
        if not first and owner_plays():
            return False
        place.tell(0, 0)
        return True
    finally:
        gate.close()


def _queue_up(kind):
    """My place in the line: a file named by the time I came, open as long as I wait."""
    line = os.path.join(HOME, "line_" + kind)
    os.makedirs(line, exist_ok=True)
    ahead = min(900.0, float(os.environ.get("SLOT_AHEAD") or 0))  # seconds a lane of goal one stands further in front (tools/line.py)
    path = os.path.join(line, f"{time.time() - ahead:.3f}_{os.getpid()}")
    return path, open(path, "a+")


def _before(path, few=8):
    """How many wait before me. Everybody looks only at the one right before him and takes his file away when he is dead: so the line stays
    clean, and eighty who wait do not each try all eighty files (24 Dec 2026: that cost two cores, and the virus scanner as much again).
    Near the front one looks at all of them: who holds a slot and waits for memory no longer looks, and a dead one before him blocked a slot."""
    line, me = os.path.split(path)
    names = sorted(name for name in os.listdir(line) if name < me)

    def dead(name):
        try:
            os.remove(os.path.join(line, name))
        except FileNotFoundError:
            pass
        except OSError:
            return False  # held open: he lives
        return True

    while names and dead(names[-1]):
        names.pop()
    return len(names) if len(names) > few else sum(not dead(name) for name in names)


def _still(needs, peak, seconds):
    """GB a program that has run for so long still counts for. It grows in its first minutes; what it has not taken by then it hardly ever takes
    (24 Dec 2026: one had 1.4 GB kept for it for 45 minutes and used 0.3, while eight others waited for memory)."""
    return peak + max(0.0, needs - peak) * min(1.0, max(0.15, 1 - (seconds - 60) / 240))


def take(kind, say=True, needs=None):
    """Returns the place, once there is a free slot of this kind and memory for `needs` GB. Close it to give it back."""
    polite()
    started, told = time.time(), 0
    path, line = _queue_up(kind)
    mine, since, alone = None, 0.0, None
    patience = 20 if os.environ.get("SLOT_FAST") == "1" else 600
    try:
        while True:
            before = 0 if mine else _before(path)
            if not mine and before < KINDS[kind]:
                lock = next(filter(None, (_lock(f"{kind}_{i}.lock") for i in range(KINDS[kind]))), None)
                mine, since = lock and Place(lock, os.path.basename(path), needs or NEEDS[kind]), time.time()
            # the browser ends work that has begun: it does not stand behind those who have not. Studio opens while --quiet holds: afterwards those
            # who came first take the memory (24 Dec 2026: 8.9 GB were free, a minute later 3.4)
            if mine and _starts(mine, kind in OWN):
                if told and say:
                    print(f"slot: got {kind} after {time.time() - started:.0f} s", file=sys.stderr)
                given, mine = mine, None
                return given
            # single runs past the queue take every bit of memory that comes free: while this is held they give way (scripts/runtime/worker).
            # 24 Dec 2026: the start of the whole game waited half an hour behind them, others two hours
            if mine and not alone and mine.needs < 3 and time.time() - since > patience:
                alone = _lock("first.lock")
            if time.time() - started >= 600 * told and say:  # at once, then every ten minutes
                told += 1
                why = f"for {needs or NEEDS[kind]:.1f} GB of memory, it is my turn" if mine else f"for {kind}, {before} before me"
                print(f"slot: waiting {why} ({room()})", file=sys.stderr, flush=True)
            time.sleep(1 if mine else 0.5 if before < KINDS[kind] else min(15, 0.5 * before))
    finally:
        if alone:
            alone.close()
        if mine:
            mine.close()
        line.close()
        try:
            os.remove(path)
        except OSError:
            pass


class _Use(ctypes.Structure):  # JOBOBJECT_MEMORY_USAGE_INFORMATION
    _fields_ = [("now", ctypes.c_uint64), ("peak", ctypes.c_uint64)]


class _Basic(ctypes.Structure):  # JOBOBJECT_BASIC_LIMIT_INFORMATION
    _fields_ = [("a", ctypes.c_int64), ("b", ctypes.c_int64), ("flags", ctypes.c_uint32), ("low", ctypes.c_size_t), ("high", ctypes.c_size_t),
                ("count", ctypes.c_uint32), ("cores", ctypes.c_size_t), ("priority", ctypes.c_uint32), ("schedule", ctypes.c_uint32)]


def _first(k, job):
    """The runs of the first goal (line.py sets SLOT_FAST) go before the crowd of shells: 24 Dec 2026 the evening bot got 0.19 of a core among
    760 processes, one step up in priority 1.00. They stay off cores 0 and 2 like all others, so the owner's windows are not slower."""
    if os.environ.get("SLOT_FAST") == "1":
        limit = _Basic(flags=0x20, priority=0x8000)  # JOB_OBJECT_LIMIT_PRIORITY_CLASS, ABOVE_NORMAL: for every program the run starts, too
        k.SetInformationJobObject.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_void_p, ctypes.c_uint32]
        k.SetInformationJobObject(job, 2, ctypes.byref(limit), ctypes.sizeof(limit))


def watch(child, limit=None, place=None, say=True):
    """Waits for the end of a program that was just started and gives its exit code. Watches the memory of the PC meanwhile: 75 when the
    program had to go (see LAST). After `limit` seconds: subprocess.TimeoutExpired, and the program still runs."""
    k = ctypes.WinDLL("kernel32")
    k.CreateJobObjectW.restype = ctypes.c_void_p
    k.CreateJobObjectW.argtypes = [ctypes.c_void_p, ctypes.c_wchar_p]
    k.AssignProcessToJobObject.argtypes = [ctypes.c_void_p, ctypes.c_void_p]
    k.QueryInformationJobObject.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_void_p, ctypes.c_uint32, ctypes.c_void_p]
    k.TerminateJobObject.argtypes = [ctypes.c_void_p, ctypes.c_uint32]
    k.CloseHandle.argtypes = [ctypes.c_void_p]
    job = k.CreateJobObjectW(None, None)
    k.AssignProcessToJobObject(job, int(child._handle))
    _first(k, job)
    use, tight, began = _Use(), 0, time.time()
    needs = place.needs if place else 0.0
    child.peak = 0.0
    try:
        while True:
            try:
                return child.wait(timeout=1)
            except subprocess.TimeoutExpired:
                if limit and time.time() - began > limit:
                    raise
            except KeyboardInterrupt:
                if limit:
                    raise
                continue
            k.QueryInformationJobObject(job, 28, ctypes.byref(use), ctypes.sizeof(use), None)
            mine, child.peak = use.now / 2**30, use.peak / 2**30
            if place:
                place.needs = _still(needs, child.peak, time.time() - began)
                place.tell(child.peak, mine)
            free, left = memory()
            tight = tight + 1 if free < LAST[0] or left < LAST[1] else 0
            if tight and tight >= (3 if mine > 4 else 6 if mine > 2 else 12 if mine > 1 else 30):  # the largest goes first, mostly that is enough
                k.TerminateJobObject(job, 75)
                if say:
                    print(f"slot: ENDED, this PC had {free:.1f} GB of memory left ({left:.1f} GB with the page file) and this command used {mine:.1f} GB. "
                          "Not a fault of yours: run it again later, or in smaller parts.", file=sys.stderr, flush=True)
                child.wait()
                return 75
    finally:
        k.QueryInformationJobObject(job, 28, ctypes.byref(use), ctypes.sizeof(use), None)
        child.peak = max(child.peak, use.peak / 2**30)
        k.CloseHandle(job)


LEAN = "2026-12-24 17:56:20"  # since then specs and scenes take about half the memory (scripts/runtime/Heap, Loader): what they took before says nothing


def _sizes(since=""):
    """The last commands: (kind, peak GB, seconds, exit code, command)."""
    try:
        with open(os.path.join(HOME, "sizes.tsv"), "rb") as f:
            f.seek(max(0, os.path.getsize(f.name) - 200_000))
            rows = [r.split("\t") for r in f.read().decode("utf-8", "replace").splitlines()]  # the first may be cut: it has too few parts then
        return [(r[1], float(r[2]), float(r[3]), r[4], r[5]) for r in rows if len(r) == 6 and r[0] >= since]
    except (OSError, ValueError):
        return []


def _program(text):
    """What a command runs, without what it is told: `node labs/webnight/make/sim.mjs`, `lune run systems/hero_fx/tools/film`; None for anything else."""
    words = [w for w in text.replace("\\", "/").split() if not w.startswith("-")]
    first = os.path.basename(words[0]).lower().split(".")[0] if words else ""
    if first == "lune" and words[1:2] == ["run"]:
        return " ".join(words[1:3]).lower()
    return words[1].lower() if first in ("node", "python", "py", "sh", "bash") and len(words) > 1 else None


def usual(kind, command):
    """GB this very command took the last times; else what the same program took lately with other words; else what its kind usually takes."""
    text = " ".join(" ".join(command).split())
    rows = _sizes(LEAN if kind in ("test", "shot") else "")
    took = [peak for k, peak, _, _, c in rows if k == kind and c == text][-3:]
    program = _program(text)
    if not took and kind not in ("test", "shot") and program:  # those two run anything: the scene counts, not the tool
        took = [peak for _, peak, _, _, c in rows if _program(c) == program][-6:]
        took = took if len(took) > 1 else []
    if took:
        return max(0.2, 1.1 * max(took))
    if kind != "test":
        return NEEDS[kind]
    jobs = re.search(r"--jobs[ =](\d+)", text)
    files = re.findall(r" (?!-)\S+/\S+", text.split(" -- ", 1)[-1] if " -- " in text else "")  # hero/pieces_1: one file, one job
    return NEEDS[kind] * (int(jobs[1]) if jobs else min(3, len(files)) or 3) + 0.2


def remember(kind, command, child, began):
    """Writes down how much memory a program that watch() saw to its end took, for the next time (usual)."""
    with open(os.path.join(HOME, "sizes.tsv"), "a", encoding="utf-8") as f:
        text = " ".join(" ".join(command).split())
        f.write(f"{time.strftime('%Y-%m-%d %H:%M:%S')}\t{kind}\t{child.peak:.2f}\t{time.time() - began:.0f}\t{child.returncode}\t{text}\n")


def run(kind, command):
    """Takes a slot and runs the command to its end."""
    with take(kind, needs=usual(kind, command)) as place:
        began = time.time()
        child = subprocess.Popen(command, shell=False, env={**os.environ, "SLOT_HELD": kind})
        code = watch(child, place=place)
        remember(kind, command, child, began)
        return code


def quiet(minutes):
    """Takes every slot the moment it is free and keeps them all. The browser (draw) ends pictures that have begun: it goes on; Studio (film) opens."""
    os.makedirs(HOME, exist_ok=True)
    till, open_, told = time.time() + 60 * min(10, minutes), {f"{kind}_{i}.lock" for kind, n in KINDS.items() if kind not in OWN for i in range(n)}, 0
    mine, still = [], None
    while time.time() < till:
        still = still or _lock("quiet.lock")  # those who hold a slot and wait for memory stay where they are
        for name in sorted(open_):
            lock = _lock(name)
            if lock:
                mine.append(lock)
                open_.discard(name)
        if len(open_) != told:
            told = len(open_)
            print(f"{time.strftime('%H:%M:%S')} {told} still run: {', '.join(sorted(open_))}" if told else f"{time.strftime('%H:%M:%S')} all quiet", flush=True)
        time.sleep(0.03 if open_ else 0.5)


def show():
    for kind, n in KINDS.items():
        busy = 0
        for i in range(n):
            path = os.path.join(HOME, f"{kind}_{i}.lock")
            if os.path.exists(path):
                f = open(path, "a+")
                try:
                    f.seek(0)
                    msvcrt.locking(f.fileno(), msvcrt.LK_NBLCK, 1)
                    f.seek(0)
                    msvcrt.locking(f.fileno(), msvcrt.LK_UNLCK, 1)
                except OSError:
                    busy += 1
                f.close()
        line = os.path.join(HOME, "line_" + kind)
        waits = _before(os.path.join(line, "~")) if os.path.isdir(line) else 0
        print(f"{kind}: {busy} of {n} busy, {waits} waiting")
    notes = _notes("") if os.path.isdir(os.path.join(HOME, "use")) else []
    print(f"{room()}; programs that run have {sum(n[3] for n in notes):.1f} GB and will take {sum(max(0, n[1] - n[2]) for n in notes if not n[4]):.1f} more; "
          f"{sum(1 for n in notes if n[4])} hold a slot and wait for memory")


def free_again(seconds):
    """Says it as long as whoever started this listens. The program that did, lune, leaves two cores free from then on, with all it starts."""
    k = ctypes.WinDLL("kernel32")
    k.OpenProcess.restype = ctypes.c_void_p
    k.QueryFullProcessImageNameW.argtypes = [ctypes.c_void_p, ctypes.c_uint32, ctypes.c_wchar_p, ctypes.c_void_p]
    k.SetProcessAffinityMask.argtypes = [ctypes.c_void_p, ctypes.c_size_t]
    parent = k.OpenProcess(0x1200, False, os.getppid())  # PROCESS_SET_INFORMATION, PROCESS_QUERY_LIMITED_INFORMATION
    name, size = ctypes.create_unicode_buffer(1024), ctypes.c_uint32(1024)
    if parent and (os.cpu_count() or 1) >= 8 and k.QueryFullProcessImageNameW(parent, 0, name, ctypes.byref(size)) and name.value.lower().endswith("lune.exe"):
        k.SetProcessAffinityMask(parent, ((1 << os.cpu_count()) - 1) & ~0b101)
    try:
        while True:
            print(f"{min(memory()):.2f}", flush=True)
            time.sleep(seconds)
    except OSError:
        pass  # nobody listens any more


if __name__ == "__main__":
    if len(sys.argv) == 2 and sys.argv[1] == "--show":
        show()
    elif sys.argv[1:] == ["--free"]:  # for programs beside the queue that look before they start something (scripts/test)
        print(f"{min(memory()):.2f}")
    elif len(sys.argv) == 3 and sys.argv[1] == "--free":  # the same again and again, every so many seconds, for `scripts/test -- --check`
        free_again(float(sys.argv[2]))
    elif len(sys.argv) == 2 and sys.argv[1] == "--sizes":
        for kind, peak, seconds, code, command in _sizes()[-40:]:
            print(f"{peak:5.2f} GB {seconds:5.0f} s  {code:>3} {kind:5s} {command[-120:]}")
    elif len(sys.argv) == 3 and sys.argv[1] == "--quiet":
        quiet(float(sys.argv[2]))
    elif len(sys.argv) < 3 or sys.argv[1] not in KINDS:
        sys.exit(__doc__)
    else:
        sys.exit(run(sys.argv[1], sys.argv[2:]))
