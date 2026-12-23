#!/usr/bin/env python3
"""Writes scripts/runtime/MeshAssets.luau: which pet body an uploaded mesh id is, and how big that mesh is.

Reads the old game (read only). Run again when a pet's mesh is uploaded anew:  python tools/snapshot/meshassets.py
"""

import base64
import json
import re
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[2]
TABLE = ROOT.parent / "monster-ranch-idle/src/client/Visuals/MeshMonsterAssets.luau"
RIGS = Path("C:/Users/sim/Documents/monster ranch/monster-ranch-idle/art/rigs")


def main() -> None:
    rows = []
    for form, body in re.findall(r"^\s*(\w+) = \{(.*)\},", TABLE.read_text("utf-8"), re.M):
        file = RIGS / form / "mesh.json"
        if not file.is_file():
            continue
        data = json.loads(file.read_text("utf-8"))
        points = np.frombuffer(base64.b64decode(data["positions"]), "<f4").reshape(-1, 3)
        box = ", ".join(f"{v:.5g}" for v in [*points.min(0), *points.max(0)])
        for key in ("mesh", "lowMesh", "texture"):
            found = re.search(r'\b%s = "rbxassetid://(\d+)"' % key, body)
            if found:
                rows.append(f'\t["{found[1]}"] = {{ "{form}", {box} }},')
    out = ROOT / "scripts/runtime/MeshAssets.luau"
    text = "\n".join([
        "--[[",
        "\tMeshAssets: the uploaded meshes and textures of the pets' bodies, written by tools/snapshot/meshassets.py. Do not",
        "\tedit. [asset id] = { form, box of the mesh: min x, y, z, max x, y, z }.",
        "]]",
        "",
        "-- stylua: ignore",
        "return {",
        *rows,
        "} :: { [string]: { any } }",
    ]) + "\n"
    out.write_text(text, encoding="utf-8", newline="\n")
    print(f"{out}: {len(rows)} ids, {len(text) // 1000} kB")


if __name__ == "__main__":
    main()
