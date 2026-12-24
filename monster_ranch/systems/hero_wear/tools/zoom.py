"""Places of a picture, large, side by side: to see edges and gaps before a player does.

  python systems/hero_wear/tools/zoom.py build/shots/hw_surge_wear.png 60,560 1210,560 60,330      build/tailor/zoom_hw_surge_wear.png
  python systems/hero_wear/tools/zoom.py build/shots/hw_surge_poses.png 130,560,130 ...            x, y and the size of the square
"""
import sys
from pathlib import Path

from PIL import Image

BIG, ROW = 498, 3

picture = Image.open(sys.argv[1]).convert("RGB")
places = [[int(v) for v in one.split(",")] for one in sys.argv[2:]]
out = Image.new("RGB", (ROW * (BIG + 2), -(-len(places) // ROW) * (BIG + 2)), (0, 0, 0))
for i, (x, y, *size) in enumerate(places):
    wide = size[0] if size else 240
    part = picture.crop((x, y, x + wide, y + wide)).resize((BIG, BIG), Image.NEAREST)
    out.paste(part, (i % ROW * (BIG + 2), i // ROW * (BIG + 2)))
name = f"build/tailor/zoom_{Path(sys.argv[1]).stem}.png"
out.save(name)
print(name)
