"""strip.py <out> <tag> ...: one line for each look: standing from the front, the side and behind, then gliding, the stroke and
the dive by day and the stroke by night. The tags are the names see.sh gave its pictures in build/shots (hw_<tag>_sheet.png and
hw_<tag>_flight.png). Open the result with tools/look.py."""
import sys
from PIL import Image

out, tags = sys.argv[1], sys.argv[2:]
C = 300
board = Image.new("RGB", (C * 7, C * len(tags)), (255, 255, 255))
for r, tag in enumerate(tags):
    sheet = Image.open(f"build/shots/hw_{tag}_sheet.png").convert("RGB")
    w = sheet.width // 4
    cells = [sheet.crop((k * w, 0, (k + 1) * w, sheet.height)) for k in (0, 2, 3)]
    sky = Image.open(f"build/shots/hw_{tag}_flight.png").convert("RGB")
    a, b = sky.width // 3, sky.height // 3
    cells += [sky.crop((x * a, y * b, (x + 1) * a, (y + 1) * b)) for x, y in ((0, 0), (1, 0), (2, 0), (1, 1))]
    for k, cell in enumerate(cells):
        s = C / max(cell.width, cell.height)
        small = cell.resize((round(cell.width * s), round(cell.height * s)), Image.LANCZOS)
        board.paste(small, (k * C + (C - small.width) // 2, r * C + (C - small.height) // 2))
board.save(f"build/shots/{out}.png")
