"""python labs/webring/make/build.py     parts/*.js + frames.json -> webring.js (the one script of the page)"""
import json
from pathlib import Path
here = Path(__file__).resolve().parent
frames = json.loads((here / "frames.json").read_text())
text = "// Written by make/build.py from make/parts: change it there.\n(() => {\n'use strict';\n"
text += "\n".join((here / f"parts/{n}.js").read_text(encoding="utf-8") for n in ("rules", "sound", "draw", "stage", "game", "paint", "page")).replace("/*FRAMES*/{}", json.dumps(frames, separators=(",", ":")))
(here.parent / "webring.js").write_text(text + "})();\n", encoding="utf-8", newline="\n")
pics = [f for f in (here.parent / "pics").glob("*.webp")]
print("webring.js", len(text) // 1024, "KB;", len(pics), "pictures,", round(sum(f.stat().st_size for f in pics) / 2**20, 1), "MB")
