"""python labs/webnight/make/shots.py <scene[:args]> <out folder> [--size WxH] [--scale N]     lib.luau + scenes/<scene>.luau -> PNGs on nothing (alpha)
Queues by itself (tools/shot.py takes its slots); exit code 75 means: again later. The viewer without sky is labs/webring/make/render.mjs."""
import argparse, hashlib, subprocess, sys, tempfile
from pathlib import Path
here = Path(__file__).resolve().parent
root = here.parents[2]
sys.path.insert(0, str(root / "tools"))
import shot  # noqa: E402

p = argparse.ArgumentParser()
p.add_argument("scene"); p.add_argument("out"); p.add_argument("--size", default="640x640"); p.add_argument("--scale", default="1")
o = p.parse_args()
name, _, args = o.scene.partition(":")
tmp = Path(tempfile.gettempdir()) / "webnight"; tmp.mkdir(exist_ok=True)
scene = tmp / f"wn_{name}_{hashlib.md5(args.encode()).hexdigest()[:4]}.luau"
scene.write_text((root / "labs/wildpics/lib.luau").read_text(encoding="utf-8") + f'\nlocal ARGS = string.split("{args}", ",")\n' + (here / f"scenes/{name}.luau").read_text(encoding="utf-8"), encoding="utf-8")
run = shot.run
shot.run = lambda a, *more, **kw: run([str(root / "labs/webring/make/render.mjs") if str(x).endswith("render.mjs") else x for x in a], *more, **kw)
sys.argv = ["shot.py", str(scene), "--out", o.out, "--strip", "0", "--time", "--size", o.size, "--scale", o.scale]
sys.exit(shot.main())
