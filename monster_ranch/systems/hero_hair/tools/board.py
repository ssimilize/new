"""One picture for the judge: sheet above, model below, a row for each set.  python systems/hero_hair/tools/board.py <out> <set> ..."""
import subprocess, sys, re
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from PIL import Image

out, sets = sys.argv[1], sys.argv[2:]


def one(name):
    r = subprocess.run([sys.executable, "systems/hero_hair/tools/beside.py", name], capture_output=True, text=True)
    return Image.open(re.findall(r"\S+\.jpg", r.stdout)[-1]).convert("RGB")


with ThreadPoolExecutor(3) as pool:
    pics = [p.crop((0, 0, p.width, int(p.height * 2 / 3))) for p in pool.map(one, sets)]
wide = 1400
pics = [p.resize((wide, p.height * wide // p.width), Image.LANCZOS) for p in pics]
board = Image.new("RGB", (wide, sum(p.height + 8 for p in pics)), (255, 255, 255))
y = 0
for p in pics:
    board.paste(p, (0, y))
    y += p.height + 8
path = Path("systems/hero_hair/preview") / f"{out}.jpg"
board.save(path, quality=82)
print(path.resolve(), path.stat().st_size // 1024, "KB")
