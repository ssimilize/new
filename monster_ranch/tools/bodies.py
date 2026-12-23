#!/usr/bin/env python3
"""Writes core/client/Critters/Bodies.luau: the uploaded bodies of the 108 pets, as data.

    python tools/bodies.py            write the file
    python tools/bodies.py --check    exit 1 when the file on disk is not what this would write
    python tools/bodies.py --faces build/faces.png    also draw where the eyes and mouths were found

Reads only: content/Lines.luau (which forms), the old game's MeshMonsterAssets and MeshMonsters/<form>
(ids, bounds, scale, bones) and the art folder beside it (mesh.json, texture), where it measures what the
skeleton does not say: eyes, mouth, crown, neck and back. Without the art folder those marks are left out
and Critters/Rig estimates them. A line that gets its own hand-made pets later leaves OWN below.

numpy and Pillow are needed for the marks.
"""

from __future__ import annotations

import argparse
import base64
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OLD = ROOT.parent / "monster-ranch-idle" / "src" / "client" / "Visuals"
OUT = ROOT / "core" / "client" / "Critters" / "Bodies.luau"
OWN: set[str] = set()  # lines whose bodies are written by hand (Critters/Own.luau), skipped here

# Where the search below needs help: `top` = eyes are under this height (dark horns), or the two eyes as x, y
# seen from the front (heads that are turned aside).
HINTS: dict[str, dict] = {
    "lodebug": {"top": 0.6}, "magnetitan": {"top": 0.6},
    "meteorlynx": {"at": [(0.178, 0.696), (0.048, 0.696)]}, "supernova": {"at": [(0.172, 0.662), (0.069, 0.66)]},
    "umbralwyrm": {"at": [(0.065, 0.7), (-0.069, 0.7)]}, "frostleviathan": {"at": [(0.3, 0.578), (0.122, 0.577)]},
}

KINDS = [  # first match wins: a bone only this body type has
    ("fox", "thigh.L"), ("bunny", "ear.L.1"), ("golem", "arm.L.1"), ("bug", "abdomen"),
    ("moth", "wing.L.1"), ("blob", "top"), ("slug", "hips"), ("sprite", "body"),
]


def art_folder() -> Path | None:
    """The art lives beside the main checkout, not in every worktree."""
    for base in [ROOT, *ROOT.parents]:
        folder = base / "monster-ranch-idle" / "art"
        if (folder / "rigs").is_dir():
            return folder
    return None


def forms() -> list[tuple[str, int, str]]:
    text = (ROOT / "content" / "Lines.luau").read_text(encoding="utf-8")
    rows = re.findall(r'\bline\(\s*"(\w+)".*?\{([^}]*)\}', text, re.S)
    return [(line, stage, name.lower().replace(" ", ""))
            for line, names in rows if line not in OWN
            for stage, name in enumerate(re.findall(r'"([^"]*)"', names), 1)]


def old_body(form: str) -> dict:
    text = (OLD / "MeshMonsters" / f"{form}.luau").read_text(encoding="utf-8").split("clips = {")[0]
    bones = [(name, int(parent), [float(x) for x in cf.split(",")]) for name, parent, cf in re.findall(
        r'name = "([^"]+)",\s*parent = (\d+),.*?cframe = \{([^}]*)\}', text, re.S)]
    bounds = [float(x) for x in re.search(r"bounds = \{([^}]*)\}", text).group(1).split(",")]
    scale = re.search(r"\n\tscale = ([\d.]+)", text)
    row = re.search(rf"^\t{form} = (.*)$", (OLD / "MeshMonsterAssets.luau").read_text(encoding="utf-8"), re.M).group(1)
    ids = dict(re.findall(r'(\w+) = "rbxassetid://(\d+)"', row))
    names = {b[0] for b in bones}
    return {
        "kind": next(kind for kind, bone in KINDS if bone in names),
        "mesh": ids["mesh"], "light": ids.get("lowMesh"), "texture": ids["texture"],
        "bounds": bounds, "scale": float(scale.group(1)) if scale else 1.0, "bones": bones,
    }


# ─── Measuring ───────────────────────────────────────────────────────────────────────


def measure(art: Path, form: str, body: dict) -> tuple[dict, dict]:
    """Eyes, mouth, crown, neck and back from the mesh and its texture, in the mesh's own space
    (1 tall, the face looks towards -z)."""
    import numpy as np
    from PIL import Image

    data = json.loads((art / "rigs" / form / "mesh.json").read_text())

    def array(key: str, kind: str, width: int):
        return np.frombuffer(base64.b64decode(data[key]), kind).reshape(-1, width)

    points = array("positions", "<f4", 3)
    uvs = array("uvs", "<f4", 2)
    raw = base64.b64decode(data["tris"])
    tris = np.frombuffer(raw, "<u2" if len(raw) == data["triangles"] * 6 else "<u4").reshape(-1, 3)
    texture = np.asarray(Image.open(art / "export" / f"{form}.png").convert("RGB"))
    height, width = texture.shape[:2]

    # An even spray of points over the skin, with colour and normal.
    rng = np.random.default_rng(7)
    a, b, c = points[tris[:, 0]], points[tris[:, 1]], points[tris[:, 2]]
    cross = np.cross(b - a, c - a)
    area = np.linalg.norm(cross, axis=1)
    pick = rng.choice(len(tris), 90000, p=area / area.sum())
    u = np.sqrt(rng.random(len(pick)))[:, None]
    v = rng.random(len(pick))[:, None]
    weights = (1 - u, u * (1 - v), u * v)
    skin = a[pick] * weights[0] + b[pick] * weights[1] + c[pick] * weights[2]
    at = uvs[tris[pick, 0]] * weights[0] + uvs[tris[pick, 1]] * weights[1] + uvs[tris[pick, 2]] * weights[2]
    colour = texture[np.clip((at[:, 1] * height).astype(int), 0, height - 1),
                     np.clip((at[:, 0] * width).astype(int), 0, width - 1)].astype(float)
    normal = cross[pick] / np.maximum(area[pick], 1e-12)[:, None]

    joints = {name: np.array(cf[:3]) for name, _, cf in body["bones"]}
    head = joints.get("head", joints.get("top", joints.get("body")))
    low, high = body["bounds"][1], body["bounds"][4]

    hint = HINTS.get(form, {})
    # Eyes: two round, almost black spots on the front of the head, at one height, left and right.
    front = (normal[:, 2] < 0.25) & (skin[:, 2] < head[2] + 0.12) & (skin[:, 1] > low + 0.2) \
        & (skin[:, 1] < hint.get("top", 9))
    dark = front & (colour.max(axis=1) < 52) & (colour.max(axis=1) - colour.min(axis=1) < 34)
    spots = skin[dark]
    face = skin[front]
    is_dark = dark[front]
    best, eyes = 0.0, []

    def spot(centre) -> tuple[float, float]:
        """How much a place looks like an eye (dark inside, not dark around), and its radius."""
        distance = np.linalg.norm(face - centre, axis=1)
        top = (0.0, 0.0)
        for radius in (0.035, 0.05, 0.07, 0.095):
            inside, around = distance < radius, (distance > radius * 1.45) & (distance < radius * 2.1)
            if inside.sum() > 12 and around.sum() > 12:
                score = (is_dark[inside].mean() - 1.3 * is_dark[around].mean()) * radius ** 0.7
                top = max(top, (float(score), radius))
        return top

    if "at" in hint:
        dark = (normal[:, 2] < 0.6) & (colour.max(axis=1) < 85) & (skin[:, 1] > low + 0.4)
        spots = skin[dark]
        for x, y in hint["at"]:
            near = spots[np.hypot(spots[:, 0] - x, spots[:, 1] - y) < 0.035]
            eyes.append((near[near[:, 2] < near[:, 2].min() + 0.08].mean(axis=0), 0.035))
    elif len(spots) > 40:
        left, right = (spots[np.sign(spots[:, 0] - head[0]) == way] for way in (-1, 1))
        ones = [(spot(x), x) for x in left[rng.choice(len(left), min(len(left), 160), replace=False)]] if len(left) else []
        twos = [(spot(x), x) for x in right[rng.choice(len(right), min(len(right), 160), replace=False)]] if len(right) else []
        for (one, size_one), x in ones:
            for (two, size_two), y in twos:
                wide = float(np.linalg.norm(x - y))
                if min(one, two) <= 0 or abs(x[1] - y[1]) > 0.06 or not 0.08 < wide < 0.8 or max(size_one, size_two) > 2 * min(size_one, size_two):
                    continue
                score = (min(one, two) * 2 + one + two) * (0.6 + 0.4 * (x[1] - low)) - 0.03 * abs(x[0] + y[0] - 2 * head[0])
                if score > best:
                    best, eyes = score, [(x, size_one), (y, size_two)]
    found = []
    for centre, reach in eyes:
        for _ in range(6):
            near = np.linalg.norm(spots - centre, axis=1) < reach * 1.3
            centre = spots[near].mean(axis=0)
        near = np.linalg.norm(spots - centre, axis=1) < reach * 1.6
        spread = spots[near] - centre
        out = normal[dark][near].mean(axis=0)
        out /= np.linalg.norm(out)
        radius_x = float(np.percentile(np.abs(np.hypot(spread[:, 0], spread[:, 2])), 90))
        radius_y = float(np.percentile(np.abs(spread[:, 1]), 90))
        ring = front & (np.linalg.norm(skin - centre, axis=1) < max(radius_x, radius_y) * 2.1) & \
            (colour.max(axis=1) > 70) & (skin[:, 1] > centre[1] + radius_y * 0.9)
        lid = np.median(colour[ring], axis=0) if ring.sum() > 5 else np.median(colour[front], axis=0)
        found.append((centre, out, max(0.018, radius_x), max(0.018, radius_y), lid))

    marks: dict = {}
    if len(found) == 2:
        marks["eyes"] = [[*centre, *out, rx, ry] for centre, out, rx, ry, _ in found]
        marks["lid"] = np.mean([x[4] for x in found], axis=0)
        middle = (found[0][0] + found[1][0]) / 2
        gap = float(np.linalg.norm(found[0][0] - found[1][0]))
        mouth_y = middle[1] - max(0.05, gap * 0.38)
    else:
        middle, mouth_y = head + np.array([0, 0.12, -0.2]), head[1] + 0.05

    # Mouth: the front of the face below the eyes.
    strip = (np.abs(skin[:, 0] - middle[0]) < 0.05) & (np.abs(skin[:, 1] - mouth_y) < 0.03)
    marks["mouth"] = [middle[0], mouth_y, float(skin[strip][:, 2].min()) if strip.any() else middle[2]]

    # Crown: the top of the skull, without what sticks out of it (ears, horns, a flag).
    owner = array("skin", "u1", 8)
    names = [name for name, _, _ in body["bones"]]
    heavy = owner[np.arange(len(owner)), owner[:, 4:].argmax(axis=1)]
    vertex = tris[pick, 0]
    on_head = np.isin(heavy[vertex], [i for i, n in enumerate(names) if n in ("head", "top", "neck") or
                                      (n == "body" and "head" not in names)])
    skull = on_head & (np.abs(skin[:, 0]) < 0.06) & (np.abs(skin[:, 2] - (middle[2] + 0.12)) < 0.14)
    top = float(np.percentile(skin[skull][:, 1], 90)) if skull.sum() > 20 else high
    marks["crown"] = [0.0, max(top, float(middle[1]) + 0.06), float(middle[2]) + 0.12]

    # Neck: a slice through the body where head and chest meet; its middle and half widths.
    chest = joints.get("chest", joints.get("hips", joints.get("body")))
    if "neck" in joints:
        centre, axis = joints["neck"] * 0.45 + joints["head"] * 0.55, joints["head"] - joints["neck"]
    elif "head" in joints:
        centre, axis = joints["head"].copy(), joints["head"] - chest
    else:
        centre, axis = np.array([0, mouth_y - 0.1, middle[2] + 0.2]), np.array([0, 1.0, 0])
    if np.linalg.norm(axis) < 0.02:
        axis = np.array([0, 1.0, 0])
    axis = axis / np.linalg.norm(axis)
    axis = axis + np.array([0, 0.7, 0])  # scarves hang nearly level
    axis /= np.linalg.norm(axis)
    if centre[1] > mouth_y - 0.04:  # never over the mouth
        centre = centre + axis * ((mouth_y - 0.04 - centre[1]) / max(0.35, axis[1]))
    slab = np.abs((skin - centre) @ axis) < 0.02
    side = np.array([1.0, 0, 0])
    ahead = np.cross(side, axis)
    limbs = np.isin(heavy[vertex], [i for i, n in enumerate(names) if n.split(".")[0] in
                                    ("tail", "wing", "arm", "fin", "ear", "antenna", "stalk", "upperarm", "forearm")])
    ring = skin[slab & ~limbs] - centre
    if len(ring) > 30:
        x, z = ring @ side, ring @ ahead
        near = np.hypot(x, z) < 0.6
        lo_x, hi_x = np.percentile(x[near], [3, 97])
        lo_z, hi_z = np.percentile(z[near], [3, 97])
        centre = centre + side * (lo_x + hi_x) / 2 + ahead * (lo_z + hi_z) / 2
        half = [(hi_x - lo_x) / 2, (hi_z - lo_z) / 2]
    else:
        half = [0.2, 0.2]
    marks["neck"] = [*centre, *axis, *half]

    # Back: where a rider or a wing pack sits. The top of a long body, the shoulder blades of an upright one.
    hips = joints.get("hips", joints.get("body"))
    long_body = body["kind"] in ("fox", "slug", "bug")
    if long_body:
        spine = (chest + hips) / 2 if body["kind"] != "bug" else (joints["abdomen"] + joints["body"]) / 2
        patch = (np.abs(skin[:, 0]) < 0.06) & (np.abs(skin[:, 2] - spine[2]) < 0.07) & ~on_head & ~limbs
        y = float(np.percentile(skin[patch][:, 1], 90)) if patch.sum() > 10 else spine[1] + 0.2
        marks["back"] = [0.0, y, float(spine[2]), 0, 1, 0]
    else:
        level = float(chest[1]) if "chest" in joints else float(centre[1])
        patch = (np.abs(skin[:, 0]) < 0.07) & (np.abs(skin[:, 1] - level) < 0.05) & ~limbs
        z = float(np.percentile(skin[patch][:, 2], 97)) if patch.sum() > 10 else 0.25
        marks["back"] = [0.0, level, z, 0, 0.35, 0.94]
    return marks, {"skin": skin, "colour": colour}


def draw_faces(path: str, drawn: list[tuple[str, dict, dict]]) -> None:
    import numpy as np
    from PIL import Image, ImageDraw

    size = 230
    sheet = Image.new("RGB", (12 * size, -(-len(drawn) // 12) * size), (120, 130, 140))
    pen = ImageDraw.Draw(sheet)
    for index, (form, marks, seen) in enumerate(drawn):
        left, top = index % 12 * size, index // 12 * size
        order = np.argsort(-seen["skin"][:, 2])
        skin, colour = seen["skin"][order], seen["colour"][order].astype(np.uint8)
        scale = size * 0.8 / max(1.0, 2 * float(np.abs(skin[:, 0]).max()))
        image = np.full((size, size, 3), (120, 130, 140), np.uint8)
        x = (size / 2 - skin[:, 0] * scale).astype(int)
        y = (size * 0.94 - skin[:, 1] * scale * 0.85).astype(int)
        for dx in (0, 1):
            for dy in (0, 1):
                image[np.clip(y + dy, 0, size - 1), np.clip(x + dx, 0, size - 1)] = colour
        sheet.paste(Image.fromarray(image), (left, top))

        def spot(at, rx, ry, line):
            cx, cy = left + size / 2 - at[0] * scale, top + size * 0.94 - at[1] * scale * 0.85
            pen.ellipse((cx - rx * scale, cy - ry * scale * 0.85, cx + rx * scale, cy + ry * scale * 0.85), outline=line, width=2)

        for eye in marks.get("eyes", []):
            spot(eye, eye[6], eye[7], (255, 0, 255))
        spot(marks["mouth"], 0.015, 0.015, (255, 0, 0))
        spot(marks["crown"], 0.03, 0.01, (0, 255, 0))
        neck = marks["neck"]
        spot(neck, neck[6], neck[7] * 0.35, (255, 255, 255))
        pen.text((left + 4, top + 4), form + ("" if "eyes" in marks else "  NO EYES"), fill=(255, 255, 0))
    Path(path).parent.mkdir(parents=True, exist_ok=True)
    sheet.save(path)


# ─── Writing ─────────────────────────────────────────────────────────────────────────


def holds(art: Path, form: str, body: dict, at) -> list[tuple[str, float]]:
    """The bones that carry the skin at this place, heaviest first: marks have to move like the skin there."""
    import numpy as np

    data = json.loads((art / "rigs" / form / "mesh.json").read_text())
    points = np.frombuffer(base64.b64decode(data["positions"]), "<f4").reshape(-1, 3)
    skin = np.frombuffer(base64.b64decode(data["skin"]), "u1").reshape(-1, 8)
    near = np.argsort(((points - np.array(at[:3])) ** 2).sum(axis=1))[:12]
    share: dict[str, float] = {}
    for vertex in near:
        for k in range(4):
            name = body["bones"][skin[vertex, k]][0]
            share[name] = share.get(name, 0) + skin[vertex, 4 + k] / 255 / len(near)
    best = [x for x in sorted(share.items(), key=lambda x: -x[1])[:3] if x[1] > 0.08]
    total = sum(w for _, w in best)
    return [(name, w / total) for name, w in best]


def tears(art: Path, form: str, body: dict) -> dict[str, float]:
    """Bones whose skin is badly shared out (a tail tip that hangs on the head): name -> how far it may turn.
    For every edge of the mesh: the jump in weight times the distance to the joint is how wide it opens per radian.
    A clean joint has about 0.1 of the body's height."""
    import numpy as np

    data = json.loads((art / "rigs" / form / "mesh.json").read_text())
    points = np.frombuffer(base64.b64decode(data["positions"]), "<f4").reshape(-1, 3)
    raw = base64.b64decode(data["tris"])
    tris = np.frombuffer(raw, "<u2" if len(raw) == data["triangles"] * 6 else "<u4").reshape(-1, 3)
    skin = np.frombuffer(base64.b64decode(data["skin"]), "u1").reshape(-1, 8)
    bones = body["bones"]
    held = np.zeros((len(points), len(bones)))
    for k in range(4):
        np.add.at(held, (np.arange(len(points)), skin[:, k].astype(int)), skin[:, 4 + k] / 255)
    for i in range(len(bones) - 1, 0, -1):  # what hangs on a bone goes with it
        if bones[i][1] > 0:
            held[:, bones[i][1] - 1] += held[:, i]
    one, two = np.concatenate([tris[:, [0, 1]], tris[:, [1, 2]], tris[:, [2, 0]]]).T
    middle = (points[one] + points[two]) / 2
    out = {}
    for i, (name, _, cf) in enumerate(bones):
        far = np.linalg.norm(middle - np.array(cf[:3]), axis=1)
        opening = np.sort(np.abs(held[one, i] - held[two, i]) * far)[-12:].mean()
        # The skin of a wing is meant to open wide.
        if opening > (0.6 if name.startswith("wing") else 0.25):
            out[name] = 0.16 / opening
    return out


def outline(art: Path, form: str, body: dict) -> list[tuple[int, list[float]]]:
    """The outermost points of the skin, each with the bone that carries it: enough to know how much room she takes
    from any side and in any pose. Asked from eight sides, a little from above, as pictures of her are taken."""
    import numpy as np

    data = json.loads((art / "rigs" / form / "mesh.json").read_text())
    points = np.frombuffer(base64.b64decode(data["positions"]), "<f4").reshape(-1, 3)
    skin = np.frombuffer(base64.b64decode(data["skin"]), "u1").reshape(-1, 8)
    kept: list[int] = []
    for side in range(8):
        yaw = side * np.pi / 4 + 0.5
        across = np.array([np.cos(yaw), 0, -np.sin(yaw)])
        up = np.array([np.sin(yaw) * -0.2, 0.98, np.cos(yaw) * -0.2])
        for turn in range(8):
            a = turn * np.pi / 4
            best = int(np.argmax(points @ (across * np.cos(a) + up * np.sin(a))))
            if all(np.linalg.norm(points[best] - points[other]) > 0.025 for other in kept):
                kept.append(best)
    return [(int(skin[i, int(np.argmax(skin[i, 4:]))]) + 1, points[i].tolist()) for i in sorted(kept)]


def number(value: float, digits: int = 4) -> str:
    text = f"{float(value):.{digits}f}"
    if digits:
        text = text.rstrip("0").rstrip(".")
    return "0" if text in ("-0", "") else text


def row(values, digits: int = 4) -> str:
    return "{ " + ", ".join(number(x, digits) for x in values) + " }"


HEADER = '''--[[
	Bodies: the uploaded bodies of the pets. Written by tools/bodies.py, do not edit by hand.

	  kind      body type: fox bunny golem blob slug moth bug sprite (Moves picks the movement by it)
	  mesh, light, texture   asset numbers; light = the same body with fewer triangles, same bones
	  bounds    low and high corner of the mesh as it was made: 1 tall, feet at y = 0, face towards -z
	  scale     long or wide bodies are drawn smaller, so every kind has about the same bulk
	  bones     name, number of the parent (0 = none), rest CFrame in the mesh's space: x y z, qx qy qz qw
	  eyes      two of: centre, direction it looks, half width, half height;   lid = colour of the lid
	  holds     for each mark the bones that carry the skin there, with their shares
	  outline   the outermost points of the skin: number of the bone, x y z, and so on
	  stiff     bones whose skin would tear, and the most they may turn (radians)
	  mouth crown neck back   where things are held: neck = centre, axis, half widths; back = point, direction
	  clips     (none here) hand-made animation that takes the place of a computed movement: see README.md
]]

-- stylua: ignore
return {
'''


def text() -> tuple[str, list]:
    art = art_folder()
    if art is None:
        print("no art folder: eyes, mouth, neck and back are estimated in the game", file=sys.stderr)
    out, drawn = [HEADER], []
    for _, _, form in forms():
        body = old_body(form)
        marks, seen = measure(art, form, body) if art else ({}, {})
        drawn.append((form, marks, seen))
        light = f', light = {body["light"]}' if body["light"] else ""
        out.append(f'\t{form} = {{ kind = "{body["kind"]}", mesh = {body["mesh"]}{light}, texture = {body["texture"]},\n')
        out.append(f'\t\tbounds = {row(body["bounds"])}, scale = {number(body["scale"])},\n')
        if "eyes" in marks:
            out.append(f'\t\teyes = {{ {row(marks["eyes"][0], 3)}, {row(marks["eyes"][1], 3)} }}, lid = {row(marks["lid"], 0)},\n')
        if marks:
            out.append("\t\t" + ", ".join(f"{key} = {row(marks[key], 3)}" for key in ("mouth", "crown", "neck", "back")) + ",\n")
        if marks:
            held = {key: holds(art, form, body, marks[key]) for key in ("mouth", "crown", "neck", "back")}
            if "eyes" in marks:
                left, right = (dict(holds(art, form, body, eye)) for eye in marks["eyes"])
                both = {name: (left.get(name, 0) + right.get(name, 0)) / 2 for name in {**left, **right}}
                held["eyes"] = sorted(both.items(), key=lambda x: (-x[1], x[0]))[:3]
            out.append("\t\tholds = { " + ", ".join(
                f"{key} = {{ " + ", ".join(f'"{name}", {number(w, 2)}' for name, w in list_) + " }"
                for key, list_ in sorted(held.items())) + " },\n")
            out.append("\t\toutline = { " + ", ".join(
                f"{bone}, " + ", ".join(number(x, 2) for x in at) for bone, at in outline(art, form, body)) + " },\n")
        stiff = tears(art, form, body) if art else {}
        if stiff:
            out.append("\t\tstiff = { " + ", ".join(f'["{name}"] = {number(value, 2)}' for name, value in stiff.items()) + " },\n")
        out.append("\t\tbones = {\n")
        out += [f'\t\t\t{{ "{name}", {parent}, {", ".join(number(x) for x in cf)} }},\n' for name, parent, cf in body["bones"]]
        out.append("\t\t} },\n")
    out.append("}\n")
    return "".join(out), drawn


def main() -> int:
    parser = argparse.ArgumentParser(description="Write core/client/Critters/Bodies.luau.")
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--faces", help="also draw what was measured into this picture")
    options = parser.parse_args()
    written, drawn = text()
    if options.faces:
        draw_faces(options.faces, drawn)
    if options.check:
        same = OUT.is_file() and OUT.read_text(encoding="utf-8") == written
        print("Bodies.luau is up to date" if same else "Bodies.luau is old: run python tools/bodies.py")
        return 0 if same else 1
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(written, encoding="utf-8", newline="\n")
    print(f"{OUT.relative_to(ROOT)}: {len(drawn)} bodies, {len(written) / 1000:.0f} kB, "
          f"{sum('eyes' in m for _, m, _ in drawn)} with eyes")
    return 0


if __name__ == "__main__":
    sys.exit(main())
