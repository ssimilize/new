"""Step 2 of an outfit: from the numbered cells of the drawing to a cutting pattern in studs.

  python systems/hero_wear/tools/fit.py surge        reads patterns/surge.toml, writes build/tailor/surge/
                                                     pattern.json, pattern.npz (for pattern.py) and flat.png (laid flat, for our eyes)

forms   solids: rows { y, half width, front, back, x, z }, measured from the outlines, or given
maps    areas on a solid, unrolled: { around in degrees (0 = front, 90 = her right), up in studs }, seen by all four views at
        once; each place is asked of the view that looks at it most squarely. What an arm hides is asked of another view,
        the mirror image, or carried on from its neighbours.
"""
import json
import math
import sys
import tomllib
from pathlib import Path

import cv2
import numpy as np
from scipy import ndimage as nd
from skimage import measure

sys.path.insert(0, str(Path(__file__).resolve().parent))
import cells as C  # noqa: E402

GAME = C.GAME
YAW = {"front": 180, "quarter": 145, "side": 90, "back": 0}
LINE = 0.036  # the ink of the drawings, studs


class Sheet:
    def __init__(self, name):
        self.home = GAME / "build/tailor" / name
        self.views = json.loads((self.home / "cells.json").read_text(encoding="utf8"))
        self.data = np.load(self.home / "cells.npz")
        self.recipe = tomllib.loads((GAME / f"systems/hero_wear/patterns/{name}.toml").read_text(encoding="utf8"))
        big = C.original(name)
        big = cv2.resize(big, None, fx=C.SCALE, fy=C.SCALE, interpolation=cv2.INTER_CUBIC)
        colours = json.loads((GAME / "design/hero/palettes.json").read_text(encoding="utf8"))
        self.colours = colours.get("sets", colours)[name]["colours"]
        for v in self.views:
            v["cells"] = self.data[v["view"] + "_cells"]
            v["lab"] = C.lab(big[:, int(v["x0"]) : int(v["x1"])])
        self.kept = {}

    def mask(self, i, names, channel=None):
        """The area of these cloths in view i, 0..1, with a soft edge of a pixel or two."""
        key = (i, tuple(names), channel)
        if key not in self.kept:
            v = self.views[i]
            numbers = [n for one in names for n in self.recipe["cells"][one][i]]
            m = np.isin(v["cells"], numbers)
            if channel:
                refs = {c: C.hexlab(self.colours[c]) for c in ("main", "second", "accent", "metal", "skin", "glow")}
                own = refs[channel]
                rivals = [r for c, r in refs.items() if c != channel and np.linalg.norm(r - own) > 14]
                # Told apart by hue and strength; how light it is says little (shade).
                w = np.array([0.45, 1, 1], np.float32)
                near = np.linalg.norm((v["lab"] - own) * w, axis=2)
                other = np.min([np.linalg.norm((v["lab"] - r) * w, axis=2) for r in rivals], axis=0)
                m = m & (near < other)
                m = nd.binary_opening(m, iterations=2)
                m = nd.binary_closing(m, iterations=3)
            # A line drawn inside of a cloth is no edge of it.
            m = nd.binary_fill_holes(m)
            self.kept[key] = nd.gaussian_filter(m.astype(np.float32), 1.6)
        return self.kept[key]

    def pixel(self, i, across, up):
        v = self.views[i]
        return v["middle"] + across / v["studs"], v["ground"] - up / v["studs"]

    def spans(self, i, names, up, channel=None):
        """How far the cloth reaches in view i at these heights: left and right, in studs."""
        m = self.mask(i, names, channel) > 0.5
        v = self.views[i]
        out = []
        for y in up:
            row = int(round(v["ground"] - y / v["studs"]))
            xs = np.where(m[row])[0] if 0 <= row < m.shape[0] else []
            out.append(((xs[0] - v["middle"]) * v["studs"], (xs[-1] - v["middle"]) * v["studs"]) if len(xs) else (np.nan, np.nan))
        return np.array(out)


def frame(sheet, o):
    """Where the space of a form lies in the drawing: that of the hero, or that of her right arm, which hangs a little out."""
    if o.get("on") != "arm":
        return np.eye(3), np.zeros(3)
    x, z = math.radians(sheet.recipe.get("arm_x", 4)), math.radians(sheet.recipe.get("arm", 13))
    rx = np.array([[1, 0, 0], [0, math.cos(x), -math.sin(x)], [0, math.sin(x), math.cos(x)]])
    rz = np.array([[math.cos(z), -math.sin(z), 0], [math.sin(z), math.cos(z), 0], [0, 0, 1]])
    return rx @ rz, np.array(sheet.recipe.get("shoulder", [0.5, 2.83, 0.0]))


def seen(i, turn, at, x, y, z):
    """Places of a form -> across and up in view i."""
    X, Y, Z = (turn[k][0] * x + turn[k][1] * y + turn[k][2] * z + at[k] for k in range(3))
    yaw = math.radians(YAW[C.VIEWS[i]])
    return X * math.cos(yaw) - Z * math.sin(yaw), Y


def reach(sheet, i, names, ys, turn, at, along, middle):
    """How far the cloth reaches at these heights of the form, along its x or its z."""
    line = np.linspace(-1.1, 1.1, 1101)
    P, Y = np.meshgrid(line, ys)
    x, z = (P + middle[0], np.full_like(P, middle[1])) if along == "x" else (np.full_like(P, middle[0]), P + middle[1])
    across, up = seen(i, turn, at, x, Y, z)
    u, v = sheet.pixel(i, across, up)
    m = nd.map_coordinates(sheet.mask(i, names), [v, u], order=1) > 0.5
    low, high = np.full(len(ys), np.nan), np.full(len(ys), np.nan)
    for r in range(len(ys)):
        k = np.where(m[r])[0]
        if len(k) > 4:
            low[r], high[r] = line[k[0]], line[k[-1]]
    return low, high


def even(v):
    """Fills the gaps of a row of numbers and takes the shake out."""
    v = np.array(v, float)
    ok = ~np.isnan(v)
    if not ok.any():
        return None
    v = np.interp(np.arange(len(v)), np.where(ok)[0], v[ok])
    return nd.gaussian_filter1d(v, 2.2, mode="nearest")


def slim(ys, table, miss=0.007):
    """The fewest heights whose straight lines stay within `miss` of all columns."""
    keep = {0, len(ys) - 1}
    while True:
        k = sorted(keep)
        worst, at = miss, None
        for c in range(table.shape[1]):
            d = np.abs(np.interp(ys, ys[k], table[k, c]) - table[:, c])
            if d.max() > worst:
                worst, at = d.max(), int(d.argmax())
        if at is None:
            return k
        keep.add(at)


def form(sheet, o):
    if "measure" not in o:
        return [list(r) + [0] * (6 - len(r)) for r in o["rows"]]
    names = o["measure"] if isinstance(o["measure"], list) else [o["measure"]]
    turn, at = frame(sheet, o)
    ys = np.arange(o["low"], o["high"] + 1e-6, 0.012)
    mid = o.get("middle", [0, 0])
    sides = []
    for i in (0, 3):
        low, high = reach(sheet, i, names, ys, turn, at, "x", mid)
        sides.append((low, high))
    with np.errstate(all="ignore"):
        left, right = (np.nanmean([sides[0][k], sides[1][k]], axis=0) for k in (0, 1))
    fore, aft = reach(sheet, 2, names, ys, turn, at, "z", mid)
    left, right, fore, aft = even(left), even(right), even(fore), even(aft)
    cx = (left + right) / 2 if "middle" in o else np.zeros(len(ys))
    wide = (right - left) / 2
    less = o.get("less", 0)  # so much of it is the thickness of the cloth
    table = np.stack([wide - less, -fore - less, aft - less, cx + mid[0], np.full(len(ys), float(mid[1]))], 1)
    k = slim(ys, table)
    rows = [[round(float(ys[i]), 3)] + [round(float(x), 3) for x in table[i]] for i in k]
    for r in o.get("rows", []):  # what no view shows is said by hand
        rows.append(list(r) + ([mid[0], mid[1]] if "middle" in o else [0, 0])[: 6 - len(r)])
    return sorted(rows)


def curve(rows, y):
    r = np.array(rows)
    y = np.clip(y, r[0, 0], r[-1, 0])
    return [np.interp(y, r[:, 0], r[:, c]) for c in range(1, 6)]


def drops(area, A, U, wide, list_):
    """Drops said by hand, where no view looks: { around, from, down to, half width }."""
    for a, high, low, r in list_:
        far = np.degrees(np.angle(np.exp(1j * (A - math.radians(a))))) * math.pi / 180 * wide
        t = np.clip((high - U) / (high - low), 0, 1)
        r_here = r * (0.72 + 0.28 * t**2)
        end = np.hypot(far, np.where(U < low + r, U - low - r, 0))
        area = np.maximum(area, np.where(U < high, np.clip((r_here - end) / 0.02 + 0.5, 0, 1), 0))
    return area


def unroll(sheet, name, o, forms):
    """The area as 0..1 over around (columns) and up (rows)."""
    rows = forms[o["form"]]
    grow = o.get("grow", 0)
    around = np.radians(np.arange(0, 360, 1.0))
    up = np.arange(o["low"], o["high"], 0.006)
    A, U = np.meshgrid(around, up)
    wide, fore, aft, cx, cz = curve(rows, U)
    source = sheet.recipe["forms"][o["form"]]
    turn, at0 = frame(sheet, source)
    lone = np.abs(cx).max() > 0.05 or source.get("on") == "arm"
    wide, fore, aft = wide + grow, fore + grow, aft + grow
    s, c = np.sin(A), np.cos(A)
    depth = np.where(c > 0, fore, aft)
    x, z = cx + wide * s, cz - depth * c
    nx, nz = s / wide, -c / depth
    long = np.hypot(nx, nz)
    nx, nz = nx / long, nz / long
    total, weight = np.zeros_like(A), np.zeros_like(A)
    def ask(i, mirrored, trust):
        yaw = math.radians(YAW[C.VIEWS[i]])
        # Her left side looks like her right one, the inner side of a leg like its outer one.
        px, mx = (2 * cx - x, -nx) if mirrored else (x, nx)
        across, high = seen(i, turn, at0, px, U, z)
        facing = mx * math.sin(yaw) + nz * math.cos(yaw)
        u, v = sheet.pixel(i, across, high)
        at = [v, u]
        area = nd.map_coordinates(sheet.mask(i, o["of"], o.get("channel")), at, order=1)
        hidden = nd.map_coordinates(sheet.mask(i, o["over"]), at, order=1) if o.get("over") else 0
        hidden = nd.grey_dilation(hidden, size=(13, 5)) if o.get("over") else 0
        w = np.clip((facing - 0.42) / 0.5, 0, 1) ** 2 * (1 - np.clip(hidden * 3, 0, 1)) * trust
        nonlocal total, weight
        total += w * area
        weight += w
    ask(0, False, 1)
    ask(3, False, 1)
    ask(2, False, 0.8)
    ask(1, False, 0.12)
    ask(2, True, 0.8 if not lone else 0.5)
    known = weight > 0.004
    area = np.where(known, total / np.maximum(weight, 1e-6), 0)
    if not known.all():
        wide3 = np.concatenate([known] * 3, 1)
        _, (iy, ix) = nd.distance_transform_edt(~wide3, sampling=(3, 1), return_indices=True)
        n = known.shape[1]
        area = np.concatenate([area] * 3, 1)[iy, ix][:, n : 2 * n]
    if "solid" in o:
        low, high = o["solid"]
        area = np.where((U >= low) & (U <= high), 1, area)
    if "none" in o:
        low, high = o["none"]
        area = np.where((U >= low) & (U <= high), 0, area)
    area = drops(area, A, U, (wide + (fore + aft) / 2) / 2, o.get("drops", []))
    # The edges in even studs, not in degrees.
    r = float(np.mean(wide + (fore + aft) / 2) / 2)
    return tidy(nd.gaussian_filter(area, (1, 1), mode=("nearest", "wrap")), r), up, r


def tidy(area, r, small=0.026):
    """Slits and threads thinner than the ink line go: they come from two views that do not quite agree."""
    n = area.shape[1]
    m = np.concatenate([area] * 3, 1) > 0.5
    step = (0.006, math.radians(1) * r)
    def grow(a, by):
        return nd.distance_transform_edt(~a, sampling=step) <= by
    def shrink(a, by):
        return nd.distance_transform_edt(a, sampling=step) > by
    m = np.pad(m, ((8, 8), (0, 0)), mode="edge")
    m = shrink(grow(m, small), small)
    m = grow(shrink(m, small), small)
    m = m[8:-8, n : 2 * n].astype(np.float32)
    return nd.gaussian_filter(m, (0.014 / 0.006, math.degrees(0.014 / r)), mode=("nearest", "wrap"))


def loops(area, up, r, miss=0.0045):
    """Closed outlines { around, up }, those that go all the way around as one line from 0 to 360."""
    n = area.shape[1]
    tall = np.concatenate([area, area, area], 1)
    tall = np.pad(tall, ((1, 1), (0, 0)))
    out = []
    for line in measure.find_contours(tall, 0.5):
        v = up[0] + (line[:, 0] - 1) * 0.006
        a = line[:, 1] - n
        whole = abs(a[0] - a[-1]) > 1.5 * n
        if whole:
            if a[0] > a[-1]:
                a, v = a[::-1], v[::-1]
            k = (a >= -4) & (a <= n + 4)
            a, v = a[k], v[k]
        else:
            if np.hypot(a[0] - a[-1], (v[0] - v[-1]) * 50) > 3 or not 0 <= a.mean() < n:
                continue
            if cv2.contourArea(np.float32(np.stack([np.radians(a) * r, v], 1))) < 0.006:
                continue
        flat = np.float32(np.stack([np.radians(a) * r, v], 1))
        slimmed = cv2.approxPolyDP(flat.reshape(-1, 1, 2), miss, not whole).reshape(-1, 2)
        out.append(dict(whole=bool(whole), at=[(math.degrees(p / r), float(q)) for p, q in slimmed]))
    return out


def flat(path, name, maps):
    """The pattern as one lays it on the table."""
    pictures = []
    for key, m in maps.items():
        pic = np.full((int(len(m["up"]) * 0.006 * 150) + 40, 1120, 3), 250, np.uint8)
        area = cv2.resize(m["area"][::-1], (1080, pic.shape[0] - 40))
        pic[20:-20, 20:1100] = (250 - area[..., None] * np.array([70, 40, 20])).clip(0, 255)
        for one in m["loops"]:
            pts = [(20 + a * 3, 20 + (m["up"][-1] - v) * 150) for a, v in one["at"]]
            cv2.polylines(pic, [np.int32(np.round(pts))], not one["whole"], (40, 30, 160), 2, cv2.LINE_AA)
            for p in pts:
                cv2.circle(pic, (int(p[0]), int(p[1])), 2, (0, 120, 0), -1)
        for a, word in ((0, "front"), (90, "her right"), (180, "back"), (270, "her left")):
            cv2.line(pic, (20 + a * 3, 0), (20 + a * 3, 12), (120, 120, 120), 1)
            cv2.putText(pic, word, (24 + a * 3, 12), cv2.FONT_HERSHEY_SIMPLEX, 0.4, (90, 90, 90), 1, cv2.LINE_AA)
        cv2.putText(pic, key, (1040, 14), cv2.FONT_HERSHEY_SIMPLEX, 0.5, (0, 0, 0), 1, cv2.LINE_AA)
        pictures.append(pic)
    cv2.imwrite(str(path), np.vstack(pictures))


def swell(area, up, wide, fore, aft):
    """How thick a fluid lies there: like a drop, as high as it is half wide, 0 at its edge (Poisson, then the root)."""
    from scipy.sparse import coo_matrix
    from scipy.sparse.linalg import spsolve

    inside = area > 0.5
    rows, n = area.shape
    number = np.full(area.shape, -1)
    number[inside] = np.arange(inside.sum())
    dx = np.radians(1) * (wide[:, 0] + (fore[:, 0] + aft[:, 0]) / 2) / 2
    dy = 0.006
    ii, jj, vv = [], [], []
    r, c = np.where(inside)
    me = number[r, c]
    ax, ay = 1 / dx[r] ** 2, np.full(len(r), 1 / dy**2)
    diagonal = 2 * ax + 2 * ay
    for dr, dc, w in ((0, 1, ax), (0, -1, ax), (1, 0, ay), (-1, 0, ay)):
        rr, cc = r + dr, (c + dc) % n
        ok = (rr >= 0) & (rr < rows)
        # Above the top of the map the cloth goes on: no edge there.
        top = rr >= rows
        diagonal = diagonal - np.where(top, w, 0)
        near = np.full(len(r), -1)
        near[ok] = number[rr[ok], cc[ok]]
        k = near >= 0
        ii.append(me[k]), jj.append(near[k]), vv.append(-w[k])
    ii.append(me), jj.append(me), vv.append(diagonal)
    m = coo_matrix((np.concatenate(vv), (np.concatenate(ii), np.concatenate(jj)))).tocsr()
    u = np.zeros(area.shape)
    u[inside] = spsolve(m, np.full(inside.sum(), 2.0))
    return np.sqrt(np.maximum(u, 0))


def far(area, r):
    """Studs to the edge, above 0 inside."""
    n = area.shape[1]
    m = np.concatenate([area] * 3, 1) > 0.5
    step = (0.006, math.radians(1) * r)
    d = nd.distance_transform_edt(m, sampling=step) - nd.distance_transform_edt(~m, sampling=step)
    return nd.gaussian_filter(d, 1.0)[:, n : 2 * n]


def write(sheet, forms, maps):
    """For Blender: build/tailor/<set>/pattern.json and .npz."""
    data = {"forms": forms, "maps": {}, "views": []}
    grids = {}
    for key, m in maps.items():
        data["maps"][key] = dict(form=m["form"], grow=m["grow"], low=float(m["up"][0]), step=0.006, loops=m["loops"])
        grids[key + "_far"], grids[key + "_high"] = m["far"].astype(np.float32), m["high"].astype(np.float32)
    for v in sheet.views:
        data["views"].append({k: v[k] for k in ("view", "middle", "ground", "studs", "x0", "x1")})
    data["colours"] = sheet.colours
    data["shoulder"] = sheet.recipe.get("shoulder", [0.5, 2.83, 0.0])
    (sheet.home / "pattern.json").write_text(json.dumps(data, default=float), encoding="utf8")
    np.savez_compressed(sheet.home / "pattern.npz", **grids)


def main(name):
    sheet = Sheet(name)
    forms = {k: form(sheet, o) for k, o in sheet.recipe["forms"].items()}
    for k, rows in forms.items():
        print(k, len(rows), "rows", " ".join(str(r) for r in rows) if "measure" in sheet.recipe["forms"][k] else "given")
    maps = {}
    for key, o in sheet.recipe["maps"].items():
        area, up, r = unroll(sheet, key, o, forms)
        if "within" in o:  # only where another cloth is as well
            other = maps[o["within"]]
            both = np.zeros_like(area)
            for i, y in enumerate(up):
                k = int(round((y - other["up"][0]) / 0.006))
                if 0 <= k < len(other["up"]):
                    both[i] = np.minimum(area[i], other["area"][k])
            area = both
        wide, fore, aft, _, _ = curve(forms[o["form"]], up[:, None] * np.ones((1, 1)))
        maps[key] = dict(form=o["form"], grow=o.get("grow", 0), area=area, up=up, loops=loops(area, up, r, 0.003), far=far(area, r), high=swell(area, up, wide, fore, aft))
        print(key, [(("round" if one["whole"] else "piece"), len(one["at"])) for one in maps[key]["loops"]], "thickest", round(float(maps[key]["high"].max()), 3))
    flat(sheet.home / "flat.png", name, maps)
    write(sheet, forms, maps)


if __name__ == "__main__":
    main(sys.argv[1])
