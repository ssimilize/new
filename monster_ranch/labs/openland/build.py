"""Builds the places of this lab: python labs/openland/build.py bare|full [name] [--size 4096] [--mode slice|fast|saved]

bare  terrain only, for the ground, the flight and the change of a region
full  the core of the game, its pets and the things of three worlds on the same ground
Out: build/labs/openland_<name>.rbxl
"""
import argparse
import json
import os
import shutil
import subprocess

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.join(ROOT, "build", "labs")
WORLDS = {"WorldToon": "world_toon", "WorldPlush": "world_plush", "WorldClay": "world_clay"}


def variant(base, **maps):
    props = {"BaseMaterial": base, "StudsPerTile": maps.pop("studs", 10)}
    props.update({key: "rbxassetid://%d" % value for key, value in maps.items()})
    return {"$className": "MaterialVariant", "$properties": props}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("kind", choices=["bare", "full"])
    ap.add_argument("name", nargs="?")
    ap.add_argument("--size", type=int, default=2048)
    ap.add_argument("--mode", default="slice")
    a = ap.parse_args()
    name = a.name or a.kind
    with open(os.path.join(ROOT, "default.project.json"), encoding="utf8") as fh:
        project = json.load(fh)
    tree = project["tree"]
    project["name"] = "openland_" + name
    scripts = tree["StarterPlayer"]["StarterPlayerScripts"]
    lab = {"$path": "labs/openland/shared"}
    if a.kind == "bare":
        tree["ReplicatedStorage"] = {"OpenLand": lab}
        tree["ServerScriptService"] = {}
        tree.pop("ReplicatedFirst", None)
        for key in list(scripts):
            scripts.pop(key)
    else:
        critters = os.path.join(OUT, "openland_core")
        shutil.rmtree(critters, ignore_errors=True)
        shutil.copytree(os.path.join(ROOT, "core", "client"), critters)
        path = os.path.join(critters, "Critters", "init.luau")
        with open(path, encoding="utf8") as fh:
            text = fh.read()
        assert "local LIGHT = { 6, 10, 12 }" in text
        with open(path, "w", encoding="utf8", newline="\n") as fh:
            fh.write(text.replace("local LIGHT = { 6, 10, 12 }", "local LIGHT = { 22, 22, 22 }"))
        tree["ReplicatedStorage"]["OpenLand"] = lab
        shared = {"$className": "Folder", "Bodies": {"$path": "systems/bodies/src/shared"}, "Things": {"$path": "systems/things/src/shared"}}
        for key, folder in WORLDS.items():
            shared[key] = {"$path": f"systems/{folder}/src/shared"}
        tree["ReplicatedStorage"]["Systems"] = shared
        tree["ServerScriptService"]["Systems"] = {"$className": "Folder", "Bodies": {"$path": "systems/bodies/src/server"}, "Things": {"$path": "systems/things/src/server"}}
        scripts["Core"] = {"$path": "build/labs/openland_core"}
        scripts["Systems"] = {"$className": "Folder", "OpenLand": {"$path": "labs/openland/systems/openland/src/client"}}
    tree["ServerScriptService"]["OpenLand"] = {"$path": "labs/openland/server"}
    scripts["OpenLand"] = {"$path": "labs/openland/client"}
    tree["Workspace"] = {
        "$properties": {
            "SignalBehavior": "Deferred",
            "StreamingEnabled": True,
            "StreamingMinRadius": 64,
            "StreamingTargetRadius": 1024,
            "StreamOutBehavior": "Opportunistic",
            "StreamingIntegrityMode": "PauseOutsideLoadedArea",
            "ModelStreamingBehavior": "Improved",
            "FallenPartsDestroyHeight": -2000,
        },
        "$attributes": {"OL_Size": a.size, "OL_Mode": a.mode, "OL_Seed": 7},
    }
    # Roblox's own maps, no upload. Without a ColorMap the ground has exactly the colour of its slot, like SmoothPlastic.
    flat = {"RoughnessMap": 9873282563, "studs": 6}
    tree["MaterialService"] = {
        "OL_Flat": variant("Grass", **flat),
        "OL_FlatRock": variant("Rock", **flat),
        "OL_FlatGround": variant("Ground", **flat),
        "OL_FlatSand": variant("Sand", **flat),
        "OL_Felt": variant("Snow", NormalMap=14108663154, RoughnessMap=14108663726, studs=18),
        "OL_Clay": variant("Sandstone", NormalMap=14108671870, RoughnessMap=14108672378, studs=40),
    }
    tree["Players"] = {"$properties": {"CharacterAutoLoads": False, "RespawnTime": 1}}

    def lift(node):
        if isinstance(node, dict):
            if "$path" in node:
                node["$path"] = "../../" + node["$path"]
            for value in node.values():
                lift(value)

    lift(tree)
    os.makedirs(OUT, exist_ok=True)
    target = os.path.join(OUT, f"openland_{name}.project.json")
    with open(target, "w", encoding="utf8", newline="\n") as fh:
        json.dump(project, fh, indent="\t")
    subprocess.run(["rojo", "build", target, "-o", os.path.join(OUT, f"openland_{name}.rbxl")], check=True)


if __name__ == "__main__":
    main()
