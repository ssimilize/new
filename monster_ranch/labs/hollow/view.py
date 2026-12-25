"""A Hollow drawn on the processor, in seconds and without a slot: form, colour, where things stand. Light only roughly; films say the rest.

    lune run labs/hollow/dump Hills bolster/,hollow/door,hollow/picture build/hollow.json
    python labs/hollow/view.py build/hollow.json room|sheet [out.jpg]
"""
import json, math, sys
import numpy as np
from numba import njit
from PIL import Image

W, H, AA = 800, 450, 1


@njit(cache=True)
def draw(P, N, C, G, neon, clear, eye, R, foc, w, h, img, zb, L, LC, LR, amb):
    n = P.shape[0]
    sx = np.empty(3); sy = np.empty(3); iz = np.empty(3)
    for t in range(n):
        ok = True
        for k in range(3):
            d0 = P[t, k, 0] - eye[0]; d1 = P[t, k, 1] - eye[1]; d2 = P[t, k, 2] - eye[2]
            x = R[0, 0] * d0 + R[0, 1] * d1 + R[0, 2] * d2
            y = R[1, 0] * d0 + R[1, 1] * d1 + R[1, 2] * d2
            z = R[2, 0] * d0 + R[2, 1] * d1 + R[2, 2] * d2
            if z < 0.3:
                ok = False
                break
            sx[k] = w / 2 + x / z * foc; sy[k] = h / 2 - y / z * foc; iz[k] = 1 / z
        if not ok:
            continue
        area = (sx[1] - sx[0]) * (sy[2] - sy[0]) - (sx[2] - sx[0]) * (sy[1] - sy[0])
        if area >= -1e-9:
            continue
        x0 = max(0, int(min(sx[0], sx[1], sx[2]))); x1 = min(w - 1, int(max(sx[0], sx[1], sx[2])) + 1)
        y0 = max(0, int(min(sy[0], sy[1], sy[2]))); y1 = min(h - 1, int(max(sy[0], sy[1], sy[2])) + 1)
        for py in range(y0, y1 + 1):
            for px in range(x0, x1 + 1):
                a = ((sx[1] - px) * (sy[2] - py) - (sx[2] - px) * (sy[1] - py)) / area
                b = ((sx[2] - px) * (sy[0] - py) - (sx[0] - px) * (sy[2] - py)) / area
                c = 1 - a - b
                if a < 0 or b < 0 or c < 0:
                    continue
                z = a * iz[0] + b * iz[1] + c * iz[2]
                if z <= zb[py, px]:
                    continue
                wa = a * iz[0] / z; wb = b * iz[1] / z; wc = c * iz[2] / z
                q = np.zeros(3); m = np.zeros(3); col = np.zeros(3)
                for i in range(3):
                    q[i] = wa * P[t, 0, i] + wb * P[t, 1, i] + wc * P[t, 2, i]
                    m[i] = wa * N[t, 0, i] + wb * N[t, 1, i] + wc * N[t, 2, i]
                    col[i] = wa * C[t, 0, i] + wb * C[t, 1, i] + wc * C[t, 2, i]
                if neon[t]:
                    for i in range(3):
                        col[i] = min(1.0, col[i] * 1.25 + 0.05)
                else:
                    li = np.zeros(3)
                    for i in range(3):
                        li[i] = amb[i] * (0.72 + 0.28 * m[1])
                    for l in range(L.shape[0]):
                        e0 = L[l, 0] - q[0]; e1 = L[l, 1] - q[1]; e2 = L[l, 2] - q[2]
                        far = math.sqrt(e0 * e0 + e1 * e1 + e2 * e2) + 1e-6
                        if far < LR[l]:
                            dot = max(0.0, (m[0] * e0 + m[1] * e1 + m[2] * e2) / far)
                            dot = dot * (1 - G[t]) + G[t] * 0.6
                            s = dot * (1 - far / LR[l]) ** 1.3
                            for i in range(3):
                                li[i] += LC[l, i] * s
                    for i in range(3):
                        col[i] = 1 - math.exp(-col[i] * li[i] * 1.5)
                if clear[t] > 0:
                    for i in range(3):
                        img[py, px, i] = img[py, px, i] * clear[t] + col[i] * (1 - clear[t])
                else:
                    zb[py, px] = z
                    for i in range(3):
                        img[py, px, i] = col[i]


def turn(y, x=0.0, z=0.0):
    cy, sy, cx, sx, cz, sz = (f(math.radians(v)) for v in (y, x, z) for f in (math.cos, math.sin))
    return np.array([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]]) @ np.array([[1, 0, 0], [0, cx, -sx], [0, sx, cx]]) @ np.array([[cz, -sz, 0], [sz, cz, 0], [0, 0, 1]])


class Scene:
    def __init__(self, data):
        self.data, self.parts, self.late = data, [], []

    def put(self, name, at=(0, 0, 0), rot=None, scale=1.0):
        rot = np.eye(3) if rot is None else rot
        for piece in self.data[name]:
            p = np.array(piece["p"], float).reshape(-1, 3) * scale @ rot.T + np.array(at, float)
            n = np.array(piece["n"], float).reshape(-1, 3) @ rot.T
            c = np.array(piece["c"], np.int64)
            c = np.stack([c >> 16, c >> 8 & 255, c & 255], 1) / 255.0
            t = len(p) // 3
            one = (p.reshape(-1, 3, 3), n.reshape(-1, 3, 3), c.reshape(-1, 3, 3) ** 1.6, np.array(piece["g"], float),
                   np.full(t, piece["material"] == "Neon"), np.full(t, float(piece["clear"])))
            (self.late if piece["clear"] > 0 else self.parts).append(one)

    def shot(self, eye, to, fov, lights, amb=(0.42, 0.33, 0.4), w=W, h=H, sky=(0.1, 0.05, 0.12)):
        eye, to = np.array(eye, float), np.array(to, float)
        f = (to - eye) / np.linalg.norm(to - eye)
        r = np.cross(f, [0, 1, 0]) if abs(f[1]) < 0.999 else np.array([1.0, 0, 0])
        r /= np.linalg.norm(r)
        R = np.stack([r, np.cross(r, f), f])
        w, h = w * AA, h * AA
        img, zb = np.ones((h, w, 3)) * np.array(sky), np.zeros((h, w))
        foc = h / 2 / math.tan(math.radians(fov) / 2)
        L = np.array([l[0] for l in lights], float); LC = np.array([l[1] for l in lights], float); LR = np.array([l[2] for l in lights], float)
        for one in self.parts + self.late:
            draw(*one, eye, R, foc, w, h, img, zb, L, LC, LR, np.array(amb, float))
        out = Image.fromarray((np.clip(img, 0, 1) ** (1 / 1.6) * 255).astype(np.uint8))
        return out.resize((w // AA, h // AA), Image.LANCZOS)


def paste(pics, cols, out):
    w, h = pics[0].size
    sheet = Image.new("RGB", (w * cols, h * math.ceil(len(pics) / cols)))
    for i, p in enumerate(pics):
        sheet.paste(p, (i % cols * w, i // cols * h))
    sheet.save(out, quality=88)
    print(out, sheet.size)


if __name__ == "__main__":
    data = json.load(open(sys.argv[1]))
    what = sys.argv[2]
    AA = 2 if what == "sheet" else 1
    out = sys.argv[3] if len(sys.argv) > 3 else f"build/shots/hollow_{what}.jpg"
    if what == "giant":  # labs/hollow/giant.luau
        W, H = 800, 560
        pics = []
        for pose in data[".poses"]:
            s = Scene(data)
            for one in pose["list"]:
                m = np.array(one["at"][3:], float).reshape(3, 3)
                k = np.array(one["scale"], float)
                s.put(one["name"], one["at"][:3], m @ np.diag(k), 1.0)
            low = pose["name"] in ("cherry", "calm")
            eye = (120, 16, 270) if low else (210, 90, 260) if pose["name"] == "tower" else (150, 80, 270)
            pics.append(s.shot(eye, (0, 58 if "joy" not in pose["name"] else 80, 20), 50, [((-300, 420, 360), (1.5, 1.4, 1.25), 1500)], (0.6, 0.6, 0.7), W, H, (0.55, 0.75, 0.9)))
        paste(pics, 2, out)
        sys.exit()
    if what == "sheet":
        names = [n for n in sorted(data) if n[0] != "." and n.split("/")[1] not in ("shell", "ribs", "spine", "lights", "petals1", "petals2", "veins", "ear", "moss", "brook", "bridge", "vine", "ray", "walls", "sand", "glow", "surface", "floor1", "floor2", "seams", "rim", "shaft", "scarf", "door", "picture")]
        pics = []
        for n in names:
            s = Scene(data)
            s.put(n)
            p = np.concatenate([x[0].reshape(-1, 3) for x in s.parts + s.late])
            lo, hi = p.min(0), p.max(0)
            mid, size = (lo + hi) / 2, np.linalg.norm(hi - lo)
            eye = mid + np.array([0.45, 0.38, 1.0]) * size * 1.35
            light = [(mid + np.array([-1, 1.4, 1.2]) * size, (1.5, 1.4, 1.25), size * 5)]
            pics.append(s.shot(eye, mid, 36, light, (0.6, 0.6, 0.7), 320, 320, (0.75, 0.8, 0.85)))
        paste(pics, 6, out)
    elif what == "bloom":
        den, floor = data[".den"], data[".floor"]
        s = Scene(data)
        y = lambda x, z: floor.get(f"{round(x / 2) * 2} {round(z / 2) * 2}", 0)
        for n in ("petals1", "petals2", "veins", "ear", "moss", "brook", "bridge", "vine"):
            s.put("bloom/" + n)
        s.put("hollow/door", (0, 0, 55), turn(180), 1.4)
        s.put("bloom/moon", (0, 109, -20), turn(0, 90))
        s.put("bloom/bell", (3, 104, -16))
        for d in den["decks"]:
            s.put("bloom/crown" if d.get("top") else "bloom/leaf", (d["x"], d["y"], d["z"]), turn(d["turn"]))
        lights = [((0, 100, -20), (1.3, 1.1, 1.5), 45), ((0, 60, -20), (1.5, 0.9, 1.0), 50), ((0, 30, -20), (2.3, 1.9, 1.3), 62), ((0, 8, 54), (0.8, 0.75, 0.6), 50)]
        for i, (name, x, z, a, k) in enumerate(den["Lost"]):
            s.put(name + ("_open" if i % 2 == 0 else ""), (x, y(x, z), z), turn(a), k)
            if i % 2 == 0:
                lights.append(((x, y(x, z) + 9, z), (0.9, 0.7, 0.4), 24))
        for name, x, z, a, k in den["Crumbs"]:
            s.put(name, (x, y(x, z) - 0.15, z), turn(a), k)
        for name, x, z, a, k in den["Small"]:
            s.put(name, (x, y(x, z), z), turn(a), k)
        s.put("bloom/ray", (0, 62, -20))
        for i, t in enumerate(den["THROWS"]):
            s.put(f"bloom/toadstool{i % 2 + 1}", (t["x"], y(t["x"], t["z"]) * 0.5, t["z"]), turn(t["turn"]), t["r"] / 7.2)
        h = den["HOME"]
        s.put("bloom/acorn", (h["x"], y(h["x"], h["z"]), h["z"]), turn(h["turn"]), h["scale"])
        s.put("bloom/bee", (-9, 9, 31), turn(20), 1.2)
        for side in (-1, 1):
            s.put("bloom/wing", (-9 + side * 1.2, 10.2, 31), turn(0 if side > 0 else 180, 0, 25), 1.2)
        for i in range(18):
            z = 44 - i * 3.3
            x = 3 * math.sin(i * 0.5) + (1.2 if i % 2 else -1.2)
            s.put(f"bloom/sprout{i % 3 + 1}", (x, y(x, z), z), turn(i * 50))
        e = lambda *a: s.shot(*a, lights, (0.55, 0.46, 0.5))
        paste([
            e((0, 11, 48), (0, 15, -40), 74),
            e((24, 15, 12), (-14, 8, -26), 78),
            e((9, 4, -4), (-1, 60, -21), 80),
            e((8, 97, -13), (-1, 60, -21), 80),
            e((-18, 6, 26), (-35, 3, 38), 60),
            e((-7, 96.5, -13), (1, 105, -21), 80),
        ], 2, out)
    elif what == "deep":
        den, floor = data[".den"], data[".floor"]
        s = Scene(data)
        y = lambda x, z: floor.get(f"{round(x / 2) * 2} {round(z / 2) * 2}", 0)
        g = den["GLASS"]
        for n in ("walls", "sand", "rim", "shaft", "glow"):
            s.put("burble/" + n)
        s.put("hollow/door", (0, 0, 55), turn(180), 1.4)
        s.put("burble/surface", (0, 41.5, 0))
        s.put("burble/ship", (g["x"] + 15, -47, g["z"] - 7), turn(34, 14, 17))
        w = np.array([g["x"] - 2, 10 - g["deep"], g["z"]])
        s.put("burble/whale", w)
        s.put("burble/whale_open", w + np.array([13, 11.6, -2]), turn(0, 0, -22))
        lights = [((0, 33, 6), (1.2, 1.35, 1.2), 75), ((g["x"], 6, g["z"]), (0.5, 0.9, 1.0), 26), ((g["x"], -26, g["z"]), (0.7, 1.3, 1.5), 50), ((g["x"], -66, g["z"]), (0.7, 0.9, 1.5), 55), ((g["x"], 26 - g["deep"], g["z"]), (1.6, 1.2, 2.1), 55), ((0, 8, 54), (0.8, 0.75, 0.6), 50)]
        for i, h in enumerate(den["shelves"]):
            R = turn(h["turn"])
            s.put("burble/shelf", (h["x"], h["y"], h["z"]), R)
            s.put("burble/" + ("pup", "seal")[i % 2] + ("_awake" if i in (0, 3) else ""), np.array([h["x"], h["y"], h["z"]]) + R @ np.array([0, 0, -2.6]), R, 0.85)
            v = den["vents"][i]
            lo = y(v["x"], v["z"])
            s.put("burble/vent", (v["x"], lo - 0.3, v["z"]), turn(math.degrees(math.atan2(-v["x"], -v["z"]))))
            s.put("burble/bubble", (v["x"], lo + 0.9 + (9 if i == 0 else 0), v["z"]))
        for name, x, z, a, k in den["Crumbs"]:
            s.put(name, (x, y(x, z) - 0.2, z), turn(a), k)
        for i, t in enumerate(den["THROWS"]):
            s.put(t.get("thing", "hollow/gum"), (t["x"], y(t["x"], t["z"]) * 0.5, t["z"]), turn(t["turn"]), 1 if "thing" in t else 0.9)
        for i in range(24):
            a = i / 24 * 2 * math.pi
            far = 9.5 + 3 * math.sin(a * 3)
            s.put(f"burble/fish{i % 3 + 1}", (3 + math.cos(a) * far, 12 + 2.6 * math.sin(a * 2) + i % 3 * 0.9, 8 + math.sin(a) * far), turn(-math.degrees(a)), 0.85 + i % 4 * 0.14)
        for i, (far, _, a, k) in enumerate(den["DUCKS"]):
            R, at = turn(-math.degrees(a)), np.array([math.cos(a) * far, 40.4, math.sin(a) * far])
            s.put("burble/duck", at, R, k)
            for side in (-1, 1):
                s.put("burble/foot", at + R @ np.array([side * 2 * k, -2.6 * k, -0.6]), R @ turn(0, side * 35), k)
        for i in range(7):
            a = i * 2.4
            s.put("burble/medusa", (g["x"] + math.cos(a) * (8 + i % 3 * 4), -14 - i * 11, g["z"] + math.sin(a) * (8 + i % 3 * 4)), turn(i * 50, 9), 0.8 + i % 3 * 0.35)
        for i in range(4):
            a = i * 1.7
            s.put("burble/ray", (math.cos(a) * (14 + i * 5), 41, math.sin(a) * (12 + i * 5)), turn(0, 6, 5 - i * 3))
        a = 2.2
        px, pz = g["x"] + math.cos(a) * (g["r"] - 2), g["z"] + math.sin(a) * (g["r"] - 2)
        R = turn(math.degrees(math.atan2(g["x"] - px, g["z"] - pz)))
        s.put("burble/crab", (px, g["y"], pz), R)
        s.put("burble/sponge", np.array([px, g["y"], pz]) + R @ np.array([2.8, 0, 3]), R)
        e = lambda *a: s.shot(*a, lights, (0.52, 0.56, 0.62))
        paste([
            e((0, 10, 48), (0, 15, -40), 74),
            e((21, 14, 14), (-22, 9, -22), 78),
            e((0, 19, -4), (0, -112, -15), 72),
            e((-22, 17, 16), (-46, 14, 10), 60),
            e((0, 6, 20), (-4, 40, -6), 80),
            e((3, 7, 4), (-8, 2, -8), 60),
        ], 2, out)
    elif what == "suds":
        den, floor = data[".den"], data[".floor"]
        s = Scene(data)
        y = lambda x, z: floor.get(f"{round(x / 2) * 2} {round(z / 2) * 2}", 0)
        for n in ("walls", "seams", "roof", "floor", "tongue", "ropes"):
            s.put("suds/" + n)
        for i, d in enumerate(((4, 14), (-14, -3), (25, -24), (5, 13), (-13, -5))):
            s.put("suds/drop", (d[0], 6 + i * 6, d[1]), turn(0, 180))
        s.put("suds/bubble", (-13, 12, 0), turn(0, 180))
        s.put("hollow/door", (0, 0, 55), turn(180), 1.4)
        s.put("suds/machine", (0, 0, -43))
        s.put("suds/eyes", (0, 0, -43))
        s.put("suds/drum", (0, 12.5, -43), turn(0, 0, 20))
        s.put("suds/door", (-13, 12.5, -42.4), turn(-115))
        s.put("suds/rainbow", (0, 0, -21))
        P = den["PEGS"]
        for i, n in ((0, 1), (1, 2), (3, 4), (4, 5)):
            s.put(f"suds/lamb{n}", (P[i]["x"], P[i]["y"] - 4, P[i]["z"]), turn(-P[i]["x"]))
        s.put("suds/sock", (P[5]["x"], P[5]["y"] - 3, P[5]["z"]), turn(0))
        for i, l in enumerate(den["LAMBS"]):
            if i in (0, 1, 4):
                s.put("suds/grey", (l["x"], y(l["x"], l["z"]), l["z"]), turn(l["turn"]))
        for name, x, z, a, k in den["Crumbs"]:
            s.put(name, (x, y(x, z), z), turn(a), k)
        for t in den["THROWS"]:
            s.put("hollow/tub", (t["x"], 0.3, t["z"]), turn(t["turn"]))
        s.put("suds/sock", (30, 3, 16), turn(-30))
        lights = [((0, 32, 8), (1.25, 1.15, 1.1), 72), ((0, 20, -22), (1.0, 0.85, 0.7), 40), ((0, 8, 54), (0.8, 0.75, 0.6), 50)]
        e = lambda *a: s.shot(*a, lights, (0.55, 0.52, 0.64))
        paste([
            e((0, 10, 48), (0, 13, -40), 74),
            e((14, 6, 26), (-10, 8, -14), 74),
            e((3, 8, -14), (0, 14, -43), 74),
            e((0, 38, 20), (0, 0, -8), 80),
            e((0, 5, 20), (4, 40, -14), 80),
            e((-6, 5, 22), (-17, 4, 10), 50),
        ], 2, out)
    elif what == "covers":
        den = data[".den"]
        s = Scene(data)
        for n in ("walls", "roof", "floor"):
            s.put("covers/" + n)
        s.put("hollow/door", (0, 0, 55), turn(180), 1.4)
        s.put("covers/moon", (0, 34, 4), turn(20), 1.3)
        s.put("covers/oven", (0, 0, -46), None, 1.25)
        s.put("covers/eyes", (0, 0, -46), None, 1.25)
        lie = int(sys.argv[4]) if len(sys.argv) > 4 else 9
        for n in range(1, 10):
            if n == lie:
                s.put(f"covers/cover{n}")
                c = den["CORNERS"][n - 1]
                s.put("covers/corner", (c["x"], 0, c["z"]), turn(math.degrees(math.atan2(c["x"], c["z"]))))
            elif n > lie:
                h = den["HOOKS"][n - 1]
                s.put(f"covers/flat{n}", h[:3], turn(h[3]))
        if lie == 0:
            for name, x, z, a, k in den["LOST"]:
                s.put(name, (x, 0, z), turn(a), k)
        for i in range(3):
            s.put("covers/bun", (-13 + i * 13, 0, -31 + i % 2 * 2), turn(-20 + i * 20))
        for name, x, z, a, k in den["Crumbs"]:
            s.put(name, (x, 0, z), turn(a), k)
        for t in den["THROWS"]:
            s.put("hollow/buns", (t["x"], 0, t["z"]), turn(t["turn"]))
        lights = [((0, 27, 6), (1.35, 1.1, 0.8), 76), ((0, 10, -30), (1.3, 0.75, 0.4), 34), ((0, 8, 54), (0.8, 0.72, 0.55), 50)]
        e = lambda *a: s.shot(*a, lights, (0.56, 0.48, 0.46))
        paste([
            e((0, 11, 48), (0, 12, -40), 74),
            e((30, 14, 14), (-14, 6, -14), 74),
            e((6, 12, -14), (0, 10, -46), 74),
            e((0, 37, 22), (0, 0, -6), 80),
            e((0, 5, 34), (4, 40, -8), 80),
            e((-20, 6, -20), (-12, 3, -32), 50),
        ], 2, out)
    elif what == "eggs":
        den = data[".den"]
        s = Scene(data)
        for n in ("dome", "floor"):
            s.put("eggs/" + n)
        s.put("hollow/door", (0, 0, 55), turn(180), 1.4)
        for n in ("lantern", "flame"):
            s.put("eggs/" + n, (0, 34, 2), None, 1.2)
        s.put("eggs/chair", (0, 0, -42), turn(0, -4))
        for i, g in enumerate(den["List"]):
            at = (g["x"], 0, g["z"])
            s.put("eggs/nest", at, turn(g["turn"] * 2))
            if i in (1, 4):
                s.put("eggs/shell", at, turn(g["turn"]))
            else:
                s.put(f"eggs/egg{i + 1}", at, turn(g["turn"]))
                if i == 0:
                    s.put("eggs/crack", at, turn(g["turn"]))
        for i in range(6):
            s.put(f"eggs/hatch{i + 1}", (-9 + i * 4.6, 0, 6 - (i % 2) * 2), turn(-10 + i * 6))
        for name, x, z, a, k in den["Crumbs"]:
            s.put(name, (x, 0, z), turn(a), k)
        for t in den["THROWS"]:
            s.put("eggs/drift", (t["x"], 0, t["z"]), turn(t["turn"]))
        lights = [((0, 24, 4), (1.4, 1.05, 0.7), 74), ((0, 14, -26), (0.9, 0.75, 0.7), 40), ((0, 8, 54), (0.8, 0.75, 0.6), 50)]
        e = lambda *a: s.shot(*a, lights, (0.5, 0.5, 0.62))
        paste([
            e((0, 11, 48), (0, 12, -40), 74),
            e((-4, 10, 32), (-12, 4, -6), 74),
            e((4, 9, -14), (0, 12, -44), 74),
            e((0, 34, 30), (0, 0, -4), 80),
            e((0, 5, 12), (4, 40, -16), 80),
            e((5, 5, 20.5), (1.5, 2.6, 4), 66),
        ], 2, out)
    elif what == "airs":
        den = data[".den"]
        s = Scene(data)
        for n in ("shell", "floor", "frame", "sky"):
            s.put("airs/" + n)
        s.put("hollow/door", (0, 0, 55), turn(180), 1.4)
        g = den["GATE"]
        for side in (1, 2):
            s.put(f"airs/door{side}", ((side * 2 - 3) * (17 if len(sys.argv) > 4 else 0), 0, g["z"]))
        for i, p in enumerate(den["PADS"]):
            s.put("airs/pad", (p["x"], 0, p["z"]))
            s.put("airs/" + p["kind"], (p["x"], 3, p["z"]), turn(-p["x"]))
        up = {1: "airs/flower_up", 2: "airs/brolly_up", 3: "eggs/hatch3", 4: "airs/bot_up", 5: "airs/kite"}
        low = {1: "airs/flower", 2: "airs/brolly", 3: "airs/puddle", 4: "airs/bot", 5: "airs/kite"}
        half = len(sys.argv) > 4
        for q in den["GUESTS"]:
            w = q["want"]
            y = {5: 24 if half else 0.4}.get(w, 0)
            s.put((up if half else low)[w], (q["x"], y, q["z"]), turn(q["turn"]) if w != 5 or half else turn(q["turn"], -88), 2.2 if w == 3 and half else 1)
        for name, x, z, a, k in den["Crumbs"]:
            s.put(name, (x, 0, z), turn(a), k)
        for t in den["THROWS"]:
            s.put("airs/drift", (t["x"], 0, t["z"]), turn(t["turn"]))
        lights = [((0, 34, 8), (1.3, 1.15, 0.95), 84), ((0, 14, -36), (1, 0.7, 0.5), 44), ((0, 8, 54), (0.8, 0.75, 0.6), 50)]
        e = lambda *a: s.shot(*a, lights, (0.62, 0.62, 0.7))
        paste([
            e((0, 11, 48), (0, 11, -40), 74),
            e((-6, 9, 18), (-34, 5, -14), 74),
            e((2, 9, -23), (0, 11, -50), 84),
            e((0, 38, 34), (0, 0, -4), 80),
            e((14, 8, 20), (30, 6, 8), 80),
            e((-10, 8, 22), (-36, 5, 14), 66),
        ], 2, out)
    elif what == "lamps":
        den = data[".den"]
        s = Scene(data)
        for n in ("walls", "floor", "hundred", "stars"):
            s.put("lamps/" + n)
        s.put("hollow/door", (0, 0, 55), turn(180), 1.4)
        s.put("lamps/cord", (0, 6, 0))
        for g in den["List"]:
            s.put("lamps/" + g["land"], (g["x"], 0, g["z"]), turn(g["turn"]))
        for t in den["THROWS"]:
            s.put(t.get("thing") or "lamps/drift", (t["x"], 0, t["z"]), turn(t["turn"]))
        s.put("lamps/shade", (9, 0, -13), turn(-20))
        s.put("lamps/eyes", (-4, 2, -28), turn(0))
        for name, x, z, a, k in den["Crumbs"]:
            s.put(name, (x, 0, z), turn(a), k)
        dark = len(sys.argv) > 4
        lights = [((0, 26, 2), (0.9, 0.75, 0.6), 80), ((0, 8, 54), (0.8, 0.75, 0.6), 50)]
        lights += [((g["x"] * 0.9, g["lamp"] + 1, g["z"] * 0.9), (1, 0.75, 0.45), 26) for g in den["List"]]
        if dark:
            lights = [((9, 4, -11), (1, 0.8, 0.4), 22)]
        e = lambda *a: s.shot(*a, lights, (0.16, 0.16, 0.3) if dark else (0.4, 0.38, 0.55))
        paste([
            e((0, 11, 48), (0, 11, -40), 74),
            e((-6, 9, 24), (-34, 5, 4), 74),
            e((6, 9, 24), (36, 6, 4), 74),
            e((0, 38, 34), (0, 0, -4), 80),
            e((0, 5, 16), (0, 40, -8), 84),
            e((4, 6, -2), (1, 4, -30), 66),
        ], 2, out)
    elif what == "cord":
        s = Scene(data)
        for i, land in enumerate(("toon", "plush", "jelly")):
            x = (i - 1) * 40
            s.put("cord/" + land, (x, 34, 0))
            for k in range(3):
                s.put("cord/rope", (x, 34 + 12 * k, 0))
            for k in range(4):
                a = k * 2.1
                s.put("cord/hand", (x + 2.4 * math.sin(a), 37.5 + 3.4 * k, 2.4 * math.cos(a)), turn(math.degrees(a)))
            s.put("cord/knot", (x, 72, 0))
        for n in range(10):
            s.put(f"cord/mark_{n + 1}", ((n % 5 - 2) * 16, -8 - 26 * (n // 5), 60), turn(20 * (n % 5 - 2)))
        for i, land in enumerate(("toon", "plush", "jelly")):
            x = (i - 1) * 40
            s.put("cord/flower", (x - 12, 0, 8))
            s.put("cord/flower", (x + 13, 0, 6), turn(40))
        lights = [((0, 50, 90), (0.9, 0.85, 0.75), 300)]
        paste([
            s.shot((0, 30, 110), (0, 36, 0), 56, lights, (0.55, 0.55, 0.62)),
            s.shot((-30, 16, 48), (-40, 24, 0), 62, lights, (0.55, 0.55, 0.62)),
            s.shot((8, 16, 48), (0, 24, 0), 62, lights, (0.55, 0.55, 0.62)),
            s.shot((46, 16, 48), (40, 24, 0), 62, lights, (0.55, 0.55, 0.62)),
            s.shot((-20, -26, 112), (-20, -28, 60), 60, lights, (0.6, 0.6, 0.66)),
            s.shot((20, -26, 112), (20, -28, 60), 60, lights, (0.6, 0.6, 0.66)),
        ], 2, out)
    elif what == "round":
        s = Scene(data)
        for i, land in enumerate(("toon", "plush", "jelly")):
            s.put("round/head_" + land, ((i - 1) * 60, 0, 0))
            s.put("round/basket_" + land, ((i - 1) * 60, -14, 36))
        lights = [((0, 60, 80), (0.95, 0.88, 0.75), 300)]
        paste([
            s.shot((0, 34, 130), (0, -2, 0), 60, lights, (0.55, 0.55, 0.62)),
            s.shot((-38, 22, 48), (-60, 0, 8), 60, lights, (0.55, 0.55, 0.62)),
            s.shot((22, 22, 48), (0, 0, 8), 60, lights, (0.55, 0.55, 0.62)),
            s.shot((62, 6, 74), (60, -6, 30), 50, lights, (0.55, 0.55, 0.62)),
        ], 2, out)
    elif what == "sketch":
        den = data[".den"]
        s = Scene(data)
        for n in ("walls", "page", "ink"):
            s.put("sketch/" + n)
        s.put("hollow/door", (0, 0, 55), turn(180), 1.4)
        s.put("sketch/puddle", (0, 0, 21))
        lights = [((0, 30, 10), (1.25, 1.15, 1.0), 70), ((0, 20, -24), (1.0, 0.9, 0.75), 40), ((0, 8, 54), (0.8, 0.75, 0.6), 50)]
        for k in range(1, 7):
            a = math.radians((k - 3.5) * 34)
            at = np.array([math.sin(a) * 53, 1.5, -math.cos(a) * 53])
            R = turn(-math.degrees(a), 3)
            s.put(f"sketch/wall{k}" + ("_on" if k in (2, 3, 5) else ""), at, R)
            if k in (2, 3, 5):
                s.put("sketch/" + {2: "chick", 3: "worm", 5: "bunny"}[k], at + R @ np.array([-9 if k % 2 == 0 else 9, 0.5, 3.4]), R)
        s.put("sketch/easel", (0, 0, -30))
        s.put("sketch/canvas", (0, 16, -28.4), turn(0, -6))
        s.put("sketch/arm", (9, 5, -34), turn(-20))
        for name, x, z, a, k in den["Crumbs"]:
            s.put(name, (x, 0, z), turn(a), k)
        for t in den["THROWS"]:
            s.put("sketch/crumple", (t["x"], 0, t["z"]), turn(t["turn"]), t["r"] / 8)
        for i, (x, z) in enumerate(((-22, 4), (20, 8), (24, -20), (-15, -16))):
            s.put("sketch/moon", (x, 27 + i % 2 * 4, z), turn(i * 40))
        s.put("sketch/bunny", (8, 0, 6), turn(20))
        s.put("sketch/chick", (-6, 0, 2), turn(200))
        s.put("sketch/whale", (-18, 0, -8), turn(10))
        s.put("sketch/worm", (14, 0, -8), turn(-30))
        e = lambda *a: s.shot(*a, lights, (0.6, 0.55, 0.62))
        paste([
            e((0, 10, 48), (0, 13, -40), 74),
            e((14, 6, 18), (-8, 6, -14), 74),
            e((3, 9, -8), (0, 14, -34), 70),
            e((0, 40, 14), (0, 0, -6), 80),
            e((0, 6, 14), (0, 40, -20), 80),
            e((-4, 5, 34), (6, 2, 20), 70),
        ], 2, out)
    else:
        den, floor = data[".den"], data[".floor"]
        s = Scene(data)
        y = lambda x, z: floor.get(f"{round(x / 2) * 2} {round(z / 2) * 2}", 0)
        for n in ("shell", "ribs", "spine", "lights", "floor1", "floor2", "seams", "rim", "shaft", "scarf"):
            s.put("bolster/" + n)
        s.put("hollow/door", (0, 0, 55), turn(180), 1.4)
        s.put("hollow/picture", (0, 19, -50), turn(0, 8))
        well = den["WELL"]
        s.put("bolster/heart", (well["x"], -well["deep"] + 3, well["z"] + 1))
        for i, t in enumerate(den["THROWS"]):
            s.put(f"bolster/sock{i % 2 + 1}", (t["x"], y(t["x"], t["z"]) * 0.5, t["z"]), turn(t["turn"]), 0.95)
        lamps = []
        for name, x, z, a, k in den["Lost"]:
            s.put(name, (x, y(x, z), z), turn(a), k)
            lamps.append(((x, y(x, z) + 6, z), (1.1, 0.75, 0.35), 24))
        for name, x, z, a, k in den["Crumbs"]:
            s.put(name, (x, y(x, z) - 0.15, z), turn(a), k)
        for name, a, share, yy, k in den["Hung"]:
            wide = well["r"] * share
            at = (well["x"] + math.cos(math.radians(a)) * wide, yy, well["z"] + math.sin(math.radians(a)) * wide)
            s.put(name, at, turn(a * 2), k)
            lamps.append(((at[0], yy + 5, at[2]), (1.0, 0.7, 0.35), 20))
        h = den["HOME"]
        s.put("bolster/slipper", (h["x"], y(h["x"], h["z"]) - 0.6, h["z"]), turn(h["turn"]), h["scale"])
        s.put("bolster/fluff", (-18, y(-18, 33), 33), turn(20), 1)
        s.put("bolster/fluff_glad", (-6, y(-6, 22), 22), turn(-30), 1)
        lights = [((0, -90, -24), (2.4, 0.9, 0.8), 75), ((0, -34, -24), (1.7, 0.85, 0.6), 60), ((0, 5, -24), (1.6, 0.9, 0.55), 60),
                  ((0, 30, 24), (0.75, 0.6, 0.42), 60), ((0, 30, -26), (0.6, 0.45, 0.4), 60), ((0, 8, 54), (0.8, 0.75, 0.6), 50)] + lamps
        e = lambda *a: s.shot(*a, lights)
        paste([
            e((0, 10, 48), (0, 12, -40), 74),
            e((4, 14, 4), (0, -22, -30), 66),
            e((0, 12, -14), (0, -112, -26), 70),
            e((-17, 8, 38), (-42, 3, 26), 66),
            e((20, 16, 22), (-12, 5, -30), 78),
            e((9, 3.4, 30), (34, 4, 2), 70),
        ], 2, out)
