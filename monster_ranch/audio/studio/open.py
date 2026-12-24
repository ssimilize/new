"""One page with the ten most important sounds of the open world, for the owner's Pagebox. The lead sends it.

  lune run audio/studio/score ten                 plays them (scenes.luau JOBS.ten): marks "card/button", or "card/button@side"
  python audio/studio/open.py                     build/listen/open/index.html with its MP3s; also says how loud and long each is
  py -I C:/Users/sim/Desktop/claude/pagebox/pagebox.py publish build/listen/open/index.html --root build/listen/open --id monster-ranch-hear-the-open-world --from "Sound"

The page is audio/studio/page.html with other words. What the owner says stands in choices/u_owner: { votes: { "gong": "keep" | "change" }, words }.
"""
import json, os, re, subprocess

import numpy as np
from scipy.signal import sosfilt, butter

from judge import PHONE, load, loudest, path, weigh
from page import GAIN, fade
from render import SR, limit, mix

OUT = path("build", "listen", "open")
# { id: title, small line, text }
CARDS = {
    "eyes": ("Close your eyes", "four riddles, best with headphones", "Listen first, read on afterwards. Somebody comes and says something. How big is it, what is it made of, where does it stand, and is it in a good mood? "
             "The answers. One: a house of jelly behind you, happy. Two: a kitten of foil on the left, giggling. Three: a hill of clay behind you on the right, yawning. Four: a horse of plush on the right, sad."),
    "size": ("Larger and smaller", "the sound you will hear most often", "A pop, the body grows, and her own voice drops an octave with every size. Smaller is a dry pf. The lights leave and come as a chord."),
    "step": ("Steps", "four sizes, nine stuffs each", "Ink, jelly, clay, plush, foil, paint, film, fluff, moon, one after the other. A kitten taps; a hill is felt in the belly."),
    "growl": ("I am a house now", "one family in four sizes", "The growl in the ring. All 36 families have one. You should know the family and the size at once."),
    "clash": ("The hit in the ring", "you hear who won", "The larger one wins, only the kitten tickles the hill. What the loser is made of is what gives way."),
    "fight": ("The music of a fight", "the song of Toon, 25 seconds", "Every hit falls on the first beat, and the last half second before it lifts. The smaller the foe can still be, the faster it goes."),
    "gong": ("A Hill wakes", "the largest sound of the game", "Near it is bronze and earth. From far away it comes late, soft and dull, and the mountains answer."),
    "power": ("Powers", "six of twelve, in four sizes", "One power, played by a kitten, a horse, a house and a hill: the same idea, four times as large each time."),
    "land": ("The song of a land on the ground", "Toon, as others hear it", "Quiet, sixteen seconds, then a long rest. A kitten hears it slow and deep, a hill hears only bells from far below. In a dream it is played wrong."),
    "work": ("Work at home", "a rhythm of everybody", "Garden, press, oven, mill, letters, tower: each has its own strokes, and all of them together are a band."),
}
SIDES = {"left": (1.25, 0.28), "right": (0.28, 1.25), "behind": (0.8, 0.8, 2300), "behindleft": (1.05, 0.35, 2300), "behindright": (0.35, 1.05, 2300)}  # Audio.luau


def mp3(name, y):
    y = np.asarray(y, np.float64) * GAIN
    y = np.stack([limit(c.copy(), 0.89) for c in (y if y.ndim == 2 else [y, y])], 1).astype(np.float32)
    subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-f", "f32le", "-ar", str(SR), "-ac", "2", "-i", "-", "-b:a", "112k", os.path.join(OUT, "a", name + ".mp3")],
                   input=y.tobytes(), check=True)


def main():
    os.makedirs(os.path.join(OUT, "a"), exist_ok=True)
    score = load("ten")
    whole = mix(score)
    marks = score["marks"]
    cards = {id: dict(group="ten", id=id, title=f"{k}. {title}", small=small, text=text, sounds=[], picture=None) for k, (id, (title, small, text)) in enumerate(CARDS.items(), 1)}
    for k, m in enumerate(marks):
        end = marks[k + 1]["t"] if k + 1 < len(marks) else score["seconds"]
        y = fade(whole[int(m["t"] * SR) : int(end * SR)], 0.25)
        card, label = m["name"].split("/", 1)
        label, _, side = label.partition("@")
        w = weigh(y)
        print(f"{m['name']:44} {end - m['t']:5.1f} s {loudest(w):6.1f} LUFS, phone {loudest(weigh(sosfilt(PHONE, y))):6.1f}, peak {np.abs(y).max():.2f}")
        if side:
            row = SIDES[side]
            if len(row) == 3:
                y = sosfilt(butter(2, row[2], "low", fs=SR, output="sos"), y)
            y = np.stack([y * row[0], y * row[1]])
        name = card + "_" + re.sub(r"\W+", "_", label.lower())
        mp3(name, y)
        cards[card]["sounds"].append([label, f"a/{name}.mp3"])
    page = open(path("audio", "studio", "page.html"), encoding="utf8").read()
    page = page.replace("Monster Ranch: hear every new sound", "Monster Ranch: ten sounds of the open world").replace("Hear every new sound", "Ten sounds of the open world")
    page = page.replace("Click a picture to hear it. Then say", "Nobody has heard these yet, they were only measured. Press a button to hear one. Then say")
    # No pictures: ears only. The play button of the picture goes, the buttons below say what they play.
    page = page.replace("const picture = el(", "const picture = row.picture && el(").replace("sounds.length > 1 && el(\"div\"", "el(\"div\"").replace("sounds: sounds.length > 1 ? sounds : []", "sounds")
    page = page.replace("</style>", ".all, nav { display: none; }\nh2 { display: none; }\nsection { padding-top: 18px; }\n</style>")
    page = page.replace("/*CARDS*/", json.dumps(dict(groups=[["ten", "Ten sounds", ""]], cards=list(cards.values())), ensure_ascii=False).replace("</", "<\\/"))
    open(os.path.join(OUT, "index.html"), "w", encoding="utf8", newline="\n").write(page)
    size = sum(os.path.getsize(os.path.join(root, f)) for root, _, files in os.walk(OUT) for f in files)
    print(len(cards), "cards,", sum(len(c["sounds"]) for c in cards.values()), "sounds,", round(size / 1e6, 1), "MB:", OUT)


if __name__ == "__main__":
    main()
