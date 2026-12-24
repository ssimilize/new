"""Sheets of the stuffs in a Studio of their own, the real engine.

  python tools/slot.py heavy python labs/stuffsheet/build.py sit [minutes = 20]    in the background: waits for memory, builds
                                            build/labs/stuffsheet.rbxl, opens it, closes it when the time is up or `close` is called
  python labs/stuffsheet/build.py open      the same without the queue; closes only the Studio it opened last time
  python labs/stuffsheet/build.py lease <studio id> [seconds to wait]     the Foundry lease of this Studio, right after opening it
  python labs/stuffsheet/build.py close     closes that Studio and gives the lease back

Core and content of the game with sheet.luau (its header says what it can do), no systems; Edit mode is enough. A change needs `open` again.
"""
import glob
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.join(ROOT, "build", "labs")
PLACE, NOTE = os.path.join(OUT, "stuffsheet.rbxl"), os.path.join(OUT, "stuffsheet.pid")
FOUNDRY = "C:/Users/sim/Documents/foundry"


def lease(*words):
    return subprocess.run(["py", "-m", "foundry", "bridge", "lease", *words], cwd=FOUNDRY).returncode


def build():
    with open(os.path.join(ROOT, "default.project.json"), encoding="utf8") as fh:
        project = json.load(fh)
    tree = project["tree"]
    project["name"] = "stuffsheet"
    tree["ReplicatedStorage"]["Systems"] = {"$className": "Folder"}
    tree["ServerScriptService"] = {}
    tree.pop("ReplicatedFirst", None)
    scripts = tree["StarterPlayer"]["StarterPlayerScripts"]
    for key in list(scripts):
        if key not in ("$className", "$properties", "Core"):
            scripts.pop(key)
    tree["ReplicatedStorage"]["Sheet"] = {"$path": "labs/stuffsheet/sheet.luau"}

    def lift(node):
        for key, value in node.items():
            if key == "$path":
                node[key] = "../../" + value
            elif isinstance(value, dict):
                lift(value)

    lift(tree)
    os.makedirs(OUT, exist_ok=True)
    target = os.path.join(OUT, "stuffsheet.project.json")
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


if __name__ == "__main__":
    what = sys.argv[1]
    if what == "build":
        build()
    elif what == "lease":
        with open(NOTE) as fh:
            pid = fh.read().strip()
        sys.exit(lease("acquire", "--holder", "stuff", "--session", "stuff sheets", "--studio", sys.argv[2], "--studio-pid", pid, "--mode", "edit",
                       "--ttl", "1500", "--reason", "sheets of nine materials, in a Studio of its own", "--wait", sys.argv[3] if len(sys.argv) > 3 else "0"))
    elif what in ("open", "sit"):
        close()
        build()
        exe = max(glob.glob(os.path.expandvars(r"%LOCALAPPDATA%\Roblox\Versions\*\RobloxStudioBeta.exe")), key=os.path.getmtime)
        started = subprocess.Popen(f'"{exe}" -task EditFile -localPlaceFile "{PLACE}"', creationflags=0x8)
        with open(NOTE, "w") as fh:
            fh.write(str(started.pid))
        print("studio", started.pid, flush=True)
        if what == "sit":
            try:
                started.wait(60 * float(sys.argv[2] if len(sys.argv) > 2 else 20))
            except subprocess.TimeoutExpired:
                close()
                lease("release", "--holder", "stuff")
    elif what == "close":
        close()
        lease("release", "--holder", "stuff")
