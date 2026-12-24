"""Several players in Studio with one line. How: labs/play/README.md

  python labs/play/play.py                  build and open
  python labs/play/play.py --build          build only
  python labs/play/play.py --lua idle 2 20  the line for execute_luau (Edit): scene, clients, seconds
  python labs/play/play.py --show out.json  the answer as tables
  python labs/play/play.py --close
"""
import glob
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.join(ROOT, "build", "labs")
NOTE = os.path.join(OUT, "play_studio.pid")
PLACE = os.path.join(OUT, "play.rbxl")


def build():
    with open(os.path.join(ROOT, "default.project.json"), encoding="utf8") as fh:
        project = json.load(fh)
    tree = project["tree"]
    project["name"] = "play"
    tree["ReplicatedStorage"]["PlayLab"] = {
        "$className": "Folder",
        "Play": {"$path": "labs/play/Play.luau"},
        "Scenes": {"$path": "labs/play/scenes"},
    }
    tree["ServerScriptService"]["PlayServer"] = {"$path": "labs/play/Server.server.luau"}
    tree["StarterPlayer"]["StarterPlayerScripts"]["PlayClient"] = {"$path": "labs/play/Client.client.luau"}
    tree.setdefault("Workspace", {}).setdefault("$attributes", {})["QA_MemoryProfiles"] = True

    def lift(node):
        if isinstance(node, dict):
            if "$path" in node:
                node["$path"] = "../../" + node["$path"]
            for value in node.values():
                lift(value)

    lift(tree)
    os.makedirs(OUT, exist_ok=True)
    target = os.path.join(OUT, "play.project.json")
    with open(target, "w", encoding="utf8", newline="\n") as fh:
        json.dump(project, fh, indent="\t")
    subprocess.run(["rojo", "build", target, "-o", PLACE], check=True)


def close():
    if not os.path.exists(NOTE):
        return
    with open(NOTE) as fh:
        pid = fh.read().strip()
    name = subprocess.run(["tasklist", "/FI", f"PID eq {pid}", "/FO", "CSV", "/NH"], capture_output=True, text=True).stdout
    if "RobloxStudio" in name:
        subprocess.run(["taskkill", "/PID", pid, "/F"], check=True, capture_output=True)
        print("closed", pid)
    os.remove(NOTE)


def launch():
    exe = max(glob.glob(os.path.expandvars(r"%LOCALAPPDATA%\Roblox\Versions\*\RobloxStudioBeta.exe")), key=os.path.getmtime)
    started = subprocess.Popen(f'"{exe}" -task EditFile -localPlaceFile "{PLACE}"', creationflags=0x8)
    with open(NOTE, "w") as fh:
        fh.write(str(started.pid))
    print("studio", started.pid)


def show(path):
    with open(path, encoding="utf8") as fh:
        text = fh.read()
    data = json.loads(text[text.index("{"):text.rindex("}") + 1])
    print(f"Scene {data['scene']}, {data['seconds']} s, everybody reported: {data['everybody']}\n")
    print("| Client | Character | Can move | fps | Median ms | 95 % | Worst | Over 33 ms | KB/s in | Memory MB | Pets (MB) |")
    print("|---|---|---|---|---|---|---|---|---|---|---|")
    for name, one in sorted(data["clients"].items()):
        t, f, c = one["times"], one["frames"], one.get("critters") or {}
        print(f"| {name} | {t['character']:.1f} s | {t['ready']:.1f} s | {f['fps']} | {f.get('ms', 0):.1f} | {f.get('p95', 0):.1f} | {f.get('worst', 0):.0f} "
              f"| {f.get('over33', 0)} | {one['kbps']:.1f} | {one['memory']['total']:.0f} | {c.get('full', 0)} full, {c.get('light', 0)} light ({c.get('mb', 0):.0f}) |")
    first = next(iter(sorted(data["clients"].items())), None)
    if first:
        print(f"\n| Work of {first[0]} | ms a second | ms each | Peak |\n|---|---|---|---|")
        for row in first[1]["costs"]:
            print(f"| {row['name']} | {row['perSecond']:.1f} | {row['averageMs']:.2f} | {row['peakMs']:.1f} |")
        print("\nMemory by tag:", ", ".join(f"{k} {v}" for k, v in sorted(first[1]["memory"]["tags"].items(), key=lambda x: -x[1])))
    for name, one in sorted(data["clients"].items()):
        for key, value in (one.get("notes") or {}).items() if isinstance(one.get("notes"), dict) else []:
            print(f"{name}: {key} = {value}")
        if one.get("err"):
            print(f"{name} FAILED: {one['err']}")
    traffic = data["server"]["traffic"]
    print("\n| From the server | Kind | A second | Bytes each | B/s |\n|---|---|---|---|---|")
    for row in traffic["rows"][:14]:
        print(f"| {row['name']} | {row['kind']} | {row['count'] / traffic['seconds']:.1f} | {row['bytes'] / row['count']:.0f} | {row['perSecond']:.0f} |")
    print("\n| Server work | ms a second | Longest | Calls a second |\n|---|---|---|---|")
    for row in traffic["work"][:14]:
        print(f"| {row['name']} | {row['ms']:.2f} | {row['peak']:.1f} | {row['calls'] / traffic['seconds']:.1f} |")
    print(f"\nServer memory {data['server']['memory']['total']:.0f} MB")


if __name__ == "__main__":
    word = sys.argv[1] if len(sys.argv) > 1 else ""
    if word == "--lua":
        scene, clients, seconds = (sys.argv[2:] + ["idle", "2", "20"][len(sys.argv) - 2:])[:3]
        print(f'return game:GetService("StudioTestService"):ExecuteMultiplayerTestAsync({clients}, '
              f'{{ play = "{scene}", clients = {clients}, seconds = {seconds} }})')
    elif word == "--show":
        show(sys.argv[2])
    elif word == "--build":
        build()
    else:
        close()
        if word != "--close":
            build()
            launch()
