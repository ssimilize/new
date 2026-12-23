"""Hairstyles in the hair colours a player can pick: a row for every style, front and back in each colour. One small JPG.

  python systems/hero_hair/tools/tints.py <out> <id> [<id> ...] [--tints 2,4,5,8,9] [--set]

The numbers are rows of Colours.HAIR in systems/hero_studio (0 = the colour it was drawn in).
"""
import argparse, os, subprocess, sys, tempfile, time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from PIL import Image

a = argparse.ArgumentParser()
a.add_argument("out")
a.add_argument("ids", nargs="+")
a.add_argument("--tints", default="0,2,4,5,8,9")
o = a.parse_args()
HOME = Path(tempfile.gettempdir()) / "monster_ranch_look"
HOME.mkdir(exist_ok=True)
tints = [int(t) for t in o.tints.split(",")]


failed = []


def view(job):
    name, tint = job
    env = dict(os.environ, HH_STYLE=name, HH_BARE="1", HH_TINT=str(tint))
    out = f"tint_{name}_{tint}"
    for once in (False, True):  # a second time: another lane may just be saving a file of the kit
        r = subprocess.run(["lune", "run", "systems/hero/tools/view", "style", "head", out], capture_output=True, text=True, env=env)
        if r.returncode == 0:
            break
        if once:
            failed.append(f"{name} in {tint}: " + (r.stdout + r.stderr).strip()[:200].replace(chr(10), " "))
            return Image.new("RGB", (300, 160))
        time.sleep(8)
    file = Path(f"build/shots/{out}.png")
    im = Image.open(file).convert("RGB")
    n = im.width // 4
    pair = Image.new("RGB", (2 * n, im.height // 2))
    for i, k in enumerate((1, 3)):
        pair.paste(im.crop((k * n, 0, k * n + n, im.height // 2)), (i * n, 0))
    for one in Path("build/shots").glob(out + "*.png"):
        one.unlink()
    return pair.resize((300, pair.height * 300 // pair.width), Image.LANCZOS)


jobs = [(i, t) for i in o.ids for t in tints]
with ThreadPoolExecutor(4) as pool:
    pics = list(pool.map(view, jobs))
high = max(p.height for p in pics)
sheet = Image.new("RGB", (300 * len(tints), high * len(o.ids)))
for i, p in enumerate(pics):
    sheet.paste(p, (i % len(tints) * 300, i // len(tints) * high))
path = HOME / f"{o.out}.jpg"
sheet.save(path, quality=84)
print(path, path.stat().st_size // 1024, "KB")
if failed:
    print(len(failed), "of", len(jobs), "pictures are MISSING:", *failed, sep="\n  ")
    sys.exit(1)
