"""The whole game plus a director for films of the pets: python labs/film/build.py [name] -> build/labs/film.rbxl

Without the opening (a new player's first minute would cover the picture). How to film: labs/film/README.md
"""

import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))


def main():
    name = sys.argv[1] if len(sys.argv) > 1 else "film"
    with open(os.path.join(ROOT, "default.project.json"), encoding="utf8") as fh:
        project = json.load(fh)

    def lift(node):
        if isinstance(node, dict):
            if "$path" in node:
                node["$path"] = "../../" + node["$path"]
            for value in node.values():
                lift(value)

    lift(project)
    project["name"] = "film_lab"
    tree = project["tree"]
    scripts = tree["StarterPlayer"]["StarterPlayerScripts"]["Systems"]
    for holder in (tree["ReplicatedStorage"]["Systems"], tree["ServerScriptService"]["Systems"], scripts):
        holder.pop("Opening", None)
    scripts["Film"] = {"$path": "systems/film/src/client"}
    target = os.path.join(HERE, "film.project.json")
    with open(target, "w", encoding="utf8", newline="\n") as fh:
        json.dump(project, fh, indent="\t")
        fh.write("\n")
    out = os.path.join(ROOT, "build", "labs")
    os.makedirs(out, exist_ok=True)
    subprocess.run(["rojo", "build", target, "-o", os.path.join(out, name + ".rbxl")], check=True)


if __name__ == "__main__":
    main()
