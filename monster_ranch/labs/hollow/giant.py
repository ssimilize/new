"""The stills of labs/hollow/giant.luau, in the light of the evening: python labs/hollow/giant.py build/giant.json out.jpg [columns] [wide]"""
import json
import sys

import numpy as np
from PIL import Image

import view

data = json.load(open(sys.argv[1]))
out = sys.argv[2]
cols = int(sys.argv[3]) if len(sys.argv) > 3 else 3
W = int(sys.argv[4]) if len(sys.argv) > 4 else 640
H = W * 9 // 16
view.AA = 2
pics = []
for pose in data[".poses"]:
    v = pose["view"]
    s = view.Scene(data)
    if v.get("sky") != "far":
        s.put("meadow", (0, -0.05, 0))
    for one in pose["list"]:
        m = np.array(one["at"][3:], float).reshape(3, 3)
        s.put(one["name"], one["at"][:3], m @ np.diag(np.array(one["scale"], float)), 1.0)
    for one in s.parts + s.late:  # things that were stretched have long normals
        n = one[1]
        n /= np.linalg.norm(n, axis=2, keepdims=True) + 1e-9
    # The sun stands low behind him and to the side, as at 18:24; warm light, blue shade.
    sun = ((-900, 700, 700), (1.5, 1.05, 0.8), 6000) if v.get("sky") != "far" else ((-900, 260, -1500), (0.5, 0.25, 0.2), 9000)
    amb = (0.62, 0.56, 0.72) if v.get("sky") != "far" else (0.34, 0.25, 0.42)
    pic = s.shot(v["eye"], v["to"], v["fov"], [sun], amb, W, H, (0.01, 0.99, 0.01))
    # A sky from red to violet behind everything.
    a = np.asarray(pic, float)
    t = np.linspace(0, 1, H)[:, None, None]
    sky = (np.array([96, 88, 170]) * (1 - t) + np.array([255, 150, 92]) * t) * np.ones((H, W, 1))
    key = np.clip((a[..., 1:2] - np.maximum(a[..., 0:1], a[..., 2:3]) - 90) / 100, 0, 1)
    pics.append(Image.fromarray((a * (1 - key) + sky * key).astype(np.uint8)))
view.paste(pics, cols, out)
