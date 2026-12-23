"""Level: makes the climbs of all nine songs equally loud and writes `loud` into each song.

  lune run audio/studio/score songs && python audio/studio/level.py
"""
import re
from concurrent.futures import ProcessPoolExecutor
from judge import lufs, weigh, sections
from render import SR, load, mix, path

WANTED = dict(toon=-21.5, jelly=-21.5, clay=-21.5, plush=-21.8, foil=-21.3, painted=-21.5, film=-21.3, fluff=-22, moon=-22)


def climb(name):
    score = load(name)
    w = weigh(mix(score))
    return next(lufs(w[int(a * SR) : int(b * SR)]) for label, a, b in sections(score) if label == "climb")


if __name__ == "__main__":
    with ProcessPoolExecutor(5) as pool:
        for name, loud in zip(WANTED, pool.map(climb, WANTED)):
            file = path("core", "client", "Stage", "Songs", name + ".luau")
            text = open(file, encoding="utf8").read()
            old = re.search(r"\n\tloud = ([\d.]+),", text)
            now = (float(old.group(1)) if old else 1) * 10 ** ((WANTED[name] - loud) / 20)
            line = f"\n\tloud = {now:.3g},"
            text = text.replace(old.group(0), line) if old else re.sub(r"(\n\tkey = -?\d+,)", lambda m: m.group(1) + line, text, count=1)
            open(file, "w", encoding="utf8", newline="\n").write(text)
            print(f"{name:8} climb {loud:.1f} LUFS, loud = {now:.3g}")
