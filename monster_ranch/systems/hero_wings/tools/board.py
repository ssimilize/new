"""One picture for whoever judges: for every look the drawn sheet, the model below it, and the flight beside.

  python systems/hero_wings/tools/board.py <out name> surge shadowking paperwind      (draws nothing: run see.sh <look> sheet flight before)

Writes systems/hero_wings/preview/<out name>.jpg.
"""
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
SHOTS = ROOT / "build/shots"
rows = []
for look in sys.argv[2:]:
    tag = "".join(c if c.isalnum() else "_" for c in look)
    left = SHOTS / f"hw_{tag}_beside.png"
    if not left.exists():
        left = SHOTS / f"hw_{tag}_sheet.png"
    left = Image.open(left).convert("RGB")
    left = left.resize((1000, round(left.height * 1000 / left.width)), Image.LANCZOS)
    right = Image.open(SHOTS / f"hw_{tag}_flight.png").convert("RGB")
    right = right.resize((round(right.width * left.height / right.height), left.height), Image.LANCZOS)
    row = Image.new("RGB", (left.width + right.width + 8, left.height), "white")
    row.paste(left, (0, 0))
    row.paste(right, (left.width + 8, 0))
    rows.append(row)
wide = max(r.width for r in rows)
sheet = Image.new("RGB", (wide, sum(r.height + 8 for r in rows)), "white")
y = 0
for r in rows:
    sheet.paste(r, (0, y))
    y += r.height + 8
out = ROOT / "systems/hero_wings/preview" / f"{sys.argv[1]}.jpg"
out.parent.mkdir(exist_ok=True)
sheet.save(out, quality=82)
print(out.relative_to(ROOT).as_posix(), sheet.size, out.stat().st_size // 1024, "KB")
