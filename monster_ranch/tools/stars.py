"""Star pictures of all 36 lines, traced from their own bodies.

    python tools/shot.py starbirth/silhouettes --size 512x512 --strip 0 > build/shots/eyes.txt
    mv build/shots/eyes.txt build/shots/starbirth-silhouettes/      the adults before one flat colour, and their eyes
    python tools/stars.py                                         traces them; writes src/shared/Figures.luau of starbirth
                                                                  and a board to look at: build/stars.png

Run both again when a line has got a new body. By hand: more or fewer corners for one line in CORNERS.
"""

import glob
import re

import cv2
import numpy as np
from PIL import Image, ImageDraw

SHOTS = "build/shots/starbirth-silhouettes/starbirth-silhouettes-%02d.png"
OUT = "systems/starbirth/src/shared/Figures.luau"
CORNERS = {}  # line: how many stars its outline may have, if not USUAL
USUAL = 17
FINE = 46  # corners of the thin line
BACK = np.array([255, 0, 255], dtype=np.float32)


def lines():
    text = open("content/Lines.luau", encoding="utf8").read()
    return re.findall(r'line\(\s*"(\w+)",\s*"\w+",\s*\d', text)


def round_(k):
    return cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (k, k))


def simple(contour, want):
    low, high = 0.0002, 0.2
    long = cv2.arcLength(contour, True)
    for _ in range(24):
        middle = (low + high) / 2
        if len(cv2.approxPolyDP(contour, middle * long, True)) > want:
            low = middle
        else:
            high = middle
    return cv2.approxPolyDP(contour, high * long, True).reshape(-1, 2)


def trace(path, corners):
    image = np.asarray(Image.open(path).convert("RGB")).astype(np.float32)
    green = image[:, :, 1]
    away = np.linalg.norm(image - BACK, axis=2)
    mask = ((away > 120) & (green > 6)).astype(np.uint8)
    # The light around her is not her: what is left of it is a thin rim.
    k = max(3, image.shape[0] // 170) | 1
    mask = cv2.morphologyEx(mask, cv2.MORPH_OPEN, round_(k))
    mask = cv2.morphologyEx(mask, cv2.MORPH_CLOSE, round_(3 * k))
    mask = (cv2.GaussianBlur(mask.astype(np.float32), (0, 0), k * 0.9) > 0.5).astype(np.uint8)
    found, _ = cv2.findContours(mask, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
    found = sorted(found, key=cv2.contourArea, reverse=True)
    most = cv2.contourArea(found[0])
    parts = [c for c in found if cv2.contourArea(c) > most * 0.012][:3]
    out = []
    for n, contour in enumerate(parts):
        flat = contour.reshape(-1, 2)
        fine = simple(contour, FINE if n == 0 else 12)
        stars = simple(contour, corners if n == 0 else 4)
        # One closed line through all of them, in the order of the outline; a star stands on some of its corners.
        at = {}
        for poly, star in ((fine, False), (stars, True)):
            for x, y in poly:
                where = int(np.argmin(np.abs(flat - (x, y)).sum(1)))
                at[where] = at.get(where, False) or star
        kept = []
        for i in sorted(at):
            here = flat[i].astype(np.float64)
            near = [c for c in (kept[-1:] + kept[:1]) if np.linalg.norm(c[0] - here) < image.shape[0] / 170]
            if near:
                near[0][1] = near[0][1] or at[i]
            else:
                kept.append([here, at[i]])
        out.append(kept)
    return mask, out


# Where her eyes are: the scene says it (lines with EYES in what shot.py printed).
def eyes():
    out = {}
    for path in glob.glob("build/shots/starbirth-silhouettes/*.txt"):
        for row in open(path, encoding="utf8"):
            m = re.search(r"EYES (\w+) (\S+) (\S+)", row)
            if m:
                out[m[1]] = (float(m[2]), float(m[3]))
    return out


def main():
    all_lines = lines()
    assert len(all_lines) == 36, len(all_lines)
    look = eyes()
    rows = []
    cell = 260
    board = Image.new("RGB", (cell * 9, cell * 4), (12, 16, 44))
    draw = ImageDraw.Draw(board)
    for index, line in enumerate(all_lines):
        mask, parts = trace(SHOTS % (index + 1), CORNERS.get(line, USUAL))
        points = np.array([p for part in parts for p, _ in part])
        low, high = points.min(0), points.max(0)
        middle, size = (low + high) / 2, (high - low).max()
        scale = 20 / size
        side = mask.shape[0]
        strokes = []
        for part in parts:
            strokes.append(
                [(*(round(v, 1) for v in (p - middle) * scale * [1, -1]), star) for p, star in part]
            )
        eye = None
        if line in look:
            half = np.tan(np.radians(9 / 2))
            px = (np.array(look[line]) / half * [1, -1] + 1) / 2 * side
            eye = tuple(round(v, 1) for v in (px - middle) * scale * [1, -1] - [0.9, 0])  # she looks to the right
        rows.append((line, strokes, eye))
        cx, cy = (index % 9 + 0.5) * cell, (index // 9 + 0.5) * cell
        k = cell / 25
        for stroke in strokes:
            p = [(cx + x * k, cy - y * k) for x, y, _ in stroke]
            draw.line(p + [p[0]], fill=(110, 140, 225), width=2)
            for (x, y), (_, _, star) in zip(p, stroke):
                if star:
                    draw.ellipse((x - 4, y - 4, x + 4, y + 4), fill=(255, 244, 200))
        if eye:
            for d in (-0.9, 0.9):
                x, y = cx + (eye[0] + d) * k, cy - eye[1] * k
                draw.ellipse((x - 5, y - 5, x + 5, y + 5), fill=(255, 210, 90))
        draw.text((cx - 100, cy + 108), f"{line} {sum(map(len, strokes))}", fill=(200, 210, 255))
    board.save("build/stars.png")
    text = [
        "-- Made by tools/stars.py from the bodies of the pets. Do not edit by hand.",
        "-- [line] = { eyes = { x, y }, closed outlines { x, y, star 1 or 0, ... } }: 20 units in the longer direction, 0 in the",
        "-- middle. Three numbers a corner.",
        "-- stylua: ignore",
        "return {",
    ]
    for line, strokes, eye in rows:
        text.append(f"\t{line} = {{")
        text.append("\t\teyes = { %g, %g }," % (eye or (0, 4)))
        for stroke in strokes:
            text.append("\t\t{ " + ", ".join("%g, %g, %d" % p for p in stroke) + " },")
        text.append("\t},")
    text.append("}")
    open(OUT, "w", encoding="utf8", newline="\n").write("\n".join(text) + "\n")
    print("build/stars.png", OUT, "eyes:", len(look))


main()
