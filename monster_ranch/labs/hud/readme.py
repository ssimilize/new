"""Pictures for systems/hud/README.md -> systems/hud/docs/*.jpg:   python labs/hud/readme.py      (parts, all stuffs, the play screen)"""
import subprocess, sys
from pathlib import Path
from PIL import Image
ROOT = Path(__file__).resolve().parents[2]
DOCS = ROOT / "systems/hud/docs"
DOCS.mkdir(exist_ok=True)
jobs = [subprocess.Popen([sys.executable, *a], cwd=ROOT) for a in (
    ["labs/hud/dry.py", "parts", "--size", "390x160", "--strip", "0"],
    ["labs/hud/dry.py", "kit", "--size", "390x410", "--strip", "5"],
    ["labs/hud/over.py", "568x320"])]
if any([j.wait() for j in jobs]):
    sys.exit(1)
for one in (ROOT / "build/shots/dry_parts_390x160").glob("*_*.png"):
    Image.open(one).convert("RGB").save(DOCS / f"{one.stem[3:]}.jpg", quality=86)
strip = Image.open(ROOT / "build/shots/dry_kit_390x410/strip.png").convert("RGB")
strip.resize((1800, strip.height * 1800 // strip.width), Image.LANCZOS).save(DOCS / "nine.jpg", quality=84)
Image.open(ROOT / "build/hud_568x320_2.png").save(DOCS / "screen.jpg", quality=86)
print(*(f"{p.name} {p.stat().st_size // 1024} KB" for p in DOCS.glob("*.jpg")))
