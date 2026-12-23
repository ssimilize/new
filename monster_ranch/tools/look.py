"""Pictures for our own eyes, small: everything a session opens lands in its record, and records of 300 MB froze the desktop app (23 Dec 2026).

  python tools/look.py a.png [b.png ...] [--cols 2] [--wide 1600] [--out name]     one sheet, one small JPG; open the printed path
  python tools/look.py a.png --crop 0.3,0.1,0.7,0.5                                a part of it (left, top, right, bottom as shares), sharp

Open this instead of a large PNG, and one sheet of six pictures instead of six pictures.
"""
import argparse
import os
import sys
import tempfile
from pathlib import Path

from PIL import Image

a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
a.add_argument("pictures", nargs="+")
a.add_argument("--cols", type=int, default=0)
a.add_argument("--wide", type=int, default=1600)
a.add_argument("--crop", default="")
a.add_argument("--out", default="")
o = a.parse_args()
ims = []
for p in o.pictures:
    im = Image.open(p)
    if im.mode in ("RGBA", "LA", "P"):
        im = im.convert("RGBA")
        im = Image.alpha_composite(Image.new("RGBA", im.size, (236, 236, 236, 255)), im)
    im = im.convert("RGB")
    if o.crop:
        l, t, r, b = (float(v) for v in o.crop.split(","))
        im = im.crop((int(l * im.width), int(t * im.height), int(r * im.width), int(b * im.height)))
    ims.append(im)
cols = o.cols or (1 if len(ims) == 1 or ims[0].width > 2.4 * ims[0].height else 2 if len(ims) < 7 else 3)
w = min(o.wide // cols, max(i.width for i in ims) if cols == 1 else o.wide)
ims = [i.resize((w, max(1, round(i.height * w / i.width))), Image.LANCZOS) if i.width != w else i for i in ims]
rows = [ims[i : i + cols] for i in range(0, len(ims), cols)]
sheet = Image.new("RGB", (w * cols, sum(max(i.height for i in r) for r in rows)), (255, 255, 255))
y = 0
for r in rows:
    for x, im in enumerate(r):
        sheet.paste(im, (x * w, y))
    y += max(i.height for i in r)
home = Path(tempfile.gettempdir()) / "monster_ranch_look"
home.mkdir(exist_ok=True)
out = home / f"{o.out or Path(o.pictures[0]).stem}_{os.getpid()}.jpg"
sheet.save(out, quality=84)
print(f"{out}  {sheet.width}x{sheet.height}  {out.stat().st_size // 1024} KB")
sys.exit(0)
