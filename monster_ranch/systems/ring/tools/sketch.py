"""Powers and stuffs of the ring as sketches: what Magic draws, with the real drawings and places, simple bodies, no browser, no queue.
For the composition only; the real picture is python tools/shot.py ring/spells_a.

    python systems/ring/tools/sketch.py [names with commas | all] [mine] [its] [--small] [--film]      writes build/shots/ring_sketch.png
--film: a picture every tenth of a second, 160 pixels wide.
"""
import math, subprocess, sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[3]
SMALL = "--small" in sys.argv
FILM = "--film" in sys.argv
args = [a for a in sys.argv[1:] if not a.startswith("--")]
if FILM:
    args = (args + ["all", "1", "2"][len(args):])[:3] + ["film"]
data, meshes = ROOT / "build/ring_sketch.txt", ROOT / "build/ring_signs.txt"
kit = ROOT / "systems/ring/src/shared/Kit/Signs.luau"
if not meshes.exists() or meshes.stat().st_mtime < kit.stat().st_mtime or meshes.read_text().count("@ ") < 40:
    subprocess.run(["lune", "run", "systems/ring/tools/board", str(meshes)], cwd=ROOT, check=True)
subprocess.run(["lune", "run", "systems/ring/tools/sketch", str(data), *args], cwd=ROOT, check=True)

signs, now = {}, None
for line in meshes.read_text().splitlines():
    if line.startswith("@ "):
        now = signs.setdefault(line[2:], ([], []))
    else:
        x, y, z, c = line.split()
        now[0].append((float(x), float(y), float(z)))
        c = int(c)
        now[1].append((c >> 16, c >> 8 & 255, c & 255))
MESH = {}
for name, (p, c) in signs.items():
    p = np.array(p)
    lo, hi = p.min(0), p.max(0)
    MESH[name] = (p - (lo + hi) / 2, np.array(c, float).reshape(-1, 3, 3).mean(1), (lo + hi) / 2, np.maximum(hi - lo, 1e-3))


def ball(cx, cy, cz, rx, ry, rz, colour, n=10):
    points, colours = [], []
    grid = [[(cx + rx * math.sin(math.pi * i / n) * math.cos(2 * math.pi * j / n), cy + ry * math.cos(math.pi * i / n),
              cz + rz * math.sin(math.pi * i / n) * math.sin(2 * math.pi * j / n)) for j in range(n + 1)] for i in range(n + 1)]
    for i in range(n):
        for j in range(n):
            a, b, c, d = grid[i][j], grid[i + 1][j], grid[i + 1][j + 1], grid[i][j + 1]
            points += [a, b, c, a, c, d]
            up = 1 - 0.45 * (i + 0.5) / n
            colours += [[k * up for k in colour]] * 2
    return points, colours


# One stud high, feet at 0, looks along -z.
def creature(coat, belly):
    P, K = [], []
    for part in [(0, 0.36, 0.12, 0.27, 0.26, 0.33, coat), (0, 0.68, -0.14, 0.3, 0.25, 0.26, coat), (0, 0.6, -0.33, 0.13, 0.09, 0.1, belly),
                 (0.13, 0.71, -0.36, 0.055, 0.075, 0.04, (30, 18, 50)), (-0.13, 0.71, -0.36, 0.055, 0.075, 0.04, (30, 18, 50)),
                 (0.19, 0.93, -0.1, 0.08, 0.13, 0.05, coat), (-0.19, 0.93, -0.1, 0.08, 0.13, 0.05, coat), (0, 0.5, 0.5, 0.07, 0.2, 0.08, coat),
                 *[(x, 0.09, z, 0.09, 0.12, 0.1, belly) for x in (-0.16, 0.16) for z in (-0.12, 0.33)]]:
        p, k = ball(*part)
        P += p
        K += k
    return np.array(P), np.array(K, float)


BODY = {"me": creature((255, 205, 70), (255, 240, 200)), "it": creature((130, 205, 110), (235, 250, 215))}
WIDE, HIGH, TWICE = 568, 320, 2


def place(v):
    v = [float(x) for x in v]
    return np.array(v[3:12]).reshape(3, 3), np.array(v[:3])


def rgb(n):
    n = int(n)
    return np.array([n >> 16, n >> 8 & 255, n & 255], float)


shots, lens = [], None
for line in data.read_text().splitlines():
    w = line.split(" ")
    if w[0] == "LENS":
        lens = (*place(w[1:13]), float(w[13]))
    elif w[0] == "SHOT":
        shots.append({"name": line[5:], "light": {}, "bodies": [], "signs": []})
    elif w[0] == "LIGHT":
        shots[-1]["light"][w[1]] = float(w[2])
    elif w[0] == "BODY":
        shots[-1]["bodies"].append(w[1:])
    elif w[0] == "SIGN":
        shots[-1]["signs"].append(w[1:])


def draw(shot):
    L = shot["light"]
    wash = L.get("wash", 0)
    W, H = WIDE * TWICE, HIGH * TWICE
    sky = [(72, 160, 240), (150, 212, 250), (232, 246, 255), (120, 200, 90)]
    keys = ["top", "high", "low", "ground"]
    sky = [np.array(s, float) * (1 - wash) + rgb(L[k]) * wash if k in L else np.array(s, float) for s, k in zip(sky, keys)]
    R, eye, fov = lens
    f = H / 2 / math.tan(math.radians(fov / 2))
    pitch = math.asin(max(-1, min(1, -R[1, 2])))
    horizon = H / 2 + math.tan(pitch) * f
    ys = np.arange(H)
    image = np.zeros((H, W, 3))
    for y in ys:
        if y < horizon:
            u = (horizon - y) / max(1, horizon)
            c = sky[2] * (1 - u * 2) + sky[1] * u * 2 if u < 0.5 else sky[1] * (2 - 2 * u) + sky[0] * (2 * u - 1)
        else:
            c = sky[3] * (1.05 - 0.3 * (y - horizon) / max(1, H - horizon))
        image[y] = c
    img = Image.fromarray(np.clip(image, 0, 255).astype("uint8")).convert("RGBA")
    faces = []  # away, polygon, colour, see
    tint = rgb(L["tint"]) / 255 if "tint" in L else np.ones(3)
    dim = min(1, 0.55 + 0.25 * L.get("bright", 2)) if "bright" in L else 1

    def project(p):
        q = (p - eye) @ R
        away = -q[:, 2]
        return np.stack([W / 2 + q[:, 0] / np.maximum(away, 0.05) * f, H / 2 - q[:, 1] / np.maximum(away, 0.05) * f], 1), away

    def put(points, colours, see, sort=None):
        xy, away = project(points)
        t, a = xy.reshape(-1, 3, 2), away.reshape(-1, 3)
        for i in range(len(t)):
            if a[i].min() > 0.1:
                faces.append((a[i].mean() if sort is None else sort - 1e-5 * i, t[i], colours[i], see))

    for who, tall, press, fill, see, line, lsee, seen, *frame in shot["bodies"]:
        P, K = BODY[who]
        press, tall = float(press), float(tall)
        wide = min(1 / math.sqrt(press), 2.1)
        M, at = place(frame)
        P = (P * np.array([wide, press, wide]) * tall) @ M.T + at
        s = float(see)
        colours = (K * tint * dim) * s + rgb(fill) * (1 - s)
        if float(lsee) < 0.7:  # the outline: the same body a little larger, behind
            mid = P.mean(0)
            back = (P - mid) * 1.06 + mid + (P.mean(0) - eye) / np.linalg.norm(P.mean(0) - eye) * tall * 0.6
            put(back, np.tile(rgb(line), (len(K), 1)), 0)
        put(P, colours, 0)
    for name, see, colour, sx, sy, sz, *frame in shot["signs"]:
        if name not in MESH:
            print("no drawing", name)
            continue
        P, K, mid, size = MESH[name]
        # The stand-in part is 1 x 1 x 1 and its home is the origin: its size is the scale.
        scale = np.array([float(sx), float(sy), float(sz)])
        M, at = place(frame)
        c = rgb(colour) / 255
        # A card is one layer; within it the drawing's own layers (its z). A ring of rope goes round a body: triangle by triangle.
        order = np.argsort(P.reshape(-1, 3, 3)[:, :, 2].mean(1), kind="stable")
        Q = ((P + mid) * scale).reshape(-1, 3, 3)[order].reshape(-1, 3) @ M.T + at
        flat = abs(M[1, 2]) > 0.7
        put(Q, K[order] * c, float(see), None if name in ("loop", "rope") or flat else -((at - eye) @ R)[2])
    faces.sort(key=lambda x: -x[0])
    clear = [x for x in faces if x[3] > 0.02]
    pen = ImageDraw.Draw(img)
    for away, t, c, see in faces:
        c = tuple(int(max(0, min(255, k))) for k in c)
        if see <= 0.02:
            pen.polygon([tuple(p) for p in t], fill=c + (255,))
        else:
            x0, y0 = np.floor(t.min(0)).astype(int) - 1
            x1, y1 = np.ceil(t.max(0)).astype(int) + 2
            x0, y0, x1, y1 = max(0, x0), max(0, y0), min(W, x1), min(H, y1)
            if x1 <= x0 or y1 <= y0:
                continue
            over = Image.new("RGBA", (x1 - x0, y1 - y0), c + (0,))
            ImageDraw.Draw(over).polygon([(p[0] - x0, p[1] - y0) for p in t], fill=c + (int(255 * (1 - see)),))
            img.alpha_composite(over, (int(x0), int(y0)))
    img = img.convert("RGB")
    if L.get("colour", 0) < 0:
        grey = img.convert("L").convert("RGB")
        img = Image.blend(img, grey, min(1, -L["colour"]))
    return img.resize((160, 90) if FILM else (200, 113) if SMALL else (WIDE, HIGH), Image.LANCZOS)


cells = [draw(s) for s in shots]
w, h = cells[0].size
cols = 16 if FILM else 8 if SMALL else 4
rows = -(-len(cells) // cols)
sheet = Image.new("RGB", (cols * (w + 4), rows * (h + 18)), (250, 250, 250))
pen = ImageDraw.Draw(sheet)
for i, (cell, shot) in enumerate(zip(cells, shots)):
    x, y = i % cols * (w + 4), i // cols * (h + 18)
    sheet.paste(cell, (x, y))
    pen.text((x + 4, y + h + 2), shot["name"], fill=(20, 16, 40))
out = ROOT / "build/shots/ring_sketch.png"
sheet.save(out)
print(out, len(cells))
