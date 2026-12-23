#!/usr/bin/env python3
"""Writes scripts/runtime/FontMetrics.luau: how wide every letter of Roblox's built-in fonts is.

The numbers come from the fonts in the Roblox install on this PC; the fonts themselves are never copied.
Run again only when Roblox adds a font:  python tools/snapshot/fontmetrics.py
"""

import json
import os
import re
import sys
from pathlib import Path

from fontTools.ttLib import TTFont

ROOT = Path(__file__).resolve().parents[2]
CHARS = [*range(32, 127), *range(160, 256)] + [ord(c) for c in "–—‘’“”•…€™←→↑↓−×★☆✓✕❤"]


def install() -> Path:
    base = Path(os.environ["LOCALAPPDATA"]) / "Roblox" / "Versions"
    found = [d for d in base.glob("version-*") if (d / "content/fonts/families/FredokaOne.json").is_file()]
    if not found:
        sys.exit("no Roblox install with fonts found")
    return max(found, key=lambda d: d.stat().st_mtime) / "content/fonts"


def main() -> None:
    fonts = install()
    lines = [
        "--[[",
        "\tFontMetrics: letter widths of Roblox's built-in fonts, written by tools/snapshot/fontmetrics.py. Do not edit.",
        "\tOne face: { weight, italic, file, ascent, descent, widths }: ascent and descent in thousandths of the em, widths the",
        "\tsame for each letter of Chars. A line of text is TextSize high, so 1 em = TextSize * 1000 / (ascent + descent).",
        "]]",
        "",
        "-- stylua: ignore",
        "local Families = {",
    ]
    seen = 0
    for family in sorted((fonts / "families").glob("*.json")):
        faces = []
        for face in json.loads(family.read_text("utf-8"))["faces"]:
            asset = face["assetId"]
            if not asset.startswith("rbxasset://fonts/"):
                continue
            file = fonts / asset.removeprefix("rbxasset://fonts/")
            if not file.is_file() or file.stat().st_size > 8_000_000:
                continue
            font = TTFont(file, lazy=True)
            k = 1000 / font["head"].unitsPerEm
            cmap, hmtx = font.getBestCmap(), font["hmtx"]
            widths = [str(round(hmtx[cmap[c]][0] * k)) if c in cmap else "" for c in CHARS]
            hhea = font["hhea"]
            faces.append('{ %d, %s, "%s", %d, %d, "%s" }' % (
                face["weight"], "true" if face["style"] == "italic" else "false", file.name,
                round(hhea.ascent * k), round(-hhea.descent * k), ",".join(widths)))
            seen += 1
        if faces:
            lines.append("\t%s = {" % family.stem)
            lines += ["\t\t%s," % f for f in faces]
            lines.append("\t},")
    lines += ["}", "",
              "-- The code points the widths belong to, in the same order.",
              "-- stylua: ignore", 'local Chars = "%s"' % ",".join(map(str, CHARS)), "",
              "return { Families = Families, Chars = Chars }"]
    out = ROOT / "scripts/runtime/FontMetrics.luau"
    text = "\n".join(lines) + "\n"
    out.write_text(text, encoding="utf-8", newline="\n")
    print(f"{out}: {seen} faces, {len(text) // 1000} kB")


if __name__ == "__main__":
    main()
