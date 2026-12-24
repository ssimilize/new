"""What the pitch video shows, says and plays when. 120 beats a minute: one beat is 0.5 s, a bar 2 s; every cut lies on a beat.

  TAKES   which recording a shot comes from (build/pitch/raw/<take>.json)
  CLIPS   film seconds and seconds of the shot in pairs; between two pairs the shot runs evenly
  WORDS   what is written; HITS the picture jumps, FLASHES it turns white
  MUSIC   what the band of the game plays; SOUNDS what is added by hand to the sounds that were filmed (cut.py --sounds)
"""
LONG, FADE = 60.0, 0.5
GOLD, PINK, MINT, WHITE = (255, 214, 64), (255, 140, 190), (150, 240, 200), (255, 255, 255)
LOUD = "LuckiestGuy-Regular.ttf"

TAKES = {
    "small": "f4", "grow": "g1", "big": "f4", "hatch": "f7", "hello": "f7",
    "geyser": "g1", "whirl": "g1", "copter": "g1", "moonball": "g1", "bigbang": "g1", "premiere": "g1", "mossball": "g1", "updraft": "g1",
    "be": "h2", "foxlantern": "h1", "dragonlord": "h1", "crosswind": "h1", "stitches": "h1", "lanternmoth": "h1", "hatched": "h1", "comet": "h1", "gemqueen": "h1",
    "dream_comet": "f1", "dream_fox": "f1", "pile": "f7", "title": "h1",
}


def clip(shot, *points, **more):
    return {"take": TAKES[shot], "shot": shot, "map": [(points[i], points[i + 1]) for i in range(0, len(points), 2)], **more}


def row(begin, step, shots, **more):
    """Quick cuts: each (shot, second) is seen for `step` seconds from that second of the shot on."""
    return [clip(shot, begin + i * step, at, begin + (i + 1) * step, at + step, **more) for i, (shot, at) in enumerate(shots)]


PETS = [("geyser", 2.2), ("copter", 2.6), ("mossball", 1.5), ("updraft", 2.5), ("moonball", 3.9), ("bigbang", 6.9)]
HEROES = [("foxlantern", 7.6), ("dragonlord", 7.8), ("crosswind", 6.9), ("comet", 7.6), ("hatched", 7.2)]
CLIPS = [
    # Small pet, small jump
    clip("small", 0, 1.125, 16 / 60, 1.125 + 16 / 60), # then the camera would go through a white flower for five pictures
    clip("small", 16 / 60, 1.485, 3, 1.485 + 3 - 16 / 60),
    clip("small", 3, 9.17, 4, 10.17),
    # She is fed and grows: bursts at 5, 6, 7
    clip("grow", 4, 1.02, 8, 5.02),
    # Big pet, big jump: one ride through eight worlds to the Moon. Two takes of the same flight, cut at a gate: each is
    # smooth where the other one stood still for a moment.
    clip("big", 8, 0.9, 9, 1.9),
    clip("big", 9, 2.72, 12, 5.72),
    clip("big", 12, 5.72, 26, 19.72, take="f6"),
    clip("big", 26, 19.72, 28, 21.72, take="f6"),
    clip("big", 28, 23.9, 29, 24.9, take="f6"),
    clip("big", 29, 26.1, 30, 27.1, take="f6"),
    # An eye in the crack, the egg shakes, and the baby looks at whoever is watching
    clip("hatch", 30, 1.5, 30.5, 2.0),
    clip("hatch", 30.5, 2.55, 31, 3.05),
    clip("hello", 31, 4.25, 32, 5.25),
    *row(32, 1, PETS),
    # Eight outfits, the second four twice as fast; then what they turn into
    clip("be", 38, 0, 39.5, 1.5),
    clip("be", 39.5, 1.52, 40, 2.01, 41, 4), # the fourth has no face yet in her first picture
    *row(41, 1, HEROES),
    *row(46, 0.5, [("dream_comet", 7.2), ("dream_comet", 7.8), ("dream_comet", 12.1), ("dream_fox", 6.0)]),
    clip("dream_fox", 48, 6.9, 49, 7.9),
    *row(49, 0.5, [("dream_fox", 8.8), ("dream_fox", 12.7)]),
    # A pile of giants: a landing on every beat, the smallest last, the bang on 53.5
    clip("pile", 50, 2.99, 54, 6.99),
    clip("title", 54, 0.2, 60, 6.2),
]

WORLDS = ["TOON MEADOWS", "JELLY LAGOON", "CLAY CANYON", "PLUSH HILLS", "FOIL FAIR", "PAINTED FOREST", "FILM CITY", "FLUFF PEAKS"]
WORDS = [
    {"text": "SMALL PET.", "at": (0.15, 1.95), "size": 140},
    {"text": "SMALL JUMP.", "at": (2.3, 3.95), "size": 140},
    {"text": "FEED HER STARS.", "at": (4.05, 4.95), "size": 130},
    {"text": "BIG.", "at": (5, 5.95), "size": 150},
    {"text": "BIGGER.", "at": (6, 6.95), "size": 190},
    {"text": "GIANT!", "at": (7, 7.95), "size": 260, "font": LOUD, "colour": GOLD, "place": (0.5, 0.8)},
    {"text": "BIG PET.", "at": (8.1, 9.75), "size": 140},
    {"text": "BIG JUMP!", "at": (10, 11.8), "size": 270, "font": LOUD, "colour": GOLD, "place": (0.5, 0.78), "turn": -4},
    *[{"text": name, "at": (10 + 2 * i, 11.85 + 2 * i), "size": 92, "place": (0.5, 0.9), "turn": 0} for i, name in enumerate(WORLDS) if i > 0],
    {"text": "THE MOON", "at": (26.2, 28.9), "size": 150, "place": (0.5, 0.86), "turn": 0},
    {"text": "FIND EGGS.", "at": (29.05, 30.9), "size": 140},
    {"text": "HELLO!", "at": (31, 31.95), "size": 150},
    {"text": "EVERY PET HAS\nITS OWN TRICKS.", "at": (32.1, 35.95), "size": 104, "place": (0.5, 0.82)},
    {"text": "BE ANYONE.", "at": (38.05, 40.95), "size": 140},
    {"text": "AWAKEN!", "at": (41, 42.95), "size": 210, "font": LOUD, "colour": GOLD, "place": (0.5, 0.86)},
    {"text": "A DREAM WORLD\nEVERY DAY.", "at": (46.1, 48.4), "size": 104, "place": (0.5, 0.82)},
    {"text": "STACK THEM UP.", "at": (50.05, 53.4), "size": 130, "place": (0.5, 0.86)},
    {"text": "MONSTER RANCH", "at": (54, 60), "size": 210, "font": LOUD, "colour": GOLD, "place": (0.5, 0.2), "turn": -2, "grow": 0.3, "out": False},
    {"text": "HOW HIGH CAN YOU GO?", "at": (56, 60), "size": 104, "place": (0.5, 0.35), "turn": -2, "out": False},
]
HITS = [
    {"at": 2, "zoom": 0.04, "shake": 5},
    {"at": 5, "zoom": 0.03}, {"at": 6, "zoom": 0.04}, {"at": 7, "zoom": 0.06, "shake": 8},
    {"at": 10, "zoom": 0.1, "shake": 18},
    *[{"at": t, "zoom": 0.05, "shake": 7} for t in range(12, 26, 2)],
    {"at": 26, "zoom": 0.08, "shake": 10},
    {"at": 31, "zoom": 0.07, "shake": 6},
    *[{"at": t, "zoom": 0.035} for t in range(32, 39)],
    *[{"at": t, "zoom": 0.02} for t in (38.5, 39, 39.5, 40, 40.25, 40.5, 40.75)],
    *[{"at": t, "zoom": 0.06, "shake": 6} for t in range(41, 46)],
    *[{"at": t, "zoom": 0.03} for t in (46, 46.5, 47, 47.5, 48, 49, 49.5)],
    *[{"at": 50 + 0.5 * i, "zoom": 0.02 + 0.006 * i, "shake": 4 + 2 * i} for i in range(5)],
    {"at": 53.5, "zoom": 0.08, "shake": 16},
    {"at": 54, "zoom": 0.1, "shake": 18},
]
FLASHES = [{"at": 10, "white": 0.7}, {"at": 26, "white": 0.95, "long": 0.4}, {"at": 31, "white": 0.9, "long": 0.25}, {"at": 41, "white": 0.7}, {"at": 54, "white": 1.0, "long": 0.5}]

# Sounds the takes do not have by themselves: what the pets do, what the outfits and the awakenings need.
SOUNDS = [
    [31.0, "play", "hatch", {}], [31.25, "play", "giggle", {"pitch": 1.2}], [31.6, "play", "squeak", {"volume": 0.8, "pitch": 1.1}],
    [32.0, "play", "whoosh", {}], [32.1, "play", "bubble", {"volume": 0.8}], [32.5, "play", "bubble", {"volume": 0.7, "pitch": 1.2}],
    [33.0, "play", "spin", {"volume": 0.8}], [33.3, "play", "chuff", {"volume": 0.7}], [33.6, "play", "chuff", {"volume": 0.7, "pitch": 1.15}],
    [34.0, "play", "roll", {}], [34.35, "play", "giggle", {"volume": 0.9, "pitch": 1.15}], [34.6, "play", "bounce", {"volume": 0.8}],
    [35.0, "play", "gust", {}], [35.3, "play", "surprised", {"volume": 0.9}],
    [36.0, "play", "bounce", {}], [36.4, "play", "giggle", {"volume": 0.9}],
    [37.0, "play", "charge", {"volume": 0.8}], [37.5, "play", "bang", {"volume": 0.9}],
    *[[t, "play", "poof", {"volume": 0.8, "pitch": 1 + 0.05 * i}] for i, t in enumerate((38, 38.5, 39, 39.5, 40, 40.25, 40.5, 40.75))],
    [40.55, "play", "charge", {"volume": 0.8}],
    [41, "play", "legendary", {}], [42, "play", "thunder", {"volume": 0.9}], [43, "play", "clunk", {"volume": 0.9}], [43.1, "play", "surprised", {"volume": 0.8, "pitch": 0.6}], [44, "play", "rocket", {"volume": 0.9}],
    [45, "play", "cheer", {}],
    *[[t, "play", "whoosh", {"volume": 0.7, "pitch": 0.9 + 0.08 * i}] for i, t in enumerate((46, 46.5, 47, 47.5, 48, 49, 49.5))],
    [54, "play", "fanfare", {}], [54.3, "play", "cheer", {}], [56, "play", "star", {}], [58, "play", "giggle", {"volume": 0.8}],
]
MUSIC = [
    [0, "world", "toon"], [0, "energy", 0.45], [0, "mark", "small pet"],
    [3.98, "energy", 0.65], [3.98, "mark", "feed"],
    [7.98, "hush", {"roll": 0.25}], [8.6, "hush", {"roll": 0.55}], [9.2, "hush", {"roll": 1}], [9.75, "hush", {}],
    [10, "energy", 0.7], [10, "bang", "toon"],
    *[r for i, name in enumerate(["jelly", "clay", "plush", "foil", "painted", "film", "fluff"]) for r in (
        [11.7 + 2 * i, "world", name], [12 + 2 * i, "mark", name], [12 + 2 * i, "hit", "crash", {"gain": 0.5}])],
    [15.7, "energy", 1],
    [25.2, "hush", {"roll": 0.7}],
    [25.98, "world", "moon"], [25.98, "hush", {"chord": True}], [25.98, "mark", "moon"],
    [29.98, "world", "toon"], [29.98, "hush", {"roll": 0.35}], [29.98, "mark", "egg"], [31, "hush", {"roll": 0.9}],
    [32, "energy", 1], [32, "bang", "pets"], # a new song at the bang itself would begin softly
    [38, "hit", "crash", {"gain": 0.7}], [38, "mark", "heroes"],
    [41, "hit", "crash", {"gain": 0.8}], [41, "mark", "awaken"],
    [45.7, "world", "neon"], [46, "hit", "crash", {"gain": 0.7}], [46, "mark", "dreams"],
    [47.7, "world", "kaiju"],
    [49.98, "world", "toon"], [49.98, "hush", {"roll": 0.2}], [49.98, "mark", "pile"],
    *[[49.98 + 0.5 * i, "hush", {"roll": round(0.2 + 0.13 * i, 2)}] for i in range(1, 7)],
    [53.4, "hush", {}], [53.5, "hit", "crash", {"gain": 0.7}],
    [54, "energy", 1], [54, "bang", "title"],
    [56, "hush", {"chord": True}],
]
