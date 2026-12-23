"""The drawn sheet above, the model below, at the same height: what counts.

  python systems/hero_wings/tools/beside.py surge [picture = build/shots/hw_sheet.png] [out]
"""
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[3]
name = sys.argv[1]
model = Image.open(ROOT / (sys.argv[2] if len(sys.argv) > 2 else "build/shots/hw_sheet.png")).convert("RGB")
drawn = next(p for p in [ROOT / f"art/hero/sets/{name}.jpg", ROOT / f"art/hero/{name}.jpg"] if p.exists())
top = Image.open(drawn).convert("RGB")
top = top.resize((model.width, round(top.height * model.width / top.width)), Image.LANCZOS)
sheet = Image.new("RGB", (model.width, top.height + model.height))
sheet.paste(top, (0, 0))
sheet.paste(model, (0, top.height))
out = ROOT / "build/shots" / f"{sys.argv[3] if len(sys.argv) > 3 else 'hw_beside_' + name.replace('/', '_')}.png"
sheet.save(out)
print(out.relative_to(ROOT).as_posix(), sheet.size)
