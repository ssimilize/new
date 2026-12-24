"""Judge: ears made of numbers. Reads scores, renders them and says what a listener would complain about.

  python audio/studio/judge.py songs [name ...]    loudness of every section and part, how clear the tune is, harmony, melody;
                                                   a picture of every bar in build/listen/<name>.png, and the wav
  python audio/studio/judge.py harmony [name ...]  rubs of a semitone, how much of the tune comes back
  python audio/studio/judge.py masking flight      which effects drown in the music on a phone
  python audio/studio/judge.py notes               loudness and pitch of one note of every instrument
  python audio/studio/judge.py list <score>        every marked thing in a score: loudness, length, brightness, click

Loudness is LUFS (K weighting). "phone" is the same behind a small speaker: nothing below 350 Hz.
"""
import sys, math, json
from concurrent.futures import ProcessPoolExecutor

import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy.signal import lfilter, butter, sosfilt, stft

from render import SR, load, mix, path, write, voice, source, limit

K1 = ([1.5308412300498355, -2.6509799951536985, 1.1690790799210682], [1.0, -1.6636551132560202, 0.7125954280732254])
K2 = ([1.0, -2.0, 1.0], [1.0, -1.9891696736297957, 0.9891990357870394])
PHONE = butter(4, 350, "high", fs=SR, output="sos")
NAMES = "C C# D Eb E F F# G Ab A Bb B".split()
SONGS = "toon jelly clay plush foil painted film fluff moon shrine kaiju neon comic temple halls castle toys sugar".split()
PARTS = "tune under third octave pad chop arp bass kick snare fill hat extra crash roll".split()
COLOURS = dict(tune="#ffcf38", under="#ff8a5c", third="#ffe9a0", octave="#fff6d0", pad="#5a6ea8", chop="#6fc7ff", arp="#a6f0c6",
               bass="#d06bff", kick="#ff5470", snare="#ff9ab0", fill="#ff9ab0", hat="#8a93a8", extra="#c2a27a", crash="#ffffff", roll="#ff7a45")
FONT = ImageFont.truetype("C:/Windows/Fonts/segoeui.ttf", 13)
BIG = ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf", 17)


def weigh(y):
    return lfilter(*K2, lfilter(*K1, y))


def lufs(w):  # of a weighted signal
    return -0.691 + 10 * np.log10(np.mean(w**2) + 1e-10)


def loudest(w, seconds=0.4):
    n = int(seconds * SR)
    if len(w) < n:
        w = np.pad(w, (0, n - len(w)))
    c = np.cumsum(np.concatenate([[0], w**2]))
    return -0.691 + 10 * np.log10(((c[n:] - c[:-n]) / n).max() + 1e-10)


def pitch(y, near):
    """The strongest partial next to `near` Hz, in cents beside it."""
    n = 1 << 17
    m = min(len(y), int(0.5 * SR))
    X = np.abs(np.fft.rfft(y[:m] * np.hanning(m), n))
    f = np.fft.rfftfreq(n, 1 / SR)
    band = (f > near * 0.9) & (f < near * 1.12)
    return 1200 * math.log2(f[band][np.argmax(X[band])] / near)


def bright(y):
    X = np.abs(np.fft.rfft(y)) ** 2
    f = np.fft.rfftfreq(len(y), 1 / SR)
    return float((X * f).sum() / (X.sum() + 1e-12))


def notes():
    score = load("instruments")
    marks = score["marks"]
    rows = []
    for i, mark in enumerate(marks):
        a = mark["t"]
        mine = [v for v in score["voices"] if a - 0.01 <= v[1] < a + 2.9]
        first, parts = mine[0], [voice(score, v) for v in mine]
        y = np.zeros(int(3 * SR))
        for at, s, *_ in parts:
            k = int((at - a) * SR)
            k = max(k, 0)
            s = s[: len(y) - k]
            y[k : k + len(s)] += s
        midi = parts[0][5]
        w = weigh(y)
        rows.append((mark["name"], loudest(w), loudest(weigh(sosfilt(PHONE, y))), abs(y).max(),
                     pitch(y, 440 * 2 ** ((midi + score["rows"][first[0] - 1].get("semis", 0) - 69) / 12)) if midi else None, bright(y)))
    return rows


def key_of(score, a, b):
    """Krumhansl's profiles against the notes: which key is it?"""
    major = np.array([6.35, 2.23, 3.48, 2.33, 4.38, 4.09, 2.52, 5.19, 2.39, 3.66, 2.29, 2.88])
    minor = np.array([6.33, 2.68, 3.52, 5.38, 2.60, 3.53, 2.54, 4.75, 3.98, 2.69, 3.34, 3.17])
    h = np.zeros(12)
    for v in score["voices"]:
        if v[11] and a <= v[1] < b:
            h[int(v[11]) % 12] += min(v[5], 1) * v[7]
    best = max(((np.corrcoef(np.roll(p, k), h)[0, 1], NAMES[k] + s) for k in range(12) for p, s in ((major, ""), (minor, "m"))))
    return best[1]


def sections(score):
    marks = score["marks"]
    out = []
    for i, m in enumerate(marks):
        end = marks[i + 1]["t"] if i + 1 < len(marks) else score["seconds"]
        out.append((m["name"], m["t"], end))
    return out


def melody(score, a, b):
    seen, notes = set(), []
    for v in sorted(score["voices"], key=lambda v: v[1]):
        if v[10] == "tune" and v[11] and a - 0.02 <= v[1] < b - 0.02 and round(v[1], 3) not in seen:
            seen.add(round(v[1], 3))
            notes.append((v[1], int(v[11])))
    if len(notes) < 3:
        return "-"
    m = [n for _, n in notes]
    leaps = [abs(q - p) for p, q in zip(m, m[1:])]
    step = sum(1 for l in leaps if l <= 2) / len(leaps)
    big = sum(1 for l in leaps if l > 9)
    return f"{min(m)}-{max(m)} mean {np.mean(m):.0f}, {len(m)/(b-a):.1f}/s, steps {step:.0%}, leaps>9: {big}"


def song(name):
    score, stems = load(name), {}
    y = mix(score, stems=stems)
    write(name, y)
    out = limit(y, 0.89)
    w, wp = weigh(out), weigh(sosfilt(PHONE, out))
    ws = {p: weigh(s * 0.55) for p, s in stems.items()}
    rest = {}
    lines = [f"== {name}  peak before the limiter {abs(y).max():.2f}"]
    cut = lambda s, a, b: s[int(a * SR) : int(b * SR)]
    tune = stems.get("tune", np.zeros(len(y)))
    others = sum(s for p, s in stems.items() if p not in ("tune", "third", "octave"))
    for label, a, b in sections(score):
        if b - a < 1:
            continue
        own = lufs(cut(ws.get("tune", w * 0), a, b))
        own = own if own > -60 else lufs(cut(w, a, b))  # a roll has no tune: beside the whole
        parts = " ".join(f"{p}{lufs(cut(ws[p], a, b)) - own:+.0f}" for p in PARTS if p in ws and p != "tune" and lufs(cut(ws[p], a, b)) > -55)
        # How often the tune stands out in the bands where it lives (350 Hz to 5 kHz), a 23 ms frame at a time.
        f, _, T = stft(cut(tune, a, b), SR, nperseg=2048, noverlap=1024)
        _, _, O = stft(cut(others, a, b), SR, nperseg=2048, noverlap=1024)
        band = (f > 300) & (f < 5000)
        T, O = np.abs(T[band]) ** 2, np.abs(O[band]) ** 2
        sounding = T.sum(0) > T.sum(0).max() * 0.02
        peak = T.argmax(0)
        k = np.arange(T.shape[1])
        near = lambda Z: sum(Z[np.clip(peak + d, 0, Z.shape[0] - 1), k] for d in (-2, -1, 0, 1, 2))
        clear = (near(T) > near(O) * 1.6)[sounding].mean() if sounding.any() else 0
        lines.append(f"{label:7} {lufs(cut(w, a, b)):6.1f} LUFS phone {lufs(cut(wp, a, b)):6.1f}  tune clear {clear:4.0%}  key {key_of(score, a, b):3} | {parts}")
        lines.append(f"{'':7} tune {melody(score, a, b)}")
    picture(name, score, out, w)
    return "\n".join(lines)


def notes_of(score, part, a, b):
    seen = {}
    for v in score["voices"]:
        if v[10] == part and v[11] and a - 0.02 <= v[1] < b - 0.02:
            seen[(round((v[1] - a) / 0.125), int(v[11]))] = v[5]
    return sorted((s, m, d / 0.125) for (s, m), d in seen.items())


def harmony(name):
    """Without rendering: rubs between the tune and what sounds with it, how much of the tune comes back, its range."""
    score, lines = load(name), []
    for label, a, b in sections(score):
        tune = notes_of(score, "tune", a, b)
        if len(tune) < 6:
            continue
        rubs, held = [], 0
        for part in ("pad", "under", "third", "bass"):
            for s2, m2, d2 in notes_of(score, part, a, b):
                for s, m, d in tune:
                    long = min(s + d, s2 + min(d2, 16)) - max(s, s2)
                    if long >= 3 and abs(m - m2) % 12 in (1, 11) and abs(m - m2) < 25:
                        rubs.append(f"{part}@{max(s, s2) / 16:.1f}:{NAMES[m % 12]}/{NAMES[m2 % 12]}")
            held += 1
        bars = {}
        for s, m, d in tune:
            bars.setdefault(s // 16, []).append((s % 16, m))
        rhythms = [tuple(s for s, _ in v) for v in bars.values()]
        shapes = [tuple((s, m - v[0][1]) for s, m in v) for v in bars.values()]
        again = lambda x: 1 - len(set(x)) / len(x)
        lines.append(f"{name:8}{label:7} rhythm returns {again(rhythms):4.0%} shape {again(shapes):4.0%} range {max(m for _, m, _ in tune) - min(m for _, m, _ in tune):2}  rubs {len(rubs)} {' '.join(rubs[:7])}")
    return "\n".join(lines)


def picture(name, score, y, w):
    """Every bar: the notes by part, the loudness, the spectrum."""
    wide, per = 2000, 32.0  # seconds a row
    rows = math.ceil(score["seconds"] / per)
    high, x0 = 330, 46
    img = Image.new("RGB", (wide, 40 + rows * high), "#14161f")
    d = ImageDraw.Draw(img)
    d.text((10, 8), f"{name}: every bar", font=BIG, fill="#fff")
    for i, p in enumerate(PARTS):
        d.text((260 + i * 78, 10), p, font=FONT, fill=COLOURS[p])
    px = (wide - x0 - 10) / per
    f, tt, S = stft(y, SR, nperseg=4096, noverlap=2048)
    S = 20 * np.log10(np.abs(S) + 1e-6)
    edges = np.geomspace(60, 14000, 60)
    bands = np.array([S[(f >= lo) & (f < hi)].max(0) if ((f >= lo) & (f < hi)).any() else S[np.argmin(abs(f - lo))] for lo, hi in zip(edges, edges[1:])])
    for r in range(rows):
        top, a = 40 + r * high, r * per
        for s in range(int(per * 2) + 1):  # beats
            x = x0 + s * 0.5 * px
            d.line([(x, top), (x, top + high - 12)], fill="#2b3044" if s % 4 else "#4a5270")
        lo, hi = 36, 100
        ph = 190
        for octave in range(36, 101, 12):
            yy = top + ph - (octave - lo) / (hi - lo) * ph
            d.line([(x0, yy), (wide - 10, yy)], fill="#2b3044")
            d.text((8, yy - 8), f"C{octave // 12 - 1}", font=FONT, fill="#7a829a")
        drum = {"kick": 0, "snare": 1, "fill": 1, "hat": 2, "extra": 3, "crash": 4, "roll": 5}
        for v in sorted(score["voices"], key=lambda v: v[10] == "tune"):
            t = v[1] - a
            if not (0 <= t < per):
                continue
            x, part = x0 + t * px, v[10]
            colour = COLOURS.get(part, "#ffffff")
            if v[11]:
                yy = top + ph - (v[11] - lo) / (hi - lo) * ph
                d.rectangle([x, yy - 2, x + max(3, min(v[5], 2) * px - 1), yy + (2 if part == "tune" else 0)], fill=colour)
            elif part in drum:
                yy = top + ph + 6 + drum[part] * 5
                d.rectangle([x, yy, x + 3, yy + 3], fill=colour)
        for m in score["marks"]:
            if a <= m["t"] < a + per:
                x = x0 + (m["t"] - a) * px
                d.line([(x, top), (x, top + high - 12)], fill="#ff5470", width=2)
                d.text((x + 4, top), m["name"], font=BIG, fill="#ff9ab0")
        st = top + ph + 40
        for i, t in enumerate(tt):
            if a <= t < a + per:
                x = x0 + (t - a) * px
                for b in range(len(bands)):
                    v = np.clip((bands[b, i] + 75) / 60, 0, 1)
                    yy = st + 80 - b * 80 / len(bands)
                    d.rectangle([x, yy - 2, x + 3, yy], fill=(int(40 + 215 * v), int(20 + 180 * v * v), int(80 + 60 * (1 - v))))
        n = int(0.4 * SR)
        points = []
        for t in np.arange(a, min(a + per, len(y) / SR - 0.4), 0.2):
            points.append((x0 + (t - a) * px, st + 80 - np.clip((lufs(w[int(t * SR) : int(t * SR) + n]) + 45) / 35, 0, 1) * 80))
        if len(points) > 1:
            d.line(points, fill="#ffffff", width=2)
    img.save(path("build", "listen", name + ".png"))


def masking(name):
    """Every named effect against all that sounds with it, on a phone: how far it stands out in its own strongest thirds of an octave."""
    score = load(name)
    groups = {}
    for v in score["voices"]:
        if v[9] == "effects" and v[10]:
            key = (v[10], round(v[1] * 8) if v[10] != "note" else round(v[1] * 16))
            groups.setdefault(key, []).append(v)
    everything = mix(score, wet=False)
    edges = 350 * 2 ** (np.arange(0, 14) / 3)
    found = {}
    n = int(0.18 * SR)
    window = np.hanning(n * 2)[n // 2 : n // 2 + n]
    f = np.fft.rfftfreq(n, 1 / SR)
    for (what, _), voices in groups.items():
        a = int(min(v[1] for v in voices) * SR)
        own = np.zeros(n)
        for v in voices:
            at, y, *_ = voice(score, v)
            i = int(at * SR) - a
            if i < n:
                own[i : i + len(y)] += y[: n - i] * 0.8
        rest = everything[a : a + n]
        rest = np.pad(rest, (0, n - len(rest))) - own
        A, B = np.abs(np.fft.rfft(own * window)) ** 2, np.abs(np.fft.rfft(rest * window)) ** 2
        bands = [((f >= lo) & (f < hi)) for lo, hi in zip(edges, edges[1:])]
        A, B = np.array([A[b].sum() for b in bands]), np.array([B[b].sum() for b in bands])
        best = np.argsort(A)[-3:]
        found.setdefault(what, []).append(10 * np.log10((A[best] / (B[best] + 1e-9)).max() + 1e-9))
    print(f"{name}: dB above everything else in its best third of an octave, on a phone: median, worst")
    for what, db in sorted(found.items(), key=lambda x: np.median(x[1])):
        print(f"  {what:18}{len(db):4}x {np.median(db):6.1f} {min(db):6.1f}")


def stands(name="show"):
    """The jokes over the music, on a phone (score show): in each 0.18 s in which a joke sounds, how far its best third of an octave stands
    above all else. A joke is heard when that is above 0 dB for most of its time."""
    score = load(name)
    everything = mix(score, wet=False)
    marks = [(m["name"], m["t"]) for m in score["marks"] if m["name"].startswith(("trick.", "finale."))]
    edges, n = 350 * 2 ** (np.arange(0, 14) / 3), int(0.18 * SR)
    f = np.fft.rfftfreq(n, 1 / SR)
    bands = [((f >= lo) & (f < hi)) for lo, hi in zip(edges, edges[1:])]
    rows = []
    for what, t in marks:
        own = np.zeros(int(2.6 * SR))
        for v in score["voices"]:
            if v[9] == "effects" and v[10] == what:
                at, y, *_ = voice(score, v)
                i = int((at - t) * SR)
                if 0 <= i < len(own):
                    own[i : i + len(y)] += y[: len(own) - i] * 0.8
        k = int(t * SR)
        rest = everything[k : k + len(own)] - own
        said, heard = [], []
        for i in range(0, len(own) - n, n // 2):
            A, B = (np.abs(np.fft.rfft(x[i : i + n] * np.hanning(n))) ** 2 for x in (own, rest))
            A, B = np.array([A[b].sum() for b in bands]), np.array([B[b].sum() for b in bands])
            best = np.argsort(A)[-3:]
            said.append(A.sum())
            heard.append(10 * np.log10((A[best] / (B[best] + 1e-9)).max() + 1e-9))
        said, heard = np.array(said), np.array(heard)
        on = said > said.max() * 0.01
        rows.append((np.mean(heard[on] > 0), np.median(heard[on]), what))
    print("share of its time in which it is heard, and how far it stands out (dB, median)")
    for share, db, what in sorted(rows):
        print(f"  {what:20}{share:5.0%} {db:6.1f}")


def table(name):
    score = load(name)
    y = mix(score)
    write(name, y)
    out = []
    for label, a, b in sections(score):
        s = y[int(a * SR) : int(b * SR)]
        if len(s) < SR // 10:  # two marks at one moment
            continue
        w = weigh(s)
        e = np.sqrt(np.convolve(s**2, np.ones(441) / 441, "same"))
        on = np.nonzero(e > e.max() * 0.03)[0]
        first = np.abs(s[on[0] : on[0] + 88]).max() if len(on) else 0
        out.append((label, loudest(w), loudest(weigh(sosfilt(PHONE, s))), (on[-1] - on[0]) / SR if len(on) else 0, bright(s), abs(s).max(), first))
    return out


if __name__ == "__main__":
    what, names = sys.argv[1], sys.argv[2:]
    if what == "notes":
        for name, l, p, top, cents, b in notes():
            print(f"{name:10} {l:6.1f} LUFS  phone {p:6.1f}  peak {top:.2f}  {'' if cents is None else f'{cents:+5.1f} cents'}  bright {b:5.0f}")
    elif what == "songs":
        names = names or SONGS
        source("rbxasset://sounds/oof.ogg")
        with ProcessPoolExecutor(min(5, len(names))) as pool:
            for text in pool.map(song, names):
                print(text)
    elif what == "harmony":
        for name in names or SONGS:
            print(harmony(name))
    elif what == "masking":
        for name in names:
            masking(name)
    elif what == "stands":
        stands()
    else:
        for row in table(names[0]):
            print("%-18s %6.1f LUFS phone %6.1f  %.2f s  bright %5.0f  peak %.2f first %.2f" % row)
