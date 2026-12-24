"""Cuts what scenes/all.luau took into sheets: python labs/ring/sheet.py <part> [columns] [width of a picture] [out.jpg] [from-to]

parts: pairs pops clashes ties ideas hills; a kind of small JPG under 400 KB. RING_TREE as for film.py.
"""
import os
import sys

from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.environ.get("RING_TREE") or os.path.dirname(os.path.dirname(HERE))
PARTS = {"pairs": (1, 16), "pops": (17, 40), "clashes": (41, 76), "ties": (77, 100), "ideas": (101, 104), "hills": (105, 122)}
part = sys.argv[1]
columns = int(sys.argv[2]) if len(sys.argv) > 2 else 4
wide = int(sys.argv[3]) if len(sys.argv) > 3 else 568
out = sys.argv[4] if len(sys.argv) > 4 else os.path.join(ROOT, "build", f"ring_{part}.jpg")
first, last = PARTS[part]
if len(sys.argv) > 5:
    a, b = map(int, sys.argv[5].split("-"))
    first, last = first + a - 1, first + b - 1
name = lambda i: os.path.join(ROOT, "build/shots/all", f"all-{i:02}.png")
images = [Image.open(name(i)).convert("RGB") for i in range(first, last + 1)]
tall = round(images[0].height * wide / images[0].width)
rows = (len(images) + columns - 1) // columns
sheet = Image.new("RGB", (columns * (wide + 4) - 4, rows * (tall + 4) - 4), (24, 24, 30))
for i, image in enumerate(images):
    sheet.paste(image.resize((wide, tall), Image.LANCZOS), (i % columns * (wide + 4), i // columns * (tall + 4)))
for quality in range(88, 20, -6):
    sheet.save(out, quality=quality, optimize=True)
    if os.path.getsize(out) < 400_000:
        break
print(os.path.abspath(out), sheet.size, os.path.getsize(out) // 1024, "KB")
