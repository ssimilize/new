"""The sewing kit: what every outfit is modelled with, in Blender.

Space of the hero: x to her right, y up, z behind her, studs; feet at 0. Blender's own axes only appear in `into`.

  Form(rows)                      a solid measured from the sheet: { up, half width, front, back, x, z }
  Fit(set)                        measures, patterns and body of a set
  loft, tube, pull                closed cloth, open cloth with real thickness, folds
  wax                             thick fluid stuff cut along a drawn line and swollen like a drop, laid on what is below it
"""
import json
import math
from pathlib import Path

import bmesh
import bpy
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from mathutils.geometry import delaunay_2d_cdt

GAME = Path(__file__).resolve().parents[3]
FINE = True  # as it is modelled; False: the same garments again with few triangles, for the game
GROUNDS = []  # what things lie on is the same for the light ones: in the order they were asked for
MISS = 0.0055  # studs a light one may miss the form by


def into(p):
    p = np.asarray(p, float)
    return np.stack([p[..., 0], -p[..., 2], p[..., 1]], -1)


def outof(p):
    p = np.asarray(p, float)
    return np.stack([p[..., 0], p[..., 2], -p[..., 1]], -1)


def smooth(x, a, b):
    t = np.clip((np.asarray(x, float) - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


# ------------------------------------------------------------------------------------------------------------------ solids
class Form:
    """Rows of measures as one smooth body: a place on it for every angle (0 = front, 90 = her right) and height."""

    def __init__(self, rows, grow=0.0, square=2.0, soft=0.03, bend=None):
        """bend(angle, up, place) -> place: folds and dents, for everything that lies on it."""
        self.bend = bend
        r = np.array([list(x) + [0] * (6 - len(x)) for x in rows], float)
        self.low, self.high = r[0, 0], r[-1, 0]
        self.y = np.linspace(self.low - 0.3, self.high + 0.3, 400)
        step = self.y[1] - self.y[0]
        k = np.exp(-0.5 * (np.arange(-60, 61) * step / soft) ** 2)
        k /= k.sum()
        self.c = []
        for i in range(1, 6):
            v = np.interp(self.y, r[:, 0], r[:, i]) + (grow if i < 4 else 0)
            # carried on straight past its ends, so that smoothing does not bend them
            lo, hi = self.y < self.low, self.y > self.high
            v[lo] = v[~lo][0]
            v[hi] = v[~hi][-1]
            self.c.append(np.convolve(np.pad(v, 60, mode="edge"), k, "valid"))
        self.square = square

    def rows(self, up):
        return [np.interp(up, self.y, c) for c in self.c]

    def at(self, around, up, out=0.0):
        """around in radians"""
        w, f, b, x, z = self.rows(up)
        s, c = np.sin(around), np.cos(around)
        if self.square != 2.0:
            n = (np.abs(s) ** self.square + np.abs(c) ** self.square) ** (-1 / self.square)
            s, c = s * n, c * n
        d = np.where(c > 0, f, b)
        p = np.stack([x + w * s, np.broadcast_to(up, s.shape), z - d * c], -1)
        if self.bend:
            p = self.bend(around, up, p)
        if np.any(out):
            p = p + self.lean(around, up) * np.asarray(out)[..., None]
        return p

    def lean(self, around, up):
        e = 0.01
        a = self.at(around + e, up) - self.at(around - e, up)
        b = self.at(around, up + e) - self.at(around, up - e)
        n = np.cross(a, b)
        n /= np.linalg.norm(n, axis=-1, keepdims=True) + 1e-12
        return -n if np.mean(n[..., 0] * np.sin(around)) < 0 else n

    def radius(self, up):
        w, f, b, _, _ = self.rows(up)
        return (w + (f + b) / 2) / 2

    def find(self, p):
        """The other way: angle in degrees and height of a place near it."""
        up = p[..., 1]
        w, f, b, x, z = self.rows(up)
        c = z - p[..., 2]
        return np.degrees(np.arctan2((p[..., 0] - x) / w, c / np.where(c > 0, f, b))) % 360, up


# ------------------------------------------------------------------------------------------------------------------ meshes
def mesh(name, verts, faces, channel):
    me = bpy.data.meshes.new(name)
    me.from_pydata(into(verts).tolist(), [], [tuple(int(i) for i in f) for f in faces])
    me.update()
    me.polygons.foreach_set("use_smooth", np.ones(len(me.polygons), bool))
    ob = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(ob)
    ob["channel"] = channel
    return ob


def points(ob):
    """The model as it is after all its modifiers: places, normals, triangles."""
    d = ob.evaluated_get(bpy.context.evaluated_depsgraph_get())
    me = d.to_mesh()
    me.calc_loop_triangles()
    v = np.empty(len(me.vertices) * 3)
    me.vertices.foreach_get("co", v)
    n = np.empty(len(me.vertices) * 3)
    me.vertices.foreach_get("normal", n)
    t = np.empty(len(me.loop_triangles) * 3, int)
    me.loop_triangles.foreach_get("vertices", t)
    d.to_mesh_clear()
    return outof(v.reshape(-1, 3)), outof(n.reshape(-1, 3)), t.reshape(-1, 3)


def settle(ob):
    """Its modifiers become its form."""
    d = ob.evaluated_get(bpy.context.evaluated_depsgraph_get())
    me = bpy.data.meshes.new_from_object(d)
    ob.modifiers.clear()
    ob.data = me
    return ob


def outward(ob):
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(ob.data)
    bm.free()
    return ob


class Ground:
    """What a cloth lies on: several models as one skin."""

    def __init__(self, *objects):
        v, f, at = [], [], 0
        for ob in objects:
            p, _, t = points(ob)
            v.append(into(p))
            f.append(t + at)
            at += len(p)
        self.tree = BVHTree.FromPolygons(np.concatenate(v).tolist(), np.concatenate(f).tolist())

    def drop(self, p, way, high=0.35, deep=0.3):
        """From above the cloth down to the ground, along `way`: places, and the way out there."""
        a, d = into(p), -into(way)
        out, lean = p.copy(), way.copy()
        miss = 0
        for i in range(len(p)):
            hit, n, _, _ = self.tree.ray_cast(Vector(a[i] - d[i] * high), Vector(d[i]), high + deep)
            if hit is None:
                hit, n, _, far = self.tree.find_nearest(Vector(a[i]))
                miss += 1
                if far > 0.12:
                    continue
            out[i] = outof(hit)
            n = outof(n)
            lean[i] = n if n @ way[i] > 0 else -n
        return out, lean, miss


def bends(form, ups, miss):
    """The fewest heights whose straight lines stay that close to the form."""
    ups = np.asarray(ups, float)
    a = np.linspace(0, 2 * math.pi, 12, endpoint=False)
    A, U = np.meshgrid(a, ups)
    p = form.at(A, U)[..., [0, 2]].reshape(len(ups), -1)
    keep = {0, len(ups) - 1}
    while len(keep) < len(ups):
        k = sorted(keep)
        q = np.stack([np.interp(ups, ups[k], p[k, c]) for c in range(p.shape[1])], 1)
        far = np.abs(q - p).max(1)
        if far.max() < miss:
            break
        keep.add(int(far.argmax()))
    return ups[sorted(keep)]


def loft(name, form, channel, low=None, high=None, around=64, light=22, step=0.035, shape=None, caps=(True, True), round_=(0.05, 0.05), place=None, miss=None, arcs=2):
    """A closed body. shape(angle, up, p) -> p bends it (folds, seams). round_ = how far its ends are rounded."""
    low, high = form.low if low is None else low, form.high if high is None else high
    a = np.linspace(0, 2 * math.pi, around if FINE else light, endpoint=False)
    ups, insets = [], []
    ends = [25, 65] if arcs == 2 else [90 * (i + 0.5) / arcs for i in range(arcs)]
    if caps[0] and round_[0]:
        for t in np.radians([80, 55, 30, 0] if FINE else ends[::-1]):
            ups.append(low + round_[0] * (1 - math.sin(t))), insets.append(round_[0] * (1 - math.cos(t)))
    inner0, inner1 = low + (round_[0] if caps[0] else 0), high - (round_[1] if caps[1] else 0)
    many = max(2, int(round((inner1 - inner0) / step)))
    levels = np.linspace(inner0, inner1, many + 1)
    if not FINE:
        levels = bends(form, levels, miss or MISS)
    for y in levels[1 if ups and FINE else 0 :]:
        ups.append(y), insets.append(0)
    if caps[1] and round_[1]:
        for t in np.radians([30, 55, 80] if FINE else ends):
            ups.append(high - round_[1] * (1 - math.sin(t))), insets.append(round_[1] * (1 - math.cos(t)))
    A, U = np.meshgrid(a, np.array(ups))
    I = np.array(insets)[:, None] * np.ones_like(A)
    P = form.at(A, U)
    mid = np.stack([form.rows(U)[3], U, form.rows(U)[4]], -1)
    P = mid + (P - mid) * (1 - I / form.radius(U))[..., None]
    if shape:
        P = shape(A, U, P)
    m, n = A.shape
    faces = [(i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j) for i in range(m - 1) for j in range(n)]
    verts = P.reshape(-1, 3)
    for end, on in ((0, caps[0]), (m - 1, caps[1])):
        if on:
            verts = np.vstack([verts, verts[end * n : end * n + n].mean(0)])
            c = len(verts) - 1
            faces += [(end * n + j, end * n + (j + 1) % n, c) for j in range(n)]
    if place is not None:
        verts = verts @ place[0].T + place[1]
    return outward(mesh(name, verts, faces, channel))


def tube(name, form, channel, low, high, thick=0.06, around=72, light=26, rows=14, light_rows=3, shape=None, bevel=0.45, place=None, middle=False, inside=None, deep=0.0):
    """
    Open cloth of real thickness with a rounded hem. low, high: heights, or functions of the angle. deep: so far up nobody
    ever looks into it: the light one has no inner side above that, and no upper rim.
    """
    if not FINE:
        around, rows = light, light_rows
    a = np.linspace(0, 2 * math.pi, around, endpoint=False)
    if not FINE and callable(low):  # corners where the hem has its own
        fine = np.linspace(0, 2 * math.pi, 721)
        wide = float(form.radius(np.mean(low(fine))))
        a = fine[fewest(np.stack([fine * wide, low(fine)], 1), 0.007, 2 * math.pi * wide / light)]
        around = len(a)
    lo = low(a) if callable(low) else np.full(around, float(low))
    hi = high(a) if callable(high) else np.full(around, float(high))
    t = np.linspace(0, 1, rows + 1)[:, None]
    if not FINE:  # closer rows at the hem, where it turns
        t = t**1.4
    A = np.broadcast_to(a, (rows + 1, around))
    U = lo + (hi - lo) * t
    P = form.at(A, U)
    if shape:
        P = shape(A, U, P)
    n = around
    faces = [(i * n + j, i * n + (j + 1) % n, (i + 1) * n + (j + 1) % n, (i + 1) * n + j) for i in range(rows) for j in range(n)]
    verts = P.reshape(-1, 3)
    if place is not None:
        verts = verts @ place[0].T + place[1]
    ob = outward(mesh(name, verts, faces, channel))
    ob["inside"] = inside or channel + "-"
    ob.data.materials.append(None)
    ob.data.materials.append(None)
    s = ob.modifiers.new("cloth", "SOLIDIFY")
    s.material_offset = 1
    s.material_offset_rim = 0
    s.use_rim = FINE or bevel > 0
    s.thickness, s.offset, s.use_even_offset = thick, 0 if middle else -1, True
    if not bevel:
        return settle(ob)
    b = ob.modifiers.new("hem", "BEVEL")
    b.width, b.segments, b.limit_method, b.angle_limit = thick * bevel, 4 if FINE else 1, "ANGLE", math.radians(50)
    b.harden_normals = False
    settle(ob)
    if deep and not FINE:
        bm = bmesh.new()
        bm.from_mesh(ob.data)
        top = float(np.mean(hi))
        turn = (lambda p: p) if place is None else (lambda p: (p - place[1]) @ place[0])
        gone = []
        for f in bm.faces:
            p = turn(outof(np.array(f.calc_center_median())))
            a_ = math.atan2(p[0], -p[2]) % (2 * math.pi)
            if (f.material_index and p[1] > np.interp(a_, a, lo) + deep) or p[1] > top - thick * 0.2:
                gone.append(f)
        bmesh.ops.delete(bm, geom=gone, context="FACES")
        bm.to_mesh(ob.data)
        bm.free()
    return ob


def refine(ob, levels=1):
    m = ob.modifiers.new("fine", "SUBSURF")
    m.levels = m.render_levels = levels
    return settle(ob)


# --------------------------------------------------------------------------------------------------------------------- wax
class Map:
    def __init__(self, data, far, high):
        self.low, self.step, self.far, self.high = data["low"], data["step"], far, high
        self.loops, self.form, self.grow = data["loops"], data["form"], data["grow"]

    def edge(self, lowest=True, soft=2.0):
        """The height of its lower (or upper) line as a function of the angle in radians."""
        rows, out = self.far.shape[0], np.empty(360)
        for d in range(360):
            v = self.far[:, d] if lowest else self.far[::-1, d]
            i = int(np.argmax(v > 0))
            t = i - v[i] / max(v[i] - v[i - 1], 1e-9) if i else 0
            out[d] = self.low + (t if lowest else rows - 1 - t) * self.step
        k = np.exp(-0.5 * (np.arange(-12, 13) / soft) ** 2)
        out = np.convolve(np.pad(out, 12, mode="wrap"), k / k.sum(), "valid")
        return lambda a: np.interp(np.degrees(a) % 360, np.arange(361), np.append(out, out[0]))

    def read(self, grid, around, up):
        """around in degrees"""
        r = np.clip((np.asarray(up) - self.low) / self.step, 0, grid.shape[0] - 1.001)
        c = np.asarray(around) % 360
        r0, c0 = np.floor(r).astype(int), np.floor(c).astype(int)
        s, t = c - c0, r - r0
        c0, c1 = c0 % 360, (c0 + 1) % 360
        return (grid[r0, c0] * (1 - s) + grid[r0, c1] * s) * (1 - t) + (grid[r0 + 1, c0] * (1 - s) + grid[r0 + 1, c1] * s) * t


def fewest(p, miss, most):
    """The corners a closed line (its last place is its first one again) needs to stay that close to itself, none further apart than `most`."""
    keep = [0, len(p) // 3, 2 * len(p) // 3, len(p) - 1]
    i = 0
    while i < len(keep) - 1:
        a, b = keep[i], keep[i + 1]
        if b - a > 1:
            d = p[b] - p[a]
            long = np.hypot(*d)
            q = p[a + 1 : b] - p[a]
            far = np.abs(q[:, 0] * d[1] - q[:, 1] * d[0]) / long if long > 1e-9 else np.hypot(*q.T)
            k = int(far.argmax())
            if far[k] > miss:
                keep.insert(i + 1, a + 1 + k)
                continue
            if long > most:
                keep.insert(i + 1, (a + b) // 2)
                continue
        i += 1
    return keep[:-1]


def wax(name, m, form, ground, channel, thick=0.085, heavy=0.0, fat=1.0, cell=0.035, both=0.0, lift=0.0, high=0.35, least=0.0, place=None, line=0.034, light=2.5):
    """
    Wax poured over `ground`, cut along the pattern `m`. thick = where it stops growing; heavy = so much thicker towards its
    lower end, where a drop collects; fat = how round its edge is; both = cloth of its own (a hem): so thick on its inner side.
    """
    if not FINE:
        cell *= light
    r = float(form.radius(np.mean([m.low, m.low + m.far.shape[0] * m.step])))
    top = m.low + (m.far.shape[0] - 1) * m.step

    def flat(a, u):  # laid out as a ring, true in every angle
        rho = np.exp((u - m.low) / r)
        t = np.radians(a)
        return np.stack([rho * np.cos(t), rho * np.sin(t)], -1)

    pts, edges, info, lines = [], [], [], []
    for loop in m.loops:
        q = np.array(loop["at"], float)
        if loop["whole"]:  # all the way around: from the back of 0 to the front of 360, closed
            k = np.argmax(q[:, 0] >= 0)
            y = q[k, 1] if k == 0 else np.interp(0, q[k - 1 : k + 1, 0], q[k - 1 : k + 1, 1])
            q = q[(q[:, 0] > 0.3) & (q[:, 0] < 359.7)]
            ring = np.vstack([[[0, y]], q, [[360, y]]])
        else:
            ring = np.vstack([q, q[:1]])
        # Even steps along the line.
        d = np.hypot(np.radians(np.diff(ring[:, 0])) * r, np.diff(ring[:, 1]))
        s = np.concatenate([[0], np.cumsum(d)])
        many = max(8, int(round(s[-1] / cell)))
        at = np.linspace(0, s[-1], many, endpoint=False)
        if not FINE:  # close where the line bends, wide where it runs straight
            at = np.linspace(0, s[-1], many * 10 + 1)
            line_ = np.stack([np.interp(at, s, ring[:, 0]), np.interp(at, s, ring[:, 1])], 1)
            at = at[fewest(line_ * [math.radians(1) * r, 1], 0.0055, 0.16)]
            many = len(at)
        a, u = np.interp(at, s, ring[:, 0]), np.interp(at, s, ring[:, 1])
        lines.append((a, u))
        first = len(info)
        info += [(x, y, 0) for x, y in zip(a, u)]
        edges += [(first + i, first + (i + 1) % many) for i in range(many)]
        # Rows just inside the line: that is where the wax bends.
        for deep in (0.007, 0.024) if FINE else (0.018,):
            e = 0.012
            ga = (m.read(m.far, a + math.degrees(e / r), u) - m.read(m.far, a - math.degrees(e / r), u)) / (2 * e)
            gu = (m.read(m.far, a, u + e) - m.read(m.far, a, u - e)) / (2 * e)
            size = np.maximum(np.hypot(ga, gu), 0.3)
            x, y = a + np.degrees(ga / size * deep / r), u + gu / size * deep
            ok = m.read(m.far, x, y) > deep * 0.55
            info += [(p, q_, 1) for p, q_, k in zip(x, y, ok) if k]
    tall = cell * 0.87
    rows = int((top - m.low) / tall) + 1
    columns = int(round(2 * math.pi * r / cell))
    for i in range(rows):
        a = (np.arange(columns) + (i % 2) / 2) * 360 / columns
        u = np.full(columns, m.low + i * tall)
        ok = m.read(m.far, a, u) > (0.024 if FINE else 0.018) + cell * 0.6
        info += [(x, y, 2) for x, y, k in zip(a, u, ok) if k]
    info = np.array(info)
    xy = flat(info[:, 0], info[:, 1])
    v, _, f, over, _, _ = delaunay_2d_cdt([Vector(p) for p in xy], edges, [], 0, 1e-7)
    where = [o[0] if o else -1 for o in over]
    xy = np.array([tuple(p) for p in v])
    A = np.degrees(np.arctan2(xy[:, 1], xy[:, 0]))
    U = m.low + np.log(np.maximum(np.hypot(xy[:, 0], xy[:, 1]), 1e-6)) * r
    keep = []
    for t in f:
        c = xy[list(t)].mean(0)
        a, u = math.degrees(math.atan2(c[1], c[0])), m.low + math.log(max(math.hypot(*c), 1e-6)) * r
        if m.low - 0.01 < u < top + 0.01 and m.read(m.far, a, u) > -0.008:
            keep.append(t)
    edge = np.array([w >= 0 and info[w, 2] == 0 for w in where])
    T = np.radians(A)
    p, way = form.at(T, U), form.lean(T, U)
    if place is not None:
        p, way = p @ place[0].T + place[1], way @ place[0].T
    miss = 0
    if ground is not None:
        p, lean, miss = ground.drop(p, way, high)
        # The cloth below may have edges; what lies on it runs over them softly.
        way = lean * 0.7 + way * 0.3
        way /= np.linalg.norm(way, axis=1, keepdims=True)
    h = np.maximum(m.read(m.high, A, U), 0) * fat
    lowest = m.low + 0.02
    limit = thick * (1 + heavy * (1 - smooth(U, lowest, lowest + 0.45)))
    h = limit * np.tanh(h / limit)
    h = np.where(edge, 0, np.maximum(h, 0))
    if least:
        h = np.where(edge, 0, np.maximum(h, least * smooth(m.read(m.far, A, U), 0, 0.03)))
    upper = p + way * (h + lift)[:, None]
    # The edge itself dives a little into what it lies on.
    if not both:
        upper = upper - way * np.where(edge, 0.012, 0)[:, None]
    verts, faces = upper, [tuple(t) for t in keep]
    if both and not FINE:
        ring = [i for i, w in enumerate(where) if w >= 0 and info[w, 2] == 0]
        back = {w: k for k, w in enumerate(where[i] for i in ring)}
        rim = [(back[a], back[b]) for a, b in edges if a in back and b in back]
        v2, _, f2, over2, _, _ = delaunay_2d_cdt([Vector(xy[i]) for i in ring], rim, [], 0, 1e-7)
        q2 = np.array([tuple(q) for q in v2])
        turn = [ring[o[0]] for o in over2]
        for t in f2:
            c = q2[list(t)].mean(0)
            a, u = math.degrees(math.atan2(c[1], c[0])), m.low + math.log(max(math.hypot(*c), 1e-6)) * r
            if m.low - 0.01 < u < top + 0.01 and m.read(m.far, a, u) > 0:
                faces.append(tuple(turn[i] for i in reversed(t)))
    elif both:
        inner = p - way * (np.minimum(h * 0.8, both))[:, None]
        n = len(p)
        index = np.arange(n) + n
        index[edge] = np.arange(n)[edge]  # sewn together along the line
        verts = np.vstack([upper, inner])
        faces += [tuple(index[i] for i in reversed(t)) for t in keep]
    used = np.unique(np.array(faces).ravel())
    new = np.full(len(verts), -1)
    new[used] = np.arange(len(used))
    ob = mesh(name, verts[used], [tuple(new[i] for i in t) for t in faces], channel)
    # Facing out.
    q, n, _ = points(ob)
    if not both and np.mean(np.sum(n * way[used], 1)) < 0:
        ob.data.flip_normals()
    if both:
        outward(ob)
    if line and FINE:
        verts, faces = [], []
        for loop in lines:
            a, u = loop
            e = 0.012
            ga = (m.read(m.far, a + math.degrees(e / r), u) - m.read(m.far, a - math.degrees(e / r), u)) / (2 * e)
            gu = (m.read(m.far, a, u + e) - m.read(m.far, a, u - e)) / (2 * e)
            size = np.maximum(np.hypot(ga, gu), 0.3)
            first, n = len(verts), len(a)
            for deep, up in ((0.012, 0.012), (-line * 0.5, 0.012), (-line, 0.004)):
                x, y = a + np.degrees(ga / size * deep / form.radius(u)), u + gu / size * deep
                q, w = form.at(np.radians(x), y), form.lean(np.radians(x), y)
                if place is not None:
                    q, w = q @ place[0].T + place[1], w @ place[0].T
                if ground is not None:
                    q, w, _ = ground.drop(q, w, high)
                verts += list(q + w * (up + lift))
            for k in range(2):
                faces += [(first + k * n + i, first + k * n + (i + 1) % n, first + (k + 1) * n + (i + 1) % n, first + (k + 1) * n + i) for i in range(n)]
        rim = mesh("rim " + name, np.array(verts), faces, "ink")
        ob["rim"] = rim.name
    if not both:
        # Every corner remembers its place on the pattern: the picture is laid out like it, the ink follows its line.
        a, u = A[used], U[used]
        # Its wall is steep there: on the picture it is folded out, or a texel would be stretched over all of it.
        e = 0.012
        ga = (m.read(m.far, a + math.degrees(e / r), u) - m.read(m.far, a - math.degrees(e / r), u)) / (2 * e)
        gu = (m.read(m.far, a, u + e) - m.read(m.far, a, u - e)) / (2 * e)
        size = np.maximum(np.hypot(ga, gu), 0.3)
        push = np.where(edge[used], 0.03, 0)
        a2, u2 = a - np.degrees(ga / size * push / r), u - gu / size * push
        s = np.linspace(m.low - 0.1, top + 0.1, 200)
        w = form.at(np.zeros_like(s), s)[..., [1, 2]]
        long = np.concatenate([[0], np.cumsum(np.hypot(*np.diff(w, axis=0).T))])
        for key, value in (("cos", np.cos(np.radians(a)) * r), ("sin", np.sin(np.radians(a)) * r), ("up", u), ("cos2", np.cos(np.radians(a2)) * r), ("sin2", np.sin(np.radians(a2)) * r), ("along", np.interp(u2, s, long))):
            ob.data.attributes.new(key, "FLOAT", "POINT").data.foreach_set("value", value.astype(np.float32))
        ob["map"] = m.name
        ob["plate"] = True
    print(f"{name}: {len(ob.data.polygons)} faces, {miss} places without ground")
    return ob


def join(objects):
    """Several models of one channel as one."""
    v, f, at = [], [], 0
    for ob in objects:
        p, _, t = points(ob)
        v.append(p), f.append(t + at)
        at += len(p)
    new = mesh(objects[0].name, np.concatenate(v), np.concatenate(f), objects[0]["channel"])
    for ob in objects:
        bpy.data.objects.remove(ob)
    return new


def mirror(ob):
    """The same on her left side."""
    new = ob.copy()
    new.data = ob.data.copy()
    new.name = ob.name + " left"
    bpy.context.scene.collection.objects.link(new)
    v = np.empty(len(new.data.vertices) * 3)
    new.data.vertices.foreach_get("co", v)
    v[::3] *= -1
    new.data.vertices.foreach_set("co", v)
    new.data.flip_normals()
    new.data.update()
    if ob.get("rim"):
        new["rim"] = mirror(bpy.data.objects[ob["rim"]]).name
    return new


def skin(*objects, cell=0.03, soft=12):
    """Several garments as one smooth body, for what is poured over all of them."""
    if not FINE:
        return GROUNDS.pop(0)
    v, f, at = [], [], 0
    for ob in objects:
        p, _, t = points(ob)
        v.append(p), f.append(t + at)
        at += len(p)
    ob = mesh("ground", np.concatenate(v), np.concatenate(f), "main")
    m = ob.modifiers.new("one", "REMESH")
    m.mode, m.voxel_size = "VOXEL", cell
    m = ob.modifiers.new("soft", "SMOOTH")
    m.factor, m.iterations = 0.5, soft
    settle(ob)
    g = Ground(ob)
    bpy.data.objects.remove(ob)
    GROUNDS.append(g)
    return g


def band(name, loop, way, width, channel="ink"):
    """A narrow strip along a closed line, standing up along `way`: the ink where cloth touches her skin."""
    n = len(loop)
    verts = np.vstack([loop, loop + way * width])
    ob = mesh(name, verts, [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)], channel)
    p, m, _ = points(ob)
    mid = loop.mean(0)
    if np.sum((p - mid) * m) < 0:
        ob.data.flip_normals()
    return ob


def relax(ob, times=4, much=0.5):
    """Smooths without shrinking."""
    m = ob.modifiers.new("relax", "LAPLACIANSMOOTH")
    m.iterations, m.lambda_factor, m.lambda_border = times, much, 0
    return settle(ob)


# -------------------------------------------------------------------------------------------------------------- the set
class Fit:
    def __init__(self, name):
        self.home = GAME / "build/tailor" / name
        data = json.loads((self.home / "pattern.json").read_text(encoding="utf8"))
        grids = np.load(self.home / "pattern.npz")
        self.forms = data["forms"]
        self.maps = {k: Map(m, grids[k + "_far"], grids[k + "_high"]) for k, m in data["maps"].items()}
        for k, m in self.maps.items():
            m.name = k
        self.views, self.colours = data["views"], data["colours"]
        self.body = json.loads((self.home / "mannequin.json").read_text(encoding="utf8"))
        self.numbers = np.fromfile(self.home / "mannequin.bin", np.float32)
        self.joints = {}
        for j in self.body["joints"]:
            place = []
            for key in ("bind", "warp"):
                c = np.array(j[key])
                place.append((c[3:].reshape(3, 3), c[:3]))
            (rb, tb), (rw, tw) = place
            self.joints[j["name"]] = dict(bind=(rb, tb), warp=(rw, tw), stand=(rw @ rb, rw @ tb + tw))

    def form(self, name, **o):
        return Form(self.forms[name], **o)

    def arm(self, joint="rightshoulder"):
        """From the space of the right limb, hanging straight down, to how she stands."""
        return self.joints[joint]["stand"]
