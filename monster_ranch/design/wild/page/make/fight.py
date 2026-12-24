"""Copies the playable fight from labs/webring into the page: only what it plays with, never its tools.
Run from monster_ranch: python design/wild/page/make/fight.py"""
import shutil
from pathlib import Path

src, dst = Path("labs/webring"), Path("design/wild/page/fight")
(dst / "pics").mkdir(parents=True, exist_ok=True)
for f in [src / "index.html", src / "webring.js"]:
    shutil.copy2(f, dst / f.name)
keep = [f for f in (src / "pics").iterdir() if f.is_file() and not f.name.startswith("trial")]
for f in keep:
    shutil.copy2(f, dst / "pics" / f.name)
print(len(keep), "pictures,", sum(f.stat().st_size for f in keep) // 1024, "KB")
