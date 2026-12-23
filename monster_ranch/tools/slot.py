"""One machine, many sessions: heavy commands take a slot first, so the PC never drowns.

  python tools/slot.py <kind> <command ...>     waits for a free slot of this kind, runs the command, gives the slot back
  python tools/slot.py --show                   who holds what

Kinds: test (lune test runs), shot (pictures, a browser each), codex (painting), heavy (anything else that takes all cores),
draw (taken by shot.py itself for the browser), look (one quick look at one form: under a minute and under 2 GB, one at a time in a lane).
First come, first served: a process that waits keeps a file open in the line of its kind.
Blender has its own queue in atelier.py, Studio its lease in the Foundry bridge. A slot is a locked file in the temp folder:
when a process dies, Windows frees it. No slot is given while less than FREE GB of memory are left.
Whoever takes a slot leaves two cores free, with everything it starts: the desktop app froze on 23 Dec 2026 with all cores busy.
"""
import ctypes, msvcrt, os, subprocess, sys, tempfile, time

KINDS = {"test": 5, "shot": 3, "codex": 4, "heavy": 2, "draw": 4, "look": 3}
FREE = 3.0  # GB of memory that must be free before something new starts
HOME = os.path.join(tempfile.gettempdir(), "monster_ranch_slots")


class _Memory(ctypes.Structure):
    _fields_ = [("size", ctypes.c_ulong), ("load", ctypes.c_ulong)] + [
        (n, ctypes.c_ulonglong) for n in ("total", "free", "page", "pagefree", "virtual", "virtualfree", "extended")
    ]


def free_gb():
    m = _Memory()
    m.size = ctypes.sizeof(m)
    ctypes.windll.kernel32.GlobalMemoryStatusEx(ctypes.byref(m))
    return m.free / 2**30


def polite():
    """Two cores (0, a fast one, and 2) stay free for the desktop app; everything this process starts inherits that.
    Never lower the priority instead: Windows then throttles a program to 1 to 5 % of a core even while cores are idle (measured 23 Dec 2026)."""
    k = ctypes.windll.kernel32
    k.GetCurrentProcess.restype = ctypes.c_void_p
    if (os.cpu_count() or 1) >= 8:
        k.SetProcessAffinityMask(ctypes.c_void_p(k.GetCurrentProcess()), ctypes.c_size_t(((1 << os.cpu_count()) - 1) & ~0b101))


def _try(kind):
    os.makedirs(HOME, exist_ok=True)
    for i in range(KINDS[kind]):
        f = open(os.path.join(HOME, f"{kind}_{i}.lock"), "a+")
        try:
            f.seek(0)
            msvcrt.locking(f.fileno(), msvcrt.LK_NBLCK, 1)
            return f
        except OSError:
            f.close()
    return None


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
    started, told = time.time(), False
    path, place = _queue_up(kind)
    try:
        while True:
            before = _before(path)
            if before < KINDS[kind] and (free_gb() >= FREE or time.time() - started > 900):
                slot = _try(kind)
                if slot:
                    if told and say:
                        print(f"slot: got {kind} after {time.time() - started:.0f} s", file=sys.stderr)
                    return slot
            if not told and say:
                told = True
                print(f"slot: waiting for {kind}, {before} before me ({free_gb():.1f} GB free)", file=sys.stderr)
            time.sleep(0.5 if before < KINDS[kind] else min(5, 0.5 * before))
    finally:
        place.close()
        try:
            os.remove(path)
        except OSError:
            pass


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
            sys.exit(subprocess.call(sys.argv[2:], shell=False))
