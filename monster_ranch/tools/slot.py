"""One machine, many sessions: heavy commands take a slot first, so the PC never drowns.

  python tools/slot.py <kind> <command ...>     waits for a free slot of this kind, runs the command, gives the slot back
  python tools/slot.py --show                   who holds what

Kinds: test (lune test runs), shot (pictures, a browser each), codex (painting), heavy (anything else that takes all cores),
draw (taken by shot.py itself for the browser), look (one quick look at one form: under a minute and under 2 GB, one at a time in a lane).
First come, first served: a process that waits keeps a file open in the line of its kind.
Blender has its own queue in atelier.py, Studio its lease in the Foundry bridge. A slot is a locked file in the temp folder:
when a process dies, Windows frees it.
Whoever takes a slot leaves two cores free, with everything it starts: the desktop app froze on 23 Dec 2026 with all cores busy.

Memory: that evening the whole PC stood still for two hours and had to be switched off, because whoever had waited 15 minutes
started anyway. Since then nothing starts without room (FREE and LEFT), however long it waits; while less than PLENTY is free only
one program starts in GAP seconds, or all would count on the same memory; and when the PC is nearly full (LAST), a program that was
started through this tool is ended with exit code 75 and a line that says so, the largest first. Run it again later or in smaller parts.
"""
import ctypes, msvcrt, os, subprocess, sys, tempfile, threading, time

KINDS = {"test": 5, "shot": 3, "codex": 4, "heavy": 2, "draw": 4, "look": 3}
FREE = {"heavy": 5.0, "look": 3.5, "codex": 2.0}  # GB of memory that must be free before one starts, 3.0 for the others
LEFT = 6.0  # GB Windows must still be able to hand out, page file included
PLENTY, GAP = 8.0, 4.0  # below so many GB free, one start in so many seconds
LAST = (float(os.environ.get("SLOT_LAST", "0.9")), 2.0)  # GB free, GB left to hand out: below either the PC is about to stand still
HOME = os.path.join(tempfile.gettempdir(), "monster_ranch_slots")


class _Memory(ctypes.Structure):
    _fields_ = [("size", ctypes.c_ulong), ("load", ctypes.c_ulong)] + [
        (n, ctypes.c_ulonglong) for n in ("total", "free", "page", "pagefree", "virtual", "virtualfree", "extended")
    ]


def memory():
    """GB of memory that are free, and GB Windows can still hand out with the page file."""
    m = _Memory()
    m.size = ctypes.sizeof(m)
    ctypes.windll.kernel32.GlobalMemoryStatusEx(ctypes.byref(m))
    return m.free / 2**30, m.pagefree / 2**30


def free_gb():
    return memory()[0]


def polite():
    """Two cores (0, a fast one, and 2) stay free for the desktop app; everything this process starts inherits that.
    Never lower the priority instead: Windows then throttles a program to 1 to 5 % of a core even while cores are idle (measured 23 Dec 2026)."""
    k = ctypes.windll.kernel32
    k.GetCurrentProcess.restype = ctypes.c_void_p
    if (os.cpu_count() or 1) >= 8:
        k.SetProcessAffinityMask(ctypes.c_void_p(k.GetCurrentProcess()), ctypes.c_size_t(((1 << os.cpu_count()) - 1) & ~0b101))


def _lock(name):
    f = open(os.path.join(HOME, name), "a+")
    try:
        f.seek(0)
        msvcrt.locking(f.fileno(), msvcrt.LK_NBLCK, 1)
        return f
    except OSError:
        f.close()


def _try(kind):
    """A free slot of this kind, when the PC has room for one more program."""
    os.makedirs(HOME, exist_ok=True)
    free, left = memory()
    if free < FREE.get(kind, 3.0) or left < LEFT:
        return None
    gate = _lock("gate.lock") if free < PLENTY else None
    if free < PLENTY and not gate:
        return None
    slot = next(filter(None, (_lock(f"{kind}_{i}.lock") for i in range(KINDS[kind]))), None)
    if gate and slot:
        threading.Thread(target=lambda: (time.sleep(GAP), gate.close()), daemon=True).start()
    elif gate:
        gate.close()
    return slot


def _queue_up(kind):
    """My place in the line: a file named by the time I came, open as long as I wait."""
    line = os.path.join(HOME, "line_" + kind)
    os.makedirs(line, exist_ok=True)
    path = os.path.join(line, f"{time.time():.3f}_{os.getpid()}")
    return path, open(path, "a+")


def _before(path):
    """How many wait before me. Windows refuses to delete a file that a living process holds open, so the files of the dead go here."""
    line, me = os.path.split(path)
    n = 0
    for name in sorted(os.listdir(line)):
        if name == me:
            break
        try:
            os.remove(os.path.join(line, name))
        except FileNotFoundError:
            pass
        except OSError:
            n += 1
    return n


def take(kind, say=True):
    """Returns the open file that is the slot. Close it to give it back."""
    polite()
    started, told = time.time(), 0
    path, place = _queue_up(kind)
    try:
        while True:
            before = _before(path)
            if before < KINDS[kind]:
                slot = _try(kind)
                if slot:
                    if told and say:
                        print(f"slot: got {kind} after {time.time() - started:.0f} s", file=sys.stderr)
                    return slot
            if time.time() - started >= 600 * told and say:  # at once, then every ten minutes
                told += 1
                print(f"slot: waiting for {kind}, {before} before me ({free_gb():.1f} GB free)", file=sys.stderr, flush=True)
            time.sleep(0.5 if before < KINDS[kind] else min(5, 0.5 * before))
    finally:
        place.close()
        try:
            os.remove(path)
        except OSError:
            pass


class _Limits(ctypes.Structure):  # JOBOBJECT_MEMORY_USAGE_INFORMATION
    _fields_ = [("now", ctypes.c_uint64), ("peak", ctypes.c_uint64)]


def run(command):
    """Runs the command to its end and watches the memory of the PC meanwhile (see LAST)."""
    k = ctypes.WinDLL("kernel32")
    k.CreateJobObjectW.restype = ctypes.c_void_p
    k.CreateJobObjectW.argtypes = [ctypes.c_void_p, ctypes.c_wchar_p]
    k.AssignProcessToJobObject.argtypes = [ctypes.c_void_p, ctypes.c_void_p]
    k.QueryInformationJobObject.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_void_p, ctypes.c_uint32, ctypes.c_void_p]
    k.TerminateJobObject.argtypes = [ctypes.c_void_p, ctypes.c_uint32]
    job = k.CreateJobObjectW(None, None)
    child = subprocess.Popen(command, shell=False)
    k.AssignProcessToJobObject(job, int(child._handle))
    tight = 0
    while True:
        try:
            return child.wait(timeout=1)
        except subprocess.TimeoutExpired:
            pass
        except KeyboardInterrupt:
            continue
        free, left = memory()
        tight = tight + 1 if free < LAST[0] or left < LAST[1] else 0
        if not tight:
            continue
        mine = _Limits()
        k.QueryInformationJobObject(job, 28, ctypes.byref(mine), ctypes.sizeof(mine), None)
        mine = mine.now / 2**30
        if tight >= (3 if mine > 4 else 6 if mine > 2 else 12 if mine > 1 else 30):  # the largest goes first, mostly that is enough
            k.TerminateJobObject(job, 75)
            print(f"slot: ENDED, this PC had {free:.1f} GB of memory left ({left:.1f} GB with the page file) and this command used {mine:.1f} GB. "
                  "Not a fault of yours: run it again later, or in smaller parts.", file=sys.stderr, flush=True)
            return 75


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
    print(f"{free_gb():.1f} GB free")


if __name__ == "__main__":
    if len(sys.argv) == 2 and sys.argv[1] == "--show":
        show()
    elif len(sys.argv) < 3 or sys.argv[1] not in KINDS:
        sys.exit(__doc__)
    else:
        with take(sys.argv[1]):
            sys.exit(run(sys.argv[2:]))
