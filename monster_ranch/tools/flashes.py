"""Counts how often a series of pictures flashes: python tools/flashes.py <folder> <pictures a second>     (--test: itself)

The rule (WCAG 2.3.1): a flash is a pair of opposite changes of brightness of a tenth or more, the darker side below 0.8.
No quarter of the picture may flash more than three times within a second. Two numbers, both must be 3 or less:
  spots    how often the same spot of the picture flashes in its worst second; the number that a quarter of all spots reach
  picture  how often the whole picture turns brighter and darker: more than a quarter of it, not counting what turns the other way
The pictures are those of a `flash` scene (systems/world_neon/preview/flash.scene.luau), one after the other.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image

STEP, DARK, PART = 0.1, 0.8, 0.25


def light(path):
    a = np.asarray(Image.open(path).convert("RGB").resize((64, 36), Image.BOX), float) / 255
    a = np.where(a <= 0.03928, a / 12.92, ((a + 0.055) / 1.055) ** 2.4)
    return a @ [0.2126, 0.7152, 0.0722]


def turns(frames):
    """For every picture: which spots have just turned brighter (1) or darker (-1), each change of STEP counted once."""
    way, last, out = np.zeros(frames[0].shape), frames[0].copy(), []
    for f in frames[1:]:
        # `last` = the extreme since the last turn; while it goes on the same way the extreme moves along.
        last = np.where(way > 0, np.maximum(last, f), np.where(way < 0, np.minimum(last, f), last))
        rise = (way <= 0) & (f - last >= STEP) & (last < DARK)
        fall = (way >= 0) & (last - f >= STEP) & (f < DARK)
        out.append(rise * 1 - fall * 1)
        way = np.where(rise, 1, np.where(fall, -1, way))
        last = np.where(rise | fall, f, last)
    return out


def count(frames, rate):
    changes, second = turns(frames), max(1, round(rate))
    all_ = np.abs(np.array(changes))
    spots = 0
    for i in range(max(1, len(all_) - second + 1)):
        flashes = all_[i:i + second].sum(axis=0) // 2
        spots = max(spots, float(np.quantile(flashes, 1 - PART, method="lower")))
    events = []
    for i in range(len(changes)):
        net = sum(c.mean() for c in changes[max(0, i - 1): i + 1])
        if abs(net) >= PART and (not events or np.sign(net) != events[-1][1]):
            events.append((i, np.sign(net)))
    picture = max((sum(1 for i, _ in events if a <= i < a + second) for a, _ in events), default=0) / 2
    return spots, picture


def test():
    base = np.full((36, 64), 0.2)
    def film(hertz, share):
        out = []
        for i in range(45):
            f = base.copy()
            if int(i / 15 * hertz * 2 + 1e-6) % 2:
                f[:, : int(64 * share)] = 0.7
            out.append(f)
        return out
    for hertz, share, want in ((2, 1, 2), (3, 1, 3), (5, 1, 5), (5, 0.3, 5), (5, 0.2, 0), (0, 1, 0)):
        spots, picture = count(film(hertz, share), 15)
        ok = abs(spots - want) <= 0.5 and abs(picture - want) <= 0.5
        print(f"{hertz} a second over {share:.0%}: spots {spots:g}, picture {picture:g}, {'ok' if ok else 'WRONG'}")


if sys.argv[1] == "--test":
    test()
else:
    files = sorted(p for p in Path(sys.argv[1]).glob("*.png") if "strip" not in p.name)
    spots, picture = count([light(p) for p in files], float(sys.argv[2]))
    fine = max(spots, picture) <= 3
    print(f"{len(files)} pictures: spots {spots:g}, picture {picture:g} flashes in the worst second, {'fine' if fine else 'TOO MANY'}")
    sys.exit(not fine)
