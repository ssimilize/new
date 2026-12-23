"""The head of a set beside its sheet: the four views of the sheet above, ours below, cut to the head, one small JPG.

  python systems/hero_hair/tools/beside.py <out name> <set> [<set> ...] [--top 0.42] [--wide 1500]
"""
import argparse, subprocess, tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from PIL import Image

a = argparse.ArgumentParser()
a.add_argument("out")
a.add_argument("sets", nargs="+")
a.add_argument("--top", type=float, default=0.5, help="how much of the sheet's height is head")
a.add_argument("--wide", type=int, default=1500)
o = a.parse_args()
HOME = Path(tempfile.gettempdir()) / "monster_ranch_look"
HOME.mkdir(exist_ok=True)


def view(name):
    out = f"hb_{name}"
    r = subprocess.run(["lune", "run", "systems/hero/tools/view", name, "turn", out], capture_output=True, text=True)
    if r.returncode:
        print(name, (r.stdout + r.stderr)[-600:])
        return None
    return Image.open(f"build/shots/{out}.png").convert("RGB")


with ThreadPoolExecutor(3) as pool:
    ours = list(pool.map(view, o.sets))
rows = []
for name, im in zip(o.sets, ours):
    sheet = Image.open(f"art/hero/sets/{name}.jpg").convert("RGB")
    sheet = sheet.crop((0, 0, sheet.width, int(sheet.height * o.top)))
    rows.append(sheet)
    if im:
        rows.append(im)
rows = [r.resize((o.wide, r.height * o.wide // r.width), Image.LANCZOS) for r in rows]
page = Image.new("RGB", (o.wide, sum(r.height for r in rows)))
y = 0
for r in rows:
    page.paste(r, (0, y))
    y += r.height
path = HOME / f"{o.out}.jpg"
page.save(path, quality=84)
print(path, page.size)
