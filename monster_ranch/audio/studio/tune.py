"""Tune: brings one note of every instrument to the loudness of its group and writes the gain into Instruments.luau.

  lune run audio/studio/score instruments && python audio/studio/tune.py
"""
import re
from judge import notes, path

WANTED = {
    -19: "marimba toypiano xylo musicbox glock bell piano ukulele banjo harp bubble drops",
    -20.5: "kazoo whistle ocarina flute clarinet organ brass accordion choir sheep saw",
    -22: "hum strings glass",
    -17: "round pluck tuba disco wobble deep",
    -19.1: "kick tom crash splash chimes",
    -21: "clap snare soft",
    -23: "snap brush block clop roll rolltoy rolltom",
    -25: "hat shaker drip bell12 rolltick rollleaf",
    -28: "tick",
}
wanted = {name: loud for loud, names in WANTED.items() for name in names.split()}
file = path("core", "client", "Stage", "Instruments.luau")
text = open(file, encoding="utf8").read()
for name, loud, *_ in notes():
    if name not in wanted:
        print("no group for", name)
        continue
    change = 10 ** ((wanted[name] - loud) / 20)
    pattern = re.compile(r"(\n\t" + name + r" = \{.*?\bgain = )([\d.]+)", re.S)
    old = float(pattern.search(text).group(2))
    text = pattern.sub(lambda m: m.group(1) + f"{old * change:.3g}", text, count=1)
    if abs(wanted[name] - loud) > 0.7:
        print(f"{name:10} {loud:6.1f} -> {wanted[name]}")
open(file, "w", encoding="utf8", newline="\n").write(text)
