"""The stills of labs/hollow/bed.luau: every pose from the front and from the side."""
import json, sys, os
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from view import Scene, paste

data = json.load(open(sys.argv[1]))
only = sys.argv[3].split(",") if len(sys.argv) > 3 else None  # poses, else all
pics = []
for pose in data[".poses"]:
    if only and pose["name"] not in only:
        continue
    for eye in ((90, 60, 330), (300, 50, 130)):
        s = Scene(data)
        for one in pose["list"]:
            m = np.array(one["at"][3:], float).reshape(3, 3)
            s.put(one["name"], one["at"][:3], m * one["scale"], 1.0)
        pics.append(s.shot(eye, (0, 45, 40), 46, [((-300, 420, 360), (1.5, 1.4, 1.25), 1500)], (0.6, 0.6, 0.7), 560, 380, (0.55, 0.75, 0.9)))
paste(pics, 2, sys.argv[2])
print([p["name"] for p in data[".poses"]])
