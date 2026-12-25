"""Several players in Studio with one line. How: labs/play/README.md

  python labs/play/play.py                  build from the last commit (the scenes as they are now) and open
  python labs/play/play.py --now            the same with every file as it is now
  python labs/play/play.py --build          build only
  python labs/play/play.py --open           stand in the line of tools/slot.py for the memory a film needs, open what is built when no other
                                            Studio runs, and keep that memory until it is closed (run it in the background)
  python labs/play/play.py --lua idle 2 20  the line for execute_luau (Edit): scene, clients, seconds
  python labs/play/play.py --show out.json  the answer as tables
  python labs/play/play.py --close
"""
import glob
import io
import json
import os
import shutil
import subprocess
import sys
import tarfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.join(ROOT, "build", "labs")
NOTE = os.path.join(OUT, "play_studio.pid")
PLACE = os.path.join(OUT, "play.rbxl")
TREE = os.path.join(OUT, "play_tree")
NEEDS = 7.0  # GB that must be free before it opens; one player in the open world made it 8.2 in the evening of 24 Dec 2026
GROWS = 8.5  # GB the others leave to it
ME = os.environ.get("CLAUDE_CODE_SESSION_ID", "")  # nobody closes the Studio another session opened
KEEP = ("boot", "content", "core", "packages", "scripts", "systems")


def committed():
    """The game as the last commit has it: nobody's half-finished edit is in the test."""
    shutil.rmtree(TREE, ignore_errors=True)
    os.makedirs(TREE)
    blob = subprocess.run(["git", "archive", "--format=tar", "HEAD", "."], cwd=ROOT, capture_output=True, check=True)
    with tarfile.open(fileobj=io.BytesIO(blob.stdout)) as tar:
        tar.extractall(TREE, members=[m for m in tar.getmembers() if m.name.split("/")[0] in KEEP or "/" not in m.name], filter="data")
    subprocess.run(["lune", "run", "scripts/project"], cwd=TREE, check=True)
    if os.path.isfile(os.path.join(TREE, "scripts", "closed.luau")):  # as a published place: without what nobody can reach yet
        # with what opens later: there are scenes and films of it
        subprocess.run(["lune", "run", "scripts/closed", "--", "--out", "--everything"], cwd=TREE, check=True, stdout=subprocess.DEVNULL)
        subprocess.run(["lune", "run", "scripts/project"], cwd=TREE, check=True)
    subprocess.run(["lune", "run", "scripts/kits", "--", "packages/Craft/Index.luau"], cwd=TREE, check=True)
    if "--shelves" in sys.argv:  # what a player is not sent at joining (packages/Shelf); for every build once scene `shelves` has shown it in the engine
        subprocess.run(["lune", "run", "scripts/shelves", "--", "core/server/ShelfIndex.luau"], cwd=TREE, check=True)
    head = subprocess.run(["git", "log", "-1", "--format=%h %s"], cwd=ROOT, capture_output=True, text=True, encoding="utf8").stdout
    print("from", head.strip()[:100])


def build(now):
    source = "../../" if now else "play_tree/"
    if not now:
        committed()
    with open(os.path.join(ROOT if now else TREE, "default.project.json"), encoding="utf8") as fh:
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
                path = node["$path"]
                node["$path"] = ("../../" if path.startswith("labs/play/") else source) + path
            for value in node.values():
                lift(value)

    lift(tree)
    os.makedirs(OUT, exist_ok=True)
    target = os.path.join(OUT, "play.project.json")
    with open(target, "w", encoding="utf8", newline="\n") as fh:
        json.dump(project, fh, indent="\t")
    fresh = PLACE.replace("play.rbxl", "play_new.rbxl")
    subprocess.run(["rojo", "build", target, "-o", fresh], check=True)
    subprocess.run(["lune", "run", "scripts/pack", "--", fresh], cwd=ROOT, check=True)
    os.replace(fresh, PLACE)  # whoever opens it meanwhile gets a whole one


def close():
    if not os.path.exists(NOTE):
        return
    with open(NOTE) as fh:
        pid, owner = (fh.read().split() + [""])[:2]
    if owner and owner != ME and "--force" not in sys.argv:
        sys.exit(f"Studio {pid} belongs to session {owner[:8]}, who is driving: ask with yard msg. (--force closes it all the same.)")
    name = subprocess.run(["tasklist", "/FI", f"PID eq {pid}", "/FO", "CSV", "/NH"], capture_output=True, text=True).stdout
    if "RobloxStudio" in name:
        subprocess.run(["taskkill", "/PID", pid, "/F"], check=True, capture_output=True)
        print("closed", pid)
    os.remove(NOTE)


def launch():
    exe = max(glob.glob(os.path.expandvars(r"%LOCALAPPDATA%\Roblox\Versions\*\RobloxStudioBeta.exe")), key=os.path.getmtime)
    started = subprocess.Popen(f'"{exe}" -task EditFile -localPlaceFile "{PLACE}"', creationflags=0x8)
    with open(NOTE, "w") as fh:
        fh.write(f"{started.pid} {ME}")
    print("studio", started.pid, flush=True)


def studios():
    return subprocess.run(["tasklist", "/FI", "IMAGENAME eq RobloxStudioBeta.exe", "/FO", "CSV", "/NH"], capture_output=True, text=True).stdout.count("RobloxStudioBeta")


def size():
    """GB of the largest Studio: what the others in the line may count as taken."""
    rows = subprocess.run(["tasklist", "/FI", "IMAGENAME eq RobloxStudioBeta.exe", "/FO", "CSV", "/NH"], capture_output=True, text=True).stdout
    kb = [int("".join(c for c in row.split('","')[-1] if c.isdigit()) or 0) for row in rows.splitlines() if "RobloxStudioBeta" in row]
    return max(kb, default=0) / 2**20


def wait_and_open():
    sys.path.insert(0, os.path.join(ROOT, "tools"))
    import slot

    while True:
        while studios():
            time.sleep(5)
        with slot.take("film", needs=NEEDS) as place:
            if studios():
                continue  # another project was faster: back into the line
            k = slot.ctypes.windll.kernel32  # a film may have all cores, only the queue leaves some free
            k.SetProcessAffinityMask(slot.ctypes.c_void_p(k.GetCurrentProcess()), slot.ctypes.c_size_t((1 << os.cpu_count()) - 1))
            launch()
            sys.stdout.flush()
            place.needs, peak = GROWS, 0.0
            time.sleep(20)
            while studios():
                now = size()
                peak = max(peak, now)
                place.tell(peak, now)
                time.sleep(3)
            return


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
    heaps = ", ".join(f"{name} {one['memory'].get('heap', 0):.0f}" for name, one in sorted(data["clients"].items()))
    print(f"\nLua memory in MB: server {data['server']['memory'].get('heap', 0):.0f}, {heaps}")
    weights = first and first[1].get("weights") or []
    if weights:
        print("Taken at the start, MB:", ", ".join(f"{row['name']} {row['kb'] / 1024:.1f}" for row in weights[:24]),
              f"; all {sum(row['kb'] for row in weights) / 1024:.0f}")


if __name__ == "__main__":
    word = sys.argv[1] if len(sys.argv) > 1 else ""
    if word == "--lua":
        scene, clients, seconds = (sys.argv[2:] + ["idle", "2", "20"][len(sys.argv) - 2:])[:3]
        args = f'{{ play = "{scene}", clients = {clients}, seconds = {seconds} }}'
        # one client plays in the open Studio itself, which saves the memory of two more
        start = f"ExecutePlayModeAsync({args})" if clients == "1" else f"ExecuteMultiplayerTestAsync({clients}, {args})"
        print(f'return game:GetService("StudioTestService"):{start}')
    elif word == "--show":
        show(sys.argv[2])
    elif word == "--build":
        build("--now" in sys.argv)
    elif word == "--open":
        close()
        wait_and_open()
    elif word not in ("", "--now", "--close"):
        print(__doc__)
    else:
        close()
        if word != "--close":
            build("--now" in sys.argv)
            launch()
