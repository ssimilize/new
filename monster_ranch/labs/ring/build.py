"""Builds the lab place out of the game's own project: python labs/ring/build.py [--mine staticat] [--wild gravitoad] [--hill 96]
-> build/labs/ring_lab.rbxl; Play opens the ring and the fight begins. The core is a copy with the changes of patch.json.
RING_TREE as for film.py: the game is taken from there.
"""
import argparse
import json
import os
import shutil
import subprocess

HERE = os.path.dirname(os.path.abspath(__file__))
HOME = os.path.dirname(os.path.dirname(HERE))
ROOT = os.environ.get("RING_TREE") or HOME
OUT = os.path.join(HOME, "build", "labs")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--mine", default="staticat")
    ap.add_argument("--wild", default="gravitoad")
    ap.add_argument("--hill", type=float, default=96)
    a = ap.parse_args()
    core = os.path.join(OUT, "ring_core")
    shutil.rmtree(core, ignore_errors=True)
    shutil.copytree(os.path.join(ROOT, "core", "client"), core)
    with open(os.path.join(HERE, "patch.json"), encoding="utf8") as fh:
        changes = json.load(fh)
    for change in changes:
        path = os.path.join(core, os.path.relpath(change["file"], "core/client"))
        with open(path, encoding="utf8") as fh:
            text = fh.read()
        assert change["from"] in text, change["file"] + " has changed: look at labs/ring/patch.json"
        with open(path, "w", encoding="utf8", newline="\n") as fh:
            fh.write(text.replace(change["from"], change["to"]))
    with open(os.path.join(ROOT, "default.project.json"), encoding="utf8") as fh:
        project = json.load(fh)

    def lift(node):
        if isinstance(node, dict):
            if "$path" in node:
                node["$path"] = os.path.join(ROOT, node["$path"]).replace("\\", "/")
            for value in node.values():
                lift(value)

    tree = project["tree"]
    lift(tree)
    project["name"] = "ring_lab"
    lab = os.path.join(HERE, "systems", "ring_lab", "src").replace("\\", "/")
    game = ROOT.replace("\\", "/")
    shared = {"$className": "Folder", "Bodies": {"$path": game + "/systems/bodies/src/shared"}}
    shared["Things"] = {"$path": game + "/systems/things/src/shared"}
    shared["WorldToon"] = {"$path": game + "/systems/world_toon/src/shared"}
    shared["RingLab"] = {"$path": lab + "/shared"}
    tree["ReplicatedStorage"]["Systems"] = shared
    server = {"$className": "Folder", "Bodies": {"$path": game + "/systems/bodies/src/server"}}
    server["Things"] = {"$path": game + "/systems/things/src/server"}
    tree["ServerScriptService"]["Systems"] = server
    scripts = tree["StarterPlayer"]["StarterPlayerScripts"]
    scripts["Core"] = {"$path": core.replace("\\", "/")}
    scripts["Systems"] = {"$className": "Folder", "RingLab": {"$path": lab + "/client"}}
    space = tree.setdefault("Workspace", {})
    space["$attributes"] = {"RingPlay": True, "RingMine": a.mine, "RingWild": a.wild, "RingHill": a.hill}
    tree["Players"] = {"$properties": {"CharacterAutoLoads": False}}
    target = os.path.join(OUT, "ring_lab.project.json")
    with open(target, "w", encoding="utf8", newline="\n") as fh:
        json.dump(project, fh, indent="\t")
    subprocess.run(["rojo", "build", target, "-o", os.path.join(OUT, "ring_lab.rbxl")], check=True)


if __name__ == "__main__":
    main()
