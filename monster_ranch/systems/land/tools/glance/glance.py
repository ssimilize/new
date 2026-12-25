"""A glance at the world without waiting for the renderer: six pictures in under a minute, 1 GB, no slot in the queue.

    python systems/land/tools/glance/glance.py <views file> [--reach 420] [--size 960x540] [--out x.jpg] [--keep] [--sewn]

A view a line, as for tools/view.py: name  x z height-of-the-eye  x z height-to-look-at  [field of view]; studs of the world (the ground of a
land lies at about 20). The ground, the drawn ground, all rows and presents, one sun with its shadow. With `grass` at the end of the line the tufts stand, too, with `her` they
make way for a kitten who stands where one looks; `snow0.7`: so much of the snow has fallen. Not in it: monsters, hours and weathers, the glow and the materials of the game. For shapes, places and colours; the light is judged with tools/view.py or in Studio.
"""
import argparse, json, math, subprocess, sys, time
from pathlib import Path
import numpy as np, numba as nb
from PIL import Image, ImageDraw
a = argparse.ArgumentParser(); a.add_argument("views"); a.add_argument("--reach", default="420"); a.add_argument("--size", default="960x540"); a.add_argument("--keep", action="store_true", help="only draw again what was read last time"); a.add_argument("--out"); a.add_argument("--sewn", action="store_true", help="a third of the pictures on the fold are done"); a.add_argument("--near", action="store_true", help="the drawn ground of the distance is left out")
o = a.parse_args(); t0 = time.time(); D = Path("build/labs/glance.json")
if not o.keep:
    r = subprocess.run(["lune", "run", "systems/land/tools/glance/glance", "--", o.views, str(D), o.reach] + ["sewn" if o.sewn else "plain"] + (["near"] if o.near else []), capture_output=True, text=True, encoding="utf8", errors="replace")
    if r.returncode: sys.exit(r.stdout[-2000:] + r.stderr[-3000:])
data = json.loads(D.read_text()); print(f"read {time.time() - t0:.0f} s", flush=True)
W, H = map(int, o.size.split("x")); K = 2
def rgb(c): c = np.asarray(c, dtype=np.int64); return np.stack([c >> 16 & 255, c >> 8 & 255, c & 255], -1).astype(np.float32)
kit = {}
for name, pieces in data["kit"].items():
    V, F, C, G = [], [], [], []; base = 0
    for p in pieces:
        if (p.get("clear") or 0) > 0.75: continue
        v = np.stack([p["x"], p["y"], p["z"]], 1).astype(np.float32); f = np.array(p["f"]).reshape(-1, 3) - 1
        V.append(v); F.append(f + base); C.append(rgb(p["c"]).reshape(-1, 3, 3).mean(1)); G.append(np.full(len(f), bool(p.get("glow")))); base += len(v)
    if V: kit[name] = tuple(np.concatenate(q) for q in (V, F, C, G))
@nb.njit(cache=True, fastmath=True)
def draw(X, Y, Z, col, buf, deep, ident):
    h, w = deep.shape
    for i in range(X.shape[0]):
        x0, x1, x2, y0, y1, y2 = X[i, 0], X[i, 1], X[i, 2], Y[i, 0], Y[i, 1], Y[i, 2]
        area = (x1 - x0) * (y2 - y0) - (x2 - x0) * (y1 - y0)
        if abs(area) < 1e-7: continue
        lx, hx = max(int(min(x0, x1, x2)), 0), min(int(max(x0, x1, x2)) + 1, w); ly, hy = max(int(min(y0, y1, y2)), 0), min(int(max(y0, y1, y2)) + 1, h)
        for py in range(ly, hy):
            for px in range(lx, hx):
                gx, gy = px + 0.5, py + 0.5
                b = ((gx - x0) * (y2 - y0) - (x2 - x0) * (gy - y0)) / area; c = ((x1 - x0) * (gy - y0) - (gx - x0) * (y1 - y0)) / area
                if b < -1e-4 or c < -1e-4 or b + c > 1.0001: continue
                z = Z[i, 0] + b * (Z[i, 1] - Z[i, 0]) + c * (Z[i, 2] - Z[i, 0])
                if z > deep[py, px]:
                    deep[py, px] = z; ident[py, px] = i
                    for k in range(3): buf[py, px, k] = col[i, k]
sun = np.array([0.5, 0.78, 0.38], dtype=np.float32); sun /= np.linalg.norm(sun)
outs = []
for v in data["views"]:
    T, C, G = [], [], []
    for g in v["ground"]:
        n, s = g["n"], g["step"]; h = np.array(g["h"], np.float32).reshape(n + 1, n + 1); c = rgb(g["c"]).reshape(n + 1, n + 1, 3)
        gx, gz = np.meshgrid(g["x"] + np.arange(n + 1) * s, g["z"] + np.arange(n + 1) * s, indexing="ij"); P = np.stack([gx, h, gz], -1).astype(np.float32)
        A, B, E, Q = P[:-1, :-1], P[1:, :-1], P[:-1, 1:], P[1:, 1:]; m = np.ones((n, n), bool)
        if g.get("skip"): q = g["skip"]; m = ~((A[..., 0] >= q[0]) & (B[..., 0] <= q[0] + q[2]) & (A[..., 2] >= q[1]) & (E[..., 2] <= q[1] + q[2]))
        t = np.concatenate([np.stack([A, E, B], 2)[m], np.stack([B, E, Q], 2)[m]]); T.append(t); cc = c[:-1, :-1][m]; C.append(np.concatenate([cc, cc])); G.append(np.zeros(len(t), bool))
    for q in v["tiles"]:
        p = np.array(q["p"], np.float32).reshape(-1, 3) + np.array([q["x"], 0.05, q["z"]], np.float32); f = np.array(q["f"]).reshape(-1, 3) - 1; T.append(p[f]); C.append(rgb(q["c"])[f].mean(1)); G.append(np.zeros(len(f), bool))
    # water
    e = np.array(v["eye"], np.float32); w = 900.0; q = np.array([[e[0] - w, 0, e[2] - w], [e[0] - w, 0, e[2] + w], [e[0] + w, 0, e[2] - w], [e[0] + w, 0, e[2] + w]], np.float32); T.append(q[np.array([[0, 1, 2], [2, 1, 3]])]); C.append(np.full((2, 3), (70, 178, 214), np.float32)); G.append(np.zeros(2, bool))
    for name, at, scale, colour in v["things"]:
        if name not in kit: continue
        V, F, c, glow = kit[name]; R = np.array(at[3:], np.float32).reshape(3, 3); p = (V * scale) @ R.T + np.array(at[:3], np.float32); T.append(p[F]); C.append(c * (rgb(colour) / 255) if colour >= 0 else c); G.append(glow)
    if v.get("her"):  # a kitten of two boxes with a rider
        for box, off, colour in (((1.3, 1.1, 1.8), 0.0, (236, 168, 60)), ((0.6, 1.0, 0.5), 1.05, (208, 60, 70))):
            q = np.array([[x, y, z] for x in (-.5, .5) for y in (-.5, .5) for z in (-.5, .5)], np.float32) * box + np.array(v["her"], np.float32) + [0, off - 0.9, 0]
            ff = np.array([[0, 1, 3], [0, 3, 2], [4, 6, 7], [4, 7, 5], [0, 4, 5], [0, 5, 1], [2, 3, 7], [2, 7, 6], [0, 2, 6], [0, 6, 4], [1, 5, 7], [1, 7, 3]]); T.append(q[ff].astype(np.float32)); C.append(np.full((12, 3), colour, np.float32)); G.append(np.zeros(12, bool))
    T, C, G = np.concatenate(T), np.concatenate(C), np.concatenate(G)
    n = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0]); n /= np.maximum(np.linalg.norm(n, axis=1), 1e-9)[:, None]
    to = np.array(v["to"], np.float32); f = to - e; f /= np.linalg.norm(f); r = np.cross(f, [0, 1, 0]); r /= np.linalg.norm(r); u = np.cross(r, f)
    keep = ((T.mean(1) - e) * n).sum(1) < 0; ground = np.arange(len(T)) < sum(len(x) for x in T[:0])
    # shadow map
    S = 2048; sr = np.cross([0, 1, 0], sun); sr /= np.linalg.norm(sr); su = np.cross(sun, sr); mid = e + f * 110; span = 260.0
    def light(p): q = p - mid; return (q @ sr) / span * S / 2 + S / 2, (q @ su) / span * S / 2 + S / 2, q @ sun
    lx, ly, lz = light(T); sm = np.full((S, S), -1e9, np.float32); junk = np.zeros((S, S, 3), np.float32); ident = np.full((S, S), -1, np.int32); draw(lx.astype(np.float32), ly.astype(np.float32), lz.astype(np.float32), C.astype(np.float32), junk, sm, ident)
    P = T - e; cx, cy, cz = P @ r, P @ u, P @ f; near = 0.4
    inside = keep & (cz.max(1) > near)
    full = inside & (cz.min(1) > near)
    # cut at the lens
    parts = [np.stack([cx, cy, cz], -1)[full]]; cols, idx = [C[full]], [np.nonzero(full)[0]]
    cut = np.nonzero(inside & ~full)[0]; extra, ei = [], []
    cam = np.stack([cx, cy, cz], -1)
    for i in cut[:20000]:
        poly = []
        for k in range(3):
            A, B = cam[i, k], cam[i, (k + 1) % 3]
            if A[2] > near: poly.append(A)
            if (A[2] > near) != (B[2] > near): t = (near - A[2]) / (B[2] - A[2]); poly.append(A + (B - A) * t)
        for k in range(1, len(poly) - 1): extra.append([poly[0], poly[k], poly[k + 1]]); ei.append(i)
    if extra: parts.append(np.array(extra, np.float32)); cols.append(C[ei]); idx.append(np.array(ei))
    Q, idx = np.concatenate(parts), np.concatenate(idx); w, h = W * K, H * K; k = h / 2 / math.tan(math.radians(v["fov"]) / 2)
    iz = 1 / Q[:, :, 2]; X = Q[:, :, 0] * iz * k + w / 2; Y = h / 2 - Q[:, :, 1] * iz * k
    lit = np.clip((n[idx] @ sun), 0, 1); base = C[idx]
    buf = np.zeros((h, w, 3), np.float32); deep = np.zeros((h, w), np.float32); ident = np.full((h, w), -1, np.int32); draw(X.astype(np.float32), Y.astype(np.float32), iz.astype(np.float32), base.astype(np.float32), buf, deep, ident)
    hit = ident >= 0; yy, xx = np.mgrid[0:h, 0:w]; d = np.where(hit, 1 / np.maximum(deep, 1e-9), 1e9); wx, wy = (xx + 0.5 - w / 2) / k, (h / 2 - yy - 0.5) / k
    pos = e + (f[None, None] + wx[..., None] * r + wy[..., None] * u) * np.where(hit, d, 0)[..., None]
    L = lit[np.maximum(ident, 0)]; sx, sy, sz = light(pos); ix, iy = np.clip(sx.astype(int), 0, S - 1), np.clip(sy.astype(int), 0, S - 1); shade = (sz < sm[iy, ix] - 1.1) & (sx > 0) & (sx < S) & (sy > 0) & (sy < S)
    glow = G[idx][np.maximum(ident, 0)]; amb = np.array([0.56, 0.6, 0.7]); warm = np.array([0.62, 0.58, 0.48]); up = n[idx][np.maximum(ident, 0)][..., 1] * 0.08
    img = buf * np.where(glow[..., None], 1.05, amb + up[..., None] + warm * (L * ~shade)[..., None])
    sky = np.array([88, 170, 236]) * (1 - np.clip(yy / h * 1.3, 0, 1))[..., None] + np.array([196, 228, 246]) * np.clip(yy / h * 1.3, 0, 1)[..., None]
    fog = np.clip((d - 250) / 2200, 0, 0.55)[..., None]; img = np.where(hit[..., None], img * (1 - fog) + np.array([176, 214, 240]) * fog, sky)
    im = Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)).resize((W, H), Image.LANCZOS); ImageDraw.Draw(im).text((8, 6), f"{v['name']}  {len(v['things'])} things {len(T) // 1000}k", fill=(20, 20, 40)); outs.append(im); print(v["name"], len(v["things"]), f"{time.time() - t0:.0f} s", flush=True)
c = 2 if len(outs) > 1 else 1; sheet = Image.new("RGB", (W * c, H * ((len(outs) + c - 1) // c)))
for i, im in enumerate(outs): sheet.paste(im, (i % c * W, i // c * H))
out = o.out or f"build/labs/glance_{Path(o.views).stem}.jpg"; sheet.save(out, quality=90); print(out, sheet.size, f"{time.time() - t0:.0f} s")
