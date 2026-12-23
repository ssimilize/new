"""Builds the lab place out of the game's own project: python labs/critters/build.py -> build/labs/critters.rbxl

Only the systems the lab needs are in it; everything else is the game as it is.
"""

import json
import os
import subprocess

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
UP = "../../"


def main():
    with open(os.path.join(ROOT, "default.project.json"), encoding="utf8") as fh:
        project = json.load(fh)

    def lift(node):
        if isinstance(node, dict):
            if "$path" in node:
                node["$path"] = UP + node["$path"]
            for value in node.values():
                lift(value)

    tree = project["tree"]
    project["name"] = "critters_lab"
    tree["ReplicatedStorage"]["Systems"] = {"$className": "Folder", "Bodies": {"$path": "systems/bodies/src/shared"}}
    tree["ServerScriptService"]["Systems"] = {"$className": "Folder", "Bodies": {"$path": "systems/bodies/src/server"}}
    scripts = tree["StarterPlayer"]["StarterPlayerScripts"]
    scripts["Systems"] = {"$className": "Folder", "Lab": {"$path": "labs/critters/systems/lab/src/client"}}
    # A saved look for see-through pictures: scripts may not set this mode while the game runs.
    tree["ReplicatedStorage"]["SeeThrough"] = {"$className": "SurfaceAppearance", "$properties": {"AlphaMode": "Transparency"}}
    lift(tree)
    target = os.path.join(HERE, "lab.project.json")
    with open(target, "w", encoding="utf8", newline="\n") as fh:
        json.dump(project, fh, indent="\t")
        fh.write("\n")
    out = os.path.join(ROOT, "build", "labs")
    os.makedirs(out, exist_ok=True)
    subprocess.run(["rojo", "build", target, "-o", os.path.join(out, "critters.rbxl")], check=True)


if __name__ == "__main__":
    main()
