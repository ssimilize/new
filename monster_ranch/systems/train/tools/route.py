"""The way of the train: a closed loop per land that keeps clear of everything on the map, and then baked as rows.
	python systems/train/tools/map.py toon build/labs/train_toon.png        first: what stands where (writes the .json, too)
	python systems/train/tools/route.py [toon ...]                          writes src/shared/Rails.luau, prints how clear and how tight it is
A* over a grid of 5 studs from anchor to anchor, then a rubber band that is pushed out of whatever it touches."""
import heapq, json, math, os, re, sys
import numpy as np

os.chdir(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
STEP, N, HALF = 5, 261, 650
BODY = 9  # half of what the train is wide, and a hand of air
SPACE = 20  # studs between two points of the row
ANCHORS = json.load(open("systems/train/tools/anchors.json"))
LOW = {"flowers", "leaf_big", "lily", "daisy", "crumbs", "rug", "ribbon", "tuft", "grass", "bubble"}


def taken(land):
    for line in open("design/wild/lands/TAKEN.md", encoding="utf-8"):
        cell = [c.strip() for c in line.strip().strip("|").split("|")]
        if len(cell) >= 6 and cell[0] == land and cell[1] != "ring":
            yield float(cell[1]), float(cell[2]), float(cell[3]), cell[5]


def circles(land, d):
    list_ = []
    for s in d["spots"]:
        k = s["kind"]
        r = {"home": 56, "bed": 74, "hill": s["r"], "clear": 8, "square": min(s["r"], 24), "task": 18, "hole": 14, "champion": 18, "gate": 20, "seesaw": 24, "bath": 22, "print": 14, "door": 14}.get(k, 14)
        list_.append((s["x"], s["z"], r, f"{k} {s['id']}"))
    for t in d["tasks"]:
        list_.append((t["x"], t["z"], 18, f"task {t['id']}"))
    for t in d["things"]:
        name = t["recipe"].split("/")[-1]
        if name in LOW or (t["natural"] < 0 and t["tall"] < 3):
            continue
        list_.append((t["x"], t["z"], min(t["wide"] / 2, 130 if t["natural"] >= 0 else 100), name + " " + t["key"]))
    over = np.array(d["over"]).reshape(N, N) > 1  # the dog and whatever else lies about, as a chain of circles
    for i in range(0, N, 2):
        for k in range(0, N, 2):
            if over[i : i + 2, k : k + 2].any():
                list_.append((k * STEP - HALF + 2, i * STEP - HALF + 2, 8, "over"))
    skip = ANCHORS[land].get("skip", [])
    list_ = [c for c in list_ if not any(c[3].startswith(s) for s in skip)]
    for x, z, r, who in taken(land):
        list_.append((x, z, r - ANCHORS[land].get("less", {}).get("taken " + who, 0), "taken " + who))
    return list_


def field(cs):
    ax = np.arange(N) * STEP - HALF
    X, Z = np.meshgrid(ax, ax)
    D = np.full((N, N), 1e9)
    for x, z, r, _ in cs:
        D = np.minimum(D, np.hypot(X - x, Z - z) - r)
    return D


def astar(cost, a, b):
    best, came, heap = {a: 0}, {}, [(0, a)]
    while heap:
        _, p = heapq.heappop(heap)
        if p == b:
            way = [p]
            while p in came:
                p = came[p]
                way.append(p)
            return way[::-1]
        for dz in (-1, 0, 1):
            for dx in (-1, 0, 1):
                q = (p[0] + dz, p[1] + dx)
                if (dz or dx) and 0 <= q[0] < N and 0 <= q[1] < N:
                    g = best[p] + math.hypot(dz, dx) * cost[q]
                    if g < best.get(q, 1e18):
                        best[q], came[q] = g, p
                        heapq.heappush(heap, (g + math.hypot(q[0] - b[0], q[1] - b[1]), q))
    raise SystemExit("no way")


def even(P, space):
    Q = np.vstack([P, P[:1]])
    d = np.r_[0, np.cumsum(np.hypot(*np.diff(Q, axis=0).T))]
    n = max(8, round(d[-1] / space))
    s = np.arange(n) * d[-1] / n
    return np.c_[np.interp(s, d, Q[:, 0]), np.interp(s, d, Q[:, 1])], d[-1]


def radii(P):
    a, b, c = np.roll(P, 1, 0), P, np.roll(P, -1, 0)
    A, B, C = np.hypot(*(b - a).T), np.hypot(*(c - b).T), np.hypot(*(c - a).T)
    u, v = b - a, c - a
    area = abs(u[:, 0] * v[:, 1] - u[:, 1] * v[:, 0]) / 2
    return A * B * C / np.maximum(4 * area, 1e-6)


def band(P, cs, pulls=(), rounds=1500):
    """A springy steel band, not a rubber one: it hates to bend, but does not shrink; what it touches pushes it away."""
    C = np.array([(x, z, r) for x, z, r, _ in cs])
    best = None
    for k in range(rounds):
        P, _ = even(P, 10)
        n = len(P)
        far = np.hypot(P[:, None, 0] - C[None, :, 0], P[:, None, 1] - C[None, :, 1]) + 1e-6
        deep = np.maximum(0, C[None, :, 2] + BODY + 1.5 - far)
        i, j = deep.argmax(1), np.arange(n)
        push = (P - C[i, :2]) / far[j, i][:, None] * deep[j, i][:, None]
        for x, z in pulls:  # past the village
            m = np.hypot(P[:, 0] - x, P[:, 1] - z).argmin()
            push[m] += (np.array([x, z]) - P[m]) * 0.2
        soft = sum(np.roll(push, m, 0) * (1 - abs(m) / 6) for m in range(-5, 6)) / 3
        w = 2 - 2 * np.cos(2 * np.pi * np.fft.fftfreq(n))
        P = np.real(np.fft.ifft(np.fft.fft(P + soft, axis=0) / (1 + STIFF * w[:, None] ** 2), axis=0))
        P = np.clip(P, -628, 628)
        if k > 200:
            R = radii(even(P, SPACE)[0])
            bad = np.maximum(0, -(far - C[None, :, 2] - BODY).min(1)).max() * 3 + max(0, 48 - R.min())
            if best is None or bad < best[0]:
                best = (bad, P.copy())
    return best[1]


STIFF = 14


def main(lands):
    out = {}
    for land in lands:
        d = json.load(open(f"build/labs/train_{land}.png.json", encoding="utf-8"))
        cs = circles(land, d)
        D = field(cs)
        H = np.array(d["h"], float).reshape(N, N)
        road = np.array(d["road"], float).reshape(N, N) > 0
        gz, gx = np.gradient(H, STEP)
        cost = 1 + 22 * np.hypot(gx, gz) + 1.2 * road + 3 * np.clip((BODY + 16 - D) / 16, 0, 1) + (H < 0.3) * ANCHORS[land].get("water", 6)
        cost[D < BODY - 2] = 400
        A = [(round((z + HALF) / STEP), round((x + HALF) / STEP)) for x, z in ANCHORS[land]["way"]]
        P = []
        for i, a in enumerate(A):
            P += [(x * STEP - HALF, z * STEP - HALF) for z, x in astar(cost, a, A[(i + 1) % len(A)])][:-1]
        P = band(np.array(P, float), cs, ANCHORS[land].get("pull", []))
        P, long = even(P, SPACE)
        C = [(np.hypot(P[:, 0] - x, P[:, 1] - z).min() - r, n) for x, z, r, n in cs]
        ix = np.clip(((P + HALF) / STEP).round().astype(int), 0, N - 1)
        h = np.maximum(H[ix[:, 1], ix[:, 0]], 0)
        y = h.copy()
        for _ in range(12):  # never under the ground, no steeper than one in four
            y = np.maximum(h, 0.25 * np.roll(y, 1) + 0.5 * y + 0.25 * np.roll(y, -1))
            y = np.maximum(y, np.maximum(np.roll(y, 1), np.roll(y, -1)) - SPACE / 4.2)
        R = radii(P)
        print(land, "long", round(long), "points", len(P), "tightest", R.min().round(), "at", [(p.round().astype(int).tolist(), int(r)) for p, r in zip(P, R) if r < 42], "wet", int((H[ix[:, 1], ix[:, 0]] < 0.3).sum()), "on roads", int(road[ix[:, 1], ix[:, 0]].sum()), "steep", round(float(abs(np.roll(y, 1) - y).max() / SPACE), 2), "high over ground", (y - h).max().round(1))
        for c in sorted(C)[:6]:
            print("   ", round(float(c[0]), 1), c[1])
        out[land] = [[round(float(a), 1), round(float(b), 1), round(float(c), 1)] for (a, c), b in zip(P, y)]
        d["way"] = out[land]
        json.dump(d, open(f"build/labs/train_{land}.png.json", "w"))
    return out


def write(out):
    path = "systems/train/src/shared/Rails.luau"
    old = {}
    if os.path.exists(path):
        for m in re.finditer(r"\t(\w+) = \{ -- \d+\n(.*?)\n\t\},", open(path, encoding="utf-8").read(), re.S):
            old[m[1]] = m[2]
    for land, rows in out.items():
        lines = []
        for i in range(0, len(rows), 6):
            lines.append("\t\t" + " ".join("{ %g, %g, %g }," % tuple(r) for r in rows[i : i + 6]))
        old[land] = "\n".join(lines)
    text = "--!strict\n-- Made by tools/route.py, not by hand: where the rails lie, x, y, z from the middle of the land, about 20 studs apart, a closed ring.\n-- stylua: ignore\nreturn {\n"
    for land in ("toon", "plush", "jelly"):
        if land in old:
            text += "\t%s = { -- %d\n%s\n\t},\n" % (land, old[land].count("{"), old[land])
    os.makedirs(os.path.dirname(path), exist_ok=True)
    open(path, "w", encoding="utf-8", newline="\n").write(text + "}\n")


if __name__ == "__main__":
    write(main(sys.argv[1:] or list(ANCHORS)))
