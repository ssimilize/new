"""tools/shot.py with the lab's own system in the tree: python labs/ring/film.py labs/ring/scenes/pairs.luau [the options of tools/shot.py]

RING_TREE = a copy of the game (git archive HEAD | tar -x) to film from while others change the core; the lab is copied into it.
"""
import os
import shutil
import sys
from pathlib import Path

HOME = os.path.dirname(os.path.abspath(__file__))
ROOT = os.environ.get("RING_TREE") or os.path.dirname(os.path.dirname(HOME))
if os.environ.get("RING_TREE"):
    shutil.copytree(HOME, os.path.join(ROOT, "labs/ring"), ignore=shutil.ignore_patterns("shots", "__pycache__"), dirs_exist_ok=True)
sys.path.insert(0, os.path.join(ROOT, "tools"))
os.chdir(ROOT)
import shot  # noqa: E402

shot.SNAPSHOT = Path(HOME).parents[1] / "tools/snapshot"  # its node modules are not in git
run = shot.run


def ours(args, *rest, **more):
    return run(["labs/ring/scene" if a == "scripts/scene" else a for a in args], *rest, **more)


shot.run = ours
sys.exit(shot.main())
