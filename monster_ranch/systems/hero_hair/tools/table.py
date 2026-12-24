"""
The table "Pieces" of the README, with the triangles as they are now.

    python tools/slot.py view python systems/hero_hair/tools/table.py

Every piece in src/shared/Wear gets its row: names, sets and tiers from the files, triangles from tools/weigh.luau --weight.
What stands in the column "State" stays; a new piece gets "built".
"""
import pathlib, re, subprocess, sys

HOME = pathlib.Path(__file__).resolve().parents[1]
ROOT = HOME.parents[1]
done = subprocess.run(
    ["lune", "run", "systems/hero_hair/tools/weigh", "--weight"], cwd=ROOT, capture_output=True, text=True, encoding="utf8"
)
weights = {m[1]: (int(m[2]), int(m[3])) for m in re.finditer(r"(\w+/\w+)\s+(\d+) of\s+\d+ near\s+(\d+) of", done.stdout)}
faults = [line for line in done.stdout.splitlines() if "FAULT" in line]
if not weights:
    sys.exit("nothing was weighed: " + (done.stdout + done.stderr)[-600:])
page = HOME / "README.md"
text = page.read_text(encoding="utf8")
rows = re.findall(r"^\| `(\w+/\w+)` \|.*\| ([^|]*) \|$", text[text.index("| Piece | Name | Set |") :], re.M)
state = {key: words for key, words in rows}
order = [key for key, _ in rows if key in weights] + sorted(k for k in weights if k not in state)
out = []
for key in order:
    slot, name = key.split("/")
    file = (HOME / "src/shared/Wear" / slot / (name + ".luau")).read_text(encoding="utf8")

    def find(what):
        found = re.search(r"^\t%s = \"?([^\",]+)\"?," % what, file, re.M)
        return found[1] if found else "-"

    near, far = weights[key]
    out.append("| `%s` | %s | %s | %s | %d | %d | %s |" % (key, find("name"), find("set"), find("tier"), near, far, state.get(key, "built")))
first = text.index("| `", text.index("| Piece | Name | Set |"))
last = text.index("\n\n", first)
page.write_text(text[:first] + "\n".join(out) + text[last:], encoding="utf8", newline="\n")
print(len(out), "rows;", len(faults), "faults")
print("\n".join(faults))
