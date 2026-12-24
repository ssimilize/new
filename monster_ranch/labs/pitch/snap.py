"""One picture of the film's own Studio window, now, and how pale it is.

  python labs/pitch/snap.py <name>            build/pitch/f/snap_<name>.png, 1920 x 1080
  python labs/pitch/snap.py --sheet <out> <name> <name> ...      several of them on one sheet, with their numbers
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


def numbers(im):
    a = np.asarray(im.convert("RGB")).astype(float) / 255
    hi, lo = a.max(2), a.min(2)
    colour = np.where(hi > 0, (hi - lo) / np.maximum(hi, 1e-6), 0)
    light = a @ [0.3, 0.59, 0.11]
    white = ((light > 0.88) & (colour < 0.18)).mean()
    return f"light {light.mean():.2f}, colour {colour.mean():.2f}, white {white:.0%}, dark {(light < 0.25).mean():.0%}, spread {light.std():.2f}"


def main():
    if sys.argv[1] == "--sheet":
        names = sys.argv[3:]
        columns = 2 if len(names) < 5 else 3
        w, h = 1920 // columns, 1080 // columns
        sheet = Image.new("RGB", (columns * w, -(-len(names) // columns) * h))
        draw = ImageDraw.Draw(sheet)
        for i, name in enumerate(names):
            im = Image.open(os.path.join(F, f"snap_{name}.png")).convert("RGB")
            at = (i % columns * w, i // columns * h)
            sheet.paste(im.resize((w, h), Image.LANCZOS), at)
            draw.text((at[0] + 6, at[1] + 4), f"{name}: {numbers(im)}", fill="white", stroke_width=2, stroke_fill="black")
        out = os.path.join(F, sys.argv[2] + ".jpg")
        sheet.save(out, quality=90)
        print(out)
        return
    import window
    with open(os.path.join(ROOT, "build", "labs", "pitch_studio.pid")) as fh:
        h = window.window(int(fh.read()))
    out = os.path.join(F, f"snap_{sys.argv[1]}.png")
    grab = f"gfxcapture=hwnd={h}:capture_cursor=0:max_framerate=60,hwdownload,format=bgra,crop=1920:1080:8:196,format=rgb24"
    subprocess.run(["ffmpeg", "-y", "-hide_banner", "-loglevel", "error", "-filter_complex", grab, "-frames:v", "1", out], check=True)
    print(sys.argv[1], numbers(Image.open(out)))


if __name__ == "__main__":
    main()
