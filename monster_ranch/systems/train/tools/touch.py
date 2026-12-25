"""Does he drive through anything? Every shape that stands beside the rails in the real game, against the room he needs.
	SCENE=sweep lune run scripts/runtime/worker -- systems/train/tools/dry.spec.luau      then      python systems/train/tools/touch.py
Prints what comes nearer to the middle of the rails than half his width, between knee and roof. Trees and the like bend away (Rolling)."""
import json, re, subprocess
from pathlib import Path
import numpy as np
D = Path("build/labs/train"); WIDE, LOW, HIGH = 6.5, 3.0, 22.0
subprocess.run(["lune", "run", "systems/train/tools/kit", "--", str(D / "dry/sweep"), str(D / "kit.json")], check=True, capture_output=True)
kit = json.loads((D / "kit.json").read_text())
# What bends under his wheels, what walks about, and what the grass strews as large as a thumb.
SOFT = re.compile(r"/(tuft|tiny|near_|flowers|dais|mark_|bit_|decor_pin|egg|cherry|burble_)|wild/|folk/|/folk_|baron")
ROUND = {"jelly/pancake_tail"}  # as one circle in nudge.py: his rails lie across its tip
found, solid = {}, {}
for f in sorted((D / "dry/sweep").glob("*.json")):
    land = f.stem.split()[0]; v = json.loads(f.read_text())
    W = np.array(v["way"])
    for name, at, scale, _, form in v["things"]:
        if name not in kit or name.startswith(("train/", "zz/")): continue
        o = np.array(at[:3]); key = (land, name, round(o[0]), round(o[2]))
        if key in found or np.hypot(W[:, 0] - o[0], W[:, 2] - o[2]).min() > 140: continue
        R = np.array(at[3:]).reshape(3, 3); found[key] = None
        for p in kit[name]:
            P = np.array([p["x"], p["y"], p["z"]]).T; F = np.array(p["f"]).reshape(-1, 3) - 1
            P = np.concatenate([P, P[F].mean(1), (P[F[:, 0]] + P[F[:, 1]]) / 2, (P[F[:, 1]] + P[F[:, 2]]) / 2]) * scale * np.array(form) @ R.T + o
            near = np.hypot(P[:, 0] - o[0], P[:, 2] - o[2]).max() + WIDE
            w = W[np.hypot(W[:, 0] - o[0], W[:, 2] - o[2]) < near + 3]
            if not len(w): continue
            d = np.hypot(P[:, None, 0] - w[None, :, 0], P[:, None, 2] - w[None, :, 2]); j = d.argmin(1); up = P[:, 1] - w[j, 1]
            if not SOFT.search(name) and name not in ROUND:
                low = P[(up > LOW) & (up < HIGH) & (d.min(1) < 45)]
                if len(low): solid.setdefault(land, set()).update((int(round(a / 2)) * 2, int(round(b / 2)) * 2) for a, b in low[:, [0, 2]])
            hit = (up > LOW) & (up < HIGH); m = d.min(1)[hit].min() if hit.any() else 99
            if m < WIDE and (found[key] is None or m < found[key]): found[key] = m
rows = sorted((round(float(m), 1), *k) for k, m in found.items() if m is not None)
print(len(found), "things beside the rails,", len(rows), "in his way")
for r in rows:
    if not SOFT.search(r[2]): print(*r)
(D / "solid.json").write_text(json.dumps({k: sorted(v) for k, v in solid.items()}))
