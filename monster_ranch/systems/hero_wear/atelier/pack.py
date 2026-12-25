"""From the atelier into the game: python systems/hero_wear/atelier/pack.py <set>  -> src/shared/Cloth/<set>_<slot>.txt

What `sew.py <set> game` left in build/tailor/<set>/game_<slot>.npz stands as in the drawing. fold.luau brings it into the
pose the game binds bones in, and here it is written small: one stream of a range coder (the one of LZMA, 11 bit chances
that learn), read by src/shared/Build/Unfold.luau. Nothing is uploaded.

  byte      8 bits down a tree of chances of its own kind
  file      version, side/8, names { length, text }, colours { channel, other, share, light, ink } in 1/15,
            covers { space, rows { 6 numbers } }, parts, the picture
  part      name, bind, flags (1 pair, 2 no line around it, 4 her skin), corners, triangles (16 bit), low and size (6 numbers),
            triangles (0 a new corner, else the newest minus it, plus 1), then for every corner place, normal, spot on the picture, line
  picture   per pixel: as its left one? as the upper one? else a colour; the chances know what the neighbours do
"""
import base64
import json
import subprocess
import sys
from pathlib import Path

import numpy as np

GAME = Path(__file__).resolve().parents[3]
LEVELS = 15


class Coder:
    def __init__(self):
        self.low, self.range, self.cache, self.many, self.out = 0, 0xFFFFFFFF, 0, 1, bytearray()
        self.tree = {}

    def _shift(self):
        if self.low < 0xFF000000 or self.low > 0xFFFFFFFF:
            carry = self.low >> 32
            byte = self.cache
            while self.many:
                self.out.append((byte + carry) & 255)
                byte = 255
                self.many -= 1
            self.cache = (self.low >> 24) & 255
        self.many += 1
        self.low = (self.low & 0x00FFFFFF) << 8

    def bit(self, kind, at, value):
        p = self.tree.setdefault(kind, {})
        chance = p.get(at, 1024)
        bound = (self.range >> 11) * chance
        if value:
            self.low += bound
            self.range -= bound
            p[at] = chance - (chance >> 5)
        else:
            self.range = bound
            p[at] = chance + ((2048 - chance) >> 5)
        while self.range < 1 << 24:
            self.range = (self.range << 8) & 0xFFFFFFFF
            self._shift()

    def byte(self, kind, value):
        at = 1
        for i in range(7, -1, -1):
            b = (value >> i) & 1
            self.bit(kind, at, b)
            at = at * 2 + b

    def two(self, kind, value):
        self.byte(kind, value >> 8)
        self.byte(kind + 1, value & 255)

    def step(self, kind, value):
        """A small number with a sign."""
        self.two(kind, value * 2 if value >= 0 else -value * 2 - 1)

    def text(self, value):
        raw = value.encode()
        self.byte(0, len(raw))
        for b in raw:
            self.byte(0, b)

    def number(self, value):
        self.two(1, int(round(value * 2000)) + 32768)

    def end(self):
        for _ in range(5):
            self._shift()
        return bytes(self.out)


def order(f):
    """Triangles so that neighbours follow each other; corners in the order they come up."""
    beside = {}
    for t, tri in enumerate(f):
        for v in tri:
            beside.setdefault(int(v), []).append(t)
    done, out = np.zeros(len(f), bool), []
    for start in range(len(f)):
        if done[start]:
            continue
        queue = [start]
        done[start] = True
        while queue:
            t = queue.pop()
            out.append(t)
            for v in f[t]:
                for o in beside[int(v)]:
                    if not done[o]:
                        done[o] = True
                        queue.append(o)
    f = f[out]
    _, first = np.unique(f, return_index=True)
    corners = f.ravel()[np.sort(first)]
    new = np.empty(f.max() + 1, int)
    new[corners] = np.arange(len(corners))
    return new[f], corners


def flat(n):
    """A way as two bytes."""
    n = n / (np.abs(n).sum(1, keepdims=True) + 1e-9)
    p = n[:, :2].copy()
    k = n[:, 2] < 0
    p[k] = (1 - np.abs(p[k][:, ::-1])) * np.where(p[k] >= 0, 1, -1)
    return np.clip(np.round((p + 1) * 127.5), 0, 255).astype(int)


def colours(z):
    """At most 256 mixtures of { channel, other, share, light, ink }, and which one every pixel has."""
    sys.path.insert(0, str(Path(__file__).parent))
    size = z["channel"].shape[0]
    at = 0.36
    t = np.clip((z["light"] - at) / 0.03 + 0.5, 0, 1)
    t = t * t * (3 - 2 * t)
    q = lambda v: np.round(np.clip(v, 0, 1) * LEVELS).astype(int)  # noqa: E731
    ink, light, share = q(z["ink"]), q(t), q(z["share"])
    channel, other = z["channel"].astype(int), z["other"].astype(int)
    light[ink == LEVELS] = 0
    share[(channel == other) | (ink == LEVELS)] = 0
    channel[ink == LEVELS] = 0
    other = np.where(share == 0, channel, other)
    known = channel < 255
    all_ = np.stack([channel, other, share, light, ink], -1)
    word = (all_ * [1 << 24, 1 << 16, 1 << 8, 16, 1]).sum(-1)
    words, count = np.unique(word[known], return_counts=True)
    rows = np.stack([words >> 24, words >> 16 & 255, words >> 8 & 255, words >> 4 & 15, words & 15], 1)
    best = np.argsort(-count)
    keep, rest = best[:256], best[256:]
    to = np.empty(len(words), int)
    to[keep] = np.arange(len(keep))
    for i in rest:  # the rare ones become the nearest common one
        d = ((rows[keep][:, :2] != rows[i, :2]) * 40).sum(1) + np.abs(rows[keep][:, 2:] - rows[i, 2:]).sum(1)
        to[i] = d.argmin()
    pic = np.zeros((size, size), int)
    pic[known] = to[np.searchsorted(words, word[known])]
    # Where nothing is: as the pixel to the left.
    for x in range(1, size):
        k = ~known[:, x]
        pic[k, x] = pic[k, x - 1]
    return rows[keep], pic


def picture(c, pic):
    size = len(pic)
    p = np.zeros((size + 1, size + 3), int)
    p[1:, 2:-1] = pic
    p[1:, -1] = 0
    for y in range(1, size + 1):
        up, row = p[y - 1].tolist(), p[y].tolist()
        row[1] = row[0] = 0
        for x in range(2, size + 2):
            v, left, over = row[x], row[x - 1], up[x]
            k = (left == over) + 2 * (left == up[x - 1]) + 4 * (over == up[x + 1]) + 8 * (left == row[x - 2])
            c.bit(40, k, v == left)
            if v != left:
                if over != left:
                    c.bit(41, k, v == over)
                if over == left or v != over:
                    c.byte(42, v)


def main(name):
    home = GAME / "build/tailor" / name
    plan = json.loads((home / "game.json").read_text(encoding="utf8"))
    slots = {s: np.load(home / f"game_{s}.npz") for s in plan["slots"]}
    # Into the pose of the bones.
    raw, jobs = [], []
    at = 0
    for s, z in slots.items():
        for i, part in enumerate(z["parts"]):
            k = np.unique(z["faces"][z["garment"] == i])
            jobs.append(dict(slot=s, part=str(part), bind=plan["bind"][str(part)], at=at, count=len(k), corners=k))
            raw.append(np.hstack([z["places"][k], z["normals"][k]]).astype(np.float32))
            at += len(k) * 6
    np.concatenate(raw).tofile(home / "stand.bin")
    (home / "fold.json").write_text(json.dumps([{k: v for k, v in j.items() if k != "corners"} for j in jobs]), encoding="utf8")
    said = subprocess.run(["lune", "run", "systems/hero_wear/atelier/fold", name], cwd=GAME, capture_output=True, text=True, encoding="utf8")
    print(said.stdout.strip() or said.stderr[-1500:])
    said.check_returncode()
    bound = np.fromfile(home / "bind.bin", np.float32)

    for s, z in slots.items():
        c = Coder()
        c.byte(0, 1)
        c.byte(0, z["channel"].shape[0] // 8)
        names = [str(n) for n in z["names"]]
        c.byte(0, len(names))
        for n in names:
            c.text(n)
        rows, pic = colours(z)
        c.byte(0, len(rows) - 1)
        for r in rows:
            for k, v in enumerate(r):
                c.byte(2 + k, int(v))
        covers = plan["covers"].get(s, [])
        c.byte(0, len(covers))
        for cover in covers:
            c.text(cover["space"])
            c.byte(0, len(cover["rows"]))
            for r in cover["rows"]:
                for v in r:
                    c.number(v)
        mine = [j for j in jobs if j["slot"] == s]
        c.byte(0, len(mine))
        total = 0
        for i, j in enumerate(mine):
            b = bound[j["at"] : j["at"] + j["count"] * 6].reshape(-1, 6)
            index = np.full(len(z["places"]), -1)
            index[j["corners"]] = np.arange(j["count"])
            own = z["garment"] == i
            f, uv = index[z["faces"][own]], z["uvs"][own]
            # A corner with two spots on the picture is two corners.
            side = z["channel"].shape[0]
            spot = np.round(np.stack([uv[..., 0], 1 - uv[..., 1]], -1) * side * 4).astype(int)
            key = np.stack([f.ravel(), spot[..., 0].ravel(), spot[..., 1].ravel()], 1)
            corner, turn = np.unique(key, axis=0, return_inverse=True)
            f, first = order(turn.reshape(-1, 3))
            corner = corner[first]
            p, n = b[corner[:, 0], :3], b[corner[:, 0], 3:]
            line = z["line"][j["corners"]][corner[:, 0]]
            c.text(j["part"])
            c.text(j["bind"])
            c.byte(0, int(bool(z["pairs"][i])) + 2 * int(line.max() < 0.01) + 4 * int(plan["skin"].count(j["part"])))
            c.two(1, len(corner)), c.two(1, len(f))
            low, size = p.min(0), np.maximum(np.ptp(p, axis=0), 1e-3)
            for v in (*low, *size):
                c.number(float(v))
            newest = -1
            for t in f.tolist():
                for k, v in enumerate(t):
                    c.two(10 + k * 2, 0 if v > newest else newest - v + 1)
                    newest = max(newest, v)
            places = np.round((p - low) / size * 8191).astype(int)
            way, spots, before = flat(n), corner[:, 1:], [0] * 7
            for v in range(len(corner)):
                now = [*places[v].tolist(), *way[v].tolist(), *spots[v].tolist()]
                for k in range(3):
                    c.step(16 + k * 2, now[k] - before[k])
                for k in (3, 4):
                    c.byte(19 + k, (now[k] - before[k]) & 255)
                for k in (5, 6):
                    c.step(24 + (k - 5) * 2, now[k] - before[k])
                c.byte(28, int(round(line[v] * 15)))
                before = now
            total += len(f) * (2 if z["pairs"][i] else 1)
        mesh = len(c.out)
        picture(c, pic)
        data = c.end()
        out = GAME / f"systems/hero_wear/src/shared/Cloth/{name}_{s}.txt"
        out.write_text(base64.b64encode(data).decode(), encoding="ascii", newline="")
        print(f"{out.name}: {out.stat().st_size / 1024:.1f} KB of text (form {mesh / 1024:.1f}, picture {(len(data) - mesh) / 1024:.1f} KB), {total} triangles, {len(rows)} colours, side {len(pic)}")


main(sys.argv[1])
