"""python labs/webnight/make/try.py '<json list of options>' [plays] [bots]     sim.mjs with other rules (for line.py, which hands on no environment)"""
import os, subprocess, sys
from pathlib import Path
a = sys.argv
sys.exit(subprocess.run(["node", str(Path(__file__).with_name("sim.mjs")), a[2] if len(a) > 2 else "6"], env={**os.environ, "RULES": a[1], **({"BOTS": a[3]} if len(a) > 3 else {})}).returncode)
