"""Lays the drawn sheet above the model, view by view, at the same size.

  python systems/hero_wear/tools/beside.py surge [model|game] [low high]      build/tailor/surge/beside.png; low, high: studs to look at
  python systems/hero_wear/tools/beside.py surge build/shots/hw_surge_wear.png      build/tailor/surge/worn_hw_surge_wear.png: as the game draws it
"""
import json
import sys
from pathlib import Path

import cv2
import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import cells as C  # noqa: E402

STEP = 0.004


def worn(name, shot):
    """The clothes as the game's own renderer draws them (hero_wings/tools/back.luau, view wear), under the sheet."""
    home = C.GAME / "build/tailor" / name
    views = json.loads((home / "cells.json").read_text(encoding="utf8"))
    big = C.original(name)
    big = cv2.resize(big, None, fx=C.SCALE, fy=C.SCALE, interpolation=cv2.INTER_CUBIC)
    top = []
    for v in views:
        s = v["studs"] * 1.089  # the drawn figure is smaller than she is (tools/pattern.py)
        one = big[:, int(v["x0"]) : int(v["x1"])]
        pad = int(1.12 / s)
        one = cv2.copyMakeBorder(one, 0, 0, pad, pad, cv2.BORDER_REPLICATE)
        a, d = int(v["middle"] - 1.1156 / s) + pad, int(v["ground"])
        top.append(cv2.resize(one[max(int(d - 3.4 / s), 0) : d, a : a + int(2.2312 / s)], (525, 800), interpolation=cv2.INTER_AREA))
    low = cv2.imread(str(shot))[:800, :2100]
    cv2.imwrite(str(home / f"worn_{Path(shot).stem}.png"), np.vstack([np.hstack(top), low]))


def main(name, low=0.0, high=3.2, kind="model", tag=""):
    home = C.GAME / "build/tailor" / name
    views = json.loads((home / "cells.json").read_text(encoding="utf8"))
    big = C.original(name)
    big = cv2.resize(big, None, fx=C.SCALE, fy=C.SCALE, interpolation=cv2.INTER_CUBIC)
    top, bottom = [], []
    for v in views:
        s = v["studs"]
        one = big[:, int(v["x0"]) : int(v["x1"])]
        half = 1.05 if v["view"] != "side" else 0.95
        a, b = int(v["middle"] - half / s), int(v["middle"] + half / s)
        c, d = int(v["ground"] - high / s), int(v["ground"] - low / s)
        size = (int(2 * half / STEP), int((high - low) / STEP))
        top.append(cv2.resize(one[max(c, 0) : d, a:b], size, interpolation=cv2.INTER_AREA))
        m = cv2.imread(str(home / f"{kind}_{v['view']}{tag}.png"), cv2.IMREAD_UNCHANGED).astype(np.float32)
        a4 = m[..., 3:] / 255
        m = (m[..., :3] * a4 + 221 * (1 - a4)).astype(np.uint8)
        k = 0.005
        x, y = v["middle"] * s / k, v["ground"] * s / k
        m = m[max(int(y - high / k), 0) : int(y - low / k), int(x - half / k) : int(x + half / k)]
        bottom.append(cv2.resize(m, size, interpolation=cv2.INTER_CUBIC))
    cv2.imwrite(str(home / f"beside{tag}.png"), np.vstack([np.hstack(top), np.hstack(bottom)]))
    photos = [home / f"photo_{i}{tag}.png" for i in range(4)]
    if all(p.exists() for p in photos):
        cv2.imwrite(str(home / f"photo{tag}.png"), np.hstack([cv2.imread(str(p)) for p in photos]))


if __name__ == "__main__":
    a = sys.argv
    if len(a) > 2 and a[2].endswith(".png"):
        worn(a[1], a[2])
        sys.exit()
    main(a[1], *(float(x) for x in a[3:5]), kind=a[2] if len(a) > 2 else "model")
