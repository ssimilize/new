"""design/wild/solver/answers.json -> src/shared/Answers.luau: what a perfect player answers in the plain ring, for every pair
of last bodies. python systems/ring/tests/answers.py, again whenever the solver has written new answers; the turned rules of the cups
(laws.json, by laws.py) go below them; [32] = its largest body now is a hill, the other one's a house."""
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(HERE)))
LAST = ["-", "kitten", "horse", "house", "hill"]

cups = json.load(open(os.path.join(ROOT, "design/wild/solver/answers.json")))
out = ["--!strict", "-- Written by tests/answers.py from the solver's answers.json; do not edit.",
       "-- [largest body of the cup][its own last body][the other one's last body] = how often of 100: kitten, horse, house, hill.",
       "-- -1 = none yet.", "return {"]
for cup, big in (("small", 2), ("great", 3)):
    out.append(f"\t[{big}] = {{")
    for i, mine in enumerate(LAST[: big + 2]):
        row = ", ".join("[%d] = { %s }" % (j - 1, ", ".join(str(round(100 * x)) for x in cups[cup][mine][its]))
                        for j, its in enumerate(LAST[: big + 2]))
        out.append(f"\t\t[{i - 1}] = {{ {row} }},")
    out.append("\t},")
laws = json.load(open(os.path.join(ROOT, "design/wild/solver/laws.json")))
out += ["\t-- The same under a law (Laws.luau, by its name).", "\tlaws = {"]
for law, bigs in laws.items():
    out.append(f"\t\t{law} = {{")
    for big, table in bigs.items():
        out.append(f"\t\t\t[{big}] = {{")
        rows = {}
        for key, q in table.items():
            mine, its = map(int, key.split())
            rows.setdefault(mine, {})[its] = q
        for mine, row in rows.items():
            out.append("\t\t\t\t[%d] = { %s }," % (mine, ", ".join(
                "[%d] = { %s }" % (its, ", ".join(str(round(100 * x)) for x in q)) for its, q in row.items())))
        out.append("\t\t\t},")
    out.append("\t\t},")
out += ["\t},", "}"]
with open(os.path.join(HERE, "../src/shared/Answers.luau"), "w", newline="\n") as f:
    f.write("\n".join(out) + "\n")
