"""What outlines.py made of the monsters beside the pictures it had: build/hud_faces.png.   python labs/hud/faces.py [line ...]"""
import re, sys
from pathlib import Path
import numpy as np
from PIL import Image
sys.path.insert(0, str(Path(__file__).parent))
import outlines as o

lines = sys.argv[1:] or sorted(p.stem for p in o.OUT.glob("*.luau"))
rows = []
for line in lines:
    row = []
    for stage in range(1, 5):
        raw = o.work / f"{line}_{stage}.raw"
        if not raw.is_file():
            continue
        im = np.frombuffer(raw.read_bytes(), np.uint8).reshape(256, 256, 4)
        colours, cells = o.form(im, o.eyes_of(line, stage))
        out, i = [], 0
        while i < len(cells):
            out += [ord(cells[i]) - 48] * (o.CODE.index(cells[i + 1]) + 1)
            i += 2
        table = np.vstack([[70, 120, 80], colours]).astype(np.uint8)
        cut = Image.fromarray(table[np.array(out).reshape(o.SIDE, o.SIDE)]).resize((192, 192), Image.BICUBIC)
        ground = Image.new("RGBA", (256, 256), (70, 120, 80, 255))
        a = im.copy(); a[..., 3] = np.where(a[..., 3] > 0, 255, 0)
        ground.alpha_composite(Image.fromarray(a))
        row += [ground.convert("RGB").resize((192, 192)), cut]
    if row:
        rows.append(row)
wide = max(map(len, rows))
sheet = Image.new("RGB", (wide * 192, len(rows) * 192))
for y, row in enumerate(rows):
    for x, im in enumerate(row):
        sheet.paste(im, (x * 192, y * 192))
sheet.save(Path(__file__).resolve().parents[2] / "build/hud_faces.png")
