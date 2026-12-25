"""The version for the game: few triangles, one small picture per slot, painted from the model itself.

A texel knows its place on the model. From there: which channel it is, how much sky it sees (the shade, in two steps like
the drawings), and how near the next garment is (the ink where one lies on the other). No colour is written, only
{ channel, light, ink }: the owner's colours are put in by the game.
"""
import math

import bmesh
import bpy
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree

import kit

INK = 0.026  # a line on what lies below, from the edge of the upper one outwards
RIM = 0.02  # and up the wall of the upper one


AT = 0.36  # less light than this is shade
DROP = 0.026  # studs of a drop that lie in its own shade


CAST = 0.22  # how far down a hem throws its shade


def only(ob):
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob


class Skin:
    """A garment as it was modelled, to be asked."""

    def __init__(self, ob):
        self.p, self.n, self.t = kit.points(ob)
        self.b = kit.into(self.p)
        self.tree = BVHTree.FromPolygons(self.b.tolist(), self.t.tolist())
        self.light = self.rim = None
        if ob.get("plate"):
            self.rim = self.border()

    def border(self):
        """The line where an open one ends, as many places."""
        e = np.sort(np.concatenate([self.t[:, [0, 1]], self.t[:, [1, 2]], self.t[:, [2, 0]]]), axis=1)
        e, many = np.unique(e, axis=0, return_counts=True)
        e = e[many == 1]
        a, b = self.b[e[:, 0]], self.b[e[:, 1]]
        t = np.linspace(0, 1, 10, endpoint=False)[:, None, None]
        p = (a + (b - a) * t).reshape(-1, 3)
        tree = KDTree(len(p))
        for i, v in enumerate(p.tolist()):
            tree.insert(v, i)
        tree.balance()
        return tree

    def off(self, q):
        """How far these places are from its line."""
        return np.array([self.rim.find(v)[2] for v in q.tolist()])

    def near(self, q, most=10.0):
        """distance, triangle and place of the nearest point of it, for many places (Blender's axes)."""
        find = self.tree.find_nearest
        d, t, at = np.full(len(q), 1e9), np.zeros(len(q), int), np.zeros((len(q), 3))
        for i, v in enumerate(q.tolist()):
            hit, _, f, far = find(v, most)
            if hit is not None:
                d[i], t[i], at[i] = far, f, hit
        return d, t, at

    def shares(self, t, at):
        a, b, c = (self.b[self.t[t, k]] for k in range(3))
        v0, v1, v2 = b - a, c - a, at - a
        d00, d01, d11 = (v0 * v0).sum(1), (v0 * v1).sum(1), (v1 * v1).sum(1)
        d20, d21 = (v2 * v0).sum(1), (v2 * v1).sum(1)
        den = np.maximum(d00 * d11 - d01 * d01, 1e-14)
        v, w = (d11 * d20 - d01 * d21) / den, (d00 * d21 - d01 * d20) / den
        return np.clip(np.stack([1 - v - w, v, w], 1), 0, 1)

    def ask(self, values, t, at):
        s = self.shares(t, at)
        return sum(values[self.t[t, k]] * (s[:, k] if values.ndim == 1 else s[:, k : k + 1]) for k in range(3))


def rays(many=56):
    """Evenly over half a ball, z up, denser to the middle."""
    i = np.arange(many) + 0.5
    z = np.sqrt(1 - i / many)
    a = i * math.pi * (1 + 5**0.5)
    r = np.sqrt(1 - z * z)
    return np.stack([r * np.cos(a), r * np.sin(a), z], 1)


def sky(d):
    """How bright it is in that direction: from above, a little from the front."""
    return 0.62 + 0.38 * np.clip(d @ np.array([0.0, 0.25, 0.97]), -1, 1)


def light(skin, others, reach=0.5):
    """How much of the sky every corner of the model sees."""
    trees = [o.tree for o in others]
    n = kit.into(skin.n)
    n /= np.linalg.norm(n, axis=1, keepdims=True) + 1e-9
    side = np.cross(n, np.where(np.abs(n[:, 2:3]) < 0.9, [[0, 0, 1]], [[1, 0, 0]]))
    side /= np.linalg.norm(side, axis=1, keepdims=True)
    up = np.cross(n, side)
    fan = rays()
    out = np.zeros(len(n))
    d = np.einsum("rk,nkj->nrj", fan, np.stack([side, up, n], 1))
    s = sky(d)
    open_ = np.ones(s.shape)
    start = skin.b + n * 0.012
    for i in range(len(n)):
        a = Vector(start[i])
        for r, way in enumerate(d[i].tolist()):
            for t in trees:
                if t.ray_cast(a, way, reach)[0] is not None:
                    open_[i, r] = 0
                    break
    out = (s * open_).mean(1)
    # Neighbours agree.
    e = np.concatenate([skin.t[:, [0, 1]], skin.t[:, [1, 2]], skin.t[:, [2, 0]]])
    for _ in range(14):
        total, many = out.copy(), np.ones(len(out))
        np.add.at(total, e[:, 0], out[e[:, 1]])
        np.add.at(many, e[:, 0], 1)
        np.add.at(total, e[:, 1], out[e[:, 0]])
        np.add.at(many, e[:, 1], 1)
        out = total / many
    return out


def bare(low, above):
    """Takes away what lies whole under another garment of the same piece: nobody ever sees it."""
    p, _, _ = kit.points(low)
    bm = bmesh.new()
    bm.from_mesh(low.data)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    bm.normal_update()

    def under(v, n):
        for s in above:
            hit, _, _, far = s.tree.ray_cast(v + n * 0.002, n, 0.14)
            if hit is not None:
                # Well inside of it, not under its rim.
                side = n.orthogonal().normalized()
                other = n.cross(side)
                if all(s.tree.ray_cast(v + d * 0.06 + n * 0.002, n, 0.2)[0] is not None for d in (side, -side, other, -other)):
                    return True
        return False

    known = {v: under(v.co, v.normal) for v in bm.verts}
    gone = [f for f in bm.faces if all(known[v] for v in f.verts) and under(f.calc_center_median(), f.normal)]
    bmesh.ops.delete(bm, geom=gone, context="FACES")
    bm.to_mesh(low.data)
    bm.free()
    return len(gone)


def unroll(me):
    """What was cut out of a pattern is laid out like the pattern, opened behind her."""
    if "along" not in me.attributes:
        return
    c, s, along = (np.empty(len(me.vertices)) for _ in range(3))
    for key, to in (("cos2", c), ("sin2", s), ("along", along)):
        me.attributes[key].data.foreach_get("value", to)
    f = np.empty(len(me.loops), int)
    me.loops.foreach_get("vertex_index", f)
    f = f.reshape(-1, 3)
    uv = np.empty(len(me.loops) * 2)
    layer = me.uv_layers[0].data
    layer.foreach_get("uv", uv)
    uv = uv.reshape(-1, 3, 2)
    r = np.hypot(c, s)
    plate = r[f].min(1) > 0.01
    a = np.arctan2(s, c)[f]
    mid = np.arctan2(s[f].sum(1), c[f].sum(1))[:, None]
    a = mid + (a - mid + np.pi) % (2 * np.pi) - np.pi
    own = np.stack([a * r[f], along[f]], -1)
    # Every garment beside the last: they must not lie on each other before they are packed.
    which = np.empty(len(me.polygons), int)
    me.attributes["garment"].data.foreach_get("value", which)
    uv[plate] = (own + which[:, None, None] * [0, 20.0])[plate] * 0.05 + 5
    layer.foreach_set("uv", uv.astype(np.float32).ravel())


def lay(objects, margin=0.008):
    """All of them in one picture."""
    bpy.ops.object.select_all(action="DESELECT")
    for i, ob in enumerate(objects):
        a = ob.data.attributes.new("garment", "INT", "FACE")
        a.data.foreach_set("value", np.full(len(ob.data.polygons), i))
        ob.select_set(True)
    bpy.context.view_layer.objects.active = objects[0]
    if len(objects) > 1:
        bpy.ops.object.join()
    ob = bpy.context.view_layer.objects.active
    for layer in list(ob.data.uv_layers):
        ob.data.uv_layers.remove(layer)
    ob.data.uv_layers.new(name="uv")
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(62), island_margin=margin, area_weight=0.3, correct_aspect=False, scale_to_bounds=False)
    bpy.ops.object.mode_set(mode="OBJECT")
    unroll(ob.data)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.select_all(action="SELECT")
    bpy.ops.uv.average_islands_scale()
    bpy.ops.uv.pack_islands(margin=margin, rotate=True)
    bpy.ops.object.mode_set(mode="OBJECT")
    return ob


def paint(garments, size, log=print):
    """
    garments: [{ name, ob (as modelled), low (with few triangles), channel, inside, ink (others draw their line on it), pair }], what lies below first.
    -> { places, normals, faces, uvs, garment of each face, texels { channel, light, ink } }
    """
    skins = [Skin(g["ob"]) for g in garments]
    # What throws shade: everything of the slot, the other half of a pair as well.
    shades = list(skins)
    for g in garments:
        if g["pair"]:
            shades.append(Skin(g["other"]))
    for s in skins:
        s.light = light(s, shades)
    lows, gone = [], 0
    for i, g in enumerate(garments):
        low = g["low"]
        gone += bare(low, [t for t, o in zip(skins[i + 1 :], garments[i + 1 :]) if o["channel"] != "ink"])
        index = np.empty(len(low.data.polygons), int)
        low.data.polygons.foreach_get("material_index", index)
        a = low.data.attributes.new("inside", "INT", "FACE")
        a.data.foreach_set("value", index)
        lows.append(low)
    ob = lay(lows)
    me = ob.data
    count = len(me.polygons)
    v = np.empty(len(me.vertices) * 3)
    me.vertices.foreach_get("co", v)
    v = v.reshape(-1, 3)
    f = np.empty(count * 3, int)
    me.loops.foreach_get("vertex_index", f)
    f = f.reshape(-1, 3)
    uv = np.empty(count * 6)
    me.uv_layers[0].data.foreach_get("uv", uv)
    uv = uv.reshape(-1, 3, 2)
    which, inside = np.empty(count, int), np.empty(count, int)
    me.attributes["garment"].data.foreach_get("value", which)
    me.attributes["inside"].data.foreach_get("value", inside)
    # Its corners lean as the model does there.
    lean, rough = np.zeros_like(v), np.empty(len(me.vertices) * 3)
    me.vertices.foreach_get("normal", rough)
    rough = rough.reshape(-1, 3)
    for i, s in enumerate(skins):
        k = np.unique(f[which == i])
        # Asked from a little outside: cloth has two sides, and the other one is near.
        _, t, at = s.near(v[k] + rough[k] * 0.02)
        lean[k] = kit.into(s.ask(s.n, t, at))
    lean /= np.linalg.norm(lean, axis=1, keepdims=True) + 1e-9

    pattern = np.zeros((len(v), 3))
    if "up" in me.attributes:
        for k, key in enumerate(("cos", "sin", "up")):
            w = np.empty(len(v))
            me.attributes[key].data.foreach_get("value", w)
            pattern[:, k] = w

    # The line each open one ends in, as it is with few triangles.
    edges = {}
    for i, s in enumerate(skins):
        if s.rim:
            e = Skin.__new__(Skin)
            e.b, e.t = v, f[which == i]
            e.rim = e.border()
            edges[i] = e

    # Every texel: which triangle, and where on it.
    tri = np.full((size, size), -1)
    place = np.zeros((size, size, 3))
    cut = np.zeros((size, size, 3))
    way = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]])
    way /= np.linalg.norm(way, axis=1, keepdims=True) + 1e-12
    xy = np.stack([uv[..., 0] * size, (1 - uv[..., 1]) * size], -1)
    for i in range(count):
        a, b, c = xy[i]
        x0, y0 = np.floor(xy[i].min(0)).astype(int) - 1
        x1, y1 = np.ceil(xy[i].max(0)).astype(int) + 1
        x0, y0, x1, y1 = max(x0, 0), max(y0, 0), min(x1, size), min(y1, size)
        if x1 <= x0 or y1 <= y0:
            continue
        X, Y = np.meshgrid(np.arange(x0, x1) + 0.5, np.arange(y0, y1) + 0.5)
        den = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
        if abs(den) < 1e-9:
            continue
        p = ((b[1] - c[1]) * (X - c[0]) + (c[0] - b[0]) * (Y - c[1])) / den
        q = ((c[1] - a[1]) * (X - c[0]) + (a[0] - c[0]) * (Y - c[1])) / den
        r = 1 - p - q
        soft = 0.9 / max(math.sqrt(abs(den)), 1)  # a texel over the edge as well: no seam shows
        k = (p > -soft) & (q > -soft) & (r > -soft)
        full = (p >= 0) & (q >= 0) & (r >= 0)
        k &= full | (tri[y0:y1, x0:x1] < 0)
        w = np.clip(np.stack([p, q, r], -1), 0, 1)
        w /= w.sum(-1, keepdims=True)
        tri[y0:y1, x0:x1][k] = i
        place[y0:y1, x0:x1][k] = (w[..., 0:1] * v[f[i, 0]] + w[..., 1:2] * v[f[i, 1]] + w[..., 2:3] * v[f[i, 2]])[k]
        cut[y0:y1, x0:x1][k] = (w[..., 0:1] * pattern[f[i, 0]] + w[..., 1:2] * pattern[f[i, 1]] + w[..., 2:3] * pattern[f[i, 2]])[k]
    ys, xs = np.where(tri >= 0)
    cut = cut[ys, xs]
    q, own = place[ys, xs], which[tri[ys, xs]]
    out_ = way[tri[ys, xs]]
    texel = 1 / (size * math.sqrt(np.abs(np.cross(uv[:, 1] - uv[:, 0], uv[:, 2] - uv[:, 0])).sum() / np.linalg.norm(np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]]), axis=1).sum()))
    seen, ink = np.zeros(len(q)), np.zeros(len(q))
    for i, s in enumerate(skins):
        k = np.where(own == i)[0]
        _, t, at = s.near(q[k] + out_[k] * 0.02)
        seen[k] = s.ask(s.light, t, at)
        for j in range(i + 1, len(skins)):
            if garments[j]["line"]:
                for other in [skins[j]] + ([Skin(garments[j]["other"])] if garments[j]["pair"] and not garments[i]["pair"] else []):
                    d, _, _ = other.near(at, INK * 1.6)
                    ink[k] = np.maximum(ink[k], np.clip((INK - d) / texel + 0.5, 0, 1))
                    if other.rim:  # just under it: few triangles may leave a corner open
                        d = other.off(at)
                        for n in np.where(d < 0.08)[0]:
                            if other.tree.ray_cast(at[n] + out_[k[n]] * 0.002, out_[k[n]], 0.02 + d[n])[0] is not None:
                                ink[k[n]] = 1
        if s.rim:
            ink[k] = np.maximum(ink[k], np.clip((RIM - edges[i].off(q[k])) / texel + 0.5, 0, 1))
            # Where a drop hangs, its lowest part is in its own shade.
            m = garments[i]["map"]
            a = np.degrees(np.arctan2(cut[k, 1], cut[k, 0]))
            below = m.read(m.far, a, cut[k, 2] - DROP)
            seen[k] = np.minimum(seen[k], AT + np.clip(below - 0.006, -0.05, 0.3))
    # What hangs over it throws a shade with a clear edge, all around alike: as if light came from above and from outside.
    up = np.array([0, 0, 1.0])
    soft = np.zeros_like(q)  # the way the skin faces there, as it was modelled
    for i, s in enumerate(skins):
        k = np.where(own == i)[0]
        _, t, at = s.near(q[k] + out_[k] * 0.02)
        soft[k] = kit.into(s.ask(s.n, t, at))
    slope = soft - soft[:, 2:3] * up
    slope = slope / (np.linalg.norm(slope, axis=1, keepdims=True) + 1e-9) * 0.7 + up * 0.71
    for i in range(len(garments)):
        over = [s.tree for j, s in enumerate(skins) if j > i and garments[j]["channel"] != "ink"]
        for k in np.where((own == i) & (soft[:, 2] < 0.75) & (seen > AT - 0.02))[0] if over else ():
            a, way_ = q[k] + out_[k] * 0.004, slope[k]
            if any(t.ray_cast(a, way_, CAST)[0] is not None for t in over):
                seen[k] = AT - 0.05
        if garments[i]["dark"]:
            k = own == i
            seen[k] = np.minimum(seen[k], AT - np.clip(garments[i]["dark"](kit.outof(q[k])), -0.2, 0.05))
        k = (own == i) & (soft[:, 2] < -0.3)
        seen[k] = np.minimum(seen[k], AT + (soft[k, 2] + 0.62) * 0.4)  # and what faces the ground
    # Which channel: its own, that of its inner side, or what is painted on it.
    names = sorted({c for g in garments for c in (g["channel"], g["inside"] or g["channel"], *(c for _, c in g["paint"]))})
    channel, other, share = (np.zeros(len(q), int), np.zeros(len(q), int), np.zeros(len(q)))
    within = inside[tri[ys, xs]] > 0
    for i, g in enumerate(garments):
        k = own == i
        channel[k] = names.index(g["channel"])
        channel[k & within] = names.index(g["inside"] or g["channel"])
        other[k] = channel[k]
        for field, c in g["paint"]:
            k = np.where((own == i) & ~within)[0]
            other[k], share[k] = names.index(c), np.clip(field(kit.outof(q[k])) / texel + 0.5, 0, 1)
    # How far the line around it stands off: not where it lies on another without a line.
    line = np.ones(len(v))
    for i, g in enumerate(garments):
        k = np.unique(f[which == i])
        if g["channel"] == "ink":
            line[k] = 0
        elif skins[i].rim:
            t = np.clip(skins[i].off(v[k]) / 0.045, 0, 1)
            line[k] = t * t * (3 - 2 * t)
        elif not g["line"] and i:
            d = np.min([s.near(v[k], 0.2)[0] for s in skins[:i]], axis=0)
            line[k] = np.clip((d - 0.05) / 0.05, 0, 1)
    out = dict(
        inner=inside,
        line=line, ob=ob, places=kit.outof(v), normals=kit.outof(lean), faces=f, uvs=uv, garment=which, names=names, size=size, texel=texel,
        channel=np.full((size, size), 255, np.uint8), other=np.full((size, size), 255, np.uint8), share=np.zeros((size, size)), light=np.zeros((size, size)), ink=np.zeros((size, size)), filled=tri >= 0,
    )
    out["other"][ys, xs], out["share"][ys, xs] = other, share
    out["channel"][ys, xs], out["light"][ys, xs], out["ink"][ys, xs] = channel, seen, ink
    grow(out)
    log(" ".join(f"{g['name']} {(which == i).sum()}{'x2' if g['pair'] else ''}" for i, g in enumerate(garments)))
    log(f"painted {len(garments)} garments: {count} triangles, {gone} hidden ones gone, {1 / texel:.0f} texels a stud, {len(q) / size**2:.0%} of the picture used, with pairs and ink {sum(((which == i).sum() * (2 if g["pair"] else 1) * (1 if g["channel"] == "ink" else 2)) for i, g in enumerate(garments))}, light {np.percentile(seen, [2, 25, 50, 75, 98]).round(2)}")
    return out


def grow(out, by=4):
    """The colour of an island goes on a little past its edge."""
    done = out["filled"].copy()
    for _ in range(by):
        for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
            there = np.roll(done, (dy, dx), (0, 1))
            k = there & ~done
            for key in ("channel", "other", "share", "light", "ink"):
                out[key][k] = np.roll(out[key], (dy, dx), (0, 1))[k]
            done |= k


# ---- The two tones of the drawings: lit, and in the shade; the edge between them is as sharp as the picture allows.
def tone(light):
    t = np.clip((light - AT) / 0.03 + 0.5, 0, 1)
    return t * t * (3 - 2 * t)


def coloured(out, colours, shade):
    """For our eyes: the picture in the colours of the set."""
    import stage

    size = out["size"]
    pic = np.zeros((size, size, 4), np.float32)
    t = tone(out["light"])[..., None]
    for i, name in enumerate(out["names"]):
        dark = name.endswith("-")
        c = stage.rgb(colours.get(name.rstrip("-"), 0x17100F))
        lit, dim = (shade(c), shade(shade(c))) if dark else (c, shade(c))
        both = dim + (lit - dim) * t
        pic[..., :3] += both * ((out["channel"] == i) * (1 - out["share"]) + (out["other"] == i) * out["share"])[..., None]
    line = stage.rgb(0x17100F)
    pic[..., :3] = pic[..., :3] * (1 - out["ink"][..., None]) + line * out["ink"][..., None]
    pic[..., 3] = 1
    return pic
