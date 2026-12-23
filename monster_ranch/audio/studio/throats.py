"""Throats: one loudness for the six throats of Voices.luau at four weights, written into THROATS.

  lune run audio/studio/score throats && python audio/studio/throats.py      (twice: the lines are not quite straight)
"""
import re
from judge import path, table

WANTED = {"20": -25, "340": -24, "5800": -22.5, "100000": -21}
file = path("core", "client", "Stage", "Voices.luau")
text = open(file, encoding="utf8").read()
rows = {}
for label, loud, *_ in table("throats"):
    throat, kg = label.split()
    rows.setdefault(throat, []).append(10 ** ((WANTED[kg] - loud) / 20))
for throat, change in rows.items():
    pattern = re.compile(r"\n\t" + throat + r" = \{ ([\d., ]+) \},")
    old = [float(x) for x in pattern.search(text).group(1).split(",")]
    new = ", ".join(f"{a * b:.3g}" for a, b in zip(old, change))
    text = pattern.sub(f"\n\t{throat} = {{ {new} }},", text, count=1)
    print(f"{throat:6} {new}")
open(file, "w", encoding="utf8", newline="\n").write(text)
