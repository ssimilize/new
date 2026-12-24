"""One picture instead of three: what `see.sh <look> sheet flight poses` drew, under each other: drawing, model, flight, poses.

  python systems/hero_wear/tools/strip.py <look> [parts: drawing model flight poses far wear] [--wide 1500] [--out name]

`<look>` as given to see.sh. Prints the path of one small JPG in build/tailor/strips/.
"""
import sys
from pathlib import Path

import cv2
import numpy as np

GAME = Path(__file__).resolve().parents[3]


def option(words, name, usual):
    if name in words:
        i = words.index(name)
        value = words[i + 1]
        del words[i : i + 2]
        return value
    return usual


words = sys.argv[1:]
wide, out = int(option(words, "--wide", "1500")), option(words, "--out", "")
look, parts = words[0], words[1:] or ["drawing", "model", "flight", "poses"]
tag = "".join(c if c.isalnum() else "_" for c in look.lower())
rows = []
for part in parts:
    view = {"drawing": "beside", "model": "beside"}.get(part, part)
    path = GAME / f"build/shots/hw_{tag}_{view}.png"
    if not path.exists():
        print("missing:", path.name)
        continue
    im = cv2.imread(str(path))
    if part == "drawing":
        im = im[: im.shape[0] // 2]
    elif part == "model":
        im = im[im.shape[0] // 2 :]
    elif part == "flight":
        im = im[: im.shape[0] // 3]  # by day; the other two rows are the same hero before another sky
    high = round(im.shape[0] * wide / im.shape[1])
    rows.append(cv2.resize(im, (wide, high), interpolation=cv2.INTER_AREA))
folder = GAME / "build/tailor/strips"
folder.mkdir(parents=True, exist_ok=True)
path = folder / f"{out or tag}.jpg"
cv2.imwrite(str(path), np.vstack(rows), [cv2.IMWRITE_JPEG_QUALITY, 84])
print(path)
