"""Umble in some seconds, without the renderer and its queue: his pieces with smooth light, ink and one shadow (under 1 GB).

    python systems/walk/tools/peek.py <scene> [<scene> ...] [--size 640x480] [--columns 3] [--out x.png]      scenes: tools/scenes.luau

For shapes, colours and faces. The light of the game is judged with walk/walk through tools/shot.py.
"""
import argparse, json, math, subprocess, sys, time
from pathlib import Path
import numpy as np, numba as nb
from PIL import Image, ImageDraw
a = argparse.ArgumentParser(); a.add_argument("scenes", nargs="+"); a.add_argument("--size", default="640x480"); a.add_argument("--columns", type=int, default=3); a.add_argument("--out"); a.add_argument("--keep", action="store_true")
o = a.parse_args(); t0 = time.time(); D = Path("build/labs/umble.json"); D.parent.mkdir(parents=True, exist_ok=True)
if not o.keep:
    r = subprocess.run(["lune", "run", "systems/walk/tools/peek", "--", str(D), *o.scenes], capture_output=True, text=True, encoding="utf8", errors="replace")
    print(r.stdout[-6000:])
    if r.returncode: sys.exit(r.stderr[-3000:])
data = json.loads(D.read_text()); W, H = map(int, o.size.split("x")); K = 2
def rgb(c): c = np.asarray(c, dtype=np.int64); return np.stack([c >> 16 & 255, c >> 8 & 255, c & 255], -1).astype(np.float32)
kit = {}
for name, pieces in data["kit"].items():
    V, N, C, G = [], [], [], []
    for p in pieces:
        v = np.array(p["v"], np.float32).reshape(-1, 3) + np.array(p["at"], np.float32); n = np.array(p["n"], np.float32).reshape(-1, 3)
        f = np.array(p["f"]) - 1; V.append(v[f].reshape(-1, 3, 3)); N.append(n[np.array(p["fn"]) - 1].reshape(-1, 3, 3)); C.append(rgb(p["c"])[np.array(p["fc"]) - 1].reshape(-1, 3, 3)); G.append(np.full(len(f) // 3, bool(p.get("glow"))))
    kit[name] = [np.concatenate(q) for q in (V, N, C, G)]
@nb.njit(cache=True, fastmath=True)
def draw(X, Y, Z, deep, ident, B, C):
    h, w = deep.shape
    for i in range(X.shape[0]):
        x0, x1, x2, y0, y1, y2 = X[i, 0], X[i, 1], X[i, 2], Y[i, 0], Y[i, 1], Y[i, 2]
        area = (x1 - x0) * (y2 - y0) - (x2 - x0) * (y1 - y0)
        if abs(area) < 1e-9: continue
        lx, hx = max(int(min(x0, x1, x2)), 0), min(int(max(x0, x1, x2)) + 1, w); ly, hy = max(int(min(y0, y1, y2)), 0), min(int(max(y0, y1, y2)) + 1, h)
        for py in range(ly, hy):
            for px in range(lx, hx):
                gx, gy = px + 0.5, py + 0.5
                b = ((gx - x0) * (y2 - y0) - (x2 - x0) * (gy - y0)) / area; c = ((x1 - x0) * (gy - y0) - (gx - x0) * (y1 - y0)) / area
                if b < -1e-4 or c < -1e-4 or b + c > 1.0001: continue
                z = Z[i, 0] + b * (Z[i, 1] - Z[i, 0]) + c * (Z[i, 2] - Z[i, 0])
                if z > deep[py, px]: deep[py, px] = z; ident[py, px] = i; B[py, px] = b; C[py, px] = c
sun = np.array([-0.42, 0.8, 0.46], np.float32); sun /= np.linalg.norm(sun); outs = []
for v in data["views"]:
    T, N, C, G = [], [], [], []
    e, to = np.array(v["eye"], np.float32), np.array(v["to"], np.float32)
    if v.get("floor") is not None:
        y = v["floor"]; q = 900.0; n = 24; g = np.linspace(-q, q, n + 1); P = np.stack(np.meshgrid(g, [y], g, indexing="ij"), -1)[:, 0].astype(np.float32) + np.array([to[0], 0, to[2]], np.float32)
        A, B_, E, Q = P[:-1, :-1], P[1:, :-1], P[:-1, 1:], P[1:, 1:]; t = np.concatenate([np.stack([A, E, B_], 2).reshape(-1, 3, 3), np.stack([B_, E, Q], 2).reshape(-1, 3, 3)])
        T.append(t); N.append(np.broadcast_to(np.array([0, 1, 0], np.float32), t.shape)); C.append(np.broadcast_to(np.array([112, 206, 84], np.float32), t.shape)); G.append(np.zeros(len(t), bool))
    for name, at, scale in v["things"]:
        if name not in kit: continue
        V, n, c, g = kit[name]; R = np.array(at[3:], np.float32).reshape(3, 3)
        T.append((V * scale) @ R.T + np.array(at[:3], np.float32)); N.append(n @ R.T); C.append(c); G.append(g)
    T, N, C, G = (np.concatenate(q) for q in (T, N, C, G))
    face = np.cross(T[:, 1] - T[:, 0], T[:, 2] - T[:, 0])
    f = to - e; f /= np.linalg.norm(f); r = np.cross(f, [0, 1, 0]); r /= np.linalg.norm(r); u = np.cross(r, f)
    # shadow
    S = 2048; sr = np.cross([0, 1, 0], sun); sr /= np.linalg.norm(sr); su = np.cross(sun, sr); own = T[288 * 4:] if v.get("floor") is not None else T; mid = to; span = float(min(np.linalg.norm(e - to) * 0.9, 260))
    def light(p): q = p - mid; return ((q @ sr) / span * S / 2 + S / 2).astype(np.float32), ((q @ su) / span * S / 2 + S / 2).astype(np.float32), (q @ sun).astype(np.float32)
    lx, ly, lz = light(T); sm = np.full((S, S), -1e9, np.float32); ident = np.full((S, S), -1, np.int32); bb = np.zeros((S, S), np.float32); draw(lx, ly, lz, sm, ident, bb, bb.copy())
    P = T - e; cam = np.stack([P @ r, P @ u, P @ f], -1); near = 0.5; w, h = W * K, H * K; k = h / 2 / math.tan(math.radians(v["fov"]) / 2)
    keep = ((T.mean(1) - e) * face).sum(1) < 0; ok = np.nonzero(keep & (cam[..., 2].min(1) > near))[0]
    # the floor may be cut by the lens: leave those out
    Q = cam[ok]; iz = 1 / Q[..., 2]; deep = np.zeros((h, w), np.float32); ident = np.full((h, w), -1, np.int32); B, Cc = np.zeros((h, w), np.float32), np.zeros((h, w), np.float32)
    draw((Q[..., 0] * iz * k + w / 2).astype(np.float32), (h / 2 - Q[..., 1] * iz * k).astype(np.float32), iz.astype(np.float32), deep, ident, B, Cc)
    hit = ident >= 0; tri = ok[np.maximum(ident, 0)]
    # weights in space, not on the screen
    zs = iz[np.maximum(ident, 0)]; w0, w1, w2 = (1 - B - Cc) * zs[..., 0], B * zs[..., 1], Cc * zs[..., 2]; s = np.maximum(w0 + w1 + w2, 1e-12); we = np.stack([w0, w1, w2], -1) / s[..., None]
    nrm = (N[tri] * we[..., None]).sum(2); nrm /= np.maximum(np.linalg.norm(nrm, axis=-1), 1e-6)[..., None]; base = (C[tri] * we[..., None]).sum(2); pos = (T[tri] * we[..., None]).sum(2)
    sx, sy, sz = light(pos + nrm * 0.5); ix, iy = np.clip(sx.astype(int), 0, S - 1), np.clip(sy.astype(int), 0, S - 1); shade = np.zeros((h, w), np.float32)
    for dx in (-2, 0, 2):
        for dy in (-2, 0, 2): shade += (sz < sm[np.clip(iy + dy, 0, S - 1), np.clip(ix + dx, 0, S - 1)] - span * 0.008) / 9
    L = np.clip(nrm @ sun, 0, 1) * (1 - shade); amb = np.array([0.55, 0.6, 0.68]); warm = np.array([0.6, 0.56, 0.47])
    img = base * np.where(G[tri][..., None], 1.0, amb + nrm[..., 1:2] * 0.1 + warm * L[..., None]); yy = np.mgrid[0:h, 0:w][0]
    sky = np.array([104, 184, 240]) * (1 - np.clip(yy / h, 0, 1))[..., None] + np.array([214, 236, 248]) * np.clip(yy / h, 0, 1)[..., None]
    img = np.where(hit[..., None], img, sky); im = Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)).resize((W, H), Image.LANCZOS); ImageDraw.Draw(im).text((8, 6), v["name"], fill=(20, 20, 40)); outs.append(im)
c = min(o.columns, len(outs)); sheet = Image.new("RGB", (W * c, H * ((len(outs) + c - 1) // c)))
for i, im in enumerate(outs): sheet.paste(im, (i % c * W, i // c * H))
out = Path(o.out or f"build/labs/umble_{'_'.join(o.scenes)}.png"); sheet.save(out); print(out, sheet.size, f"{time.time() - t0:.0f} s")
