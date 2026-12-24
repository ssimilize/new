"""How much of the picture does she cover herself? Every monster as a house and as a hill, running and standing, with the eye where the game has it
(Config.EYE, Seats, ASIDE), from the measured points of her body. The rule of the lead: she runs to a point one can see, and what she carries (a castle,
a wheel, a tree) never hides him or the way. First: lune run labs/body/outline

    python labs/body/cover.py              the table build/body/cover.txt, the sheet of the five worst build/body/cover.png, and Asides.luau
    python labs/body/cover.py staticat     only her, four pictures, large

  mid     share of the middle third of the picture that is her while she runs           way    the same of the window round the point she runs to
  hero    how much of him one sees, running / standing                                  head   how much of her head one sees, standing
  aside   the smallest turn round to her side at which both can be seen, standing (degrees)"""
import math, re, sys
sys.path.insert(0, "labs/body")
import seat as S
import numpy as np
from PIL import Image, ImageDraw

FAR = {"3": (62, 0.95, 17, 60), "4": (165, 0.9, 16, 58)}  # Config.EYE: far, up, degrees down, field of view
TURNS = (0, 25, 35, 50, 65, 80)
SINKS = 0.22  # of her height, that a cloud on her tail sinks and stays behind while she runs (Puppet, CLOUD)


PERCH = {}  # where he is, when not on her head


def seats():
    out = {}
    for line, row in re.findall(r"^\t(\w+) = \{ (.*) \},$", open("systems/mount/src/shared/Seats.luau", encoding="utf-8").read(), re.M):
        for form, what, on in re.findall(r"\[(\d)\] = (?:false|\{ ([-\d., ]+?)(?:, on = \{ \"\w+\", ([-\d., ]+) \})? \})", row):
            out[line + str(int(form) + 1)] = [float(v) for v in what.split(",")] if what else None
            PERCH[line + str(int(form) + 1)] = [float(v) for v in on.split(",")] if on else None
    return out


def body(key, runs):
    was, S.TRAIL = S.TRAIL, S.TRAIL if runs else 0.0
    parts, base, high, planes = S.body(key, PERCH.get(key))
    S.TRAIL = was
    if runs:  # a cloud hangs low and far behind then: planes n.x + d <= 0 of a body moved by v have d - n.v
        n, d, starts, free = planes
        d, ends, tall = d.copy(), list(starts[1:]) + [len(d)], S.TALL[key[-1]]
        for i, (name, *_) in enumerate(parts):
            if name == "cloud":
                d[starts[i]:ends[i]] -= n[starts[i]:ends[i]] @ np.array([0, -SINKS * tall, SINKS * tall], np.float32)
        planes = (n, d, starts, free)
    return parts, base, high, planes


def shoot(what, eye, yaw, down, fov, W=211, H=97):
    """hit = which part a point of the picture shows (-1: the land), hero = where he would be, seen = where one sees him."""
    parts, base, high, (n, off, starts, free) = what
    a, k = math.radians(down), math.tan(math.radians(fov / 2))
    ahead = np.array([-math.sin(yaw), 0, -math.cos(yaw)])
    right = np.array([math.cos(yaw), 0, -math.sin(yaw)])
    v, u = np.meshgrid(1 - (np.arange(H) + 0.5) / H * 2, ((np.arange(W) + 0.5) / W * 2 - 1) * W / H, indexing="ij")
    u, v = u.reshape(-1, 1) * k, v.reshape(-1, 1) * k
    ray = (u * right + (math.cos(a) + v * math.sin(a)) * ahead + (v * math.cos(a) - math.sin(a)) * np.array([0, 1, 0])).astype(np.float32)
    rest = -(n @ eye + off).astype(np.float32)
    hit, wall = np.empty(len(ray), int), np.empty(len(ray), np.float32)
    for at in range(0, len(ray), 4000):
        some = slice(at, at + 4000)
        with np.errstate(divide="ignore", invalid="ignore"):
            slope = ray[some] @ n.T
            t = rest / slope
        enter = np.maximum.reduceat(np.where(slope < 0, t, -np.inf), starts, 1)
        leave = np.minimum.reduceat(np.where(slope > 0, t, np.inf), starts, 1)
        goes = (enter < leave) & (leave > 0.3)
        enter = np.where(goes, np.maximum(enter, 0), np.inf)
        hit[some] = np.where(goes.any(1), enter.argmin(1), -1)
        wall[some] = np.where(free, np.inf, enter).min(1)
    way = ray @ ahead
    with np.errstate(divide="ignore", invalid="ignore"):
        far = np.where(way > 1e-3, ((base - eye) @ ahead) / way, np.inf)
    at = eye + ray * np.where(np.isfinite(far), far, 0)[:, None] - base
    x, y = at @ right, at[:, 1]
    hero = np.isfinite(far) & (np.abs(x) < 0.2 * high) & (y > 0) & (y < high)
    seen = hero & (wall > far - 0.3 * high)
    return hit.reshape(H, W), hero.reshape(H, W), seen.reshape(H, W), 0.5 - math.tan(a) / k / 2


def eye_of(what, key, seat, aside=0.0):
    if seat:
        back, over, down, fov = seat
        return what[1] + (0, over, back), 0.0, down, fov
    far, up, down, fov = FAR[key[-1]]
    tall, a = S.TALL[key[-1]], math.radians(down)
    focus = np.array([0, up * tall, 0])
    return focus + far * np.array([math.sin(aside) * math.cos(a), math.sin(a), math.cos(aside) * math.cos(a)]), aside, down, fov


def picture(what, shot, W, H):
    hit, hero, seen, horizon = shot
    pic = np.zeros((H, W, 3))
    pic[:] = S.LAND
    pic[: max(int(horizon * H), 0)] = S.SKY
    for i, part in enumerate(what[0]):
        pic[hit == i] = part[3]
    pic[seen] = S.RED
    return Image.fromarray(pic.astype("uint8"))


def main():
    all_seats, large = seats(), sys.argv[1:]
    keys = sorted(k for k in S.DATA if k[-1] in S.TALL and (not large or k[:-1] in large))
    size = (844, 390) if large else (211, 97)
    rows, pics = [], {}
    for key in keys:
        runs, stands = body(key, True), body(key, False)
        run = shoot(runs, *eye_of(runs, key, all_seats.get(key)), *size)
        hit, hero, seen, horizon = run
        H, W = hit.shape
        own = (hit >= 0) & ~seen
        third = slice(W // 3, W - W // 3)
        y = int(min(max(horizon, 0.05), 0.9) * H)
        mid = own[:, third].mean()
        way = own[max(y - H // 5, 0): y + H // 10 + 1, third].mean()  # a fifth of the picture over the horizon, a tenth under it
        names = [name for name, *_ in stands[0]]
        heads = [i for i, name in enumerate(names) if name in ("head", "crown")]
        best, pose = None, None
        for turn in TURNS:
            shot = shoot(stands, *eye_of(stands, key, None, math.radians(turn)), *size)
            alone = stands[0], stands[1], stands[2], stands[3]
            n, off, starts, free = alone[3]
            ends = list(starts[1:]) + [len(off)]
            keep = np.concatenate([np.arange(starts[i], ends[i]) for i in heads]) if heads else np.arange(1)
            first = np.cumsum([0] + [ends[i] - starts[i] for i in heads])[:-1] if heads else np.array([0])
            only = shoot(([stands[0][i] for i in heads], stands[1], stands[2], (n[keep], off[keep], first, np.zeros(len(first), bool))),
                         *eye_of(stands, key, None, math.radians(turn)), *size)[0] >= 0
            him = shot[2].sum() / max(shot[1].sum(), 1)
            her = (np.isin(shot[0], heads) | shot[2])[only].mean() if only.any() else 0
            if pose is None or min(him, 0.85) + min(her, 0.4) > min(pose[0], 0.85) + min(pose[1], 0.4) + 0.02:
                best, pose = turn, (him, her, shot)
            if him > 0.85 and her > 0.4:
                break
        rows.append((key, mid, way, seen.sum() / max(hero.sum(), 1), pose[0], pose[1], best))
        pics[key] = (picture(runs, run, *size), picture(stands, pose[2], *size))
        print("%-14s mid %.2f  way %.2f  hero %.2f / %.2f  head %.2f  aside %s%s" % (*rows[-1][:6], best, "" if all_seats.get(key) else "  (no seat)"), flush=True)
    rows.sort(key=lambda r: -(r[2] * 2 + r[1] + (1 - r[3])))
    if not large:
        with open("build/body/cover.txt", "w", encoding="utf-8") as f:
            for r in rows:
                f.write("%-14s mid %.2f  way %.2f  hero %.2f / %.2f  head %.2f  aside %s\n" % r)
        print("\nover 0.25 in the middle:", sum(r[1] > 0.25 for r in rows), "of", len(rows), "| way covered over 0.1:", [r[0] for r in rows if r[2] > 0.1],
              "\nstanding, he or her head hidden from everywhere:", [r[0] for r in rows if r[4] < 0.85 or r[5] < 0.4])
        with open("systems/mount/src/shared/Asides.luau", "w", encoding="utf-8", newline="\n") as f:
            f.write("--!strict\n--[[\n\tAsides: how far round to her side the eye goes while a house or a hill stands, for every monster: the smallest turn at which one\n"
                    "\tsees him and her head past her own tail, wings and drums. Made by labs/body/cover.py; do not write in here. { house, hill }, degrees\n]]\n\n"
                    "return {\n")
            turn = {r[0]: r[6] for r in rows}
            for line in sorted({k[:-1] for k in turn}):
                f.write("\t%s = { %d, %d },\n" % (line, turn.get(line + "3", 0), turn.get(line + "4", 0)))
            f.write("} :: { [string]: { number } }\n")
    show = rows if large else rows[:5]
    w, h = (844, 390) if large else (422, 194)
    sheet = Image.new("RGB", (w * 2, h * len(show)), (255, 255, 255))
    for i, r in enumerate(show):
        for j, pic in enumerate(pics[r[0]]):
            pic = pic.resize((w, h), Image.NEAREST)
            ImageDraw.Draw(pic).text((8, 6), f"{r[0]} {'stands' if j else 'runs'}: middle {r[1]:.2f}, way {r[2]:.2f}", fill=(0, 0, 0))
            sheet.paste(pic, (j * w, i * h))
    sheet.save("build/body/cover.png")


main()
