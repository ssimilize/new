"""
What lives on her head, in motion, with its particles, bolts and flames: twelve pictures of the real hero (core/client/Hero)
in the film of the effects lane (systems/hero_fx/tools/film.luau): she stands (front, back), flies, dives, pulls out, awakens.

    python systems/hero_hair/tools/live.py <out> <pieces,with,commas> [--colours hair=0x..,tip=0x..] [--sky night] [--wide 420]
                                            [--only stand,back,fly,dive,out,awake,near] [--far] [--fine] [--face eyes=cat,...]
    (several films: + between them)
    ... --times 0.1,0.3,0.6 [--clock 5] [--feel star] [--pose fly] [--eye x,y,z]      one thing, moment by moment
    python systems/hero_hair/tools/live.py hl_blaze hair/blazehair --colours hair=0xFF9A14,tip=0xE22A18 --sky night
"""
import argparse, os, pathlib, re, subprocess, sys

ROOT = pathlib.Path(__file__).resolve().parents[3]
SCENE = """
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local look = P.look("surge")
	local mine = { %(pieces)s }
	local slots = {}
	for _, path in mine do
		slots[string.match(path, "^%%w+")] = true
	end
	for i = #look.pieces, 1, -1 do
		local slot = string.match(look.pieces[i], "^%%w+")
		if slots[slot] or slot == "wings" or slot == "back" or slot == "aura" or slot == "trail" or slot == "awakening" then
			table.remove(look.pieces, i)
		end
	end
	for _, path in mine do
		table.insert(look.pieces, path)
	end
	look.colours = table.clone(look.colours)
	for key, value in { %(colours)s } do
		look.colours[key] = value
	end
	for key, value in { %(face)s } do
		look.face[key] = value
	end
	local only = { %(only)s }
	local function on(name)
		return next(only) == nil or only[name]
	end
	local hero = P.hero(s, { look = look, turn = math.pi, own = %(own)s, far = %(far)s })
	local V3, H = Vector3.new, 4.55
	local at, way, facing = V3(0, 0, 0), V3(0, 0, 0), CFrame.Angles(0, math.pi, 0)
	local eye, lens = V3(0, 0.5, 7), 40
	local lift = 0
	local function go(seconds)
		P.run(s, hero, seconds, function(_, dt)
			at += way * dt
			hero.Lift += (lift - hero.Lift) * (1 - math.exp(-dt * 6))
			hero:Place(CFrame.new(at) * facing)
			local middle = hero:Head().Position + V3(0, 0.45, 0)
			s:Camera(CFrame.lookAt(middle + eye, middle), lens)
		end)
	end
	hero:Pose("stand")
	local times = { %(times)s }
	if #times > 0 then
		eye = V3(%(eye)s)
		if "%(pose)s" ~= "stand" then
			hero.Floor, facing = nil, CFrame.identity
			at, way = V3(0, 300, 0), if "%(pose)s" == "dive" then V3(0, -64, -20) else V3(0, 4, -34)
			hero:Pose("%(pose)s")
		end
		local clock = %(clock)s
		go(math.max(clock, 0.05))
		if "%(feel)s" ~= "" then
			hero:Feel("%(feel)s")
		end
		clock = 0
		for _, t in times do
			go(math.max(t - clock, 0.01))
			clock = t
			s:Shot(string.format("%%.2f", t))
		end
		return
	end
	go(1.2)
	for _, one in { { "stand", V3(-1.6, 0.6, 6.6) }, { "near", V3(1.4, 0.4, 4.4) }, { "back", V3(2.4, 1.2, -6.2) } } do
		if on(one[1]) then
			eye = one[2]
			go(0.3)
			s:Shot(one[1])
			go(0.17)
			s:Shot(one[1])
		end
	end
	hero.Floor = nil
	at, facing = V3(0, 300, 0), CFrame.identity
	if on("fly") then
		hero:Pose("fly")
		way, eye = V3(0, 4, -34), V3(1.5, 3.2, 7.5)
		go(1)
		s:Shot("fly")
		go(0.2)
		s:Shot("fly")
	end
	if on("dive") or on("out") then
		hero:Pose("dive")
		way, eye = V3(0, -64, -20), V3(5.4, 2.4, 5)
		go(0.45)
		s:Shot("dive")
		go(0.7)
		s:Shot("dive")
		hero:Pose("fly")
		way = V3(0, 3, -30)
		go(0.22)
		s:Shot("out")
		go(0.3)
		s:Shot("out")
		if on("late") then
			go(1.05)
			s:Shot("late")
			go(0.1)
			s:Shot("late")
		end
	end
	if on("awake") then
		hero:Pose("power")
		at, way, facing, lift = V3(0, 0, 0), V3(0, 0, 0), CFrame.Angles(0, math.pi, 0), 1
		hero.Floor = 0
		eye = V3(-1.6, 0.9, 7.6)
		go(1.2)
		s:Shot("awake")
		go(0.23)
		s:Shot("awake")
	end
end
"""


def drawn(pieces):
    """The colours a hairstyle was drawn in (preview/looks/style.luau)."""
    text = (ROOT / "systems/hero_hair/preview/looks/style.luau").read_text(encoding="utf8")
    for piece in pieces.split(","):
        found = re.search(r"\b%s = \{([^}]*)\}" % piece.split("/")[-1], text) if piece.startswith("hair/") else None
        if found:
            return dict(re.findall(r"(\w+) = (0x[0-9A-Fa-f]+)", found.group(1)))
    return {}


def main(words):
    a = argparse.ArgumentParser()
    a.add_argument("out")
    a.add_argument("pieces")
    a.add_argument("--colours", default="")
    a.add_argument("--face", default="")
    a.add_argument("--sky", default="day")
    a.add_argument("--wide", default="420")
    a.add_argument("--columns", default="4")
    a.add_argument("--only", default="near,back,fly,dive,out,awake")
    a.add_argument("--fine", action="store_true")
    a.add_argument("--times", default="", help="instead of the usual twelve: a picture at each of these seconds")
    a.add_argument("--clock", default="1", help="so many seconds go by first")
    a.add_argument("--feel", default="", help="then this happens to her (Wear.Mood.FEEL)")
    a.add_argument("--pose", default="stand")
    a.add_argument("--eye", default="-1.6,0.6,6.6")
    a.add_argument("--far", action="store_true")
    o = a.parse_args(words)

    def row(text):
        parts = []
        for word in filter(None, text.split(",")):
            key, value = word.split("=")
            parts.append("%s = %s" % (key, value if value[0].isdigit() else '"%s"' % value))
        return ", ".join(parts)

    scene = SCENE % {
        "pieces": ", ".join('"%s"' % p for p in o.pieces.split(",")),
        "colours": row(o.colours or ",".join("%s=%s" % one for one in drawn(o.pieces).items())),
        "face": row(o.face),
        "only": ", ".join("%s = true" % w for w in filter(None, o.only.split(","))),
        "times": o.times,
        "clock": o.clock,
        "feel": o.feel,
        "pose": o.pose,
        "eye": o.eye,
        "own": "false" if o.far else "true",
        "far": "true" if o.far else "false",
    }
    (ROOT / "build").mkdir(exist_ok=True)
    path = ROOT / "build" / (o.out + ".scene.luau")
    path.write_text(scene, encoding="utf8", newline="\n")
    try:
        env = dict(os.environ, FX_SKY=o.sky, FX_ROUGH="" if o.fine else "1")
        code = subprocess.call(
            ["lune", "run", "systems/hero_fx/tools/film", "../../../build/" + o.out, o.columns, o.wide, o.out], cwd=ROOT, env=env
        )
    finally:
        path.unlink()
    return code


# Several films, one after the other in one slot: a line of words each, "+" between them.
bad, words = 0, []
for word in sys.argv[1:] + ["+"]:
    if word == "+":
        bad = main(words) or bad
        words = []
    else:
        words.append(word)
sys.exit(bad)
