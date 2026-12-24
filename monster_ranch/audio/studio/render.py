"""Render: turns build/score/<name>.json (score.luau) into build/listen/<name>.wav, the way Audio.luau plays it.

  python audio/studio/render.py toon jelly     these scores; without names all of them
  python audio/studio/render.py --stems toon   also one wav for each part, in build/listen/parts/

Same samples, same speeds, same envelopes (drawn at 60 frames a second like the engine does), filters, the shared echo and
the room. Not the engine's own resampler and limiter: near enough to measure, not to swear on.
The sound files come from the Roblox client on this PC, decoded once with ffmpeg into build/sources.
"""
import glob, json, math, os, subprocess, sys
from concurrent.futures import ProcessPoolExecutor

import numpy as np
from numba import njit
from scipy.io import wavfile
from scipy.signal import fftconvolve

HOME = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SR = 44100
FRAME = 1 / 60
BUS = {"effects": 0.8, "music": 1.0}  # the music's own slider comes with the volumes in the score


def path(*parts):
    return os.path.join(HOME, *parts)


_sources = {}


def source(url):
    name = os.path.splitext(os.path.basename(url))[0]
    if name not in _sources:
        wav = path("build", "sources", name + ".wav")
        if not os.path.exists(wav):
            os.makedirs(os.path.dirname(wav), exist_ok=True)
            found = glob.glob(os.path.expandvars(r"%LOCALAPPDATA%\Roblox\Versions\*\content\sounds\\" + os.path.basename(url)))
            subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", found[0], "-ac", "1", "-c:a", "pcm_f32le", wav], check=True)
        sr, x = wavfile.read(wav)
        _sources[name] = (sr, x.astype(np.float64))
    return _sources[name]


def biquad(kind, hz, q):
    w = 2 * math.pi * min(max(hz, 20), SR * 0.45) / SR
    a, c = math.sin(w) / (2 * q), math.cos(w)
    if kind.startswith("Lowpass"):
        b = ((1 - c) / 2, 1 - c, (1 - c) / 2)
    elif kind.startswith("Highpass"):
        b = ((1 + c) / 2, -(1 + c), (1 + c) / 2)
    else:
        b = (a, 0.0, -a)
    n = 1 + a
    return b[0] / n, b[1] / n, b[2] / n, -2 * c / n, (1 - a) / n


@njit(cache=True)
def _voice(x, sr, start, first, count, end, speeds, gains, coef, filtered, per, n):
    out = np.zeros(n)
    pos = start
    x1 = x2 = y1 = y2 = 0.0
    g = gains[0]
    smooth = 1 - math.exp(-1 / (0.003 * SR))
    for i in range(n):
        f = min(int(i / per), len(speeds) - 1)
        if count > 0:
            p = (pos - first) % count
            k = int(p)
            fr = p - k
            s = x[first + k] * (1 - fr) + x[first + (k + 1) % count] * fr
        else:
            k = int(pos)
            if k + 1 >= end:
                break
            fr = pos - k
            s = x[k] * (1 - fr) + x[k + 1] * fr
        pos += speeds[f] * sr / SR
        if filtered:
            c = coef[f]
            y = c[0] * s + c[1] * x1 + c[2] * x2 - c[3] * y1 - c[4] * y2
            x2, x1, y2, y1 = x1, s, y1, y
            s = y
        g += (gains[f] - g) * smooth
        out[i] = s * g
    m = min(n, 60)  # Stop is sudden; the engine fades within a block
    for i in range(m):
        out[n - 1 - i] *= i / m
    return out


def along(points, t):
    return np.interp(t, [p[0] for p in points], [p[1] for p in points])


def level(row, t, attack, length, release):
    share = np.ones_like(t) if attack <= 0 else np.minimum(1, t / attack)
    if "decay" in row:
        share = share * np.exp(-np.maximum(0, t - attack) / row["decay"])
    if "swell" in row:
        share = share * along(row["swell"], t)
    if "shake" in row:
        share = share * (1 - row["shake"][1] * (0.5 - 0.5 * np.cos(t * row["shake"][0] * 2 * math.pi)))
    return np.where(t > length, np.maximum(0, share * (1 - (t - length) / release)), share)


def bent(row, t):
    semis = np.zeros_like(t)
    if "slide" in row:
        semis += row["slide"][0] * np.maximum(0, 1 - t / row["slide"][1])
    if "bend" in row:
        semis += along(row["bend"], t)
    if "vibrato" in row:
        deep, hz, wait = row["vibrato"]
        semis += np.where(t > wait, deep * np.minimum(1, (t - wait) * 4) * np.sin((t - wait) * hz * 2 * math.pi), 0)
    return semis


def voice(score, v):
    """One voice of the score: where it starts, and what it sounds like."""
    index, at, speed, start, attack, length, release, gain, dull, bus, part, midi, changes = v
    row = score["rows"][index - 1]
    sample = score["samples"][row["sample"]]
    sr, x = source(sample["file"])
    seconds = length + release
    n = max(int(seconds * SR), 2)
    t = np.arange(0, seconds + FRAME, FRAME)
    gains = level(row, t, attack, length, release) * gain
    speeds = speed * 2 ** (bent(row, t) / 12)
    if changes:
        when = np.array([c[0] - at for c in changes])
        k = np.clip(np.searchsorted(when, t, side="right") - 1, 0, None)
        gains = gains / gain * np.array([c[1] for c in changes])[k]
        speeds = np.array([c[2] for c in changes])[k]
    flt = ["Lowpass12dB", dull] if dull else row.get("filter")
    coef = np.zeros((len(t), 5))
    if flt:
        q = flt[2] if len(flt) > 2 else 0.707
        if "mouth" in row and not dull:
            for i, hz in enumerate(along(row["mouth"], t)):
                coef[i] = biquad(flt[0], hz, q)
        else:
            coef[:] = biquad(flt[0], flt[1], q)
    first, count = sample.get("first", 0), sample.get("count", 0)
    if row.get("loop") and not count:
        first = int(sample["from"] * sr)
        count = min(int(sample["to"] * sr), len(x) - 1) - first
    end = min(int(sample.get("to", 60) * sr), len(x) - 1)
    y = _voice(x, sr, start * sr, first, count, end, speeds, gains, coef, bool(flt), SR * FRAME, n)
    return at, y, part, bus, bool(row.get("echo")), midi


def room_tail(decay, dull, low=300):
    n = int(SR * min(decay * 1.1, 5))
    t = np.arange(n) / SR
    rng = np.random.default_rng(1)
    ir = rng.standard_normal(n) * 10 ** (-3 * t / decay)
    ir[: int(0.012 * SR)] = 0
    F = np.fft.rfft(ir)
    f = np.fft.rfftfreq(n, 1 / SR)
    F *= 1 / np.sqrt(1 + (f / dull) ** 4) * 1 / np.sqrt(1 + (low / np.maximum(f, 1)) ** 4)
    ir = np.fft.irfft(F, n)
    return ir / np.sqrt((ir**2).sum())


def held(steps):
    """A volume stays until the next one is noted: without these points it would slide there, over half a minute at worst."""
    out = []
    for at, volume in steps:
        if out and at - out[-1][0] > 0.03:
            out.append((at - 0.017, out[-1][1]))
        out.append((at, volume))
    return out


def mix(score, only=None, wet=True, stems=None):
    """The whole score as one signal (before the limiter). `stems`: a dict that gets each part dry."""
    n = int((score["seconds"] + 2.5) * SR)
    busses = {b: np.zeros(n) for b in BUS}
    echo = np.zeros(n)
    for v in score["voices"]:
        if only and not only(v):
            continue
        at, y, part, bus, echoes, _ = voice(score, v)
        i = int(at * SR)
        y = y[: max(0, n - i)]
        busses[bus][i : i + len(y)] += y
        if echoes and bus == "music":
            echo[i : i + len(y)] += y
        if stems is not None:
            stems.setdefault(part or bus, np.zeros(n))[i : i + len(y)] += y
    d, g = int(0.375 * SR), 10 ** (-9 / 20)
    for k in range(1, 5):
        busses["music"][d * k :] += echo[: -d * k] * g * 0.32 ** (k - 1)
    out = np.zeros(n)
    t = np.arange(n) / SR
    for bus, y in busses.items():
        steps = held([(c["t"], c["volume"]) for c in score["volumes"] if c["bus"] == bus])
        loud = np.interp(t, *zip(*steps)) if steps else BUS[bus]
        out += y * loud
    if wet:
        rooms = score["rooms"] or [{"t": 0, "decay": 1, "wet": -16, "dull": 6000}]
        dry = out.copy()
        for i, r in enumerate(rooms):
            a = 0 if i == 0 else int(r["t"] * SR)
            b = int(rooms[i + 1]["t"] * SR) if i + 1 < len(rooms) else n
            if b > a:
                tail = fftconvolve(dry[a:b], room_tail(r["decay"], r["dull"]))[: n - a] * 10 ** (r["wet"] / 20)
                out[a : a + len(tail)] += tail
    return out


@njit(cache=True)
def limit(x, ceiling):
    """A plain limiter: looks 3 ms ahead, lets go in 80 ms."""
    n, ahead = len(x), int(0.003 * SR)
    out = np.empty(n)
    back = math.exp(-1 / (0.08 * SR))
    g = 1.0
    for i in range(n):
        p = abs(x[min(i + ahead, n - 1)])
        want = ceiling / p if p > ceiling else 1.0
        g = min(want, 1 - (1 - g) * back) if want < g else 1 - (1 - g) * back
        out[i] = max(-ceiling, min(ceiling, x[i] * g))
    return out


def load(name):
    return json.load(open(path("build", "score", name + ".json"), encoding="utf8"))


def write(name, y):
    os.makedirs(os.path.dirname(path("build", "listen", name)), exist_ok=True)
    wavfile.write(path("build", "listen", name + ".wav"), SR, (limit(y, 0.89) * 32767).astype(np.int16))


def job(args):
    name, parts = args
    score, stems = load(name), {} if parts else None
    y = mix(score, stems=stems)
    write(name, y)
    for part, s in (stems or {}).items():
        write(f"parts/{name}_{part}", s * 0.55)
    return f"{name:14} peak {abs(y).max():.2f}"


if __name__ == "__main__":
    names = [a for a in sys.argv[1:] if not a.startswith("--")]
    names = names or [os.path.basename(f)[:-5] for f in glob.glob(path("build", "score", "*.json"))]
    source("rbxasset://sounds/oof.ogg")
    with ProcessPoolExecutor(min(5, len(names))) as pool:
        for line in pool.map(job, [(n, "--stems" in sys.argv) for n in names]):
            print(line)
