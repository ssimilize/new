"""Makes the film's own Studio window larger than the screen, so that its picture is at least 1920 x 1080: python labs/pitch/window.py <width> <height> [x y]

Only the window of the Studio that labs/pitch/studio.py opened. `python labs/pitch/window.py home` puts it back on the screen.
"""
import ctypes
import os
import sys
from ctypes import wintypes

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
u = ctypes.windll.user32
ctypes.windll.shcore.SetProcessDpiAwareness(2)


def window(pid):
    best = [0, 0]

    @ctypes.WINFUNCTYPE(wintypes.BOOL, wintypes.HWND, wintypes.LPARAM)
    def each(h, _):
        p, r = wintypes.DWORD(), wintypes.RECT()
        u.GetWindowThreadProcessId(h, ctypes.byref(p))
        if p.value == pid and u.IsWindowVisible(h):
            u.GetWindowRect(h, ctypes.byref(r))
            a = (r.right - r.left) * (r.bottom - r.top)
            if a > best[0]:
                best[:] = [a, h]
        return True

    u.EnumWindows(each, 0)
    return best[1]


def where(h):
    r = wintypes.RECT()
    u.GetWindowRect(h, ctypes.byref(r))
    return r.left, r.top, r.right - r.left, r.bottom - r.top


if __name__ == "__main__":
    with open(os.path.join(ROOT, "build", "labs", "pitch_studio.pid")) as fh:
        h = window(int(fh.read()))
    if not h:
        sys.exit("no window yet")
    print("was", where(h), "zoomed", bool(u.IsZoomed(h)), "iconic", bool(u.IsIconic(h)))
    if len(sys.argv) > 1 and sys.argv[1] == "home":
        u.ShowWindow(h, 3)
    elif len(sys.argv) > 2:
        w, t = int(sys.argv[1]), int(sys.argv[2])
        x, y = (int(sys.argv[3]), int(sys.argv[4])) if len(sys.argv) > 4 else (0, 0)
        u.ShowWindow(h, 4)  # not maximised, not in front
        NOZORDER, NOACTIVATE, NOSENDCHANGING = 0x4, 0x10, 0x400
        u.SetWindowPos(h, 0, x, y, w, t, NOZORDER | NOACTIVATE | NOSENDCHANGING)
    print("is", where(h), "dpi", u.GetDpiForWindow(h))
