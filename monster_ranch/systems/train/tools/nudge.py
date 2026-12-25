"""Pushes the rails as they lie away from what he touches (touch.py), and leaves them where nothing is wrong.
	python systems/train/tools/touch.py      then      python systems/train/tools/nudge.py [toon ...]"""
import json, re, sys
import numpy as np
import route
from route import HALF, N, SPACE, STEP, even, radii

AIR = 8.0  # from the middle of the rails to anything solid
MID = json.load(open("build/labs/train/middle.json"))
solid = json.load(open("build/labs/train/solid.json"))
ROUND = {"jelly": [(292, 140, 17)]}  # the tip of Pancake's tail, which wags
text = open("systems/train/src/shared/Rails.luau", encoding="utf-8").read()


def old(land):
    body = re.search(r"\t%s = \{ -- \d+\n(.*?)\n\t\}," % land, text, re.S)[1]
    return np.array([[float(a) for a in m] for m in re.findall(r"\{ ([-\d.e]+), ([-\d.e]+), ([-\d.e]+) \}", body)])


out = {}
for land in [a for a in sys.argv[1:] if a[0] != "-"] or ["toon", "plush", "jelly"]:
    d = json.load(open(f"build/labs/train_{land}.png.json", encoding="utf-8"))
    was = old(land); P = even(was[:, [0, 2]], 5)[0]; first = P.copy()
    pts = np.array(solid.get(land, []), float).reshape(-1, 2) - MID[land]
    hold = [(x, z, r) for x, z, r, w in route.circles(land, d) if w.split()[0] in ("home", "bed", "hill")]
    hold += [(t["x"], t["z"], 10) for t in d["tasks"]]
    hold += ROUND.get(land, [])
    C = np.array([(x, z, AIR) for x, z in pts] + [(x, z, r + 8) for x, z, r in hold])
    for k in range(4000):
        far = np.hypot(P[:, None, 0] - C[None, :, 0], P[:, None, 1] - C[None, :, 1]) + 1e-6
        deep = np.maximum(0, C[None, :, 2] - far); i = deep.argmax(1); j = np.arange(len(P))
        if deep.max() < 0.05: break
        push = (P - C[i, :2]) / far[j, i][:, None] * deep[j, i][:, None]
        # spread like a bump over about 45 studs to both sides: no kink
        w = np.exp(-0.5 * (np.arange(-40, 41) / 17) ** 2); s = sum(np.roll(push, m, 0) * v for m, v in zip(range(-40, 41), w)); s *= 0.25
        P = P + s
    now, long = even(P, SPACE)
    for _ in range(12):  # a corner that is too tight gives a little
        tight = radii(now) < 33; now = now + 0.06 * tight[:, None] * (np.roll(now, 1, 0) + np.roll(now, -1, 0) - 2 * now)
    ix = np.clip(((now + HALF) / STEP).round().astype(int), 0, N - 1)
    H = np.array(d["h"], float).reshape(N, N); h = np.maximum(H[ix[:, 1], ix[:, 0]], 0); y = h.copy()
    for _ in range(12):
        y = np.maximum(h, 0.25 * np.roll(y, 1) + 0.5 * y + 0.25 * np.roll(y, -1)); y = np.maximum(y, np.maximum(np.roll(y, 1), np.roll(y, -1)) - SPACE / 4.2)
    R = radii(now)
    aside = np.hypot(P[:, None, 0] - first[None, :, 0], P[:, None, 1] - first[None, :, 1]).min(1)
    print(land, "rounds", k, "left", round(float(deep.max()), 1), "aside at most", round(float(aside.max()), 1), "at", P[aside.argmax()].round(), "tightest", R.min().round(), "before", radii(was[:, [0, 2]]).min().round(), "points", len(now), "steep", round(float(abs(np.roll(y, 1) - y).max() / SPACE), 2))
    out[land] = [[round(float(a), 1), round(float(b), 1), round(float(c), 1)] for (a, c), b in zip(now, y)]
if "--dry" not in sys.argv: route.write(out)
