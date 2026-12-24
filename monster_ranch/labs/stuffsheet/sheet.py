"""Every family in a stuff on one sheet, without Studio and without the picture slot: real shapes, real pictures, a simple light.

    python labs/stuffsheet/sheet.py ink plush jelly [--form 3] [--line staticat] [--side 256] [--coat golden] [--px 230] [--keep (the numbers stay)] [--drawn (draws what stayed)]
        -> build/stuffsheet/<stuffs>_<form>_<n>.png, six families each, for every stuff: near from the front, from behind, her face, and small
    through the queue:  python tools/line.py stuff + view ! python labs/stuffsheet/sheet.py ink plush jelly --form 2

`none` is a stuff, too: as she comes from the workshop, to compare. A body takes two or three seconds (native.luau).

What it shows truly: shape, colours, drawings, what lies over what. What it does not: the shine of Glass and Foil, shadows, the pose.
"""
import os, subprocess, sys
from pathlib import Path
import numpy as np
from numba import njit
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
WORK = ROOT / "build" / "stuffsheet"
SKY = np.array([0.66, 0.80, 0.90])


def read(path):
    raw = path.read_bytes()
    assert raw[:6] == b"SHEET1"
    n = int(np.frombuffer(raw, "<u4", 1, 6)[0]); at = 10
    rows = np.frombuffer(raw, np.dtype([("v", "<f4", (3, 8)), ("i", "<i4", 2)]), n, at); at += n * 104
    many = int(np.frombuffer(raw, "<u4", 1, at)[0]); at += 4
    pictures = []
    for _ in range(many):
        w = int(np.frombuffer(raw, "<u4", 1, at)[0]); at += 4
        pictures.append(np.frombuffer(raw, np.uint8, w * w * 4, at).reshape(w, w, 4)); at += w * w * 4
    g = int(np.frombuffer(raw, "<u4", 1, at)[0]); at += 4
    groups = np.frombuffer(raw, np.dtype([("clear", "<f4"), ("neon", "<u4"), ("tint", "<f4", 3)]), g, at); at += g * 20
    return rows, pictures, groups, np.frombuffer(raw, "<f4", 6, at).reshape(2, 3).astype(np.float64)


@njit(cache=True)
def fill(xy, z, n, uv, pic, clear, neon, tint, starts, widths, dots, colour, depth, light, glass):
    h, w = depth.shape
    for t in range(xy.shape[0]):
        ax, ay, bx, by, cx, cy = xy[t, 0, 0], xy[t, 0, 1], xy[t, 1, 0], xy[t, 1, 1], xy[t, 2, 0], xy[t, 2, 1]
        area = (bx - ax) * (cy - ay) - (cx - ax) * (by - ay)
        if area <= 1e-9:  # looks away
            continue
        for y in range(max(0, int(min(ay, by, cy))), min(h - 1, int(max(ay, by, cy)) + 1) + 1):
            for x in range(max(0, int(min(ax, bx, cx))), min(w - 1, int(max(ax, bx, cx)) + 1) + 1):
                px, py = x + 0.5, y + 0.5
                b = ((px - ax) * (cy - ay) - (cx - ax) * (py - ay)) / area
                c = ((bx - ax) * (py - ay) - (px - ax) * (by - ay)) / area
                a = 1 - b - c
                if a < 0 or b < 0 or c < 0:
                    continue
                d = a * z[t, 0] + b * z[t, 1] + c * z[t, 2]
                if d <= depth[y, x]:
                    continue
                nx = a * n[t, 0, 0] + b * n[t, 1, 0] + c * n[t, 2, 0]
                ny = a * n[t, 0, 1] + b * n[t, 1, 1] + c * n[t, 2, 1]
                nz = a * n[t, 0, 2] + b * n[t, 1, 2] + c * n[t, 2, 2]
                long = (nx * nx + ny * ny + nz * nz) ** 0.5 + 1e-9
                sun = (nx * light[0] + ny * light[1] + nz * light[2]) / long
                shade = 1.0 if neon[t] == 1 else 0.70 + 0.10 * ny / long + 0.34 * max(0.0, sun)
                r, g, e = tint[t, 0], tint[t, 1], tint[t, 2]
                if pic[t] >= 0:
                    side = widths[pic[t]]
                    u = min(side - 1, max(0, int((a * uv[t, 0, 0] + b * uv[t, 1, 0] + c * uv[t, 2, 0]) * side)))
                    v = min(side - 1, max(0, int((a * uv[t, 0, 1] + b * uv[t, 1, 1] + c * uv[t, 2, 1]) * side)))
                    k = starts[pic[t]] + (v * side + u) * 4
                    r, g, e = r * dots[k] / 255, g * dots[k + 1] / 255, e * dots[k + 2] / 255
                shine = max(0.0, sun - 0.9) * 5 if glass else 0.0
                o = clear[t]
                colour[y, x, 0] = colour[y, x, 0] * o + (r * shade + shine) * (1 - o)
                colour[y, x, 1] = colour[y, x, 1] * o + (g * shade + shine) * (1 - o)
                colour[y, x, 2] = colour[y, x, 2] * o + (e * shade + shine) * (1 - o)
                depth[y, x] = d


def draw(body, px, turn, face=False):
    """turn in degrees: 0 = she looks at us. Orthographic, a little from above."""
    rows, pictures, groups, box = body
    s = px * 2
    v = rows["v"].astype(np.float64)
    a, up = np.radians(180 + turn), np.radians(4 if face else 14)
    ry = np.array([[np.cos(a), 0, np.sin(a)], [0, 1, 0], [-np.sin(a), 0, np.cos(a)]])
    rx = np.array([[1, 0, 0], [0, np.cos(up), -np.sin(up)], [0, np.sin(up), np.cos(up)]])
    turned = v[:, :, 0:3] @ ry.T @ rx.T
    normal = v[:, :, 3:6] @ ry.T
    lo, hi = turned[:, :, :2].reshape(-1, 2).min(0), turned[:, :, :2].reshape(-1, 2).max(0)
    scale = s * 0.92 / max(hi - lo)
    mid = (lo + hi) / 2
    if face and box[0, 0] < box[1, 0]:
        corners = np.array([[box[i, 0], box[j, 1], box[k, 2]] for i in (0, 1) for j in (0, 1) for k in (0, 1)]) @ ry.T @ rx.T
        lo, hi = corners[:, :2].min(0), corners[:, :2].max(0)
        scale, mid = s * 0.66 / max(hi - lo), (lo + hi) / 2
    xy = np.empty((len(v), 3, 2))
    xy[:, :, 0] = (turned[:, :, 0] - mid[0]) * scale + s / 2
    xy[:, :, 1] = s / 2 - (turned[:, :, 1] - mid[1]) * scale
    xy = xy[:, ::-1]  # the picture's y goes down: the way round changes
    z, normal, uv = turned[:, ::-1, 2], normal[:, ::-1], v[:, ::-1, 6:8]
    group = rows["i"][:, 1]
    clear, neon, tint = groups["clear"][group].astype(np.float64), groups["neon"][group].astype(np.int64), groups["tint"][group].astype(np.float64)
    pic = rows["i"][:, 0].astype(np.int64)
    widths = np.array([p.shape[0] for p in pictures] or [1], np.int64)
    starts = np.cumsum(np.concatenate([[0], widths[:-1] ** 2 * 4])).astype(np.int64)
    dots = np.concatenate([p.reshape(-1) for p in pictures]) if pictures else np.zeros(4, np.uint8)
    colour = np.ones((s, s, 3)) * SKY
    depth = np.full((s, s), -1e9)
    light = np.array([-0.42, 0.72, 0.55]); light /= np.linalg.norm(light)
    seen = neon != 2
    for glass in (False, True):
        some = seen & ((clear > 0.02) == glass)
        if some.any():
            fill(xy[some], z[some], normal[some], uv[some], pic[some], clear[some], neon[some], tint[some], starts, widths, dots, colour, depth, light, glass)
    im = Image.fromarray((np.clip(colour, 0, 1) * 255).astype(np.uint8))
    return im.resize((px, px), Image.LANCZOS)


def option(name, rest):
    return sys.argv[sys.argv.index(name) + 1] if name in sys.argv else rest


def main():
    words, skip = [], False
    for word in sys.argv[1:]:
        if skip:
            skip = False
        elif word.startswith("--"):
            skip = word not in ("--keep", "--drawn")
        else:
            words.append(word)
    form, px = option("--form", "3"), int(option("--px", "230"))
    WORK.mkdir(parents=True, exist_ok=True)
    if "--drawn" not in sys.argv:
        more = [w for name in ("--line", "--coat") if name in sys.argv for w in (name, option(name, ""))]
        subprocess.run(["lune", "run", "labs/stuffsheet/dump", "--", *words, "--form", form, "--side", option("--side", "256"), *more], cwd=ROOT, check=True)
    names = sorted({p.name.split("_")[0] for p in WORK.glob(f"*_{form}_*.bin")})
    if "--line" in sys.argv:
        names = [option("--line", "")]
    small = px // 4
    cell = px * 3 + small
    for page in range(0, len(names), 6):
        some = names[page:page + 6]
        sheet = Image.new("RGB", (cell * len(words), px * len(some)), (168, 204, 230))
        pen = ImageDraw.Draw(sheet)
        for y, name in enumerate(some):
            for x, stuff in enumerate(words):
                path = WORK / f"{name}_{form}_{stuff}.bin"
                if not path.exists():
                    continue
                body = read(path)
                near = draw(body, px, 32)
                sheet.paste(near, (x * cell, y * px))
                sheet.paste(draw(body, px, 205), (x * cell + px, y * px))
                sheet.paste(draw(body, px, 12, True), (x * cell + 2 * px, y * px))
                sheet.paste(near.resize((small, small), Image.LANCZOS), (x * cell + 3 * px, y * px + px // 2))
                pen.text((x * cell + 4, y * px + 3), f"{name} {stuff}", fill=(30, 20, 60))
        out = WORK / f"{'-'.join(words)}_{form}_{page // 6 + 1}.png"
        sheet.save(out)
        print(out.relative_to(ROOT).as_posix(), " ".join(some))
    if "--keep" not in sys.argv:
        for path in WORK.glob(f"*_{form}_*.bin"):
            path.unlink()


if __name__ == "__main__":
    main()
