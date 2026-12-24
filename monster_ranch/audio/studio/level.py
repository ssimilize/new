"""Level: makes the climbs of all songs equally loud and writes `loud` into each song.

  lune run audio/studio/score songs && python audio/studio/level.py [name ...]
"""
import re, sys
from concurrent.futures import ProcessPoolExecutor
from judge import lufs, weigh, sections
from render import SR, load, mix, path

WANTED = dict(toon=-21.5, jelly=-21.5, clay=-21.5, plush=-21.8, foil=-21.3, painted=-21.5, film=-21.3, fluff=-22, moon=-22,
              shrine=-21.5, kaiju=-21.3, neon=-21.3, comic=-21.3, temple=-21.7, halls=-22, castle=-21.5, toys=-21.5, sugar=-21.5)


def climb(name):
    score = load(name)
    a, b = next((a, b) for label, a, b in sections(score) if label == "climb")
    # only the climb, not the two minutes around it
    score["voices"] = [[v[0], v[1] - a, *v[2:12], [[c[0] - a, *c[1:]] for c in v[12]]] for v in score["voices"] if a - 0.01 <= v[1] < b]
    for what in ("rooms", "volumes"):
        score[what] = [dict(row, t=row["t"] - a) for row in score[what] if row["t"] < b]
    score["seconds"] = b - a
    return lufs(weigh(mix(score))[: int((b - a) * SR)])


if __name__ == "__main__":
    with ProcessPoolExecutor(3) as pool:
        names = sys.argv[1:] or list(WANTED)
        for name, loud in zip(names, pool.map(climb, names)):
            file = path("core", "client", "Stage", "Songs", name + ".luau")
            text = open(file, encoding="utf8").read()
            old = re.search(r"\n\tloud = ([\d.]+),", text)
            now = (float(old.group(1)) if old else 1) * 10 ** ((WANTED[name] - loud) / 20)
            line = f"\n\tloud = {now:.3g},"
            text = text.replace(old.group(0), line) if old else re.sub(r"(\n\tkey = -?\d+,)", lambda m: m.group(1) + line, text, count=1)
            open(file, "w", encoding="utf8", newline="\n").write(text)
            print(f"{name:8} climb {loud:.1f} LUFS, loud = {now:.3g}")
