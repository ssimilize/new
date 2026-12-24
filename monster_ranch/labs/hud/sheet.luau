-- Pixels of the kit straight from the painter, without engine or browser. See sheet.py.
--   lune run labs/hud/sheet <out folder> <stuff> [<stuff> ...]
local fs = require("@lune/fs")
local process = require("@lune/process")
local load = require("./load")

local Stuffs, Shape, Painter, Weave = load("Stuffs"), load("Shape"), load("Painter"), load("Weave")
local Forms, Letters = load("Forms"), load("Letters")
local luau = require("@lune/luau")
local function bodies(line: string): any
	return luau.load(fs.readFile("systems/hud/src/shared/Outlines/" .. line .. ".luau"))()
end

local out = process.args[1]
for i = 2, #process.args do
	local stuff = Stuffs.ById[process.args[i]]
	local start = os.clock()
	Weave.get(stuff.weave)
	print(string.format("%s weave %.0f ms", stuff.id, (os.clock() - start) * 1000))
	local things = {
		{ "page", Shape.rect(196, 120, 16, 3), { tone = "page" } },
		{ "bit", Shape.rect(84, 58, 12, 5), { tone = "bit" } },
		{ "tag", Shape.tag(112, 27, 2), { tone = "tag", kind = "tag" } },
		{ "main", Shape.disc(56), { tone = "main", kind = "button" } },
		{ "soft", Shape.disc(46), { tone = "soft", kind = "button" } },
		{ "toggle", Shape.toggle(138, 44), { tone = "main", kind = "button" } },
	}
	local lines = {
		ink = "cindlet",
		jelly = "bubblin",
		clay = "cometkit",
		plush = "budling",
		foil = "brassling",
		paint = "aurowl",
		film = "boolet",
		fluff = "batterfly",
		moon = "dawnling",
	}
	for form, row in bodies(lines[stuff.id]) do
		local body = Forms.monster(row)
		local size = 34 + form * 6
		local shape = Shape.mask(body.cover, body.side, size)
		table.insert(
			things,
			{ "m" .. form, shape, { tone = "bit", kind = "cut", picture = body, sewn = false } }
		)
		if form == 3 then
			table.insert(things, { "chalk", shape, { kind = "cut", chalk = true } })
			table.insert(
				things,
				{ "dim", shape, { tone = "bit", kind = "cut", picture = body, dim = 0.8, sewn = false } }
			)
		end
	end
	local function save(name: string, pixels: buffer, w: number, h: number)
		fs.writeFile(string.format("%s/%s_%s_%dx%d.raw", out, stuff.id, name, w, h), buffer.tostring(pixels))
	end
	save("free", Painter.bead(13, { glow = 1 }, 2))
	save("used", Painter.bead(13, { glow = 0 }, 2))
	save("none", Painter.bead(13, { hollow = true }, 2))
	local ink = stuff.id == "ink"
	save("word", Letters.paint("Mañana 12", 18, stuff.page.thread, stuff.shade, 2, { ink = ink }))
	save("small", Letters.paint("Toon Meadows", 11, stuff.tag.text, stuff.shade, 2, { ink = true }))
	for _, thing in things do
		local look = thing[3]
		look.stuff = stuff
		local began = os.clock()
		local pixels, w, h = Painter.paint(thing[2], look, 2)
		print(string.format("%s %s %d %d %.0f ms", stuff.id, thing[1], w, h, (os.clock() - began) * 1000))
		fs.writeFile(
			string.format("%s/%s_%s_%dx%d.raw", out, stuff.id, thing[1], w, h),
			buffer.tostring(pixels)
		)
	end
end
