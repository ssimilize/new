"""Pictures of the film's own Studio window, one for every number that the game shows in a row of squares (codes.luau).

  python labs/pitch/codes.py <name> <seconds> [names,of,the,numbers]     build/pitch/f/snap_<name>_<number>.png and a sheet of them
"""
import os
import subprocess
import sys

import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
F = os.path.join(ROOT, "build", "pitch", "f")
sys.path.insert(0, HERE)
SIDE, W, H = 16, 1920, 1080  # eight squares in the lower left corner: 7 bits, and a white one that says "there is a number"


def code(a):
    bits = [a[H - 12:H - 4, i * SIDE + 4:i * SIDE + 12].mean() for i in range(8)]
    if bits[7] < 200 or any(60 < b < 190 for b in bits):
        return 0
    return sum(1 << i for i in range(7) if bits[i] > 128)


def main():
    import window
    from snap import numbers
    name, seconds = sys.argv[1], sys.argv[2]
    says = sys.argv[3].split(",") if len(sys.argv) > 3 else []
    with open(os.path.join(ROOT, "build", "labs", "pitch_studio.pid")) as fh:
        h = window.window(int(fh.read()))
    grab = f"gfxcapture=hwnd={h}:capture_cursor=0:max_framerate=4,hwdownload,format=bgra,crop={W}:{H}:8:196,format=rgb24"
    pipe = subprocess.Popen(["ffmpeg", "-hide_banner", "-loglevel", "error", "-filter_complex", grab, "-t", seconds, "-f", "rawvideo", "-pix_fmt", "rgb24", "-"], stdout=subprocess.PIPE)
    seen = {}
    while True:
        raw = pipe.stdout.read(W * H * 3)
        if len(raw) < W * H * 3:
            break
        a = np.frombuffer(raw, np.uint8).reshape(H, W, 3)
        n = code(a)
        if n:
            seen[n] = [a.copy()] + seen.get(n, [])[:1]
    pipe.wait()
    if not seen:
        sys.exit("no number seen")
    columns = 2 if len(seen) < 5 else 3
    w, h = W // columns, H // columns
    sheet = Image.new("RGB", (columns * w, -(-len(seen) // columns) * h))
    draw = ImageDraw.Draw(sheet)
    for i, n in enumerate(sorted(seen)):
        im = Image.fromarray(seen[n][-1])  # not the last one of its number: that may be half changed
        im.save(os.path.join(F, f"snap_{name}_{n}.png"))
        at = (i % columns * w, i // columns * h)
        sheet.paste(im.resize((w, h), Image.LANCZOS), at)
        words = f"{n} {says[n - 1] if n <= len(says) else ''}: {numbers(im)}"
        draw.text((at[0] + 6, at[1] + 4), words, fill="white", stroke_width=2, stroke_fill="black")
        print(words)
    out = os.path.join(F, name + ".jpg")
    sheet.save(out, quality=90)
    print(out)


if __name__ == "__main__":
    main()
