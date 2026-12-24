"""The place of lane body: python labs/body/build.py -> build/labs/body.rbxl

Only the systems one needs to ride (big mount land friends hud and the things of all worlds), from the working tree, plus the driver in
labs/body/lab and the toy meadow (meadow.txt) as more rows of Toon Meadows. Orders for the driver: labs/body/lab/client/init.luau.
Plays the open world whatever content/Release.luau says (wild.py); --plan only writes the project and says what is in it.
"""
import json
import os
import re
import shutil
import subprocess
import sys

import wild

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.join(ROOT, "build", "labs")
KEEP = {"Big", "Mount", "Land", "Friends", "Hud", "Settings", "Hero", "HeroWear", "HeroHair", "HeroFx", "HeroWings"}
PETS = ("staticat",)
SHARED = KEEP | {"Decor"}  # its Kit holds things that lie about in the lands


def main():
    project = wild.project()
    tree = project["tree"]
    # the switch of the open world instead of the shared one: a copy of content without it, and mine beside it
    content = os.path.join(OUT, "body_content")
    shutil.rmtree(content, ignore_errors=True)
    os.makedirs(content)
    for name in os.listdir(os.path.join(ROOT, "content")):
        source, to = os.path.join(ROOT, "content", name), os.path.join(content, name)
        if name == "pets":  # 64 MB of bodies, twice in play: only those one rides here
            for line in PETS:
                shutil.copytree(os.path.join(source, line), os.path.join(to, line))
        elif os.path.isdir(source):
            shutil.copytree(source, to)
        else:
            shutil.copy(source, to)
    shutil.copy(os.path.join(OUT, "Release.luau"), content)
    assert tree["ReplicatedStorage"]["Content"]["$path"] == "content"
    tree["ReplicatedStorage"]["Content"]["$path"] = "build/labs/body_content"
    project["name"] = "body"
    sides = [tree["ReplicatedStorage"]["Systems"], tree["ServerScriptService"]["Systems"], tree["StarterPlayer"]["StarterPlayerScripts"]["Systems"]]
    for side in sides:
        for name in list(side):
            keep = SHARED if side is sides[0] else KEEP
            if not name.startswith("$") and name not in keep and not (name.startswith("World") and name != "Worlds"):
                side.pop(name)
    land = os.path.join(OUT, "body_land")
    shutil.rmtree(land, ignore_errors=True)
    shutil.copytree(os.path.join(ROOT, "systems", "land", "src", "shared"), land)
    path = os.path.join(land, "Rows", "toon.luau")
    with open(path, encoding="utf8") as fh:
        rows = fh.read().rstrip()
    with open(os.path.join(HERE, "meadow.txt"), encoding="utf8") as fh:
        more = "\n".join(line for line in fh.read().split("\n") if line and not line.startswith("--"))
    with open(os.path.join(HERE, "lab", "shared", "Where.luau"), encoding="utf8") as fh:
        dx, dz = map(int, re.search(r"x = (-?\d+), z = (-?\d+)", fh.read()).groups())
    more = re.sub(r"(?<= )(-?\d+),(-?\d+)(?=[ \n]|$)", lambda m: f"{int(m[1]) + dx},{int(m[2]) + dz}", more)
    assert rows.endswith("]]")
    with open(path, "w", encoding="utf8", newline="\n") as fh:
        fh.write(rows[:-2] + "\n" + more + "\n]]\n")
    sides[0]["Land"] = {"$path": "build/labs/body_land"}
    sides[0]["Lab"] = {"$path": "labs/body/lab/shared"}
    sides[1]["Lab"] = {"$path": "labs/body/lab/server"}
    sides[2]["Lab"] = {"$path": "labs/body/lab/client"}

    def lift(node):
        if isinstance(node, dict):
            if "$path" in node:
                node["$path"] = "../../" + node["$path"]
            for value in node.values():
                lift(value)

    # the bridge that lets a session read costs and ask systems (core/client/QABridge)
    tree["Workspace"].setdefault("$properties", {})["Attributes"] = {"QA_MemoryProfiles": {"Bool": True}}
    lift(tree)
    os.makedirs(OUT, exist_ok=True)
    target = os.path.join(OUT, "body.project.json")
    with open(target, "w", encoding="utf8", newline="\n") as fh:
        json.dump(project, fh, indent="\t")
    print([sorted(name for name in side if name[0] != "$") for side in sides], tree["Workspace"].get("$properties"))
    if "--plan" in sys.argv:
        return
    subprocess.run(["rojo", "build", target, "-o", os.path.join(OUT, "body.rbxl")], check=True)


if __name__ == "__main__":
    main()
