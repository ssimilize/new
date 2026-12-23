"""The measured cloth of a sheet as numbers for the game:  python systems/hero_wear/tools/pattern.py surge

fit.py leaves every cut line of the drawing unrolled: around her (degrees) and up (studs), as the distance to the line. Here
that becomes systems/hero_wear/src/shared/Patterns/<set>.luau, read by src/shared/Build/Pattern.luau. Only outlines and
measures, no pixel. The drawn figure is smaller than she is (chin at 2.93 studs, hers at 3.19): everything grows by GROW.
"""
import json
import sys
from pathlib import Path

import numpy as np
from scipy import ndimage

GAME = Path(__file__).resolve().parents[3]
GROW = 1.089
COLUMNS, UP = 120, 0.024  # one number every 3 degrees and every so many studs of the drawing
REACH = 0.13  # farther from the line than this is only "far"
LETTERS = "".join(chr(i) for i in range(35, 127) if chr(i) not in "\\]")  # 90, none that ends a long string


def main(name):
    home = GAME / "build/tailor" / name
    data = json.loads((home / "pattern.json").read_text(encoding="utf8"))
    grids = np.load(home / "pattern.npz")
    out = [
        "--!strict",
        f"-- Made by tools/pattern.py out of patterns/{name}.toml and the drawn sheet; read by Build/Pattern.luau. Not to be written by hand.",
        "return {", "\tforms = {",
    ]
    for key, rows in data["forms"].items():
        out.append(f"\t\t{key} = {{")
        for r in rows:
            r = [v * GROW for v in r]
            while len(r) > 4 and abs(r[-1]) < 5e-4:
                r.pop()
            out.append("\t\t\t{ " + ", ".join(f"{v:.3f}".rstrip("0").rstrip(".") for v in r) + " },")
        out.append("\t\t},")
    out += ["\t},", "\tlines = {"]
    for key, m in data["maps"].items():
        far = grids[key + "_far"]
        every = max(1, int(round(UP / m["step"])))
        # Specks are no cloth.
        parts, many = ndimage.label(far > 0)
        for i in range(1, many + 1):
            if far[parts == i].max() < 0.035:
                far = np.where(ndimage.binary_dilation(parts == i, iterations=8), np.minimum(far, -0.06), far)
        # Calm first: a number stands for all that lies around it.
        k = np.exp(-0.5 * (np.arange(-6, 7) / 1.6) ** 2)
        k /= k.sum()
        g = np.apply_along_axis(lambda v: np.convolve(np.pad(v, 6, mode="edge"), k, "valid"), 0, far)
        g = np.apply_along_axis(lambda v: np.convolve(np.pad(v, 6, mode="wrap"), k, "valid"), 1, g)
        g = g[::every, :: 360 // COLUMNS]
        level = np.round((np.clip(g, -REACH, REACH) / REACH + 1) / 2 * (len(LETTERS) - 1)).astype(int)
        text = "\n".join("".join(LETTERS[v] for v in row) for row in level)
        out += [
            f"\t\t{key} = {{",
            f'\t\t\tform = "{m["form"]}",',
            f"\t\t\tgrow = {m['grow'] * GROW:.3f},",
            f"\t\t\tlow = {m['low'] * GROW:.4f},",
            f"\t\t\tstep = {m['step'] * every * GROW:.5f},",
            f"\t\t\treach = {REACH * GROW:.4f},",
            f"\t\t\trows = [[\n{text}]],",
            "\t\t},",
        ]
    out += ["\t},", "}"]
    to = GAME / f"systems/hero_wear/src/shared/Patterns/{name}.luau"
    to.write_text("\n".join(out) + "\n", encoding="utf8", newline="\n")
    print(f"{to.name}: {to.stat().st_size / 1024:.1f} KB, {len(data['forms'])} forms, {len(data['maps'])} lines")


main(sys.argv[1])
