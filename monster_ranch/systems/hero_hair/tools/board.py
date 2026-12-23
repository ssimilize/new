"""One picture of many hairstyles: each from the front and from her right behind, with its name.

  python systems/hero_hair/tools/board.py <out name> <id> [<id> ...] [--cols 5]
"""
import argparse, os, subprocess, tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

a = argparse.ArgumentParser()
a.add_argument("out")
a.add_argument("ids", nargs="+")
a.add_argument("--cols", type=int, default=5)
o = a.parse_args()


def view(name):
    out = f"hb_{name}"
    env = dict(os.environ, HH_STYLE=name, HH_BARE="1")
    r = subprocess.run(["lune", "run", "systems/hero/tools/view", "style", "turn", out], capture_output=True, text=True, env=env)
    if r.returncode:
        print(name, (r.stdout + r.stderr)[-600:])
        return None
    return Image.open(f"build/shots/{out}.png").convert("RGB")


with ThreadPoolExecutor(4) as pool:
    pics = list(pool.map(view, o.ids))
font = ImageFont.truetype("arialbd.ttf", 20)
wide, high = 360, 0
cells = []
for name, p in zip(o.ids, pics):
    if not p:
        continue
    quarter = p.width // 4
    parts = [p.crop((quarter * i, 0, quarter * (i + 1), int(p.height * 0.9))) for i in (0, 2 if o.cols > 5 else 1)]
    cell = Image.new("RGB", (quarter * 2, parts[0].height))
    for i, part in enumerate(parts):
        cell.paste(part, (quarter * i, 0))
    cell = cell.resize((wide, cell.height * wide // cell.width), Image.LANCZOS)
    ImageDraw.Draw(cell).text((8, 6), name, fill=(20, 24, 60), font=font)
    cells.append(cell)
    high = cell.height
rows = -(-len(cells) // o.cols)
sheet = Image.new("RGB", (wide * o.cols, high * rows), (150, 200, 240))
for i, cell in enumerate(cells):
    sheet.paste(cell, (wide * (i % o.cols), high * (i // o.cols)))
path = Path(tempfile.gettempdir()) / "monster_ranch_look" / f"{o.out}.jpg"
sheet.save(path, quality=86)
print(path, sheet.size, path.stat().st_size // 1024, "KB")
