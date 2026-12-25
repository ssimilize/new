"""Set 1, Candlelight: a wine red tunic, skirt and boots under wax that never stops running."""
import math

import bpy
import numpy as np
from kit import Form, band, join, loft, mirror, skin, smooth, tube, wax

# What the game wears as one piece: its garments from the skin outwards, and the size of the picture.
SLOTS = {
    "top": dict(size=512, garments=("throat", "bodice", "sleeves", "collar")),
    "bottom": dict(size=512, garments=("seat", "puffs", "skirt", "belt")),
    "shoes": dict(size=256, garments=("boots", "socks")),
    "gloves": dict(size=128, garments=("cuffs", "cufflines")),
}
# What moves each of them (Build/Cloth.luau).
BIND = dict(throat="body", bodice="body", sleeves="arm", collar="body", puffs="half", seat="skirt:1.98:1.1", skirt="skirt:1.98:1.1", belt="skirt:1.98:1.1", boots="leg", socks="leg", cuffs="arm", cufflines="arm")
# Which part of her body, and of the shirt and shorts below, they hide: columns { up, half width, front, back, x, z }. Wide on
# purpose: the figure of the drawing is slimmer than she is, with lower shoulders.
COVERS = {
    "top": [("body", [[1.93, 0.66, 0.6, 0.6], [2.5, 0.66, 0.6, 0.6], [2.75, 0.76, 0.55, 0.55], [3.03, 0.76, 0.5, 0.5]]), ("pair", [[2.6, 0.26, 0.55, 0.55, 0.6], [3.2, 0.26, 0.55, 0.55, 0.6]]), ("arm", [[-0.45, 0.32, 0.36, 0.36], [0.2, 0.32, 0.36, 0.36]])],
    "bottom": [("body", [[1.2, 0.76, 0.66, 0.62], [2.04, 0.7, 0.6, 0.6]]), ("pair", [[0.68, 0.32, 0.4, 0.4, 0.335], [1.3, 0.32, 0.4, 0.4, 0.335]])],
    "shoes": [("pair", [[0.0, 0.3, 0.55, 0.35, 0.335], [0.3, 0.3, 0.5, 0.35, 0.335], [0.64, 0.3, 0.35, 0.35, 0.335]])],
}
PAIRS = ("sleeves", "puffs", "boots", "socks", "cuffs", "cufflines")
NO_LINE = ("cufflines", "throat", "seat")


def painted(fit):
    """Where a garment changes its colour: { garment = [(field, channel)] }, above 0 in the other colour."""
    waves, bell = fit.maps["waves"], Form(fit.forms["skirt"])
    return {
        "skirt": [(lambda p: np.maximum(waves.read(waves.far, *bell.find(p)), 1.24 - p[:, 1]), "second")],
        # The seat is wine red: pale, seen from behind in flight, it would look like skin.
        "puffs": [(lambda p: p[:, 1] - 1.24, "main")],
    }


def shaded(fit):
    """Where a garment lies in the shade of something it does not know: above 0. Her head throws it on her neck."""
    return {"throat": lambda p: p[:, 1] - 2.98 - 0.1 * p[:, 2]}


def make(fit):
    out = {}

    # ---- What is worn under the skirt: two warm puffs, gathered above the ankle.
    def gathers(a, u, p):
        w = 1 - smooth(u, 0.64, 0.9)
        deep = 0.014 * w * np.cos(a * 13 + 0.6 * np.sin(a * 3))
        mid = np.stack([np.full_like(p[..., 0], 0.335), p[..., 1], np.zeros_like(p[..., 0])], -1)
        p = p - (p - mid) * (deep / 0.3)[..., None]
        # Two that touch are flat where they touch.
        x = p[..., 0]
        p = p.copy()
        p[..., 0] = 0.004 + np.logaddexp(0, (x - 0.004) / 0.018) * 0.018
        return p

    puff = Form(fit.forms["puff"], bend=gathers)
    out["puffs"] = [loft("puff", puff, "second", 0.64, 1.3, around=96, light=22, step=0.025, round_=(0.05, 0.12), miss=0.012)]

    # ---- Boots: round toes, a soft crease where the foot bends, a sole.
    def crease(a, u, p):
        front = np.clip(np.cos(a), 0, 1) ** 2
        dent = 0.022 * front * np.exp(-(((u - 0.385) / 0.035) ** 2)) + 0.012 * front * np.exp(-(((u - 0.45) / 0.03) ** 2))
        p = p.copy()
        p[..., 2] += dent
        # The sole: a step all the way around.
        k = 1 + 0.035 * (1 - smooth(u, 0.075, 0.095))
        p[..., 0] = 0.338 + (p[..., 0] - 0.338) * k
        p[..., 2] *= k
        return p

    boot = Form(fit.forms["boot"], square=2.25, soft=0.018, bend=crease)
    out["boots"] = [loft("boot", boot, "main", 0.04, 0.7, around=72, light=22, step=0.02, round_=(0.03, 0.05), miss=0.012)]
    sock = Form(fit.forms["sock"])
    ground = skin(out["boots"][0], cell=0.025, soft=6)
    out["socks"] = [wax("sock", fit.maps["sock"], sock, ground, "second", thick=0.072, heavy=0.15, fat=1.1, light=1.9)]

    # ---- Her neck, down into the collar: it stands lower than her own shoulders.
    neck = Form([[2.72, 0.262, 0.25, 0.262], [2.95, 0.268, 0.248, 0.288], [3.05, 0.274, 0.25, 0.3], [3.13, 0.274, 0.248, 0.299]], soft=0.02)
    out["throat"] = [loft("neck", neck, "skin", 2.72, 3.13, around=48, light=18, caps=(False, False), miss=0.004)]

    # ---- The tunic: a round body, drawn in by the belt, and two flared sleeves one can look into.
    def drawn_in(a, u, p):
        w = 1 - smooth(u, 2.05, 2.4)
        mid = np.stack([np.zeros_like(p[..., 0]), p[..., 1], np.zeros_like(p[..., 0])], -1)
        return p + (p - mid) * (0.03 * w * np.cos(a * 11 + 0.8 * np.sin(a * 2)))[..., None]

    trunk = Form(fit.forms["trunk"], square=2.3, bend=drawn_in)
    body = loft("bodice", trunk, "main", 1.94, 2.81, around=96, light=24, step=0.03, round_=(0.08, 0.02))
    out["bodice"] = [body]
    arm = fit.arm()

    def flutes(a, u, p):
        w = 1 - smooth(u, -0.7, -0.15)
        mid = np.stack([np.full_like(p[..., 0], 0.01), p[..., 1], np.zeros_like(p[..., 0])], -1)
        return p + (p - mid) * (0.045 * w * np.cos(a * 5 + 0.7))[..., None]

    sleeve = Form(fit.forms["sleeve"], bend=flutes)
    edge = lambda a: -0.6 + 0.075 * np.sin(a)  # noqa: E731  higher on the outer side
    out["sleeves"] = [tube("sleeve", sleeve, "main", edge, -0.07, thick=0.06, around=80, light=22, rows=16, light_rows=3, place=arm, deep=0.3)]

    # ---- The skirt: a bell with soft folds, its hem dipped in wax.
    def folds(a, u, p):
        w = 1 - smooth(u, 1.1, 1.85)
        wave = np.cos(a * 9 + 0.5 * np.sin(a * 2 + 1)) + 0.35 * np.cos(a * 4 + 2)
        mid = np.stack([np.zeros_like(p[..., 0]), p[..., 1], np.zeros_like(p[..., 0])], -1)
        return p + (p - mid) * (0.028 * w * wave)[..., None]

    bell = Form(fit.forms["skirt"], bend=folds)
    # The hem is only another colour of it, as in the drawing; its edge runs in waves.
    skirt = tube("skirt", bell, "main", fit.maps["skirt"].edge(), 2.04, thick=0.06, around=144, light=28, rows=26, light_rows=3, deep=0.2)
    out["skirt"] = [skirt]

    # From below, in flight, one looks up into it: there it is closed, and dark.
    out["seat"] = [loft("seat", Form([[1.4, 0.6, 0.53, 0.46], [1.5, 0.56, 0.5, 0.43]]), "main-", 1.4, 1.5, around=32, light=16, step=0.1, caps=(True, False), round_=(0.02, 0))]

    # ---- Wax around the waist and over the shoulders.
    waist = Form(fit.forms["skirt"], grow=0.05)
    out["belt"] = [wax("belt", fit.maps["belt"], waist, skin(body, skirt), "second", thick=0.085, heavy=0.25, fat=1.15, light=1.9)]
    right = out["sleeves"][0]
    left = mirror(right)
    # It stands a little off her neck, so that its edge is seen.
    throat = loft("throat", Form([[2.6, 0.287, 0.287, 0.287], [3.0, 0.287, 0.287, 0.287]]), "main")
    shoulders = Form(fit.forms["collar_on"])
    out["collar"] = [wax("collar", fit.maps["collar"], shoulders, skin(body, right, left, throat, cell=0.03, soft=14), "second", thick=0.085, heavy=0.35, fat=1.1, light=1.8)]
    out["sleeves"].append(left)
    bpy.data.objects.remove(throat)

    # ---- Two fat rings for the wrists.
    def lumps(a, u, p):
        mid = np.stack([np.zeros_like(p[..., 0]), p[..., 1], np.zeros_like(p[..., 0])], -1)
        return p + (p - mid) * (0.02 * np.cos(a * 3 + 0.4) + 0.012 * np.cos(a * 5 + 2))[..., None]

    cuff = Form(fit.forms["cuff"], bend=lumps)
    out["cuffs"] = [loft("cuff", cuff, "second", -1.26, -0.98, around=56, light=22, arcs=3, step=0.02, round_=(0.13, 0.13), place=arm)]

    # Where wax touches her skin: a line of ink around the wrists.
    many = 18
    a = np.linspace(0, 2 * math.pi, many, endpoint=False)
    rings = []
    for up in (-0.992, -1.25):
        ring = np.stack([0.196 * np.sin(a), np.full(many, up), -0.196 * np.cos(a)], 1)
        rings.append(band("cuff line", ring @ arm[0].T + arm[1], arm[0] @ np.array([0, 1.0, 0]), 0.05))
    out["cufflines"] = [join(rings)]
    for name in ("puffs", "boots", "socks", "cuffs", "cufflines"):
        out[name].append(mirror(out[name][0]))
    return out


def shown(fit, p):
    """What of her body is not under these clothes: her arms below the sleeves, her neck."""
    turn, at = fit.arm()
    q = np.stack([np.abs(p[:, 0]), p[:, 1], p[:, 2]], 1)
    q = (q - at) @ turn  # along the arm
    return (p[:, 1] > 2.97) | (q[:, 1] < -0.45) & (np.hypot(q[:, 0], q[:, 2]) < 0.4) & (np.abs(p[:, 0]) > 0.52)
