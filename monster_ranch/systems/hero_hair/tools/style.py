"""Hairstyles beside their targets: target above, the hero in four views, the head in eight. One small JPG each, side by side in time.

  python systems/hero_hair/tools/style.py <id> [<id> ...] [--poses] [--bare]
  python systems/hero_hair/tools/style.py <id> <id> ... --mix 1       every one's front with the back of the next but so many
"""
import argparse, os, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from PIL import Image

a = argparse.ArgumentParser()
a.add_argument("ids", nargs="+")
a.add_argument("--poses", action="store_true", help="in motion and awake, without the clothes")
a.add_argument("--bare", action="store_true")
a.add_argument("--mix", type=int, default=0)
o = a.parse_args()
HOME = Path(tempfile.gettempdir()) / "monster_ranch_look"
HOME.mkdir(exist_ok=True)


def view(job):
    name, word = job
    env = dict(os.environ, HH_STYLE=name)
    if o.bare or o.poses or o.mix or word == "head":
        env["HH_BARE"] = "1"
    if o.mix:
        env["HH_BACK"] = o.ids[(o.ids.index(name) + o.mix) % len(o.ids)]
    out = f"hs_{name}_{word}"
    r = subprocess.run(["lune", "run", "systems/hero/tools/view", "style", word, out], capture_output=True, text=True, env=env)
    if r.returncode:
        print(name, word, (r.stdout + r.stderr)[-900:])
        return None
    print(r.stdout.splitlines()[0])
    return Image.open(f"build/shots/{out}.png").convert("RGB")


def target(name):
    for path in [Path(f"art/hero/hair/{name}.jpg"), *sorted(Path("build/concepts/hair").glob(f"{name}_*.png"), reverse=True)]:
        if path.exists():
            return Image.open(path).convert("RGB")


if o.mix:
    jobs = [(i, "head") for i in o.ids]
    with ThreadPoolExecutor(4) as pool:
        pics = list(pool.map(view, jobs))
    pics = [p.crop((0, 0, p.width, p.height // 2)) for p in pics if p]
    pics = [p.resize((1400, p.height * 1400 // p.width), Image.LANCZOS) for p in pics]
    out = Image.new("RGB", (1400, sum(p.height for p in pics)))
    y = 0
    for p in pics:
        out.paste(p, (0, y))
        y += p.height
    path = HOME / f"hs_mix{o.mix}_{os.getpid()}.jpg"
    out.save(path, quality=82)
    print(path, path.stat().st_size // 1024, "KB")
    sys.exit()
words = ["poses", "awake"] if o.poses else ["turn", "head"]
jobs = [(i, w) for i in o.ids for w in words]
with ThreadPoolExecutor(4) as pool:
    pics = dict(zip(jobs, pool.map(view, jobs)))
for name in o.ids:
    rows = [pics[(name, w)] for w in words]
    if None in rows:
        continue
    wide = 1500
    if not o.poses:
        t = target(name)
        if t:
            top = t.crop((0, 0, t.width, int(t.height * 0.95)))
            rows.insert(0, top)
    rows = [p.resize((wide, p.height * wide // p.width), Image.LANCZOS) for p in rows]
    out = Image.new("RGB", (wide, sum(p.height for p in rows)))
    y = 0
    for p in rows:
        out.paste(p, (0, y))
        y += p.height
    path = HOME / f"hs_{name}{'_poses' if o.poses else ''}_{os.getpid()}.jpg"
    out.save(path, quality=84)
    print(path, path.stat().st_size // 1024, "KB")
