"""The visitors of one week, each made of the stuff of the land it visits, drawn on nothing by the game's own picture tool.
    python design/wild/page/make/guests.py [week]      -> img/guest_<land>_1.webp and _2.webp
Works in design/wild/page/_work, which goes away at the end. Same rule as content/Calendar.luau."""
import os, shutil, sys
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[4]
PAGE, WORK = ROOT / "design/wild/page", ROOT / "design/wild/page/_work"
sys.path.insert(0, str(ROOT / "tools"))
os.chdir(ROOT)
import shot  # noqa: E402

HOMES = {
    "toon": "budling staticat inklet cometkit", "jelly": "bubblin jellow gulperling tempestray", "clay": "scarabit mudpuff castlet pebblet",
    "plush": "mochibun tinselkit pengling drizzlet", "foil": "lodebug brassling nullkit lanternling", "painted": "silklet mossbun aurowl prismite",
    "film": "batterfly boolet eclipsette wyrmlet", "fluff": "frostfly cindlet yetikit floelet", "moon": "twinklet gravitoad dawnling orbiton"}
STUFF = {"toon": "ink", "painted": "paint"}
LANDS = list(HOMES)


def guests(week, here):
    half = week // 8 + week
    def of(step, home):
        return HOMES[LANDS[(here + 1 + step % 8) % 9]].split()[home - 1]
    return of(week, half % 2 + 1), of(week + 3, (half + 1) % 2 + 3)


def main():
    week = int(sys.argv[1]) if len(sys.argv) > 1 else 2972  # the week that began on 19 December 2026
    home = WORK / "systems/stuffs/src/shared"
    home.mkdir(parents=True, exist_ok=True)
    for name in ("Stuffs.luau", "Form.luau"):
        shutil.copy(ROOT / "labs/stuffs" / name, home)
    text = (ROOT / "scripts/scene.luau").read_text(encoding="utf-8").replace('require("./', 'require("../../../../scripts/')
    old = "\tboot({ systems = {} })\n\tlocal env"
    assert old in text
    (WORK / "scene.luau").write_text(text.replace(old, '\tLoader.mount("design/wild/page/_work/systems")\n' + old), encoding="utf-8", newline="\n")
    run = shot.run
    shot.run = lambda a, *more, **kw: run([{"scripts/scene": "design/wild/page/_work/scene"}.get(x, str(ROOT / "labs/webring/make/render.mjs") if str(x).endswith("render.mjs") else x) for x in a], *more, **kw)
    every = [(land, g, form) for i, land in enumerate(LANDS) for g, form in zip(guests(week, i), (1, 3))]
    rows = ", ".join('{ "%s", "%s", %d }' % (g, STUFF.get(land, land), form) for land, g, form in every)
    made = WORK / "guests.luau"
    made.write_text("""return function(s)
	local C = s.Core.Critters
	local Stuffs = require(game:GetService("ReplicatedStorage").Systems.Stuffs.Stuffs)
	s:Camera(CFrame.lookAt(Vector3.new(0, 4.2, 26), Vector3.new(0, 3, 0)), 24)
	for _, row in { %s } do
		local pet = C.New({ line = row[1], form = row[3], size = 5, still = true, detail = "full" })
		pet:Place(CFrame.Angles(0, math.pi + 0.4, 0))
		s:Step(1.2)
		local on = Stuffs.wear(pet, Stuffs.make(row[1], tostring(row[3]), row[2], false))
		on:Step(0.3)
		s:Step(0.1)
		s:Shot(row[1])
		pet:Destroy()
	end
end
""" % rows, encoding="utf-8", newline="\n")
    sys.argv = ["shot.py", str(made), "--out", str(WORK / "out"), "--strip", "0", "--size", "700x700", "--scale", "1", "--time"]
    if shot.main():
        sys.exit("the picture tool said no")
    for n, (land, g, form) in enumerate(every):
        im = Image.open(WORK / f"out/guests-{n + 1:02}.png").convert("RGBA")
        box = im.getchannel("A").point(lambda a: 255 if a > 90 else 0).getbbox()
        print(land, g, im.size, box)
        im = im.crop(box)
        im.thumbnail((340, 340), Image.LANCZOS)
        im.save(PAGE / f"img/guest_{land}_{n % 2 + 1}.webp", quality=88, method=6)
    shutil.rmtree(WORK)

main()
