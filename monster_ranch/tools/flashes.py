"""Counts how often a series of pictures flashes: python tools/flashes.py <folder> <pictures a second>

The rule (that of the web, WCAG 2.3.1): a flash is a pair of opposite changes of brightness of a tenth or more, the darker
one below 0.8, over at least a quarter of the picture at the same time; at most three within a second. The pictures are those of
a `flash` scene (systems/world_neon/preview/flash.scene.luau), one after the other. Prints the worst second.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image

STEP, DARK, PART, SAME = 0.1, 0.8, 0.25, 0.1


def light(path):
    a = np.asarray(Image.open(path).convert("RGB").resize((64, 36), Image.BOX), float) / 255
    a = np.where(a <= 0.03928, a / 12.92, ((a + 0.055) / 1.055) ** 2.4)
    return a @ [0.2126, 0.7152, 0.0722]


def main():
    files = sorted(p for p in Path(sys.argv[1]).glob("*.png") if "strip" not in p.name)
    rate = float(sys.argv[2])
    frames = [light(p) for p in files]
    low, high, up = frames[0].copy(), frames[0].copy(), np.zeros(frames[0].shape)
    turns = []  # per picture: share of it that has just turned brighter, and darker
    for f in frames[1:]:
        low, high = np.minimum(low, f), np.maximum(high, f)
        rise = (f - low >= STEP) & (low < DARK) & (up <= 0)
        fall = (high - f >= STEP) & (f < DARK) & (up >= 0)
        up[rise], up[fall] = 1, -1
        low, high = np.where(rise | (up > 0) & (f > high - 1e-9), f, low), np.where(fall | (up < 0) & (f < low + 1e-9), f, high)
        turns.append((rise.mean(), fall.mean()))
    wide, events = max(1, round(SAME * rate)), []
    for i in range(len(turns)):
        for k, name in enumerate(("brighter", "darker")):
            if sum(t[k] for t in turns[max(0, i - wide + 1): i + 1]) >= PART and (not events or events[-1][1] != name):
                events.append(((i + 1) / rate, name))
    worst = max((sum(1 for t, _ in events if a <= t < a + 1) for a, _ in events), default=0) / 2
    print(f"{len(frames)} pictures, {len(events)} large changes: " + ", ".join(f"{n} {t:.2f}" for t, n in events))
    print(f"worst second: {worst:g} flashes, {'fine' if worst <= 3 else 'TOO MANY'}")
    sys.exit(worst > 3)


main()
