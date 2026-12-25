"""The page for the owner's ears: the best of the new things, under three minutes, one question. The lead sends it.

  lune run audio/studio/score hear; lune run audio/studio/score songs; for l in toon plush jelly: score ground $l; score ring toon
  python audio/studio/hear.py                     build/listen/hear/index.html with its MP3s; prints how long and how loud each is
  py -I C:/Users/sim/Desktop/claude/pagebox/pagebox.py publish build/listen/hear/index.html --root build/listen/hear --id monster-ranch-hear-every-new-sound --from "Sound"

The answer stands in choices/u_owner: { off: { "song.toon": true }, said: "...", none: true }. The votes of the first version stay beside it.
"""
import json, os, subprocess

import numpy as np
from scipy.signal import sosfilt

from judge import PHONE, load, loudest, path, sections, weigh
from page import GAIN, fade
from render import SR, limit, mix

OUT = path("build", "listen", "hear")
SONGS = [("toon", "Toon", "A toy piano that hops"), ("plush", "Plush", "A music box in a teddy"), ("jelly", "Jelly", "A marimba under water"), ("clay", "Clay", "A mule on the rim, and somebody whistles"),
         ("foil", "Foil", "The organ of a merry-go-round that found the disco"), ("painted", "Painted", "A flute between wet trees"), ("film", "Film", "Ragtime under a silent screen"), ("fluff", "Fluff", "A choir on a cloud, now and then a sheep")]
GROW = [("staticat", "Thunder cat"), ("jellow", "Jellow"), ("pebblet", "Pebblet")]


def cut(name, a, b, end=0.6):
    """Seconds a to b of a score by themselves: only their voices are rendered."""
    s = load(name)
    s["voices"] = [[v[0], v[1] - a, *v[2:12], [[c[0] - a, *c[1:]] for c in v[12]]] for v in s["voices"] if a - 0.01 <= v[1] < b - 0.03]
    for what in ("rooms", "volumes"):
        s[what] = [dict(row, t=row["t"] - a) for row in s[what] if row["t"] < b]
    s["seconds"] = b - a + 0.5
    return fade(mix(s)[: int((b - a) * SR)], end)


def at(name, label):
    return next((a, b) for n, a, b in sections(load(name)) if n == label)


def main():
    os.makedirs(os.path.join(OUT, "a"), exist_ok=True)
    rows = []

    def row(group, id, title, small, y):
        w = weigh(y)
        print(f"{id:14} {len(y) / SR:5.1f} s {loudest(w):6.1f} LUFS, phone {loudest(weigh(sosfilt(PHONE, y))):6.1f}", flush=True)
        out = limit(np.asarray(y, np.float64) * GAIN, 0.89).astype(np.float32)
        subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-f", "f32le", "-ar", str(SR), "-ac", "1", "-i", "-", "-b:a", "128k", os.path.join(OUT, "a", id + ".mp3")], input=out.tobytes(), check=True)
        rows.append(dict(group=group, id=id, title=title, small=small, src=f"a/{id}.mp3", seconds=round(len(y) / SR, 1)))

    for id, title, small in SONGS:
        a, _ = at(id, "climb")
        row("songs", "song." + id, title, small, cut(id, a, a + 8))
    for line, title in GROW:
        a, b = at("hear", "grow/" + line)
        row("grow", "grow." + line, title, "kitten, horse, house, hill", cut("hear", a, b, 0.2))
    a, b = at("hear", "giant")
    row("giant", "giant", "A Hill wakes", "three friends call it, the gong, an eye opens, it gets up", cut("hear", a, b))
    a, _ = at("ring_toon", "beat 1.8")
    b = at("ring_toon", "won")[1]
    row("fight", "fight", "A fight in Toon", "the last six beats, and won", cut("ring_toon", a, b))
    for id, title, _ in SONGS[:3]:
        a, _ = at("ground_" + id, "night")
        row("night", "night." + id, title + " at night", "much softer than the songs above, on purpose", cut("ground_" + id, a, a + 9))

    page = open(path("audio", "studio", "hear.html"), encoding="utf8").read()
    page = page.replace("/*ROWS*/", json.dumps(rows, ensure_ascii=False).replace("</", "<\\/"))
    open(os.path.join(OUT, "index.html"), "w", encoding="utf8", newline="\n").write(page)
    print(len(rows), "sounds,", round(sum(r["seconds"] for r in rows)), "seconds in all:", OUT)


if __name__ == "__main__":
    main()
