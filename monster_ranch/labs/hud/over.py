"""The hud over pictures of the real world: shoots systems/hud/preview/hud_play over black and over white (labs/hud/dry.py), so its edges
and shadows are exact, and lays it over labs/wildpics/out -> build/hud_<size>_<n>.png

    python labs/hud/over.py [--again] 568x320 [1280x720 ...]      --again: lay the last shots over the pictures once more
"""
import subprocess, sys
from pathlib import Path
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
WORLDS = ["the_big.jpg", "four_sizes.jpg", "mountain_wakes.jpg"]
for size in [a for a in sys.argv[1:] if "x" in a]:
    folder = ROOT / "build/shots" / f"dry_hud_play_{size}"
    if "--again" not in sys.argv:
        scale = "2" if int(size.split("x")[0]) < 1000 else "1"
        done = subprocess.run([sys.executable, "labs/hud/dry.py", "hud_play", "--size", size, "--strip", "0", "--scale", scale], cwd=ROOT,
                              capture_output=True, text=True, encoding="utf-8")
        print(done.stdout[-1500:], done.stderr[-800:])
        if done.returncode:
            sys.exit(done.returncode)
    for i, black in enumerate(sorted(folder.glob("*black.png"))):
        white = next(folder.glob("*" + black.name[2:].replace("black", "white")))
        b = np.asarray(Image.open(black).convert("RGB"), np.float32)
        w = np.asarray(Image.open(white).convert("RGB"), np.float32)
        through = np.clip((w - b).mean(2, keepdims=True) / 255, 0, 1)
        world = Image.open(ROOT / "labs/wildpics/out" / WORLDS[i % len(WORLDS)]).convert("RGB")
        high, wide = b.shape[:2]
        f = max(wide / world.width, high / world.height)
        world = world.resize((int(world.width * f + 1), int(world.height * f + 1)))
        x, y = (world.width - wide) // 2, (world.height - high) // 2
        world = np.asarray(world.crop((x, y, x + wide, y + high)), np.float32)
        out = ROOT / "build" / f"hud_{size}_{i + 1}.png"
        Image.fromarray(np.clip(b + world * through, 0, 255).astype(np.uint8)).save(out)
        print(out)
