"""Reads the board of painted squares (board.luau) from the film's own Studio window.

  python labs/pitch/board.py <name> <seconds>      watches, then writes build/pitch/<name>.json and prints the tables
  python labs/pitch/board.py --read <name>         prints them again
"""
import json
import math
import os
import subprocess
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)
HOURS = ["day", "evening", "night", "dawn"]
GREYS = [min(255, i * 16) for i in range(17)]
COLOURS = "fff8ee ffe6d6 f7cfb2 d9a27c a9743f 6b4226 ffca52 ff8a2a e22626 8c1c1c 3c1e6e 14183c 1f6f78 4fb6d8 ff6f91 6fbf5a d9c8ff".split()
ROWS = {"hero half up": 5.6, "hero front": 3.8, "hero up": 2, "hero left": 0.2, "hero right": -1.6, "neon": -3.4,
        "plastic front": -5.2, "plastic up": -7, "plastic left": -8.8, "plastic right": -10.6}
F = 540 / math.tan(math.radians(22))


def spot(a, x, y, r=9):
    px, py = int(960 + x / 30 * F), int(540 - y / 30 * F)
    return a[py - r:py + r, px - r:px + r].reshape(-1, 3).mean(0)


def watch(name, seconds):
    import window
    with open(os.path.join(ROOT, "build", "labs", "pitch_studio.pid")) as fh:
        h = window.window(int(fh.read()))
    grab = f"gfxcapture=hwnd={h}:capture_cursor=0:max_framerate=5,hwdownload,format=bgra,crop=1920:1080:8:196,format=rgb24"
    pipe = subprocess.Popen(["ffmpeg", "-hide_banner", "-loglevel", "error", "-filter_complex", grab, "-t", str(seconds), "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], stdout=subprocess.PIPE)
    size, seen, first = 1920 * 1080 * 3, {}, {}
    while True:
        raw = pipe.stdout.read(size)
        if len(raw) < size:
            break
        a = np.frombuffer(raw, np.uint8).reshape(1080, 1920, 3).astype(float)
        bits = [spot(a, -17 + i * 3, 10).mean() for i in range(1, 7)]
        if bits[5] < 200:
            continue
        code = sum(1 << i for i in range(5) if bits[i] > 128)
        if code < 4:
            continue
        rows = {row: [spot(a, i - 17 + 0.49, y + 0.8).tolist() for i in range(34)] for row, y in ROWS.items()}
        seen.setdefault(code, []).append(rows)
        if code not in first:
            first[code] = a.astype(np.uint8)
    pipe.wait()
    out = {}
    for code, shots in sorted(seen.items()):
        shots = shots[1:-1] or shots  # the first and the last may be half changed
        out[f"{HOURS[code % 4]} {code // 4}"] = {row: np.median([s[row] for s in shots], axis=0).round(1).tolist() for row in ROWS}
    with open(os.path.join(ROOT, "build", "pitch", name + ".json"), "w") as fh:
        json.dump(out, fh)
    if first:
        from PIL import Image
        Image.fromarray(first[min(first)]).resize((960, 540)).save(os.path.join(ROOT, "build", "pitch", "f", name + "_board.jpg"), quality=88)
    print({k: len(v) for k, v in seen.items()})


def light(c):
    return 0.3 * c[0] + 0.59 * c[1] + 0.11 * c[2]


def table(name, full=False):
    with open(os.path.join(ROOT, "build", "pitch", name + ".json")) as fh:
        data = json.load(fh)
    want = [(v, v, v) for v in GREYS] + [tuple(int(h[i:i + 2], 16) for i in (0, 2, 4)) for h in COLOURS]
    for key, rows in data.items():
        print("==", key)
        for row, got in rows.items():
            if not full and not row.startswith("hero") and key.split()[1] != "1":
                continue
            if not full and row in ("hero up", "hero left", "hero right"):
                continue
            greys = " ".join(f"{light(c):.0f}" for c in got[1:17:3 if not full else 1])
            colours = " ".join("%02x%02x%02x" % tuple(int(round(v)) for v in c) for c in (got[17:] if full else got[17:23]))
            off = np.mean([math.dist(a, b) for a, b in zip(got[17:], want[17:])])
            pale = np.mean([light(a) - light(b) for a, b in zip(got[17:22], want[17:22])])
            print(f"{row:14} off {off:5.1f} skin {pale:+5.1f} | {greys} | {colours}")


if __name__ == "__main__":
    if sys.argv[1] == "--read":
        table(sys.argv[2], "--full" in sys.argv)
    else:
        watch(sys.argv[1], float(sys.argv[2]))
        table(sys.argv[1])
