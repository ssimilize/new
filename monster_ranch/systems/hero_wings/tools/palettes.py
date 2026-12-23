"""design/hero/palettes.json -> src/shared/Palettes.luau, so that looks, scenes and the game read the same colours.

  python systems/hero_wings/tools/palettes.py
"""
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
sets = json.loads((ROOT / "design/hero/palettes.json").read_text(encoding="utf8"))["sets"]
out = ["-- Made by tools/palettes.py from design/hero/palettes.json: what each set wears, by channel. Do not edit.", "return {"]
for name, row in sets.items():
    out.append(f"\t{name} = {{")
    for part in ("colours", "face"):
        out.append(f"\t\t{part} = {{")
        out += [f"\t\t\t{key} = 0x{value}," for key, value in row[part].items()]
        out.append("\t\t},")
    out.append("\t},")
out.append("}")
(ROOT / "systems/hero_wings/src/shared/Palettes.luau").write_text("\n".join(out) + "\n", encoding="utf8", newline="\n")
print(len(sets), "sets")
