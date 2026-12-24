"""Takes the measured sizes of all recipes that stand in a land into src/shared/Sizes.luau: { width, height, depth, lowest point }.

  lune run systems/land/tools/sizes -- <world> > build/labs/sizes_<world>.txt      for each world whose recipes changed
  python systems/land/tools/sizes.py
"""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
LAND = ROOT / "systems/land/src/shared"
sizes, used = {}, set()
for path in sorted((ROOT / "build/labs").glob("sizes_*.txt"), key=lambda p: p.stat().st_mtime):  # what was measured last counts
    world = path.stem[6:].split("+")[0]  # sizes_jelly+bath.txt: some of jelly, measured later
    for name, w, h, d, y in re.findall(r"(\w+) (\d+)x(\d+)x(\d+) y(-?[\d.]+) \d+", path.read_text(encoding="utf8", errors="ignore")):
        sizes[f"{world}/{name}"] = (int(w), int(h), int(d), float(y))
for path in (LAND / "Rows").glob("*.luau"):
    for names in re.findall(r"^(?:at|on|or|ring|line|strew) (\S+)", path.read_text(encoding="utf8"), re.M):
        for name in names.split(","):
            used.add(name if "/" in name else f"{'toon' if path.stem == 'homes' else path.stem}/{name}")
used |= set(re.findall(r"\"(\w+/lost_\w+)\"", (LAND / "Seam.luau").read_text(encoding="utf8")))  # what lies on the seams
used |= {name for name in sizes if name.endswith("/bath")}  # they stand at the Spots (shared/Things.seams), not in rows
toys = (ROOT / "content/Decor.luau").read_text(encoding="utf8")  # the other parts of a toy come with it (shared/Things.whole)
parts = {name for name in sizes if "/decor_" in name and f'"{name.split("/decor_")[1]}"' in toys}
used |= parts
used |= {name for name in sizes if name.startswith("plush/cord") or name.startswith("plush/rope")}  # the lane of Plush Hills hangs them up
missing = sorted(name for name in used if name not in sizes)
rows = "".join(f'\t["{name}"] = {{ {", ".join(f"{v:g}" for v in sizes[name])} }},\n' for name in sorted(used) if name in sizes)
(LAND / "Sizes.luau").write_text(
    "-- Written by tools/sizes.py: how large the recipes are that stand in the lands: { width, height, depth, lowest point }.\n"
    "return {\n" + rows + "} :: { [string]: { number } }\n",
    encoding="utf8",
    newline="\n",
)
print(len(used), "recipes", "| no size:", " ".join(missing) or "none")
