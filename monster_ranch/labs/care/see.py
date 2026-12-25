"""The things of care from the front, from the side above and from below, drawn on the processor (labs/hollow/view.py).

    lune run labs/hollow/dump Care care/ build/care.json
    python labs/care/see.py [name,name] [out.jpg]
"""
import json, os, sys
import numpy as np
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "hollow"))
import view

view.AA = 2
data = json.load(open("build/care.json"))
names = sys.argv[1].split(",") if len(sys.argv) > 1 and sys.argv[1] else [n for n in sorted(data) if n[0] != "."]
pics = []
for n in names:
    s = view.Scene(data)
    s.put(n)
    p = np.concatenate([x[0].reshape(-1, 3) for x in s.parts + s.late])
    lo, hi = p.min(0), p.max(0)
    mid, size = (lo + hi) / 2, np.linalg.norm(hi - lo)
    light = [(mid + np.array([-1, 1.4, 1.2]) * size, (1.5, 1.4, 1.25), size * 5), (mid + np.array([0.6, -1.4, 0.8]) * size, (0.7, 0.7, 0.8), size * 5)]
    for way in ((0.1, 0.2, 1.0), (0.6, 0.62, 0.9), (0.0, -1.0, 0.25)):
        pics.append(s.shot(mid + np.array(way) / np.linalg.norm(way) * size * 1.45, mid, 36, light, (0.6, 0.6, 0.7), 300, 300, (0.55, 0.75, 0.9)))
view.paste(pics, 6, sys.argv[2] if len(sys.argv) > 2 else "build/shots/care_sheet.jpg")
