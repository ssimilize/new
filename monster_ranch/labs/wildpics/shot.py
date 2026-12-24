"""python labs/wildpics/shot.py <scene> [--full] [--keep]    one picture of labs/wildpics/scenes/<scene>.luau
Without --full: 960 x 540, for a look. --full: 1600 x 900 at two pixels a point, made half as large, a JPG in out/."""
import os, subprocess, sys, tempfile
from pathlib import Path
from PIL import Image, ImageFilter
here = Path(__file__).resolve().parent
root = Path(os.environ.get('WILDPICS_ROOT', here.parents[1]))  # another copy of the game, while somebody works on this one
name, full = sys.argv[1], "--full" in sys.argv
tmp = Path(tempfile.gettempdir()) / "wildpics"; tmp.mkdir(exist_ok=True)
scene = tmp / f"wp_{name}.luau"
scene.write_text((here / "lib.luau").read_text(encoding="utf-8") + (here / f"scenes/{name}.luau").read_text(encoding="utf-8"), encoding="utf-8")
out = tmp / name
r = subprocess.run([sys.executable, str(root / "tools/shot.py"), str(scene), "--out", str(out), "--strip", "0", "--time",
    "--size", "1600x900" if full else "960x540", "--scale", "2" if full else "1.5"], cwd=root)
pngs = sorted(out.glob(f"wp_{name}*.png"))
if full and pngs:
    im = Image.open(pngs[-1]).convert("RGB").resize((1600, 900), Image.LANCZOS)
    for q in range(92, 40, -3):
        to = here / f"out/{name}.jpg"
        im.save(to, quality=q, optimize=True, progressive=True, subsampling=0)
        if to.stat().st_size < 450_000: break
    print(to, q, to.stat().st_size // 1024, "KB")
sys.exit(r.returncode)
