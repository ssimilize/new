"""Pictures of the land without Studio.  python systems/land/tools/view.py <file with views> [--reach 1500] [--size 960x540] [--strip 2]

A view a line: name  x z height-of-the-eye  x z height-to-look-at  [field of view] [hour, 11] [weather] [dog300: he is up, second 300], in studs of the world.
Out: build/shots/land_<file>/; look at them with python tools/look.py.
"""
import argparse
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
ap = argparse.ArgumentParser()
ap.add_argument("views")
ap.add_argument("--reach", default="1500")
ap.add_argument("--size", default="960x540")
ap.add_argument("--strip", default="2")
ap.add_argument("--all", action="store_true", help="all nine lands open, also those that are folded in this build")
ap.add_argument("--clients", default='{ "big", "land" }')
ap.add_argument("--limit", type=int, help="seconds it may take; else 300 and 150 for each view, the PC is full")
a = ap.parse_args()
views = Path(a.views)
scene = (ROOT / "systems/land/preview/land_view.scene.luau").read_text(encoding="utf8")
scene = scene.replace("VIEWS", "[[\n" + views.read_text(encoding="utf8").strip() + "\n]]", 1)
scene = scene.replace("CLIENTS", a.clients).replace("REACH", a.reach).replace("ALL", str(a.all).lower())
limit = a.limit or 300 + 150 * sum(1 for row in views.read_text(encoding="utf8").splitlines() if row.strip())
out = ROOT / "build/labs" / f"land_{views.stem}.scene.luau"
out.write_text(scene, encoding="utf8", newline="\n")
sys.exit(subprocess.run([sys.executable, "tools/shot.py", str(out.relative_to(ROOT)), "--strip", a.strip, "--size", a.size, "--limit", str(limit)], cwd=ROOT).returncode)
