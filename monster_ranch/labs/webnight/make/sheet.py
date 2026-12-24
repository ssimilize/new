"""python labs/webnight/make/sheet.py <pattern> [columns] [width of one]     pictures of play.mjs beside each other -> %TEMP%/webnight/sheet.jpg"""
import sys, tempfile
from pathlib import Path
from PIL import Image, ImageDraw
play = Path(tempfile.gettempdir()) / "webnight/play"
files = sorted(play.glob(sys.argv[1])); cols = int(sys.argv[2]) if len(sys.argv) > 2 else 3; wide = int(sys.argv[3]) if len(sys.argv) > 3 else 568
ims = [Image.open(f).convert("RGB") for f in files]; ims = [i.resize((wide, round(i.height * wide / i.width)), Image.LANCZOS) for i in ims]
high = max(i.height for i in ims); out = Image.new("RGB", (cols * (wide + 4), -(-len(ims) // cols) * (high + 4)), "white")
for n, (i, f) in enumerate(zip(ims, files)):
    out.paste(i, (n % cols * (wide + 4), n // cols * (high + 4))); ImageDraw.Draw(out).text((n % cols * (wide + 4) + 60, n // cols * (high + 4) + 2), f.stem, fill="white")
out.save(play.parent / "sheet.jpg", quality=90); print(len(files), out.size)
