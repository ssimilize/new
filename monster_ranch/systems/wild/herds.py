"""python systems/wild/herds.py    writes src/shared/Herds.luau from the ```herds rows in design/wild/lands/*.md

A row: family size count hours x z radius (studs from the middle of its land). Rows of one family with the same hours and
place are one herd with mixed sizes; the old ones as tall as a hill always live alone. A land without a page gets a plain set from
content/Lands (its four families, one for each floor)."""
import re
from collections import OrderedDict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
lands = (ROOT / "content/Lands.luau").read_text(encoding="utf-8")
out = []
for land, homes in re.findall(r'land\("(\w+)", "\w+", -?\d, -?\d, \{ (.*?) \}\)', lands):
    page = ROOT / f"design/wild/lands/{land}.md"
    text = page.read_text(encoding="utf-8") if page.is_file() else ""
    rows = [r.split() for r in re.split(r"[;\n]", "\n".join(re.findall(r"```herds\n(.*?)```", text, re.S))) if r.strip()]
    drawn = bool(rows)
    if not rows:
        a, b, c, d = re.findall(r"\w+", homes)
        rows = [r.split() for r in (
            f"{a} 0 8 6-20 -250 -150 60;{a} 1 4 6-20 -250 -150 60;{b} 1 12 6-20 260 150 80;{b} 0 4 6-20 260 150 80;"
            f"{b} 1 7 6-20 -200 330 60;{c} 2 3 16-6 220 -300 70;{c} 1 7 16-6 220 -300 70;{c} 1 6 16-6 -60 220 60;"
            f"{d} 1 8 18-8 -330 -350 70;{d} 2 3 18-8 -330 -350 70;{a} 0 4 6-20 60 -240 40;{d} 3 1 0-24 420 420 40").split(";")]
    herds = OrderedDict()
    for line, size, n, hours, x, z, r in rows:
        key = (line, hours, x, z, r) + ((size,) if size == "3" else ())
        herds.setdefault(key, [0, 0, 0, 0])[int(size)] += int(n)
    out.append(f"\t{land} = {{" + ("" if drawn else " -- no page yet: a plain set"))
    for (line, hours, x, z, r, *_), n in herds.items():
        a, b = hours.split("-")
        out.append(f'\t\t{{ line = "{line}", n = {{ {", ".join(map(str, n))} }}, from = {a}, till = {b}, x = {x}, z = {z}, r = {r} }},')
    out.append("\t},")
(ROOT / "systems/wild/src/shared/Herds.luau").write_text(
    "--!strict\n--[[\n\tHerds: who lives where, and when it is awake. Written by systems/wild/herds.py from design/wild/lands: change it there.\n"
    "\n\tn = how many of each size { kitten, horse, house, hill }; from, till = hours; x, z = studs from the middle of the land; r = radius\n]]\n\n"
    "return {\n" + "\n".join(out) + "\n} :: { [string]: { any } }\n", encoding="utf-8", newline="\n")
print(sum(1 for l in out if "line =" in l), "herds")
