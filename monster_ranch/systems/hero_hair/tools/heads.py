"""Heads with a hairstyle and a painted face, all on one small JPG: how the rows of the face sit on the real head.

  python systems/hero_hair/tools/heads.py <out name> <hair>:<face> [<hair>:<face> ...] [--cols 4] [--look joy]
  <face> = eyes=cat,marks=star,...   (HH_FACE of preview/looks/style.luau)
"""
import argparse, os, subprocess, tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from PIL import Image

a = argparse.ArgumentParser()
a.add_argument("out")
a.add_argument("heads", nargs="+")
a.add_argument("--cols", type=int, default=4)
a.add_argument("--wide", type=int, default=1600)
o = a.parse_args()
HOME = Path(tempfile.gettempdir()) / "monster_ranch_look"
HOME.mkdir(exist_ok=True)


def view(job):
    i, word = job
    hair, face = word.split(":", 1)
    out = f"hf_{o.out}_{i}"
    env = dict(os.environ, HH_STYLE=hair, HH_FACE=face, HH_BARE="1")
    r = subprocess.run(["lune", "run", "systems/hero/tools/view", "style", "head", out], capture_output=True, text=True, env=env)
    if r.returncode:
        print(word, (r.stdout + r.stderr)[-600:])
        return None
    im = Image.open(f"build/shots/{out}.png").convert("RGB")
    w, h = im.width // 4, im.height // 2
    pair = Image.new("RGB", (w * 2, h))
    pair.paste(im.crop((0, 0, w * 2, h)), (0, 0))
    return pair


with ThreadPoolExecutor(3) as pool:
    pictures = [p for p in pool.map(view, enumerate(o.heads)) if p]
w = o.wide // o.cols
h = pictures[0].height * w // pictures[0].width
sheet = Image.new("RGB", (w * o.cols, h * -(-len(pictures) // o.cols)), (235, 235, 235))
for i, p in enumerate(pictures):
    sheet.paste(p.resize((w, h), Image.LANCZOS), (i % o.cols * w, i // o.cols * h))
path = HOME / f"{o.out}.jpg"
sheet.save(path, quality=85)
print(path, sheet.size)
