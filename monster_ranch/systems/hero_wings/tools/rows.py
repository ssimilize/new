"""rows.py <out> <width> <picture without .png in build/shots> ...: lays pictures under each other, all as wide as <width>.
For a quick look at many: `far` of five sets, one piece in gold and neon. Open the result with tools/look.py."""
import sys
from PIL import Image

out, width = sys.argv[1], int(sys.argv[2])
rows = []
for name in sys.argv[3:]:
    cut = None
    if ":" in name:  # name:0.5-1 = only this part of its width
        name, cut = name.split(":")
    im = Image.open(f"build/shots/{name}.png").convert("RGB")
    if cut:
        a, b = (float(n) for n in cut.split("-"))
        im = im.crop((int(im.width * a), 0, int(im.width * b), im.height))
    rows.append(im.resize((width, round(im.height * width / im.width)), Image.LANCZOS))
board = Image.new("RGB", (width, sum(r.height for r in rows)))
y = 0
for r in rows:
    board.paste(r, (0, y))
    y += r.height
board.save(f"build/shots/{out}.png")
