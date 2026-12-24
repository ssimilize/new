"""This lab in a Studio of its own.

  python labs/stuffs/studio.py lease <studio id> [seconds to wait]     the Foundry lease of this Studio, right after opening it
  python labs/stuffs/studio.py open          builds build/labs/stuffs_lab.rbxl and opens it; closes only the Studio it opened last time
  python labs/stuffs/studio.py close         closes that Studio and gives the lease back

The modules of this folder are in the place file, so a change needs `open` again (half a minute). In Studio, Edit mode is enough:
  local Lab = require(game.ReplicatedStorage.Lab.lab)   Lab.start()   Lab.show({ { "staticat", 3, "jelly" } })
"""
import glob
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.join(ROOT, "build", "labs")
PLACE = os.path.join(OUT, "stuffs_lab.rbxl")
NOTE = os.path.join(OUT, "stuffs_studio.pid")
FOUNDRY = "C:/Users/sim/Documents/foundry"


def lease(*words):
    return subprocess.run(["py", "-m", "foundry", "bridge", "lease", *words], cwd=FOUNDRY).returncode


def build():
    with open(os.path.join(ROOT, "default.project.json"), encoding="utf8") as fh:
        project = json.load(fh)
    tree = project["tree"]
    project["name"] = "stuffs_lab"
    tree["ReplicatedStorage"]["Systems"] = {"$className": "Folder"}
    tree["ServerScriptService"] = {}
    tree.pop("ReplicatedFirst", None)
    scripts = tree["StarterPlayer"]["StarterPlayerScripts"]
    for key in list(scripts):
        if key not in ("$className", "$properties", "Core"):
            scripts.pop(key)
    # Only the three modules: the folder also holds scenes for the picture tool.
    tree["ReplicatedStorage"]["Lab"] = {"$className": "Folder"} | {name: {"$path": f"labs/stuffs/{name}.luau"} for name in ("Stuffs", "Form", "lab")}

    def lift(node):
        if isinstance(node, dict):
            if "$path" in node:
                node["$path"] = "../../" + node["$path"]
            for value in node.values():
                lift(value)

    lift(tree)
    target = os.path.join(OUT, "stuffs_lab.project.json")
    with open(target, "w", encoding="utf8", newline="\n") as fh:
        json.dump(project, fh, indent="\t")
    subprocess.run(["rojo", "build", target, "-o", PLACE], check=True)


def close():
    if os.path.exists(NOTE):
        with open(NOTE) as fh:
            pid = fh.read().strip()
        name = subprocess.run(["tasklist", "/FI", f"PID eq {pid}", "/FO", "CSV", "/NH"], capture_output=True, text=True).stdout
        if "RobloxStudio" in name:
            subprocess.run(["taskkill", "/PID", pid, "/F"], check=True, capture_output=True)
            print("closed", pid)
        os.remove(NOTE)


def open_studio():
    close()
    build()
    exe = max(glob.glob(os.path.expandvars(r"%LOCALAPPDATA%\Roblox\Versions\*\RobloxStudioBeta.exe")), key=os.path.getmtime)
    started = subprocess.Popen(f'"{exe}" -task EditFile -localPlaceFile "{PLACE}"', creationflags=0x8)
    with open(NOTE, "w") as fh:
        fh.write(str(started.pid))
    print("studio", started.pid)


if __name__ == "__main__":
    what = sys.argv[1]
    if what == "lease":
        sys.exit(lease("acquire", "--holder", "stuffs", "--session", "stuffs lab", "--studio", sys.argv[2],
                       "--studio-pid", open(NOTE).read().strip(), "--mode", "edit", "--ttl", "1500",
                       "--reason", "materials on monsters, in a Studio of its own", "--wait", sys.argv[3] if len(sys.argv) > 3 else "0"))
    elif what == "open":
        open_studio()
    elif what == "close":
        close()
        lease("release", "--holder", "stuffs")
