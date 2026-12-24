"""Takes the rows of the design pages (design/wild/lands/*.md: ground, roads, spots, herds) over into the game.

  python systems/land/tools/pages.py          writes content/lands/<land>.luau for every page there is

The page is where a land is thought out; this keeps the game in step with it. What stands where (Things/<land>.luau) is written by hand.
"""
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
OUT = ROOT / "content/lands"
KINDS = ("ground", "roads", "spots", "herds")

for page in sorted((ROOT / "design/wild/lands").glob("*.md")):
    found = dict.fromkeys(KINDS, "")
    for kind, body in re.findall(r"^```(\w+)\n(.*?)^```", page.read_text(encoding="utf8"), re.S | re.M):
        if kind in found:
            rows = [re.sub(r"\s*#.*", "", row).rstrip().rstrip(";") for row in body.splitlines()]
            found[kind] += "\n".join(row for row in rows if row) + "\n"
    if "is half its width" in page.read_text(encoding="utf8"):  # toon counts the width of a band from its middle; the program wants the whole
        found["ground"] = re.sub(
            r"\b(ridge|ring)\b([^;\n]*?) ([\d.]+)( -?[\d.]+ [\d.]+)(?=;|\n)",
            lambda m: f"{m[1]}{m[2]} {float(m[3]) * 2:g}{m[4]}",
            found["ground"],
        )
    if not found["ground"]:
        print(page.stem, "has no ground yet")
        continue
    text = f"-- Written by systems/land/tools/pages.py from design/wild/lands/{page.stem}.md: change it there.\nreturn {{\n"
    for kind in KINDS:
        text += f"\t{kind} = [[\n{found[kind]}]],\n"
    (OUT / f"{page.stem}.luau").write_text(text + "}\n", encoding="utf8", newline="\n")
    print(page.stem, ", ".join(f"{kind} {found[kind].count(chr(10))}" for kind in KINDS))
