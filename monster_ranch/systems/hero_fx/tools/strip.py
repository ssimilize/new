"""Films of effects, quickly, one JPG of all of them. On a full PC one process is the fastest (measured 24 Dec 2026: 19 s, four at once 100 s).

  python systems/hero_fx/tools/strip.py <scene> [scene ...] [--cols 4] [--wide 480] [--parts 1] [--fine] [--sky day|pale|night] [--look 1700]
         writes build/shots/fx_<scene>.png, and one small JPG of all of them for our own eyes (tools/look.py); prints the sounds

--fine: soft edges, twice the time. --parts n: n processes, each draws its share; only when the PC is idle.
"""
import argparse, os, subprocess, sys, time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(ROOT / "tools"))
import slot as slots  # noqa: E402

a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
a.add_argument("scenes", nargs="+")
a.add_argument("--cols", type=int, default=4)
a.add_argument("--wide", type=int, default=480)
a.add_argument("--parts", type=int, default=1)
a.add_argument("--fine", action="store_true")
a.add_argument("--sky", default="day")
a.add_argument("--look", type=int, default=1700)
a.add_argument("--out", default="")
o = a.parse_args()
if o.parts > 1:
    slots.polite()
SHOTS, LUNE = ROOT / "build/shots", str(Path.home() / ".rokit/bin/lune.exe")
began = time.time()


def part(job):
    scene, n = job
    out = f"fx_{scene}"
    old = SHOTS / (f"{out}_{n}.png" if o.parts > 1 else f"{out}_1.png")
    old.unlink(missing_ok=True)
    env = dict(os.environ, FX_PART=f"{n}/{o.parts}", FX_SKY=o.sky, FX_ROUGH="" if o.fine else "1")
    try:
        with slots.take("view", say=False, needs=0.5):
            done = subprocess.run(
                [LUNE, "run", "systems/hero_fx/tools/film", scene, "1", str(o.wide), out if o.parts > 1 else out + "_1"],
                cwd=ROOT, env=env, capture_output=True, text=True, encoding="utf8", errors="replace", timeout=150,
            )
        return done.returncode, done.stdout + done.stderr
    except subprocess.TimeoutExpired:
        return 124, "longer than 150 s"


jobs = [(s, n) for s in o.scenes for n in range(1, o.parts + 1)]
room = 4  # each of them takes a place in the queue (tools/slot.py)
with ThreadPoolExecutor(room) as pool:
    results = dict(zip(jobs, pool.map(part, jobs)))
sheets, bad = [], False
for scene in o.scenes:
    first = results[(scene, 1)][1]
    for n in range(1, o.parts + 1):
        code, text = results[(scene, n)]
        if code:
            bad = True
            print(f"{scene} part {n} FAILED ({code})")
            print(text[-1500:])
            break
    else:
        columns = []
        for n in range(1, o.parts + 1):
            path = SHOTS / f"fx_{scene}_{n}.png"
            if path.is_file():
                with Image.open(path) as im:
                    columns.append(im.convert("RGB"))
                path.unlink()
        wide, tall = o.wide, columns[0].width * 9 // 16
        many = sum(c.height // tall for c in columns)
        cols = min(o.cols, many)
        sheet = Image.new("RGB", (cols * wide, -(-many // cols) * tall))
        for i in range(many):
            own = columns[i % o.parts].crop((0, i // o.parts * tall, wide, (i // o.parts + 1) * tall))
            sheet.paste(own, (i % cols * wide, i // cols * tall))
        path = SHOTS / f"fx_{scene}.png"
        sheet.save(path)
        sheets.append(str(path))
        words = [line for line in first.splitlines() if line.startswith(("sounds", "at most"))]
        print(f"{scene}: {many} pictures. " + " | ".join(words)[:700])
print(f"{time.time() - began:.0f} s, {room} at a time at most")
if sheets:
    name = o.out or "fx_" + o.scenes[0]
    subprocess.run([sys.executable, "tools/look.py", *sheets, "--cols", "1", "--wide", str(o.look), "--out", name], cwd=ROOT)
sys.exit(1 if bad else 0)
