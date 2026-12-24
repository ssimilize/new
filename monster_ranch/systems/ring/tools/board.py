"""A sheet of all signs of the ring, large and as small as on a phone, without a browser and without the queue.

    python systems/ring/tools/board.py [part of a name]      writes build/shots/ring_signs.png
"""
import subprocess, sys
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[3]
data, out = ROOT / "build/ring_signs.txt", ROOT / "build/shots/ring_signs.png"
subprocess.run(["lune", "run", "systems/ring/tools/board", str(data), *sys.argv[1:2]], cwd=ROOT, check=True)
signs, now = {}, None
for line in data.read_text().splitlines():
    if line.startswith("@ "):
        now = signs.setdefault(line[2:], [])
    else:
        x, y, z, c = line.split()
        now.append((float(x), float(y), float(z), int(c)))
CELL, COLS, TWICE = 250, 8, 2
rows = -(-len(signs) // COLS)
sheet = Image.new("RGB", (CELL * COLS * TWICE, (CELL + 16) * rows * TWICE), (120, 190, 240))
pen = ImageDraw.Draw(sheet)
for i, (name, points) in enumerate(signs.items()):
    ox, oy = (i % COLS) * CELL * TWICE, (i // COLS) * (CELL + 16) * TWICE
    if (i // COLS + i % COLS) % 2:
        pen.rectangle([ox, oy, ox + CELL * TWICE, oy + (CELL + 16) * TWICE], fill=(104, 178, 92))
    flat = name == "crack"
    loop = name == "loop"
    seen = [(x, -z if flat else (y * 0.94 - z * 0.34 if loop else y), y if flat else z, c) for x, y, z, c in points]
    xs, ys = [p[0] for p in seen], [p[1] for p in seen]
    big = max(max(xs) - min(xs), max(ys) - min(ys)) / 0.92
    def place(p, k, ax, ay):
        return ax + (p[0] - (max(xs) + min(xs)) / 2) * k, ay - (p[1] - (max(ys) + min(ys)) / 2) * k
    faces = sorted((seen[j : j + 3] for j in range(0, len(seen), 3)), key=lambda t: sum(p[2] for p in t))
    for k, ax, ay in ((CELL * TWICE / big, ox + CELL * TWICE / 2, oy + CELL * TWICE / 2),):
        for t in faces:
            c = t[0][3]
            if len({p[3] for p in t}) > 1:
                c = sum((sum(p[3] >> s & 255 for p in t) // 3) << s for s in (16, 8, 0))
            pen.polygon([place(p, k, ax, ay) for p in t], fill=(c >> 16, c >> 8 & 255, c & 255))
    pen.text((ox + 8, oy + CELL * TWICE + 8), name, fill=(20, 16, 40), font_size=22)
sheet = sheet.resize((CELL * COLS, (CELL + 16) * rows), Image.LANCZOS)
out.parent.mkdir(parents=True, exist_ok=True)
sheet.save(out)
print(out, len(signs))
