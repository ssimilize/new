"""python labs/webring/make/shots.py <scene> <out folder> [--size WxH] [--scale N] [--sky]     lib.luau + scenes/<scene>.luau -> PNGs
Without --sky everything is drawn on nothing (alpha). Text after the scene's name goes into the scene as ARGS:  bodies:staticat,1"""
import argparse, subprocess, sys, tempfile
from pathlib import Path
here = Path(__file__).resolve().parent
root = here.parents[2]
sys.path.insert(0, str(root / "tools"))
import shot  # noqa: E402

p = argparse.ArgumentParser()
p.add_argument("scene"); p.add_argument("out"); p.add_argument("--size", default="1000x1000"); p.add_argument("--scale", default="1"); p.add_argument("--sky", action="store_true")
o = p.parse_args()
name, _, args = o.scene.partition(":")
tmp = Path(tempfile.gettempdir()) / "webring"; tmp.mkdir(exist_ok=True)
import hashlib
stem = "wr_" + name + "_" + (args.split(",")[0] or "x") + "_" + hashlib.md5(args.encode()).hexdigest()[:4]
scene = tmp / f"{stem}.luau"
scene.write_text((root / "labs/wildpics/lib.luau").read_text(encoding="utf-8") + f'\nlocal ARGS = string.split("{args}", ",")\n' + (here / f"scenes/{name}.luau").read_text(encoding="utf-8"), encoding="utf-8")
if not o.sky:
    # only the place of render.mjs changes; everything else is tools/shot.py as it is
    run = shot.run
    shot.run = lambda a, *more, **kw: run([str(here / "render.mjs") if str(x).endswith("render.mjs") else x for x in a], *more, **kw)
sys.argv = ["shot.py", str(scene), "--out", o.out, "--strip", "0", "--time", "--size", o.size, "--scale", o.scale]
sys.exit(shot.main())
