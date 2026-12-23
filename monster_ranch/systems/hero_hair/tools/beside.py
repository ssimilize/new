"""Sheet above, model below, four heads at the same scale: one small JPG to open.

  python systems/hero_hair/tools/beside.py <set> [look] [--tall 4] [--mid 4.5] [--views head|turn|...] [--no-draw]

Draws the look (default: the set's own) with systems/hero/tools/view and prints the path of the picture.
"""
import argparse, os, subprocess, sys, tempfile
from pathlib import Path
from PIL import Image

FEET, CHIN = 0.0, 3.17  # studs of the figure
# Where the soles and the chin of the first figure are on the sheet, as shares of its height.
MARKS = {
    "surge": (0.972, 0.473),
    "shadowking": (0.957, 0.478),
    "paperwind": (0.945, 0.47),
    "encore": (0.942, 0.478),
    "foxlantern": (0.958, 0.45),
    "dragonlord": (0.938, 0.452),
    "sixwings": (0.92, 0.497),
    "cometunit": (0.945, 0.468),
    "streamcat": (0.955, 0.468),
    "tinyterror": (0.948, 0.47),
    "lanternmoth": (0.93, 0.478),
    "moonwitch": (0.95, 0.492),
}
a = argparse.ArgumentParser()
a.add_argument("set")
a.add_argument("look", nargs="?")
a.add_argument("--tall", type=float, default=4)
a.add_argument("--mid", type=float, default=4.5)
a.add_argument("--no-draw", action="store_true")
o = a.parse_args()
look = o.look or o.set
name = "hh_" + o.set
if not o.no_draw:
    r = subprocess.run(["lune", "run", "systems/hero/tools/view", look, "head", name], capture_output=True, text=True)
    print((r.stdout + r.stderr)[-1500:])
    if r.returncode:
        sys.exit(1)
model = Image.open(f"build/shots/{name}.png").convert("RGB")
w, h = model.width // 4, 520
sheet = Image.open(f"art/hero/sets/{o.set}.jpg").convert("RGB")
foot, chin = MARKS.get(o.set, (0.95, 0.475))
scale = (foot - chin) * sheet.height / CHIN  # pixels a stud
bg = sheet.getpixel((3, 3))
out = Image.new("RGB", (w * 4, h + model.height), bg)
q = sheet.width / 4
for i in range(4):
    # The middle of the figure: that of its feet.
    l, t = int(q * i), int(sheet.height * (foot - 0.05))
    xs = [
        x
        for x in range(l, int(l + q))
        for y in range(t, int(sheet.height * foot), 3)
        if sum(abs(p - b) for p, b in zip(sheet.getpixel((x, y)), bg)) > 90
    ]
    middle = (min(xs) + max(xs)) / 2 if xs else l + q / 2
    if i == 2:
        middle -= 0.12 * scale
    half = o.tall * w / h / 2
    low = foot * sheet.height - (o.mid - o.tall / 2) * scale
    box = (int(middle - half * scale), int(low - o.tall * scale), int(middle + half * scale), int(low))
    out.paste(sheet.crop(box).resize((w, h), Image.LANCZOS), (w * i, 0))
out.paste(model, (0, h))
home = Path(tempfile.gettempdir()) / "monster_ranch_look"
home.mkdir(exist_ok=True)
path = home / f"{name}_{os.getpid()}.jpg"
out.resize((1500, out.height * 1500 // out.width), Image.LANCZOS).save(path, quality=86)
print(path, path.stat().st_size // 1024, "KB")
