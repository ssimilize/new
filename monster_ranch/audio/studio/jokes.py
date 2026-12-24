"""Jokes: is every one of the own sounds (48 in Jokes.luau, the awakenings in Awakes.luau) clean, short, soft enough, and unlike all others?

  lune run audio/studio/score jokes && python audio/studio/jokes.py          the table and the closest pairs
  python audio/studio/jokes.py --sheet                                       also build/listen/jokes_<n>.png: envelope and spectrum of each
  python audio/studio/jokes.py --wav                                         also one wav for each in build/listen/jokes/
  python audio/studio/jokes.py --shelf                                       also writes LOUD in Jokes.luau, so each stands where SHELF says
  the same with the word awakes (score awakes, jokes.py awakes --shelf)      for the hero's awakenings

Only what changed since the last time is rendered again (build/score/jokes.pickle).

How far two sounds are apart: each is a picture of 24 bands by 40 moments of 60 ms (dB below its own peak, down to -36), and three more
things a child hears: how bright it is over time, how its tone moves, and its rhythm. 0 = the same, about 1 = two sounds picked at random.
"""
import hashlib, os, pickle, re, sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy.signal import sosfilt, stft

from judge import PHONE, load, loudest, path, weigh
from render import BUS, SR, voice, write

FLOOR, STEP, LONG = -36.0, 0.06, 40
EDGES = np.geomspace(90, 14000, 25)


# What a climb plays at is -21.5 LUFS, a fever -19: a trick is asked for, so it stands above the climb; the quiet jokes stay quiet.
SHELF = {
    -15.5: "finale.storm finale.strike finale.boing",
    -17: "finale.bath finale.burp finale.candy finale.catch finale.cheese finale.disco finale.popcorn finale.sun finale.tornado",
    -18: "trick.staticat trick.tempestray trick.wyrmlet trick.pebblet trick.lanternling trick.gulperling trick.yetikit trick.budling trick.eclipsette",
    -21: "trick.mochibun trick.aurowl trick.drizzlet trick.silklet trick.prismite trick.dawnling",
}
WANTED = {name: loud for loud, names in SHELF.items() for name in names.split()}
REST = -19.5
WORK = next((w for w in ("awakes", "sizes_takes", "sizes", "wilds_takes", "wilds", "growls") if w in sys.argv), "jokes")

# Sizes.luau: the larger the body, the louder, 3 to 6 dB a size. A step is heard a thousand times, a clash is the reason for the fight.
SIZES = {
    "step": (-34.5, -30.5, -25, -18.5), "drop": (-27, -22, -18, -14), "size": (-21.5, -20, -17.5, -14.5), "ring.pick": (-26, -26, -25, -24),
    "clash": (-17, -17, -15, -13.5), "clash/02": -17.5, "clash/03": -16.5, "size.no": -23, "lights/in": -20, "lights/out": -22, "ring.star/1": -20, "ring.star/2": -19.5,
    "ring.star/3": -18, "ring.bow": -18, "ring.sit": -19, "ring.win": -15.5, "ring.lose": -18, "ring.swap": -18, "hold.back": -18, "hold.keep": -19.5,
    "power.": (-23, -20.5, -17.5, -14.5), "hill.gong/1": -13, "hill.gong/2": -18, "hill.gong/3": -21, "hill.rise": -14, "hill.laugh": (-21, -20, -17.5, -14.5),
    "hill.pull": -24, "hill.hollow": -17, "hill.sleep": -18, "call": -16, "light/one": -23, "light/full": -20, "light.pour/1": -19, "light.pour/3": -17, "light.pour/8": -14.5, "light.fly": -25, "light.lies": -33,
    "heart.fly": -16.5, "giant.look": -18, "giant.stand": -13.5, "giant.step": -18, "giant.breath": -27, "ring.power": -13.5, "ring.power/slid": -17, "ring.ready": -23, "ring.stuff": -17.5, "poke/0": -29, "poke/1": -27, "poke/2": -25, "poke/3": -22, "law.golden": -17, "law.shadow": -17, "law.aurora": -17, "law.thunder": -15.5, "law.comet": -17, "law.candy": -17, "law.frost": -17, "law.ember": -17, "law.rainbow": -17, "law.prism": -17, 
    "crumb": -33, "cap.up/0": -20, "cap.up/1": -25, "cap.up/2": -29, "cap.wake": (-26, -24, -22, -20), "dizzy": (-26, -24, -22, -19), "stitch": -26, "egg.knock/1": -26, "egg.knock/2": -25, "egg.knock/3": -23, "hop.off": (-28, -26, -24, -19), "hop.on": (-26, -25, -23, -21), "hop.catch": -21, "hop.open": -17.5, "hop.flap": -26, "hop.down": -24,
    "morning": -20, "morning.tells": -24, "learnt": -18.5, "learnt.again": -26, "chain.bow": -24, "chain.flags": -23, "chain.paw": -16, "cloud.pat": -17, "cloud.take": -21, "cloud.drop": -23,
    "cloud.drink": -23, "cloud.drink/full": -20, "cloud.wring": -15, "cloud.front": -17, "cloud.meet": -14, "cloud.thanks": -21,
    "shape.out": -23, "shape.lit": -21, "shape.first": -16.5, "light.catch": -16, "shloop": (-24, -22, -19.5, -17), "topple": (-26, -23, -20, -16.5), "home.place": (-25, -23, -20, -17), "home.pocket": -23, "work": -30,
}
OTHER = {n.split("/")[0] for n in SIZES if n.startswith(("hill", "call", "home", "work", "topple", "shape", "shloop", "light.", "light/", "heart", "giant", "ring.power", "ring.ready", "ring.stuff", "poke", "cloud", "crumb", "hop", "morning", "learnt", "chain.", "cap.", "dizzy", "stitch", "egg.", "law."))} | {"power." + n for n in (
    "bolt updraft copy comet bubble float blackhole slam lasso cloud bloom echo").split()}


def sized(name):
    name = name.split("~")[0]
    if WORK == "growls":
        return (-22, -20, -17.5, -15)[int(name[-1])]
    if name in SIZES:
        return SIZES[name]
    what, body = (name.split("/") + ["0"])[:2]
    what = "power." if what.startswith("power.") else what
    if not isinstance(SIZES[what], tuple):
        return SIZES[what]
    at = max(int(c) for c in body if c.isdigit())  # a clash: the larger of the two
    return SIZES[what][at]


def wanted(name):
    """An awakening is the largest moment she has; its rise stays under it."""
    if WORK not in ("jokes", "awakes"):
        return sized(name)
    if name.startswith(("rise.", "awake.")):
        return -20.5 if name.startswith("rise.") else -15.5
    return WANTED.get(name.split("/")[0], REST)


def one(job):
    """One sound by itself, dry, and all that is measured of it."""
    score, voices, seconds = job
    y = np.zeros(int(seconds * SR))
    for v in voices:
        at, s, *_ = voice(score, v)
        k = int(at * SR)
        s = s[: len(y) - k]
        y[k : k + len(s)] += s * BUS["effects"]
    w = weigh(y)
    said, long, sharp = faults(y, w)
    if any(v[7] >= 8.99 for v in voices):
        said.append("a voice is at its limit")
    return dict(y=y.astype(np.float32), said=said, long=long, sharp=sharp, full=loudest(w), phone=loudest(weigh(sosfilt(PHONE, y))), feats=features(y))


def cuts(name=WORK):
    score = load(name)
    marks, jobs, keys = score["marks"], {}, {}
    head = {k: v for k, v in score.items() if k not in ("voices", "marks")}
    with open(__file__, "rb") as f:
        tool = f.read()
    for i, m in enumerate(marks):
        end = marks[i + 1]["t"] if i + 1 < len(marks) else score["seconds"]
        voices = [[v[0], round(v[1] - m["t"], 5), *v[2:]] for v in score["voices"] if m["t"] - 0.001 <= v[1] < end - 0.001]
        jobs[m["name"]] = (head, voices, end - m["t"])
        keys[m["name"]] = hashlib.sha1(tool + repr(jobs[m["name"]]).encode()).hexdigest()
    store = path("build", "score", name + ".pickle")
    try:
        with open(store, "rb") as f:
            had = pickle.load(f)
    except (OSError, EOFError, pickle.PickleError):
        had = {}
    new = [n for n in jobs if keys[n] not in had]
    if new:
        for n in new:  # one process: each further one costs a gigabyte for Numba and saves little
            had[keys[n]] = one(jobs[n])
            had[keys[n]]["y"] = had[keys[n]]["y"][: int((had[keys[n]]["long"] + 0.2) * SR)]
    had = {k: had[k] for k in keys.values()}
    with open(store, "wb") as f:
        pickle.dump(had, f)
    return {n: had[keys[n]] for n in jobs}


def shelf(sounds):
    """LOUD times what is missing to the wanted place."""
    if WORK in ("sizes", "wilds"):
        return shelf_sizes(sounds)
    file = path("core", "client", "Stage", WORK.capitalize() + ".luau")
    text = open(file, encoding="utf8").read()
    a, b = text.index("local LOUD"), text.index("}\n", text.index("local LOUD")) + 2
    now = {n: float(v) for n, v in re.findall(r'\["([\w./]+)"\] = ([\d.]+)', text[a:b])}
    off = {}
    for n, got in sounds.items():
        off[n] = wanted(n) - got["full"]
        now[n] = now.get(n, 1) * 10 ** (off[n] / 20)
    rows = "".join(f'\t["{n}"] = {now[n]:.3g},\n' for n in sorted(sounds))
    text = text[:a] + "local LOUD: { [string]: number } = {\n" + rows + "}\n" + text[b:]
    open(file, "w", encoding="utf8", newline="\n").write(text)
    print("shelf:", sum(abs(v) > 1 for v in off.values()), "were more than 1 dB off")


def shelf_sizes(sounds):
    # A score is made with the shelf of its day: the same one twice would push everything twice as far.
    stamp, own = path("build", "score", WORK + ".shelved"), hashlib.sha1(open(path("build", "score", WORK + ".json"), "rb").read()).hexdigest()
    if os.path.exists(stamp) and open(stamp).read() == own:
        print("shelf: already written from this score; play it again first (lune run audio/studio/score " + WORK + ")")
        return
    open(stamp, "w").write(own)
    file = path("core", "client", "Stage", "SizesShelf.luau")
    text = open(file, encoding="utf8").read()
    now = {n: float(v) for n, v in re.findall(r'\["([\w./]+)"\] = ([\d.]+)', text)}
    off = {n: wanted(n) - got["full"] for n, got in sounds.items()}
    for n, more in off.items():
        now[n] = now.get(n, 1) * 10 ** (more / 20)
    mine = {n: v for n, v in now.items() if n in sounds or (WORK == "sizes") == (re.split(r"[/]", n)[0] in OTHER)}
    rows = "".join(f'\t["{n}"] = {v:.3g},\n' for n, v in sorted(mine.items()))
    open(file, "w", encoding="utf8", newline="\n").write(text[: text.index("return {")] + "return {\n" + rows + "}\n")
    print("shelf:", sum(abs(v) > 1 for v in off.values()), "were more than 1 dB off")


def picture(y):
    f, t, S = stft(y, SR, nperseg=2048, noverlap=2048 - 441)
    P = np.abs(S) ** 2
    bands = np.array([P[(f >= lo) & (f < hi)].sum(0) if ((f >= lo) & (f < hi)).any() else P[np.argmin(abs(f - (lo * hi) ** 0.5))] for lo, hi in zip(EDGES, EDGES[1:])])
    n = int(STEP * SR / 441)
    bands = bands[:, : n * LONG]
    bands = np.pad(bands, ((0, 0), (0, max(0, n * LONG - bands.shape[1])))).reshape(24, LONG, n).mean(2)
    return bands


def features(y):
    w = weigh(y)
    bands = picture(w)
    db = np.clip(10 * np.log10(bands / bands.max() + 1e-9), FLOOR, 0) / -FLOOR + 1  # 0 to 1
    power = bands.sum(0)
    loud = np.clip(10 * np.log10(power / power.max() + 1e-9), FLOOR, 0) / -FLOOR + 1
    centre = (bands * np.arange(24)[:, None]).sum(0) / (power + 1e-9) / 24 * (loud > 0.15)
    # rhythm: rises of loudness in 20 ms steps
    e = np.sqrt(np.convolve(w**2, np.ones(882) / 882, "same"))[:: 441]
    rise = np.maximum(0, np.diff(20 * np.log10(e / e.max() + 0.01), prepend=-40))
    rise = np.convolve(rise, np.hanning(9), "same")[: 240]
    rise = np.pad(rise, (0, 240 - len(rise)))
    return db, loud, centre, rise / (np.linalg.norm(rise) + 1e-9)


def apart(a, b):
    out = []
    for shift in (-1, 0, 1):  # a beat a little earlier is no other sound
        out.append(np.sqrt(((a[0] - np.roll(b[0], shift, 1)) ** 2).mean()) / np.sqrt(((a[0] ** 2).mean() + (b[0] ** 2).mean()) / 2))
    colour = np.abs(a[2] - b[2]).mean() * 4
    rhythm = 1 - max((a[3] * np.roll(b[3], s)).sum() for s in range(-4, 5))
    return 0.6 * min(out) + 0.2 * min(1.5, colour) + 0.2 * rhythm


def faults(y, w):
    said = []
    e = np.sqrt(np.convolve(y**2, np.ones(220) / 220, "same"))
    top = e.max()
    on = np.nonzero(e > top * 0.02)[0]
    long = (on[-1]) / SR
    # a click: a jump of one sample to the next that nothing around it explains
    d = np.abs(np.diff(y))
    calm = np.convolve(d, np.ones(441) / 441, "same") + top * 0.004
    ratio = d / calm
    at = int(ratio.argmax())
    if ratio[at] > 14 and d[at] > top * 0.12:
        said.append(f"click at {at / SR:.2f} ({ratio[at]:.0f}x)")
    X = np.abs(np.fft.rfft(w)) ** 2
    f = np.fft.rfftfreq(len(w), 1 / SR)
    sharp = X[(f > 2500) & (f < 5500)].sum() / X.sum()
    if sharp > 0.55:
        said.append(f"sharp {sharp:.0%}")
    return said, long, sharp


def main():
    got = cuts()
    feats, sounds = {n: g["feats"] for n, g in got.items()}, {n: g["y"] for n, g in got.items()}
    for name, g in got.items():
        said, lost = list(g["said"]), g["full"] - g["phone"]
        if g["long"] > (9 if WORK not in ("jokes", "awakes") else 2.45 if name.startswith(("finale", "awake")) else 1.08 if name.startswith("rise") else 2.35):
            said.append(f"long {g['long']:.2f}")
        if lost > (4 if WORK in ("jokes", "awakes") else 7):
            said.append(f"loses {lost:.0f} dB on a phone")
        if "--all" in sys.argv or said:
            print(f"{name:26}{g['full']:7.1f} LUFS phone {g['phone']:6.1f}  {g['long']:4.2f} s  sharp {g['sharp']:4.0%}  peak {np.abs(g['y']).max():.2f}  {'; '.join(said)}")
        if "--wav" in sys.argv:
            write(WORK + "/" + name.replace("/", "_"), g["y"])
    if "--shelf" in sys.argv:
        shelf(got)
    names = list(feats)
    pairs = sorted((apart(feats[a], feats[b]), a, b) for i, a in enumerate(names) for b in names[i + 1 :] if a.split("/")[0] != b.split("/")[0])
    every = np.array([p[0] for p in pairs])
    print(f"\napart: median {np.median(every):.2f}, 5 % {np.percentile(every, 5):.2f}, least {every[0]:.2f}; the closest:")
    for d, a, b in pairs[:14]:
        print(f"  {d:.2f}  {a}  ~  {b}")
    if WORK == "sizes":  # how far the nine stuffs of one body are apart, and one body from the next
        for what in ("step", "drop", "size"):
            for b in range(4):
                own = [n for n in names if re.match(rf"{what}/{b}u?/\w", n)]
                near = [n for n in names if re.match(rf"{what}/{b + 1}u?/\w", n)]
                if own and near:
                    print(f"  {what} {b}: stuffs {np.median([apart(feats[a], feats[c]) for i, a in enumerate(own) for c in own[i + 1:]]):.2f}, "
                          f"from the next size {np.median([apart(feats[a], feats[c]) for a in own for c in near]):.2f}")
        small = {n: features(sosfilt(PHONE, sounds[n])) for n in names if re.match(r"(step|drop|size)/[23]d?$|clash/(22|33)$", n)}
        for what, house, hill in (("step", "step/2", "step/3"), ("drop", "drop/2", "drop/3"), ("clash", "clash/22", "clash/33")):
            if house in small and hill in small:
                print(f"  on a phone a hill and a house, {what}: {apart(small[house], small[hill]):.2f} apart, {got[hill]['phone'] - got[house]['phone']:+.1f} dB")
    if "--sheet" in sys.argv:
        sheet(sounds)


def sheet(sounds, per=20):
    font = ImageFont.truetype("C:/Windows/Fonts/segoeui.ttf", 15)
    names = list(sounds)
    for page in range(0, len(names), per):
        img = Image.new("RGB", (5 * 300, 4 * 210), "#14161f")
        d = ImageDraw.Draw(img)
        for i, name in enumerate(names[page : page + per]):
            x, y = i % 5 * 300 + 6, i // 5 * 210 + 4
            d.text((x, y), name, font=font, fill="#fff")
            w = sounds[name]
            f, t, S = stft(w, SR, nperseg=2048, noverlap=2048 - 441)
            P = 20 * np.log10(np.abs(S) + 1e-7)
            P -= P.max()
            for col in range(288):
                c = int(col / 288 * 2.5 * SR / 441)
                if c >= P.shape[1]:
                    break
                for r in range(56):
                    lo = 90 * (12000 / 90) ** (r / 56)
                    k = max(1, int(lo / SR * 2048))
                    k2 = max(k + 1, int(lo * 1.09 / SR * 2048))
                    v = np.clip((P[k:k2, c].max() + 50) / 50, 0, 1)
                    d.rectangle([x + col, y + 194 - r * 3 - 3, x + col, y + 194 - r * 3], fill=(int(255 * v), int(210 * v * v), int(60 + 80 * (1 - v))))
            for s in range(1, 5):
                d.line([(x + s * 0.5 / 2.5 * 288, y + 190), (x + s * 0.5 / 2.5 * 288, y + 198)], fill="#fff")
        img.save(path("build", "listen", f"{WORK}_{page // per + 1}.png"))


if __name__ == "__main__":
    main()
