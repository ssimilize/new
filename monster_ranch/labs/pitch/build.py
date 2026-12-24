"""The whole game from the last commit plus the director of the pitch video: python labs/pitch/build.py [name] [path ...] -> build/labs/<name>.rbxl

Paths behind the name are taken as they are in the working tree now. The tree lies in build/labs/pitch_tree. How to film: labs/pitch/README.md
Changed for the film only: a climb with a fixed length takes every world in the same time (one bar of music), and the look of the
floors can be said with the Workspace attribute PitchLooks ("toon,shrine,neon").
"""
import io
import json
import os
import shutil
import subprocess
import sys
import tarfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
TREE = os.path.join(ROOT, "build", "labs", "pitch_tree")
KEEP = ("boot", "content", "core", "packages", "scripts", "systems")

CHANGES = {
    "content/Laws.luau": [
        ("local climbs: { [number]: Climb } = {}", "local EVEN = false\nlocal function even(x: number, top: number): number\n\treturn top * x\nend\nlocal climbs: { [number]: Climb } = {}"),
        ("\tlocal warp = if top > 8 then Laws.WARP / seconds else 0\n\tlocal low", "\tlocal flat = top > 5\n\tlocal warp = if top > 8 and not flat then Laws.WARP / seconds else 0\n\tlocal low"),
        ("\t\tlocal x = warp + (1 - warp) * (1 - (1 - share) ^ (1 / CURVE))", "\t\tlocal x = if flat then share else warp + (1 - warp) * (1 - (1 - share) ^ (1 / CURVE))"),
        ("\treturn plain(x, top, if top > 8 then Laws.WARP / climb.seconds else 0)", "\tif top > 5 then\n\t\treturn even(x, top)\n\tend\n\treturn plain(x, top, if top > 8 then Laws.WARP / climb.seconds else 0)"),
        ("function Laws.look(place: number, day: number?, highest: number?): Worlds.World\n", "function Laws.look(place: number, day: number?, highest: number?): Worlds.World\n\tlocal pitch = workspace:GetAttribute(\"PitchLooks\")\n\tif type(pitch) == \"string\" and pitch ~= \"\" then\n\t\tlocal id = string.split(pitch, \",\")[place]\n\t\tfor _, row in Dreams.All :: any do\n\t\t\tif row.id == id then\n\t\t\t\treturn row\n\t\t\tend\n\t\tend\n\t\treturn (Worlds :: any).ById[id or \"\"] or Worlds.List[Laws.art(place)]\n\tend\n"),
    ],
    # The light can be tried while the place runs: attributes MSun, MShade, MContrast, MColour of Workspace.
    "core/client/Stage/Measure.luau": [
        ("1 - 0.15 * math.clamp", '1 - (workspace:GetAttribute("MShade") or 0.15) * math.clamp'),
        ("look.bright * 0.42,", 'look.bright * (workspace:GetAttribute("MSun") or 0.42),'),
        ("look.contrast + 0.05,", 'look.contrast + (workspace:GetAttribute("MContrast") or 0.05),'),
        ("look.colour + 0.17 * look.rich,", 'look.colour + (workspace:GetAttribute("MColour") or 0.17) * look.rich,'),
    ],
    # How strongly a hero glows can be tried while the place runs: attribute PitchGlow of Workspace.
    "core/client/Hero/Live.luau": [("\treturn last\n", "\treturn last * (Workspace:GetAttribute(\"PitchGlow\") or 1)\n")],
    "systems/seesaw/src/client/init.luau": [("\tlocal handle = {}\n", "\tlocal handle = { Show = mine }\n")],
    "systems/seesaw/src/client/Show.luau": [("local LEARNED = 4", "local LEARNED = 0")],  # no hand that shows how to tap
    "systems/opening/src/shared/Climb.luau": [("local END = 20.75", "local END = 14.75")],
    # The climb of the film is so short that one Fever would run into the next: there is one, over the fourth world.
    "systems/flight/src/shared/Config.luau": [("FULL_CHAIN = 5,", "FULL_CHAIN = 0,"), ("FEVER_SECONDS = 5,", "FEVER_SECONDS = 2,")],
}


def run(command, cwd):
    done = subprocess.run(command, cwd=cwd, capture_output=True, text=True, encoding="utf8", errors="replace")
    if done.returncode:
        sys.exit("failed: " + " ".join(command) + "\n" + done.stdout[-2000:] + done.stderr[-2000:])
    return done.stdout.strip()


def tree(paths):
    if os.path.isdir(TREE):
        shutil.rmtree(TREE)
    os.makedirs(TREE)
    blob = subprocess.run(["git", "archive", "--format=tar", "HEAD", *KEEP, "default.project.json", "rokit.toml"], cwd=ROOT, capture_output=True, check=True)
    with tarfile.open(fileobj=io.BytesIO(blob.stdout)) as tar:
        tar.extractall(TREE, filter="data")
    for path in paths:
        source, target = os.path.join(ROOT, path), os.path.join(TREE, path)
        if os.path.isdir(source):
            shutil.rmtree(target, ignore_errors=True)
            shutil.copytree(source, target)
        else:
            os.makedirs(os.path.dirname(target), exist_ok=True)
            shutil.copy2(source, target)


def main():
    name = sys.argv[1] if len(sys.argv) > 1 else "pitch"
    tree(sys.argv[2:])
    for path, changes in CHANGES.items():
        full = os.path.join(TREE, path)
        with open(full, encoding="utf8", newline="") as fh:
            text = fh.read()
        for old, new in changes:
            if text.count(old) != 1:
                sys.exit(f"{path}: {text.count(old)} times: {old[:70]}")
            text = text.replace(old, new)
        with open(full, "w", encoding="utf8", newline="") as fh:
            fh.write(text)
    print(run(["lune", "run", "scripts/project"], TREE))
    with open(os.path.join(TREE, "default.project.json"), encoding="utf8") as fh:
        project = json.load(fh)
    parts = project["tree"]
    client = parts["StarterPlayer"]["StarterPlayerScripts"]["Systems"]
    client.pop("Opening", None)  # a new player's first minute would cover the picture
    shutil.copytree(os.path.join(HERE, "systems", "pitch"), os.path.join(TREE, "labs", "pitch"))
    shutil.copytree(os.path.join(ROOT, "labs", "film", "systems", "film"), os.path.join(TREE, "labs", "film"))
    client["Pitch"] = {"$path": "labs/pitch/src/client"}
    client["Film"] = {"$path": "labs/film/src/client"}
    parts["ServerScriptService"]["Systems"]["Pitch"] = {"$path": "labs/pitch/src/server"}
    space = parts.setdefault("Workspace", {})
    space.setdefault("$attributes", {})["QA_MemoryProfiles"] = True
    with open(os.path.join(TREE, "pitch.project.json"), "w", encoding="utf8", newline="\n") as fh:
        json.dump(project, fh, indent="\t")
    out = os.path.join(ROOT, "build", "labs", name + ".rbxl")
    print(run(["rojo", "build", "pitch.project.json", "-o", out], TREE))
    print("built", out, f"{os.path.getsize(out) / 1e6:.1f} MB")


if __name__ == "__main__":
    main()
