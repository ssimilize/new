"""The table of the pieces in README.md, from the pieces themselves: python systems/hero_fx/tools/table.py
What the lead has passed stands in PASSED, what this lane has only seen by day in DAY; the rest was judged by day and night.
The effects of a land that nobody has seen yet stand in BUILT: take a set out of it when its pictures were looked at."""
import json
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent.parent
PASSED = {
    "surge", "shadowking", "paperwind", "encore", "foxlantern", "dragonlord", "sixwings",
    "cometunit", "streamcat", "tinyterror", "lanternmoth", "moonwitch",
}
SHOWN = {"aura", "entrance", "awakening"}  # of these sets the lead has seen no trail and no footsteps yet
DAY = set()
BUILT = {"dontletgo", "tumbledry", "nearlydone", "taketwo", "fallsup"}
SLOTS = ["aura", "entrance", "awakening", "trail", "steps"]


def field(text, name):
    found = re.search(rf'^\t{name} = (?:"((?:[^"\\]|\\.)*)"|(\d+)),', text, re.M)
    return (found.group(1) or found.group(2)).replace('\\"', '"') if found else ""


rows, count = [], {}
for slot in SLOTS:
    for path in sorted((HERE / "src/shared/Wear" / slot).glob("*.luau")):
        text = path.read_text(encoding="utf-8")
        own = field(text, "set") or ""
        rows.append((own, slot, path.stem, field(text, "name"), field(text, "tier"), field(text, "line")))
        count[slot] = count.get(slot, 0) + 1

order = [row["id"] for row in json.loads((HERE.parent.parent / "design/hero/sets.json").read_text(encoding="utf-8"))]
rows.sort(key=lambda r: (order.index(r[0]) if r[0] in order else 99, SLOTS.index(r[1]), r[2]))
out = [", ".join(f"{count[s]} {s}" for s in SLOTS if s in count) + ".", ""]
out += ["| Set | Slot | Id | Name | Tier | In one sentence | State |", "|---|---|---|---|---|---|---|"]
for own, slot, name, title, tier, line in rows:
    state = "passed" if own in PASSED and slot in SHOWN else "built" if own in BUILT else "seen by day" if slot in DAY else "judged"
    out.append(f"| {own or '-'} | {slot} | {name} | {title} | {tier} | {line} | {state} |")
page = HERE / "README.md"
text = page.read_text(encoding="utf-8")
head = text.index("State: built, judged")
start = text.index("\n", head) + 1
page.write_text(text[:start] + "\n" + "\n".join(out) + "\n", encoding="utf-8", newline="\n")
print(out[0])
