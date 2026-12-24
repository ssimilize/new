"""One picture of the kit in the nine stuffs, straight from the painter: python labs/hud/sheet.py [stuff ...]
Prints the path of the picture. Three small lune processes at a time."""
import glob, os, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
STUFFS = "ink jelly clay plush foil paint film fluff moon".split()
SKY = {"ink": (118, 200, 120), "jelly": (120, 190, 235), "clay": (214, 150, 104), "plush": (196, 178, 226), "foil": (120, 80, 170),
       "paint": (104, 158, 132), "film": (120, 116, 110), "fluff": (184, 206, 244), "moon": (62, 70, 128)}
AT = {"page": (4, 4), "bit": (4, 128), "tag": (84, 128), "main": (204, 2), "soft": (264, 6), "toggle": (204, 62), "m1": (2, 176), "m2": (50, 170), "m3": (104, 164), "m4": (164, 160), "dim": (228, 160), "chalk": (288, 160), "free": (208, 112), "used": (232, 112), "none": (256, 112), "word": (26, 30), "small": (92, 132)}
which = sys.argv[1:] or STUFFS
out = Path(tempfile.mkdtemp(prefix="hud-sheet-"))
lune = str(Path.home() / ".rokit/bin/lune.exe")
def go(group):
    return subprocess.run([lune, "run", "labs/hud/sheet", str(out).replace("\\", "/"), *group], cwd=ROOT, capture_output=True, text=True, encoding="utf-8")
with ThreadPoolExecutor(3) as pool:
    for done in pool.map(go, [g for g in (which[0::3], which[1::3], which[2::3]) if g]):
        print(done.stdout[-1200:] if "-v" in os.environ.get("SHEET", "") else "", done.stderr[-1500:])
W, H = 362 * 2, 236 * 2
cols = min(3, len(which))
sheet = Image.new("RGB", (W * cols, H * ((len(which) + cols - 1) // cols)))
for i, s in enumerate(which):
    tile = Image.new("RGBA", (W, H), SKY[s] + (255,))
    for f in sorted(glob.glob(str(out / f"{s}_*.raw")), key=lambda f: ("_word" in f or "_small" in f, f)):
        _, name, size = Path(f).stem.split("_")
        w, h = map(int, size.split("x"))
        im = Image.frombytes("RGBA", (w, h), Path(f).read_bytes())
        x, y = AT[name]
        tile.alpha_composite(im, (x * 2, y * 2))
    sheet.paste(tile.convert("RGB"), (i % cols * W, i // cols * H))
to = ROOT / "build/hud_sheet.png"
to.parent.mkdir(exist_ok=True)
sheet.save(to)
print(to, sheet.size)
