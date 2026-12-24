"""Cuts the pitch video from the takes of film.py: pictures of the real game, words on the beat, music and the game's own sounds.

  python labs/pitch/cut.py                      previews/pitch/pitch.mp4
  python labs/pitch/cut.py --draft              build/pitch/draft.mp4, packed by the graphics card
  python labs/pitch/cut.py --draft --from 9 --to 14      only a piece of it
  python labs/pitch/cut.py --still 0.5 2.1 10.05 ...     single pictures on one sheet: build/pitch/f/stills.jpg
  python labs/pitch/cut.py --sounds             build/pitch/sounds.json: which sound of the game is heard when, for the audio studio

What is shown when stands in edit.py: clips, words, hits, flashes. One beat is half a second (30 pictures).
"""
import json
import math
import os
import subprocess
import sys

import cv2
import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
RAW = os.path.join(ROOT, "build", "pitch", "raw")
F = os.path.join(ROOT, "build", "pitch", "f")
sys.path.insert(0, HERE)
import edit  # noqa: E402

FPS, W, H = 60, 1920, 1080
CROP = "crop=1920:1080:8:196"  # where the game's picture lies in the recorded window (film.py)
FONTS = os.path.join(os.environ["LOCALAPPDATA"], "Roblox", "Versions")
NAVY, WHITE, GOLD = (27, 20, 64), (255, 255, 255), (255, 214, 64)


def font(name, size):
    for version in sorted(os.listdir(FONTS), reverse=True):
        path = os.path.join(FONTS, version, "content", "fonts", name)
        if os.path.isfile(path):
            return ImageFont.truetype(path, size)
    sys.exit("no font " + name)


# ─── Pictures of a take ──────────────────────────────────────────────────────────────

_takes = {}


def shot_of(take, name):
    if take not in _takes:
        with open(os.path.join(RAW, take + ".json"), encoding="utf8") as fh:
            _takes[take] = {s["name"]: s for s in json.load(fh)["shots"]}
    if name not in _takes[take]:
        sys.exit(f"take {take} has no shot {name}: {', '.join(_takes[take])}")
    return _takes[take][name]


def source(clip, t):
    """Second in the shot for a second of the film: straight lines between the points of the clip."""
    at = clip["map"]
    for (a, x), (b, y) in zip(at, at[1:]):
        if t <= b:
            return x + (y - x) * (t - a) / (b - a)
    (a, x), (b, y) = at[-2:]
    return y + (y - x) / (b - a) * (t - b)


def pictures(clip, first, last):
    """The clip's pictures for the film's pictures first..last-1, in order."""
    start = shot_of(clip["take"], clip["shot"])["start"]
    want = [round((start + source(clip, n / FPS)) * FPS) for n in range(first, last)]
    begin, end = min(want), max(want)
    pipe = subprocess.Popen(["ffmpeg", "-hide_banner", "-loglevel", "error", "-threads", "3", "-ss", f"{(begin - 0.5) / FPS:.4f}", "-i", os.path.join(RAW, clip["take"] + "_window.mkv"),
                             "-frames:v", str(end - begin + 1), "-vf", CROP, "-f", "rawvideo", "-pix_fmt", "bgr24", "-"], stdout=subprocess.PIPE, bufsize=W * H * 3 * 4)
    at, frame = begin - 1, None
    try:
        for n in want:
            while at < n:
                raw = pipe.stdout.read(W * H * 3)
                if len(raw) < W * H * 3:
                    if frame is None:
                        sys.exit(f"{clip['take']}/{clip['shot']} has no picture at {n / FPS - start:.2f} s")
                    break
                frame, at = np.frombuffer(raw, np.uint8).reshape(H, W, 3), at + 1
            yield frame
    finally:
        pipe.kill()
        pipe.wait()


def clip_at(t):
    for clip in edit.CLIPS:
        if clip["map"][0][0] - 1e-6 <= t < clip["map"][-1][0] - 1e-6:
            return clip
    return None


# ─── Words ───────────────────────────────────────────────────────────────────────────

_sprites = {}


def sprite(word):
    """A word as a picture with a rim and a soft shadow: BGR and alpha, both 0 to 1."""
    key = (word["text"], word.get("size", 130), word.get("colour", WHITE), word.get("font", "FredokaOne-Regular.ttf"))
    if key in _sprites:
        return _sprites[key]
    text, size, colour, name = key
    rows = text.split("\n")
    f = font(name, size)
    rim = max(6, size // 9)
    pad = rim * 2 + size // 5
    boxes = [f.getbbox(row, stroke_width=rim) for row in rows]
    wide = max(b[2] - b[0] for b in boxes)
    step = int(size * 1.08)
    im = Image.new("RGBA", (wide + pad * 2, step * len(rows) + pad * 2), (0, 0, 0, 0))
    rims, fill = Image.new("L", im.size, 0), Image.new("RGBA", im.size, (0, 0, 0, 0))
    for i, row in enumerate(rows):
        x = (im.size[0] - (boxes[i][2] - boxes[i][0])) / 2 - boxes[i][0]
        ImageDraw.Draw(rims).text((x, pad + i * step), row, font=f, fill=255, stroke_width=rim)
        ImageDraw.Draw(fill).text((x, pad + i * step), row, font=f, fill=colour + (255,))
    rims, fill = np.asarray(rims).astype(np.float32) / 255, np.asarray(fill).astype(np.float32) / 255
    drop = np.zeros_like(rims)
    down = max(3, size // 18)
    drop[down:] = rims[:-down]
    shadow = np.maximum(drop, cv2.GaussianBlur(drop, (0, 0), size / 14) * 0.6)
    navy = np.array(NAVY, np.float32) / 255
    body = np.array(fill[..., :3])
    # A little light from above in the letters, so that they do not look like cardboard.
    shine = np.linspace(1.0, 0.9, body.shape[0], dtype=np.float32)[:, None, None]
    body *= shine
    a = fill[..., 3:4]
    rgb = body * a + navy * (1 - a)
    alpha = np.maximum(rims, shadow)[..., None]
    _sprites[key] = (rgb[..., ::-1].copy(), alpha)
    return _sprites[key]


def back_out(u, over=1.9):
    u = min(max(u, 0), 1) - 1
    return u * u * ((over + 1) * u + over) + 1


def put(frame, picture, alpha, x, y, scale, turn=0.0, strength=1.0):
    """Lays a sprite with its middle at x, y over the frame."""
    if scale < 0.02 or strength <= 0:
        return
    h, w = alpha.shape[:2]
    c, s = math.cos(math.radians(turn)) * scale, math.sin(math.radians(turn)) * scale
    rw, rh = abs(c) * w + abs(s) * h, abs(s) * w + abs(c) * h
    x0, y0 = max(0, int(x - rw / 2) - 1), max(0, int(y - rh / 2) - 1)
    x1, y1 = min(W, int(x + rw / 2) + 2), min(H, int(y + rh / 2) + 2)
    if x1 <= x0 or y1 <= y0:
        return
    m = np.float32([[c, -s, x - x0 - c * w / 2 + s * h / 2], [s, c, y - y0 - s * w / 2 - c * h / 2]])
    flag = cv2.INTER_AREA if scale < 0.7 else cv2.INTER_LINEAR
    p = cv2.warpAffine(picture, m, (x1 - x0, y1 - y0), flags=flag)
    a = cv2.warpAffine(alpha, m, (x1 - x0, y1 - y0), flags=flag)[..., None] * strength
    part = frame[y0:y1, x0:x1].astype(np.float32) / 255
    frame[y0:y1, x0:x1] = np.clip((part * (1 - a) + p * a) * 255 + 0.5, 0, 255).astype(np.uint8)


def words(frame, t):
    for word in edit.WORDS:
        begin, end = word["at"]
        if not begin <= t < end:
            continue
        u, left = t - begin, end - t
        grow = word.get("grow", 0.2)
        scale = back_out(u / grow, word.get("over", 1.9)) if u < grow else 1 + 0.012 * (u - grow)
        strength = min(1, u / 0.05)
        if left < 0.1 and word.get("out", True):
            strength, scale = left / 0.1, scale * (0.86 + 0.14 * left / 0.1)
        x, y = word.get("place", (0.5, 0.84))
        put(frame, *sprite(word), x * W, y * H, scale, word.get("turn", -1.5), strength)


# ─── The film ────────────────────────────────────────────────────────────────────────


def hits(frame, t):
    """A hit makes the picture jump at the viewer and shake; a flash is white and gone after a third of a second."""
    zoom, dx, dy = 1.0, 0.0, 0.0
    for hit in edit.HITS:
        u = t - hit["at"]
        if 0 <= u < 0.45:
            fade = (1 - u / 0.45) ** 2
            zoom += hit.get("zoom", 0.05) * fade
            shake = hit.get("shake", 0) * fade
            dx += shake * math.sin(u * 95)
            dy += shake * math.cos(u * 83)
    if zoom > 1.0005 or abs(dx) + abs(dy) > 0.3:
        zoom = max(zoom, 1 + 2 * max(abs(dx) / W, abs(dy) / H))
        m = np.float32([[zoom, 0, W / 2 * (1 - zoom) + dx], [0, zoom, H / 2 * (1 - zoom) + dy]])
        frame = cv2.warpAffine(frame, m, (W, H), flags=cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)
    for flash in edit.FLASHES:
        u = t - flash["at"]
        long = flash.get("long", 0.3)
        if 0 <= u < long:
            share = flash.get("white", 0.9) * (1 - u / long) ** 1.6
            frame = cv2.addWeighted(frame, 1 - share, np.full_like(frame, 255), share, 0)
    return frame


def dress(frame, t):
    frame = hits(frame, t)
    if not frame.flags.writeable:
        frame = frame.copy()
    if hasattr(edit, "over"):
        edit.over(frame, t, put, sprite)
    words(frame, t)
    dark = max(0.0, 1 - (edit.LONG - t) / edit.FADE) if edit.FADE else 0
    if dark > 0:
        frame = cv2.convertScaleAbs(frame, alpha=max(0, 1 - dark))
    return frame


def frames(first, last):
    n = first
    while n < last:
        clip = clip_at(n / FPS)
        if not clip:
            yield dress(np.zeros((H, W, 3), np.uint8), n / FPS)
            n += 1
            continue
        end = min(last, round(clip["map"][-1][0] * FPS))
        for frame in pictures(clip, n, end):
            yield dress(frame, n / FPS)
            n += 1


def stills(times):
    columns = 2 if len(times) < 5 else 3 if len(times) < 13 else 4
    w, h = W // columns, H // columns
    sheet = Image.new("RGB", (columns * w, -(-len(times) // columns) * h))
    draw = ImageDraw.Draw(sheet)
    for i, t in enumerate(times):
        n = round(t * FPS)
        frame = next(iter(frames(n, n + 1)))
        at = (i % columns * w, i // columns * h)
        sheet.paste(Image.fromarray(cv2.resize(frame, (w, h), interpolation=cv2.INTER_AREA)[..., ::-1]), at)
        draw.text((at[0] + 6, at[1] + h - 18), f"{t:.2f}", fill="white", stroke_width=2, stroke_fill="black")
    out = os.path.join(F, "stills.jpg")
    sheet.save(out, quality=90)
    print(out)


def film_time(clip, x):
    """The second of the film for a second of the shot, None = not in the clip."""
    at = clip["map"]
    for (a, one), (b, two) in zip(at, at[1:]):
        if one <= x < two:
            return a + (x - one) * (b - a) / (two - one)
    return None


def sounds():
    """What the band plays (edit.MUSIC), every sound of the game that is heard in the clips and those of edit.SOUNDS, in order."""
    out, kinds = [], ("play", "note", "stop")
    for clip in edit.CLIPS:
        if clip.get("mute") is True:
            continue
        for one in shot_of(clip["take"], clip["shot"]).get("heard") or []:
            when, kind, name = one[0], one[1], one[2]
            t = film_time(clip, when)
            if t is None or kind not in kinds or name in clip.get("mute", ()):
                continue
            options = one[3] if len(one) > 3 and isinstance(one[3], dict) else {}
            out.append([round(t, 3), kind, name, options])
    game = len(out)
    out += [list(row) for row in edit.SOUNDS]
    out += [list(row) for row in edit.MUSIC]
    out.sort(key=lambda one: one[0])
    with open(os.path.join(ROOT, "build", "pitch", "sounds.json"), "w", encoding="utf8") as fh:
        json.dump({"long": edit.LONG, "rows": out}, fh)
    print(f"{game} sounds of the game, {len(edit.SOUNDS)} by hand, {len(edit.MUSIC)} rows of music")


def main():
    args = sys.argv[1:]
    if args[:1] == ["--still"]:
        return stills([float(a) for a in args[1:]])
    if args[:1] == ["--sounds"]:
        return sounds()
    draft = "--draft" in args
    begin = float(args[args.index("--from") + 1]) if "--from" in args else 0.0
    end = float(args[args.index("--to") + 1]) if "--to" in args else edit.LONG
    out = os.path.join(ROOT, "build", "pitch", "draft.mp4") if draft else os.path.join(ROOT, "previews", "pitch", "pitch.mp4")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    mix = os.path.join(ROOT, "build", "pitch", "mix.wav")
    command = ["ffmpeg", "-y", "-hide_banner", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "bgr24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-"]
    if os.path.isfile(mix):
        command += ["-ss", str(begin), "-i", mix, "-map", "0:v", "-map", "1:a", "-c:a", "aac", "-b:a", "256k"]
    pack = ["-c:v", "h264_nvenc", "-preset", "p5", "-cq", "21", "-b:v", "0"] if draft else ["-c:v", "libx264", "-preset", "slow", "-crf", "17", "-threads", "8"]
    command += ["-t", f"{end - begin:.3f}", *pack, "-vf", "scale=out_color_matrix=bt709:out_range=tv:flags=accurate_rnd+full_chroma_int", "-pix_fmt", "yuv420p",
                "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709", "-color_range", "tv", "-movflags", "+faststart", out]
    pipe = subprocess.Popen(command, stdin=subprocess.PIPE)
    count = 0
    for frame in frames(round(begin * FPS), round(end * FPS)):
        pipe.stdin.write(frame.tobytes())
        count += 1
    pipe.stdin.close()
    if pipe.wait():
        sys.exit("ffmpeg failed")
    print(f"{out}  {count} pictures, {os.path.getsize(out) / 1e6:.1f} MB")


if __name__ == "__main__":
    main()
