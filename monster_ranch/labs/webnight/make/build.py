"""python labs/webnight/make/build.py     parts/*.js + frames.json -> webnight.js (the one script of the page)"""
import json
from pathlib import Path
here = Path(__file__).resolve().parent
file = here / "frames.json"
frames = json.loads(file.read_text()) if file.is_file() else {}
text = "// Written by make/build.py from make/parts: change it there.\n(() => {\n'use strict';\n"
text += "\n".join((here / f"parts/{n}.js").read_text(encoding="utf-8") for n in ("rules", "sound", "draw", "stage", "game", "paint", "page")).replace("/*FRAMES*/{}", json.dumps(frames, separators=(",", ":")))
(here.parent / "webnight.js").write_text(text + "})();\n", encoding="utf-8", newline="\n")
pics = list((here.parent / "pics").glob("*.webp"))
print("webnight.js", len(text) // 1024, "KB;", len(pics), "pictures,", round(sum(f.stat().st_size for f in pics) / 2**20, 1), "MB")
