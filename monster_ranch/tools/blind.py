"""Blind seconds of a film: one plain colour fills more than half of the picture (design/wild/CAMERA.md).

    python tools/blind.py previews/film/bus2_ride_1.mp4 [...]     four pictures a second; prints seconds and where they are
"""
import subprocess, sys
import numpy as np

W, H, FPS = 96, 54, 4


def blind(path):
    raw = subprocess.run(
        ["ffmpeg", "-v", "error", "-i", path, "-vf", f"fps={FPS},scale={W}:{H}:flags=area", "-f", "rawvideo", "-pix_fmt", "rgb24", "-"],
        capture_output=True, check=True).stdout
    films = np.frombuffer(raw, np.uint8).reshape(-1, H, W, 3).astype(np.int16)
    found = []
    for i, pic in enumerate(films):
        # a plain surface: hardly any change from one point to the next, and near the commonest colour
        flat = pic.reshape(-1, 3)
        keys = (flat // 24) @ np.array([1, 16, 256])
        common = np.median(flat[keys == np.bincount(keys).argmax()], axis=0)
        near = (np.abs(flat - common).max(axis=1) < 26).mean()
        if near > 0.55:
            found.append(i / FPS)
    return found, len(films) / FPS


for path in sys.argv[1:]:
    found, length = blind(path)
    spans = []
    for t in found:
        if spans and t - spans[-1][1] <= 0.5:
            spans[-1][1] = t
        else:
            spans.append([t, t])
    print(f"{path}: {len(found) / FPS:.1f} of {length:.0f} s blind  " + ", ".join(f"{a:.1f}-{b:.1f}" for a, b in spans))
