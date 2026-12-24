"""Step 1 of an outfit: the drawn sheet as a colouring book. Every area between ink lines gets a number, a colour channel and its place in studs.

  python systems/hero_wear/tools/cells.py surge            build/tailor/surge/cells.png (numbered, for our eyes) and cells.npz
  python systems/hero_wear/tools/cells.py surge back:3,17 side:24      how far these areas reach from the middle, height by height
  python systems/hero_wear/tools/cells.py shadowking grid 3.4 0        for dark cloth, where no line is found: the four views from 0 to 3.4
                                                   studs, brightened, under a grid of tenths: build/tailor/shadowking/grid_front.png ...

The four views are set to the measures of the hero: feet on 0, chin on CHIN. x is what one sees: to the right of the picture.
Only measures leave this tool, never a pixel of the drawing.
"""
import json
import sys
import tomllib
from pathlib import Path

import cv2
import numpy as np
from scipy import ndimage as nd

GAME = Path(__file__).resolve().parents[3]
VIEWS = ("front", "quarter", "side", "back")
CHIN = 3.15  # underside of the head of the figure
GROW = 1.089
SCALE = 2  # the drawing is worked on so many times larger: lines get smooth edges
CHANNELS = ("skin", "hair", "tip", "main", "second", "accent", "metal", "glow")


def original(name):
    """The large take the kept sheet was made from."""
    kept = cv2.imread(str(GAME / f"art/hero/sets/{name}.jpg"))
    best, take = 1e9, None
    for path in sorted((GAME / "build/concepts/sets").glob(f"{name}_*.png")):
        one = cv2.imread(str(path))
        far = np.abs(cv2.resize(one, kept.shape[1::-1], interpolation=cv2.INTER_AREA).astype(int) - kept).mean()
        if far < best:
            best, take = far, one
    return take if best < 6 else kept


def lab(bgr):
    return cv2.cvtColor(bgr.astype(np.float32) / 255, cv2.COLOR_BGR2LAB)


def hexlab(word):
    v = int(word, 16)
    return lab(np.uint8([[[v & 255, v >> 8 & 255, v >> 16]]]))[0, 0]


def load(name):
    big = original(name)
    big = cv2.resize(big, None, fx=SCALE, fy=SCALE, interpolation=cv2.INTER_CUBIC)
    colours = json.loads((GAME / "design/hero/palettes.json").read_text(encoding="utf8"))
    colours = colours.get("sets", colours)[name]["colours"]
    L = lab(big)
    ground = np.median(L[:20].reshape(-1, 3), axis=0)
    figure = np.linalg.norm(L - ground, axis=2) > 9
    figure = nd.binary_opening(figure, iterations=2)
    # Four views: the widest empty columns between them.
    full = figure.sum(0) > 0
    wide = big.shape[1]
    marks, many = nd.label(nd.binary_closing(np.pad(full, 40), iterations=9)[40:-40])
    spans = [(np.where(marks == i)[0].min(), np.where(marks == i)[0].max()) for i in range(1, many + 1)]
    spans = [s for s in spans if s[1] - s[0] > wide * 0.05]
    while len(spans) > 4:
        gaps = [spans[i + 1][0] - spans[i][1] for i in range(len(spans) - 1)]
        i = int(np.argmin(gaps))
        spans[i : i + 2] = [(spans[i][0], spans[i + 1][1])]
    recipe = GAME / f"systems/hero_wear/patterns/{name}.toml"
    told = tomllib.loads(recipe.read_text(encoding="utf8")).get("sheet", {}) if recipe.exists() else {}
    ink = L[..., 0] < told.get("ink", 19)  # coloured lines: more
    return big, L, figure, ink, spans, colours


def place(name):
    big, L, figure, ink, spans, colours = load(name)
    skin = hexlab(colours["skin"])
    out = []
    for (x0, x1), view in zip(spans, VIEWS):
        x0, x1 = max(0, x0 - 20), min(big.shape[1], x1 + 20)
        fig, black = figure[:, x0:x1], ink[:, x0:x1]
        rows = np.where(fig.sum(1) > 30)[0]
        ground = rows.max()
        out.append(dict(view=view, x0=x0, x1=x1, ground=int(ground)))
    front = out[0]
    recipe = GAME / f"systems/hero_wear/patterns/{name}.toml"
    told = tomllib.loads(recipe.read_text(encoding="utf8")).get("sheet", {}) if recipe.exists() else {}
    if "eyes" in told:
        # A scarf hides the chin: it lies at 0.836 of the height of the eyes in every sheet (row of the numbered picture).
        chin = front["ground"] - 0.836 * (front["ground"] - told["eyes"])
    else:
        # The chin: down the middle of the face in the front view, over the mouth, to the next line. `chin` in the recipe is a row.
        fig = figure[:, front["x0"] : front["x1"]]
        middle = np.average(np.arange(fig.shape[1]), weights=fig[: int(front["ground"])].sum(0) ** 2)
        feet = np.where(fig[int(front["ground"]) - 40 : int(front["ground"])].any(0))[0]
        middle = (feet.min() + feet.max()) / 2 if len(feet) else middle
        face = np.linalg.norm(L[:, front["x0"] : front["x1"]] - skin, axis=2) < 14
        col = face[:, int(middle) - 12 : int(middle) + 12].mean(1) > 0.5
        marks, many = nd.label(col)
        runs = [np.where(marks == i)[0] for i in range(1, many + 1)]
        runs = [(r.min(), r.max()) for r in runs if len(r) >= 8 and r.min() < front["ground"] * 0.75]
        if "chin" in told:
            chin = told["chin"]
        elif not runs:
            sys.exit(f"{name}: the chin is hidden: write [sheet] chin = <row in a picture of twice the size> into {recipe}")
        else:
            at = max(range(len(runs)), key=lambda i: runs[i][1] - runs[i][0])
            chin = runs[at][1]
            if at + 1 < len(runs) and runs[at + 1][0] - chin < 16:
                chin = runs[at + 1][1]
        # (As if measured at the mouth, for which widths() grows everything: GROW.)
        chin = front["ground"] - (front["ground"] - chin) * CHIN * GROW / 3.19
    studs = CHIN / (front["ground"] - chin)
    for one in out:
        one["studs"] = float(studs)
    # Upright middle of each view: what stands on the ground, and the neck.
    for one in out:
        fig = figure[:, one["x0"] : one["x1"]]
        feet = fig[int(one["ground"] - 0.25 / studs) : one["ground"]].sum(0)
        xs = np.where(feet > 0)[0]
        one["feet"] = float((xs.min() + xs.max()) / 2)
        y = int(one["ground"] - 1.75 / studs)
        neck = np.where(fig[int(one["ground"] - 3.0 / studs) - 6 : int(one["ground"] - 3.0 / studs) + 6].mean(0) > 0.5)[0]
        one["neck"] = float((neck.min() + neck.max()) / 2)
        hips = np.where(fig[int(one["ground"] - 1.0 / studs)])[0]
        one["hips"] = float((hips.min() + hips.max()) / 2)
        # Where a tail or a cape hangs beside her the hips say nothing: `middle` in the recipe moves the four views (studs of the hero).
        one["middle"] = one["hips"] + told.get("middle", [0, 0, 0, 0])[VIEWS.index(one["view"])] / GROW / studs
    return big, L, figure, ink, colours, out


def main(name):
    big, L, figure, ink, colours, views = place(name)
    home = GAME / "build/tailor" / name
    home.mkdir(parents=True, exist_ok=True)
    refs = {c: hexlab(colours[c]) for c in CHANNELS}
    data, pictures = {}, []
    for one in views:
        x0, x1 = one["x0"], one["x1"]
        fig = nd.binary_fill_holes(figure[:, x0:x1])
        black = ink[:, x0:x1] & fig
        here = L[:, x0:x1]
        marks, many = nd.label(fig & ~black)
        sizes = nd.sum_labels(np.ones_like(marks), marks, range(1, many + 1))
        keep = {}
        order = np.argsort(-sizes)
        cells = np.zeros_like(marks)
        n = 0
        rows = []
        for i in order:
            if sizes[i] < 120:
                break
            n += 1
            m = marks == i + 1
            cells[m] = n
            tone = np.median(here[m], axis=0)
            near = sorted((float(np.linalg.norm(tone - ref)), c) for c, ref in refs.items())
            ys, xs = np.where(m)
            s = one["studs"]
            rows.append(
                dict(
                    n=n,
                    channel=near[0][1],
                    off=round(near[0][0], 1),
                    x=[round((xs.min() - one["middle"]) * s, 2), round((xs.max() - one["middle"]) * s, 2)],
                    y=[round((one["ground"] - ys.max()) * s, 2), round((one["ground"] - ys.min()) * s, 2)],
                )
            )
        # Every cell up to the middle of its ink line.
        far, (iy, ix) = nd.distance_transform_edt(cells == 0, return_indices=True)
        grown = np.where(fig & (far < 9), cells[iy, ix], 0)
        data[one["view"] + "_cells"], data[one["view"] + "_grown"], data[one["view"] + "_figure"] = cells, grown, fig
        one["rows"] = rows
        pic = big[:, x0:x1].copy()
        pic = (pic * 0.55 + 115).clip(0, 255).astype(np.uint8)
        for r in rows:
            m = nd.distance_transform_edt(cells == r["n"])
            y, x = np.unravel_index(m.argmax(), m.shape)
            size = 0.42 if m.max() < 9 else 0.6
            cv2.putText(pic, str(r["n"]), (int(x) - 6 * len(str(r["n"])), int(y) + 6), cv2.FONT_HERSHEY_SIMPLEX, size, (190, 20, 20), 1, cv2.LINE_AA)
        pictures.append(pic)
    cv2.imwrite(str(home / "cells.png"), np.hstack(pictures))
    np.savez_compressed(home / "cells.npz", **data)
    (home / "cells.json").write_text(json.dumps(views, indent=1, default=float), encoding="utf8")
    print(f"{name}: {', '.join(str(len(one['rows'])) + ' ' + one['view'] for one in views)} areas, one pixel is {views[0]['studs']:.4f} studs")


def widths(name, asked):
    """Studs of the hero (grown to her size): height, then from and to; the ink line around an area counts half."""
    grow = GROW
    home = GAME / "build/tailor" / name
    views = {v["view"]: v for v in json.loads((home / "cells.json").read_text(encoding="utf8"))}
    data = np.load(home / "cells.npz")
    for word in asked:
        view, numbers = word.split(":")
        v = views[view]
        m = np.isin(data[view + "_cells"], [int(n) for n in numbers.split(",")])
        rows = np.where(m.any(1))[0]
        s, line = v["studs"] * grow, 0.018
        out = []
        for r in np.linspace(rows.min(), rows.max(), 9).astype(int):
            xs = np.where(m[r])[0]
            out.append(f"{(v['ground'] - r) * s:.2f}: {(xs.min() - v['middle']) * s - line:.2f} {(xs.max() - v['middle']) * s + line:.2f}")
        print(word, "|", " | ".join(out))


def grid(name, top=3.4, low=0.0):
    home = GAME / "build/tailor" / name
    big = original(name)
    big = cv2.resize(big, None, fx=SCALE, fy=SCALE, interpolation=cv2.INTER_CUBIC)
    big = (np.power(big / 255.0, 0.55) * 255).astype(np.uint8)
    large, wide = 330, 3.0
    for v in json.loads((home / "cells.json").read_text(encoding="utf8")):
        s, middle = v["studs"] * GROW, v["x0"] + v["middle"]
        at = np.float32([[s * large, 0, wide / 2 * large - middle * s * large], [0, s * large, top * large - v["ground"] * s * large]])
        pic = cv2.warpAffine(big, at, (int(wide * large), int((top - low) * large)), flags=cv2.INTER_CUBIC, borderValue=(220, 220, 220))
        for k in range(int(low * 10), int(top * 10) + 1):
            y = int((top - k / 10) * large)
            cv2.line(pic, (0, y), (pic.shape[1], y), (0, 140, 255) if k % 5 == 0 else (120, 200, 120), 1)
            cv2.putText(pic, f"{k / 10}", (2, y - 2), cv2.FONT_HERSHEY_SIMPLEX, 0.45, (0, 0, 255), 1)
        for k in range(int(-wide * 5), int(wide * 5) + 1):
            x = int((wide / 2 + k / 10) * large)
            cv2.line(pic, (x, 0), (x, pic.shape[0]), (0, 140, 255) if k % 5 == 0 else (120, 200, 120), 1)
            if k % 2 == 0:
                cv2.putText(pic, f"{k / 10}", (x + 2, 12), cv2.FONT_HERSHEY_SIMPLEX, 0.45, (0, 0, 255), 1)
        cv2.imwrite(str(home / f"grid_{v['view']}.png"), pic)


if __name__ == "__main__":
    if len(sys.argv) > 2 and sys.argv[2] == "grid":
        grid(sys.argv[1], *map(float, sys.argv[3:5]))
    elif len(sys.argv) > 2:
        widths(sys.argv[1], sys.argv[2:])
    else:
        main(sys.argv[1])
