"""python labs/warm/view.py build/warm.json build/shots/warm.jpg [name,name]    draws what labs/warm/see.luau wrote"""
import json, os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "hollow"))
import numpy as np
import view

data = json.load(open(sys.argv[1]))
only = sys.argv[3].split(",") if len(sys.argv) > 3 else None
W, H = (900, 760) if only else (640, 600)
view.AA = 2
pics = []
for pose in data[".poses"]:
    if only and pose["name"] not in only:
        continue
    s = view.Scene(data)
    for one in pose["list"]:
        m = np.array(one["at"][3:], float).reshape(3, 3)
        before = len(s.parts)
        s.put(one["name"], one["at"][:3], m @ np.diag(np.array(one["scale"], float)), 1.0)
        tint = np.array(one["colour"], float) ** 1.6
        for i in range(before, len(s.parts)):
            p = s.parts[i]
            s.parts[i] = (p[0], p[1], p[2] * tint, *p[3:])
    eye = pose["eye"]
    light = [((-300, 520, 420), (1.45, 1.38, 1.25), 1700)]
    pics.append(s.shot(eye, pose["to"], pose["fov"], light, (0.66, 0.66, 0.78), W, H, (0.52, 0.74, 0.52)))
view.paste(pics, min(3, len(pics)), sys.argv[2])
