"""python design/wild/page/make/make.py     shrinks the pictures into img/, makes the nine cloths and the seams.
Real pictures of the game only. Run it again when labs/wildpics/out has something new."""
import math, random
from urllib.parse import quote
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

HERE = Path(__file__).resolve().parents[1]
ROOT = HERE.parents[2]
IMG = HERE / "img"
IMG.mkdir(exist_ok=True)
SHOTS = ROOT / "build/shots"


def save(im, name, limit=290_000, size=(1600, 1600)):
    im = im.convert("RGB")
    im.thumbnail(size, Image.LANCZOS)
    to = IMG / f"{name}.webp"
    for q in range(88, 40, -4):
        im.save(to, quality=q, method=6)
        if to.stat().st_size < limit:
            break
    print(to.name, im.size, to.stat().st_size // 1024, "KB")


# name, file, part of it (left, top, right, bottom in shares) or None
WILD = "the_big four_sizes mountain_wakes pocket_house dream home_on_a_back jungle_of_grass patchwork".split()
PICS = [(w, ROOT / f"labs/wildpics/out/{w}.jpg", None) for w in WILD] + [
    ("studio_hill", ROOT / "labs/openland/shots/12_plush_meets_clay_hill.jpg", None),
    ("studio_eye", ROOT / "labs/openland/shots/10_toon_meets_plush_eye.jpg", None),
    ("family", ROOT / "previews/pets/family.jpg", None),
    ("land_foil", SHOTS / "world_foil-climb/world_foil-climb-10.png", (0.12, 0, 0.95, 1)),
    ("land_fluff", SHOTS / "world_fluff-look/world_fluff-look-02.png", (0.2, 0.1, 0.8, 0.95)),
    ("land_moon", SHOTS / "world_moon-climb/world_moon-climb-07.png", (0.1, 0, 0.9, 1)),
    ("land_plush", ROOT / "labs/openland/shots/12_plush_meets_clay_hill.jpg", (0.05, 0.42, 0.42, 1)),
    ("land_toon", SHOTS / "world_toon-meadow/world_toon-meadow-03.png", (0.12, 0, 1, 1)),
    ("land_painted", SHOTS / "world_painted-climb/world_painted-climb-11.png", (0.1, 0, 0.9, 1)),
    ("land_clay", SHOTS / "world_clay-climb/world_clay-climb-09.png", (0.42, 0, 1, 0.8)),
    ("land_jelly", SHOTS / "world_jelly-climb/world_jelly-climb-09.png", (0, 0.1, 0.47, 1)),
    ("land_film", SHOTS / "world_film-look/world_film-look-03.png", (0.15, 0.05, 0.85, 0.98)),
    ("way_house", ROOT / "labs/wildpics/out/four_sizes.jpg", (0.17, 0.47, 0.365, 0.81)),
    ("way_back", ROOT / "labs/wildpics/out/four_sizes.jpg", (0.045, 0.575, 0.235, 0.99)),
    *[(f"line_{n}", ROOT / f"build/shots/lines/lines-{i}.png", c) for i, n, c in [
        ("08", "cindlet", (0.1, 0, 1, 0.9)), ("03", "gravitoad", (0.1, 0.02, 1, 0.92)), ("05", "inklet", (0.1, 0.12, 0.9, 0.92)), ("07", "budling", (0.1, 0.12, 0.9, 0.92)),
        ("02", "mossbun", (0.1, 0, 1, 0.9)), ("06", "tempestray", (0.1, 0, 1, 0.9)), ("01", "staticat", (0.1, 0, 1, 0.9))]],
    ("nine_stuffs", ROOT / "labs/stuffs/shots/one_cat_nine_stuffs.jpg", (0, 0.03, 1, 1)),
    ("hud", ROOT / "build/hud_sheet.png", None),
    ("dream_shrine", SHOTS / "world_shrine-poster/world_shrine-poster.png", None),
    ("dream_pirate", SHOTS / "world_pirate-poster/world_pirate-poster.png", None),
    ("dream_sugar", SHOTS / "world_sugar-poster/world_sugar-poster.png", None),
]
CUT = ["1_stand", "1_laugh1", "1_giggle", "1_win3", "1_air", "1_shock", "1_sneak", "2_stand", "3_stand", "3_shock", "3_win2", "3_laugh2"]


def pictures():
    for name, file, part in PICS:
        if not file.is_file():
            print("   waits:", name)
            continue
        im = Image.open(file)
        if im.mode == "RGBA":
            base = Image.new("RGBA", im.size, "white"); base.alpha_composite(im); im = base
        if part:
            w, h = im.size
            im = im.crop((int(part[0] * w), int(part[1] * h), int(part[2] * w), int(part[3] * h)))
        save(im, name, size=(900, 900) if name.startswith(("land", "way", "dream_", "line", "hud")) else (1600, 1600))
    for c in CUT:
        f = ROOT / f"labs/webring/pics/staticat_{c}.webp"
        if f.is_file():
            im = Image.open(f).convert("RGBA")
            im.putalpha(im.getchannel("A").point(lambda a: 0 if a < 90 else min(255, int((a - 90) * 1.55))))  # a faint veil around it goes
            im = im.crop(im.getbbox())
            im.thumbnail((520, 520), Image.LANCZOS)
            im.save(IMG / f"cat_{c}.webp", quality=86, method=6)


# ---------------------------------------------------------------- the nine materials, 512 x 512, each without an edge
N = 512
rng = np.random.default_rng(7)


def noise(scale, ax=1.0, ay=1.0):
    """soft noise that repeats: scale = size of the lumps in pixels, ax/ay stretch it"""
    f = np.fft.fft2(rng.standard_normal((N, N)))
    ky, kx = np.meshgrid(np.fft.fftfreq(N), np.fft.fftfreq(N), indexing="ij")
    r = np.exp(-((kx * scale * ax) ** 2 + (ky * scale * ay) ** 2) * 6)
    x = np.real(np.fft.ifft2(f * r))
    return (x - x.mean()) / x.std()


def cloth(name, colour, height, strength, tint=None):
    c = np.array([int(colour[i:i + 2], 16) for i in (1, 3, 5)], float)
    k = np.clip(1 + height * strength, 0, 2)[..., None]
    a = np.where(k > 1, c + (255 - c) * (k - 1), c * k)
    if tint is not None:
        a = tint(a)
    Image.fromarray(np.clip(a, 0, 255).astype("uint8")).save(IMG / f"cloth_{name}.webp", quality=72, method=6)


def cloths():
    y, x = np.mgrid[0:N, 0:N]
    weave = np.sin(x * 2 * math.pi / 4) * np.sin(y * 2 * math.pi / 4) + 0.6 * noise(3) + 0.5 * noise(1.5, 12, 1) + 0.5 * noise(1.5, 1, 12)
    cloth("cotton", "#FFC62B", weave, 0.022)
    # paper with printed dots
    g = 16
    fade = np.clip(noise(150) * 0.5 + 0.2, 0, 1)
    d = np.hypot((x + (y // g % 2) * g / 2) % g - g / 2, y % g - g / 2)
    cloth("paper", "#FFF3D3", -np.clip(fade * 4.6 - d, 0, 1) + 0.12 * noise(2), 0.055)
    cloth("grass", "#5FC93F", -np.clip(fade * 5.2 - d, 0, 1) + 0.1 * noise(3), 0.10)
    # jelly: bubbles in it
    im = Image.new("L", (N * 3, N * 3), 128)
    dr = ImageDraw.Draw(im)
    r = random.Random(3)
    for _ in range(26):
        cx, cy, q = r.randrange(N), r.randrange(N), r.choice([5, 7, 9, 14, 20, 34])
        for ox in range(3):
            for oy in range(3):
                X, Y = cx + ox * N, cy + oy * N
                dr.ellipse((X - q, Y - q, X + q, Y + q), fill=150)
                dr.ellipse((X - q * .55, Y - q * .65, X - q * .1, Y - q * .2), fill=235)
    b = np.asarray(im.filter(ImageFilter.GaussianBlur(1.2)).crop((N, N, 2 * N, 2 * N)), float) / 128 - 1
    cloth("jelly", "#FF8ABA", b + 0.10 * noise(90), 0.45)
    # plush: quilted diamonds, each a small cushion, short fur
    s = 128
    u, v = ((x + y) % s) / s, ((x - y) % s) / s
    puff = (np.sin(u * math.pi) * np.sin(v * math.pi)) ** 0.45
    cloth("plush", "#6A3FB8", (puff - 0.75) * 1.0 + 0.10 * noise(2.2), 0.24)
    # fluff: wool, small soft tufts
    near = np.full((N, N), 1e9)
    for gy in range(16):
        for gx in range(16):
            px, py = (gx + .5 * (gy % 2) + rng.uniform(.1, .7)) * 32, (gy + rng.uniform(.1, .7)) * 32
            near = np.minimum(near, np.hypot((x - px + N / 2) % N - N / 2, (y - py + N / 2) % N - N / 2))
    cloth("fluff", "#DCD3FA", .35 - (near / 26) ** 2 + 0.12 * noise(2.5), 0.05)
    # clay: thumb prints
    h = 0.35 * noise(40) + 0.12 * noise(4)
    r = random.Random(5)
    for _ in range(7):
        cx, cy, a = r.randrange(N), r.randrange(N), r.random() * 3
        dx, dy = (x - cx + N / 2) % N - N / 2, (y - cy + N / 2) % N - N / 2
        X, Y = dx * math.cos(a) + dy * math.sin(a), -dx * math.sin(a) + dy * math.cos(a)
        rr = np.hypot(X, Y * 1.35 + 6 * np.sin(X / 18))
        h += np.exp(-(rr / 42) ** 4) * (np.sin(rr * 1.05) * .55 - .55)
    cloth("clay", "#B5481F", h, 0.11)
    # foil: crumpled; every fold is a straight line, the faces between them are flat
    f = np.zeros((N, N))
    for k, (a, b) in enumerate([(1, 0), (0, 1), (1, 1), (2, -1), (1, -2), (3, 1), (-1, 3), (2, 3)]):
        q = (a * x + b * y) / N + rng.random() + 0.10 * np.where((x * (k % 2) + y * (1 - k % 2)) % N < N / 2, 1, -1) * (((x if k % 2 else y) % (N / 2)) / (N / 2) - .5)
        side = np.where(q % 1 < .5, 1.0, -1.0)
        f += side * (a * .8 + b * .6) / math.hypot(a, b) * rng.uniform(.5, 1)
        f += np.exp(-(np.minimum(q % .5, .5 - q % .5) / math.hypot(a, b) * N / 1.6)) * .9
    cloth("foil", "#B3166F", f, 0.05)
    # paint: strokes of a wide brush on canvas
    yy = ((y + 16 * np.sin(x / N * 2 * math.pi) + 7 * np.sin(x / N * 4 * math.pi + 1)) % N).astype(int)
    st = noise(5, 9, .5) * .6 + noise(2.2, 30, .8) * .45 + 0.25 * np.sin(x * math.pi / 2) * np.sin(y * math.pi / 2)
    st = st[yy, x]
    cloth("paint", "#F6EBCF", st, 0.035)
    cloth("blue", "#1E63C9", st, 0.07); cloth("red", "#C5302F", st, 0.07); cloth("green", "#1C7A4C", st, 0.07)
    # film: grain and scratches
    sc = np.zeros((N, N))
    for _ in range(9):
        sc[:, int(rng.integers(N))] += rng.random() * 2.2
    cloth("film", "#191818", noise(1.3) * .7 + sc, 0.045)
    # moon: dust and craters
    h = 0.5 * noise(70) + 0.18 * noise(3)
    r = random.Random(12)
    for _ in range(15):
        cx, cy, q = r.randrange(N), r.randrange(N), r.choice([7, 9, 12, 18, 30, 44])
        dx, dy = (x - cx + N / 2) % N - N / 2, (y - cy + N / 2) % N - N / 2
        t = np.hypot(dx, dy) / q
        h += np.where(t < 1, (dx + dy) / q * .9 - .3, 0) + np.exp(-((t - 1.05) / .09) ** 2) * np.clip(-(dx + dy) / q, -.4, 1) * .9
    cloth("moon", "#1D1F5C", h, 0.075)
    print("cloths", sum(f.stat().st_size for f in IMG.glob("cloth_*")) // 1024, "KB")


# ---------------------------------------------------------------- seams: a hand sewed them, no two stitches alike
W, H = 1200, 48
EDGES = []


def edge(kind):
    if kind == "pinked":  # cut with zigzag shears
        n = 60
        return [(i * W / n / 1, H / 2 + (-6 if i % 2 else 6)) for i in range(n + 1)]
    if kind == "scallop":
        n = 20
        return [(i * W / (n * 10), H / 2 - 9 + 17 * abs(math.sin(i * math.pi / 10)) ** .6) for i in range(n * 10 + 1)]
    if kind == "drip":
        r = random.Random(4); n = 24; h = [r.choice([2, 4, 9, 14, 20, 5]) for _ in range(n)]
        return [(i * W / (n * 10), 14 + h[int(i // 10) % n] * math.sin((i % 10) / 10 * math.pi) ** .7 + 3 * math.sin(i * 2 * math.pi / (n * 10) * 3)) for i in range(n * 10 + 1)]
    return [(i * W / 120, H / 2 + 4 * math.sin(i * 2 * math.pi / 120 * 3) + 2 * math.sin(i * 2 * math.pi / 120 * 7)) for i in range(121)]


def seam(name, kind, stitch, thread, dark, step=30, seed=1):
    r = random.Random(seed)
    e = edge(kind)
    p = "M" + " L".join(f"{a:.1f} {b:.1f}" for a, b in e)
    # a mask must come with the page itself: from a file on disk the browser refuses it
    svg = f"<svg xmlns='http://www.w3.org/2000/svg' width='{W}' height='{H}' viewBox='0 0 {W} {H}'><path d='{p} L{W} -2 L0 -2 Z'/></svg>"
    EDGES.append(f'.seam-{name} {{ --edge: url("data:image/svg+xml,{quote(svg, safe=chr(39) + "/:= ")}"); --seam: url(img/seam_{name}.svg); }}')
    o = [f'<path d="{p}" fill="none" stroke="#000" stroke-opacity=".16" stroke-width="9" transform="translate(0 4)"/>',
         f'<path d="{p}" fill="none" stroke="#000" stroke-opacity=".28" stroke-width="3" transform="translate(0 2)"/>',
         f'<path d="{p}" fill="none" stroke="#fff" stroke-opacity=".28" stroke-width="2" transform="translate(0 -1.5)"/>']
    lines = []
    y = lambda q: 0 if kind == "scallop" else (min(e, key=lambda t: abs(t[0] - q % W))[1] - H / 2) if kind != "pinked" else 0
    n = W // step
    for i in range(n):
        X = (i + .5) * step
        j = lambda a: r.uniform(-a, a)
        Y = H / 2 + y(X)
        if stitch == "whip":
            lines.append((X - 6 + j(1.5), Y - 13 + j(2), X + 6 + j(1.5), Y + 13 + j(2)))
        elif stitch == "cross":
            lines.append((X - 9 + j(1.5), Y - 11 + j(1.5), X + 9 + j(1.5), Y + 11 + j(1.5)))
            lines.append((X + 9 + j(1.5), Y - 11 + j(1.5), X - 9 + j(1.5), Y + 11 + j(1.5)))
        elif stitch == "run":
            lines.append((X - 9 + j(1.5), Y - 13 + j(1.2), X + 9 + j(1.5), Y - 13 + j(1.2)))
        elif stitch == "ladder":
            lines.append((X + j(1), Y - 13 + j(2), X + j(1), Y + 13 + j(2)))
        elif stitch == "zig":
            a = 11 if i % 2 else -11
            lines.append((X - step / 2 + 2, Y + a + j(1), X + step / 2 - 2, Y - a + j(1)))
    for a, b, c, d in lines:
        for hx, hy in ((a, b), (c, d)):
            o.append(f'<circle cx="{hx:.1f}" cy="{hy:.1f}" r="3.6" fill="#000" fill-opacity=".35"/>')
        o.append(f'<path d="M{a:.1f} {b + 2:.1f}L{c:.1f} {d + 2:.1f}" stroke="#000" stroke-opacity=".3" stroke-width="6" stroke-linecap="round"/>')
        o.append(f'<path d="M{a:.1f} {b:.1f}L{c:.1f} {d:.1f}" stroke="{dark}" stroke-width="6" stroke-linecap="round"/>')
        o.append(f'<path d="M{a:.1f} {b - .8:.1f}L{c:.1f} {d - .8:.1f}" stroke="{thread}" stroke-width="3.6" stroke-linecap="round"/>')
    (IMG / f"seam_{name}.svg").write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">{"".join(o)}</svg>')


def seams():
    seam("a", "wave", "whip", "#FFF9EA", "#B9A98A", 30, 1)
    seam("b", "wave", "cross", "#5B2BC0", "#36147E", 40, 2)
    seam("c", "pinked", "run", "#E8392E", "#9A1D16", 40, 3)
    seam("d", "scallop", "zig", "#E8392E", "#9A1D16", 30, 4)
    seam("e", "drip", "ladder", "#FFF9EA", "#A79B80", 40, 5)
    (HERE / "edges.css").write_text("/* made by make/make.py */\n" + "\n".join(EDGES) + "\n")
    # a straight one for the patches inside a section, lying and standing, and a frame for pictures
    r = random.Random(9)
    def bit(a, b, c, d, t="#FFF9EA", k="#B9A98A"):
        return (f'<circle cx="{a:.1f}" cy="{b:.1f}" r="3.2" fill="#000" fill-opacity=".35"/><circle cx="{c:.1f}" cy="{d:.1f}" r="3.2" fill="#000" fill-opacity=".35"/>'
                f'<path d="M{a:.1f} {b + 2:.1f}L{c:.1f} {d + 2:.1f}" stroke="#000" stroke-opacity=".3" stroke-width="5.5" stroke-linecap="round"/>'
                f'<path d="M{a:.1f} {b:.1f}L{c:.1f} {d:.1f}" stroke="{k}" stroke-width="5.5" stroke-linecap="round"/><path d="M{a:.1f} {b - .7:.1f}L{c:.1f} {d - .7:.1f}" stroke="{t}" stroke-width="3.2" stroke-linecap="round"/>')
    lie = "".join(bit(i * 26 + 9 + r.uniform(-1.5, 1.5), 4 + r.uniform(-1, 1), i * 26 + 17 + r.uniform(-1.5, 1.5), 24 + r.uniform(-1, 1)) for i in range(24))
    stand = "".join(bit(4 + r.uniform(-1, 1), i * 26 + 9 + r.uniform(-1.5, 1.5), 24 + r.uniform(-1, 1), i * 26 + 17 + r.uniform(-1.5, 1.5)) for i in range(24))
    (IMG / "sew_h.svg").write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="624" height="28" viewBox="0 0 624 28"><path d="M0 14H624" stroke="#000" stroke-opacity=".3" stroke-width="3"/>{lie}</svg>')
    (IMG / "sew_v.svg").write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="28" height="624" viewBox="0 0 28 624"><path d="M14 0V624" stroke="#000" stroke-opacity=".3" stroke-width="3"/>{stand}</svg>')
    s, g = 72, 12  # 9-slice frame: corners 24
    fr = [bit(28, g, 44, g), bit(28, s - g, 44, s - g), bit(g, 28, g, 44), bit(s - g, 28, s - g, 44),
          bit(g, 20, 20, g), bit(s - 20, g, s - g, 20), bit(g, s - 20, 20, s - g), bit(s - 20, s - g, s - g, s - 20)]
    (IMG / "frame.svg").write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="{s}" height="{s}" viewBox="0 0 {s} {s}">{"".join(fr)}</svg>')
    # the thread of a length: it hangs a little
    pts = "M" + " L".join(f"{i * 6 - 6} {14 + 3.2 * math.sin(i * math.pi / 10) + 1.6 * math.sin(i * math.pi / 25):.2f}" for i in range(103))
    (IMG / "thread.svg").write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="600" height="28" viewBox="0 0 600 28"><path d="{pts}" transform="translate(0 3)" fill="none" stroke="#000" stroke-opacity=".18" stroke-width="7"/><path d="{pts}" fill="none" stroke="#8E1D5D" stroke-width="7"/><path d="{pts}" transform="translate(0 -1)" fill="none" stroke="#F0418F" stroke-width="4.2"/></svg>')


if __name__ == "__main__":
    pictures(); cloths(); seams()
