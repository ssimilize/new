"""The seat of the eye behind the hero on a house and on a hill (Config.NEAR, systems/mount/src/shared/Seats.luau), found from the measured
points of every monster: the hero whole, from behind, a sixth of the picture high, and as little of her own back, ears, wings, drums and tail
in the picture as there can be. Where he is hidden on her head, or she covers the way (a lantern, a wheel, a sun on her back), he stands on
the highest place of what she carries that holds still while she runs: { .., { bone, x, y, z } }. That is measured by
sh labs/body/steady.sh (writes build/body/steady.json). First: lune run labs/body/outline

    python labs/body/seat.py                       searches all, writes Seats.luau and the sheet build/body/seats.png
    python labs/body/seat.py staticat              only shows her two seats, large
    python labs/body/seat.py staticat4 30,18,12,50 draws this one: studs behind the hero, over his feet, degrees down, field of view"""
import json, math, os, sys
os.environ.setdefault("OPENBLAS_NUM_THREADS", "1")  # twice as fast as many threads that wait for each other
import numpy as np
from scipy.spatial import ConvexHull
from PIL import Image, ImageDraw

DATA = json.load(open("build/body/outlines.json"))
TALL = {"3": 26, "4": 96}
HERO = {"3": 4.3, "4": 5.4}  # on her head: he sits on a house and stands on a hill
SKY, LAND, RED = (170, 215, 245), (120, 195, 95), (225, 40, 60)
COL = [("ear", (250, 170, 60)), ("head", (255, 214, 120)), ("crown", (255, 214, 120)), ("cheek", (255, 214, 120)), ("tail", (170, 110, 220)), ("wing", (120, 200, 190)),
       ("feat", (120, 200, 190)), ("spine", (230, 160, 80)), ("hips", (210, 140, 70)), ("chest", (235, 170, 90)), ("drum", (90, 130, 230))]

TRAIL = math.radians(36)  # core/client/Critters/Puppet: so far a tail goes down while she runs with somebody on her

NEVER = ("ear", "leg", "arm", "mid", "wing", "feat", "cheek", "tail", "rib", "lure", "lamp", "fin", "veil", "horn", "flame", "beak", "bill", "jaw", "whisk")

# Where he sits when nothing measured says it: Mochibun's thick ears bulge over her head and swallowed him, so he sits in the dent between them.
SITS = {"mochibun3": ("head", (0.0, 1.0, -0.15))}
KEEP = ("staticat4",)  # the lead has seen it: "exactly the promise"
STEADY = json.load(open("build/body/steady.json")) if os.path.exists("build/body/steady.json") else {}

def swings(key, name):
    """She hops with all of her when she runs, and her head is where he sits otherwise: a third more than the head is too much."""
    row = STEADY.get(key, {})
    return row.get(name, 9) > max(row.get("head", 0) * 1.32 + 0.02, 0.06)

def perches(key):
    """The highest place of every part in her middle on which somebody can stand: { bone: (x, y, z) } in shares of her height."""
    row, out = DATA[key], {}
    for name, pts in row["by"].items():
        smoke = name.startswith("smoke")  # it curls: he stands on it, but it is her head that carries him
        if name.startswith(NEVER) or name in row["tail"] or key in KEEP or swings(key, name) and not smoke:
            continue
        p = np.array(pts, float) / 1000
        top = p[p[:, 1] > p[:, 1].max() - 0.03].mean(0)
        if abs(top[0]) < 0.06 and top[1] > row["crown"][1] * 0.8:
            bone, at = "head" if smoke else name, (0.0, float(p[:, 1].max()), float(top[2]))
            if bone not in out or out[bone][1] < at[1]:
                out[bone] = at
    best = {}
    for name, at in sorted(out.items(), key=lambda one: -one[1][1]):
        if len(best) < 3 and all(at[1] < other[1] - 0.08 for other in best.values()):
            best[name] = at
    return best

def body(key, on=None):
    """Every bone as a convex hull: planes that a ray can be cut with. on = where he is, else on her head."""
    tall, row = TALL[key[-1]], DATA[key]
    seat = on or row["crown"]
    parts = []
    for name, pts in row["by"].items():
        p = np.array(pts, float) / 1000
        if name in row["tail"]:
            at = np.array(row["joint"]) / 10000
            y, z = p[:, 1] - at[1], p[:, 2] - at[2]
            p = np.stack([p[:, 0], at[1] + y * math.cos(TRAIL) - z * math.sin(TRAIL), at[2] + z * math.cos(TRAIL) + y * math.sin(TRAIL)], 1)
            p = np.concatenate([p + (0.05, 0, 0), p - (0.05, 0, 0)])  # it swings
        p = np.unique(np.round(p, 2), axis=0) * tall  # a hundredth of her height is fine enough, and has a tenth of the planes
        try:
            planes = ConvexHull(p).equations
        except Exception:
            continue
        colour = next((v for n, v in COL if name.startswith(n)), (200, 120, 60))
        parts.append((name, planes[:, :3], planes[:, 3], colour))
    high = HERO[key[-1]]
    base = np.array([0, seat[1] * tall, seat[2] * tall])
    # a tuft whose hull holds his feet is one he stands in, not one that hides him
    stands = [i for i, (_, n, d, _) in enumerate(parts) if any((n @ (base + (0, h * high, 0)) + d).max() < 0.02 * tall for h in (0.02, 0.2, 0.45))]
    starts = np.cumsum([0] + [len(p[1]) for p in parts])[:-1]
    free = np.isin(np.arange(len(parts)), stands)
    return parts, base, high, (np.concatenate([p[1] for p in parts]).astype(np.float32), np.concatenate([p[2] for p in parts]).astype(np.float32), starts, free)

def draw(what, seat, W=844, H=390, quiet=False):
    parts, base, high, planes = what
    back, over, down, fov = seat
    eye = base + (0, over, back)
    a, k = math.radians(down), math.tan(math.radians(fov / 2))
    v, u = np.meshgrid(1 - (np.arange(H) + 0.5) / H * 2, ((np.arange(W) + 0.5) / W * 2 - 1) * W / H, indexing="ij")
    ray = np.stack([u * k, v * k * math.cos(a) - math.sin(a), -(math.cos(a) + v * k * math.sin(a))], -1).reshape(-1, 3).astype(np.float32)
    # every plane of every hull at once, then the last way in and the first way out of each hull
    n, off, starts, free = planes
    rest = -(n @ eye + off).astype(np.float32)
    hit, near, wall = np.empty(len(ray), int), np.empty(len(ray), np.float32), np.empty(len(ray), np.float32)
    for at in range(0, len(ray), 4000):  # in pieces: a whole picture at once would be gigabytes
        some = slice(at, at + 4000)
        with np.errstate(divide="ignore", invalid="ignore"):
            slope = ray[some] @ n.T
            t = rest / slope
        enter = np.maximum.reduceat(np.where(slope < 0, t, -np.inf), starts, 1)
        leave = np.minimum.reduceat(np.where(slope > 0, t, np.inf), starts, 1)
        goes = (enter < leave) & (leave > 0.3)
        enter = np.where(goes, np.maximum(enter, 0), np.inf)
        hit[some] = np.where(goes.any(1), enter.argmin(1), -1)
        near[some] = enter.min(1)
        wall[some] = np.where(free, np.inf, enter).min(1)  # what can hide him
    # the hero: an upright pill that faces the eye
    ahead = back / -ray[:, 2]
    x, y = ray[:, 0] * ahead, eye[1] + ray[:, 1] * ahead - base[1]
    wide = 0.2 * high * np.where(y > high * 0.7, 0.85, 1)
    hero = (np.abs(x) < wide) & (y > 0) & (y < high)
    seen = hero & (wall > ahead - 0.3 * high)
    share = high * math.cos(math.radians(max(math.degrees(math.atan2(over - high / 2, back)), 0))) / (2 * k * math.hypot(back, over))
    horizon = 0.5 - math.tan(a) / k / 2
    if quiet:
        if np.maximum.reduceat(n @ eye + off, starts).min() < 0.8:  # in her, or so near that the lens cuts her open
            return 1.0, share, 0.0, horizon
        return float(((hit >= 0) & ~seen).mean()), share, float(seen.sum() / max(hero.sum(), 1)), horizon
    pic = np.where((ray[:, 1] > 0)[:, None], SKY, LAND).astype(float)
    for i, part in enumerate(parts):
        m = hit == i
        light = 0.72 + 0.28 * np.clip(1 - near[m] / 90, 0, 1)
        pic[m] = np.array(part[3]) * light[:, None]
    pic[seen] = RED
    img = Image.fromarray(pic.reshape(H, W, 3).astype("uint8"))
    ImageDraw.Draw(img).text((8, 6), f"{back:g} behind, {over:g} over, {down:g} down, fov {fov:g}: hero {share:.3f}", fill=(0, 0, 0))
    return img

def search(what):
    """All seats with few rays, then the best dozen once more with many."""
    seats = []
    for fov in (50, 56, 62):
        half = math.tan(math.radians(fov / 2))
        for want in (0.2, 0.166, 0.14, 0.115):
            far = what[2] / (want * 2 * half)
            for tilt in (10, 16, 22, 28, 34, 40, 46, 53):  # how steeply one looks at his chest
                back, over = far * math.cos(math.radians(tilt)), far * math.sin(math.radians(tilt)) + what[2] / 2
                under = math.degrees(math.atan2(over, back))
                for foot in (0.74, 0.82, 0.9):
                    down = under - math.degrees(math.atan((foot - 0.5) * 2 * half))
                    if not -2 < down < 34:
                        continue
                    seat = (round(back, 1), round(over, 1), round(down, 1), fov)
                    seats.append(judge(what, seat, 25, 12))
    return min(judge(what, one[5], 57, 27) for one in sorted(seats)[:12])

def judge(what, seat, w, h):
    fur, share, seen, horizon = draw(what, seat, w, h, True)
    bad = fur + abs(share - 0.166) * 1.5 + max(0, 0.3 - horizon) * 1.2 + max(0, 0.97 - seen) * 3 + max(0, fur - 0.45) * 2
    return bad, fur, share, seen, horizon, seat

def middle(what, seat):
    """How much of the middle third she covers herself."""
    parts, base, high, planes = what
    pic = np.array(draw(what, seat, 105, 49))[:, 35:70]
    sky, land, red = (np.abs(pic.astype(int) - c).max(-1) < 3 for c in (SKY, LAND, RED))
    return float(1 - (sky | land | red).mean())

def good(found):
    _, fur, _, seen, horizon, _ = found
    return seen > 0.85 and fur < 0.6 and horizon > 0.1

def choose(key):
    """Her head if that is a good place, else the highest one of what she carries."""
    if key in SITS:
        bone, at = SITS[key]
        what = body(key, at)
        return what, search(what), (bone, *at)
    what = body(key)
    head = search(what)
    if good(head) and middle(what, head[5]) <= 0.25:
        return what, head, None
    best = (what, head, None, (0 if good(head) else 5) + middle(what, head[5]) * 2 + head[0])
    for bone, at in perches(key).items():
        there = body(key, at)
        found = search(there)
        bad = (0 if good(found) else 5) + middle(there, found[5]) * 2 + found[0] + 0.15
        if bad < best[3]:
            best = (there, found, (bone, *at), bad)
    return best[:3]

def main():
    args = sys.argv[1:]
    if len(args) == 2 and "," in args[1]:
        draw(body(args[0]), tuple(float(v) for v in args[1].split(","))).save("build/body/seat.png")
        return
    lines = args or sorted({k[:-1] for k in DATA if k[-1] in TALL})
    rows, tiles = [], []
    for line in lines:
        row = {}
        for form in "34":
            if line + form in DATA:
                what, found, on = choose(line + form)
                bad, fur, share, seen, horizon, seat = found
                row[form] = (seat, on) if good(found) else None  # None: she is seen from far behind, as when she stands
                print(f"{line}{form}  fur {fur:.2f}  middle {middle(what, seat):.2f}  hero {share:.3f}  seen {seen:.2f}  horizon {horizon:.2f}  {seat}"
                      + (f"  on her {on[0]}" if on else ""), flush=True)
                img = draw(what, seat) if args else draw(what, seat, 422, 195)
                ImageDraw.Draw(img).text((8, 22), f"{line} {form}: fur {fur:.2f}", fill=(0, 0, 0))
                tiles.append(img)
        rows.append((line, row))
    w, h = tiles[0].size
    across = 2 if args else 6
    sheet = Image.new("RGB", (w * across, h * ((len(tiles) + across - 1) // across)), (255, 255, 255))
    for i, t in enumerate(tiles):
        sheet.paste(t, (i % across * w, i // across * h))
    sheet.save("build/body/seats.png")
    if args:
        return
    with open("systems/mount/src/shared/Seats.luau", "w", encoding="utf-8", newline="\n") as f:
        f.write("--[[\n\tSeats: from where one sees the hero while she runs as a house or as a hill, for every monster. Made by labs/body/seat.py from the\n"
                "\tpoints of her own body; do not write in here. { studs behind the hero, over his feet, degrees down, field of view }; false = no seat\n\tnear him is good, she is seen from as far as when she stands.\n\tA fifth: he is not on her head but on this bone, at x, y, z in shares of her height (labs/body/steady: it does not swing)\n]]\n\n-- stylua: ignore\nreturn {\n")
        for line, row in rows:
            seats = ["[%d] = %s" % (int(form) - 1, "{ %s%s }" % (", ".join("%g" % v for v in row[form][0]),
                     ', { "%s", %g, %g, %g }' % tuple(round(v, 3) if i else v for i, v in enumerate(row[form][1])) if row[form][1] else "")
                     if row[form] else "false") for form in sorted(row)]
            if seats:
                f.write("\t%s = { %s },\n" % (line, ", ".join(seats)))
        f.write("}\n")

if __name__ == "__main__":
    main()
