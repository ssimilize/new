"""The room under the quilt without the engine: python labs/plush/room.py -> build/labs/plush_room.jpg (shapes and colours, not the light)"""
import subprocess, sys
from pathlib import Path
root = Path(__file__).resolve().parents[2]; own = root / "build/labs/plush_room"
(own / "build/labs").mkdir(parents=True, exist_ok=True)
r = subprocess.run(["lune", "run", "labs/plush/room", str(own / "build/labs/glance.json")], cwd=root, capture_output=True, text=True, encoding="utf8", errors="replace")
if r.returncode: sys.exit(r.stdout[-2000:] + r.stderr[-3000:])
sys.exit(subprocess.run([sys.executable, str(root / "systems/land/tools/glance/glance.py"), "room", "--keep", "--size", "760x430", "--out", str(root / "build/labs/plush_room.jpg")], cwd=own).returncode)
