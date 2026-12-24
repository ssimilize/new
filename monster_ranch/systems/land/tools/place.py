"""A place with nothing but the land, for looking at it in Studio while the game around it is still being built.

  python systems/land/tools/place.py           writes build/labs/land.rbxl
  python systems/land/tools/place.py --open    and opens it in a Studio of its own (its process id: build/labs/land_studio.pid)
  python systems/land/tools/place.py --close   closes that Studio, no other

Server: Big, Land, Things. Client: Big, Land. The ground carries when Workspace has the attribute LandReady; then everybody stands.
"""
import glob
import json
import os
import re
import shutil
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
OUT = os.path.join(ROOT, "build", "labs")
NOTE = os.path.join(OUT, "land_studio.pid")
KEEP = {"Big", "Land", "Things"}

STAND = """-- stands everybody on the ground as soon as it carries
local Players = game:GetService("Players")
local Land = game:GetService("ReplicatedStorage").Systems.Land
local began = os.clock()
local function stand(player)
	player:LoadCharacterAsync()
	local x, z = workspace:GetAttribute("StandX") or 12, workspace:GetAttribute("StandZ") or -560
	player.Character:PivotTo(CFrame.new(x, require(Land.Ground).Height(x, z) + 6, z))
end
workspace:GetAttributeChangedSignal("LandReady"):Once(function()
	print(string.format("[land] carries after %.1f s", os.clock() - began))
	Players.PlayerAdded:Connect(stand)
	for _, player in Players:GetPlayers() do
		task.spawn(stand, player)
	end
end)
"""


def close():
    if not os.path.exists(NOTE):
        return
    pid = open(NOTE).read().strip()
    name = subprocess.run(["tasklist", "/FI", f"PID eq {pid}", "/FO", "CSV", "/NH"], capture_output=True, text=True).stdout
    if "RobloxStudio" in name:
        subprocess.run(["taskkill", "/PID", pid, "/F"], check=True, capture_output=True)
        print("closed", pid)
    os.remove(NOTE)


def variants():
    text = open(os.path.join(ROOT, "systems/land/src/shared/Palette.luau"), encoding="utf8").read()
    flat = re.search(r"local FLAT = (\d+)", text)[1]
    out = {}
    for name, body in re.findall(r"^\t(Land\w+) = \{ (.+?) \},$", text, re.M):
        row = dict(re.findall(r'(\w+) = "?(\w+)"?', body))
        props = {"BaseMaterial": row.pop("base"), "StudsPerTile": int(row.pop("StudsPerTile"))}
        for key, value in row.items():
            props[key] = "rbxassetid://" + (flat if value == "FLAT" else value)
        out[name] = {"$className": "MaterialVariant", "$properties": props}
    assert len(out) >= 5, "Palette.Variants has another form now"
    return out


def build():
    project = json.load(open(os.path.join(ROOT, "default.project.json"), encoding="utf8"))
    tree = project["tree"]
    project["name"] = "land"
    core = os.path.join(OUT, "land_core_server")
    shutil.rmtree(core, ignore_errors=True)
    shutil.copytree(os.path.join(ROOT, "core", "server"), core)
    path = os.path.join(core, "Adapters.luau")
    text = open(path, encoding="utf8").read()
    if "adapters.Terrain" not in text:
        text = text.replace("\treturn adapters\nend", "\tadapters.Terrain = workspace.Terrain\n\treturn adapters\nend")
        open(path, "w", encoding="utf8", newline="\n").write(text)
    server = tree["ServerScriptService"]
    server["Core"] = {"$path": "build/labs/land_core_server"}
    content = os.path.join(OUT, "land_content")  # the open world is on in this place, whatever the game itself plays
    shutil.rmtree(content, ignore_errors=True)
    # one monster is enough: the place is 8 MB instead of 72 and opens sooner
    others = [name for name in os.listdir(os.path.join(ROOT, "content", "pets")) if name != "budling"]
    shutil.copytree(os.path.join(ROOT, "content"), content, ignore=lambda path, _: others if os.path.basename(path) == "pets" else [])
    path = os.path.join(content, "Release.luau")
    text = open(path, encoding="utf8").read()
    text, n = re.subn(r'^local Set = "\w+"', 'local Set = "wild"', text, flags=re.M)
    assert n == 1, "content/Release.luau has another form now"
    open(path, "w", encoding="utf8", newline="\n").write(text)
    assert tree["ReplicatedStorage"]["Content"].get("$path") == "content"
    tree["ReplicatedStorage"]["Content"]["$path"] = "build/labs/land_content"
    os.makedirs(os.path.join(OUT, "land_stand"), exist_ok=True)
    open(os.path.join(OUT, "land_stand", "Stand.server.luau"), "w", encoding="utf8", newline="\n").write(STAND)
    server["LandStand"] = {"$path": "build/labs/land_stand"}
    for systems in (server["Systems"], tree["StarterPlayer"]["StarterPlayerScripts"]["Systems"]):
        for name in list(systems):
            if name[0] != "$" and name not in KEEP:
                systems.pop(name)
    tree["Workspace"] = {
        # PlayerScripts.QABridge:Invoke("system", { system = "Land", method = "Ask", args = { 22, "clear" } }) turns the clock for a picture
        "$attributes": {"QA_MemoryProfiles": {"Bool": True}},
        "$properties": {
            "SignalBehavior": "Deferred",
            "StreamingEnabled": True,
            "StreamingMinRadius": 64,
            "StreamingTargetRadius": 1024,
            "StreamOutBehavior": "Opportunistic",
            "ModelStreamingBehavior": "Improved",
            "FallenPartsDestroyHeight": -2000,
        }
    }
    tree["MaterialService"] = variants()
    tree["Players"] = {"$properties": {"CharacterAutoLoads": False, "RespawnTime": 1}}

    def lift(node):
        if isinstance(node, dict):
            if "$path" in node:
                node["$path"] = "../../" + node["$path"]
            for value in node.values():
                lift(value)

    lift(tree)
    target = os.path.join(OUT, "land.project.json")
    json.dump(project, open(target, "w", encoding="utf8", newline="\n"), indent="\t")
    subprocess.run(["rojo", "build", target, "-o", os.path.join(OUT, "land.rbxl")], check=True)


if __name__ == "__main__":
    if "--close" in sys.argv:
        close()
        sys.exit()
    build()
    if "--open" in sys.argv:
        close()
        exe = max(glob.glob(os.path.expandvars(r"%LOCALAPPDATA%\Roblox\Versions\*\RobloxStudioBeta.exe")), key=os.path.getmtime)
        place = os.path.join(OUT, "land.rbxl")
        started = subprocess.Popen(f'"{exe}" -task EditFile -localPlaceFile "{place}"', creationflags=0x8)
        open(NOTE, "w").write(str(started.pid))
        print("studio", started.pid)
