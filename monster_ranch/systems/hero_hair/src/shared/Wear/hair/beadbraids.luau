--!native
-- Cornrows that run from the forehead over the head, the scalp in fine lines between them, and hang down behind as long thin
-- braids with three bright beads at every end.
local Build = script.Parent.Parent.Parent.Build
local Mane = require(Build.Mane)
local Rope = require(Build.Rope)
local Shell = require(Build.Shell)
local Small = require(Build.Small)
local Tone = require(Build.Tone)

local OWN = 0x2A2432 -- the hair it was drawn in

local LINE = Shell.line({
	-- Above the brows: the scalp is a thin shell of skin and would lie over them.
	{ 0, 0.55 },
	{ 26, 0.53 },
	{ 43, 0.42 },
	{ 54, 0.27 },
	{ 67, 0.14 },
	{ 74, 0.07 },
	{ 82, 0.02 },
	{ 88, -0.1 },
	{ 97, -0.14 },
	{ 112, -0.36 },
	{ 135, -0.66 },
	{ 180, -0.74 },
})
local STEP, MANY = 15.5, 5
local BEADS = { 0x2EC9C0, 0xFF5F7E, 0xFFD23C }

-- A place on row f (degrees away from the middle one): t = 0 at the forehead, 1 behind.
local function row(f: number, t: number): (number, number)
	local much = math.abs(f) / 90
	local start = 60 - 28 * much * much -- degrees forward from the crown: low over the brows, as on the sheet
	local s, k = math.sin(math.rad(f)), math.cos(math.rad(f))
	-- From the forehead to the crown around her, then fanned out behind.
	local a, b, c
	if t < 0.5 then
		local e = math.rad(start * (1 - t * 2))
		a, b, c = s * math.cos(e), k * math.cos(e), -math.sin(e)
	else
		local u = (t - 0.5) * 2
		local turn, high = math.rad(180 - f * 0.86), math.rad(8)
		local x, y, z = math.sin(turn) * math.cos(high), math.sin(high), -math.cos(turn) * math.cos(high)
		-- Along the great circle.
		local dot = math.clamp(s * x + k * y, -0.999, 0.999)
		local w = math.acos(dot)
		local m, n = math.sin((1 - u) * w) / math.sin(w), math.sin(u * w) / math.sin(w)
		a, b, c = s * m + x * n, k * m + y * n, z * n
	end
	return math.deg(math.atan2(a, -c)), math.deg(math.asin(math.clamp(b, -1, 1)))
end

local function look(w: any, hair: any): (any, any)
	hair.ring = false
	local line = Tone.line(w, OWN, w.colours.hair, 0x08060E, 0.62)
	Mane.begin(w, hair, { own = OWN, line = line, dusk = 0x14101E, much = 0.6, lines = 0 })
	return line, w.Colour.mix(w.colours.hair, 0xB8B0D8, 0.52)
end

-- The whole way of one braid: thin and flat at the forehead, over the head, then straight down.
local function way(w: any, i: number): any
	local f = i * STEP
	local places = {}
	for k = 0, 10 do
		local turn, high = row(f, k / 10)
		places[k + 1] = { turn, high, 0.075 * math.min(k / 2, 1) - 0.01 }
	end
	local turn, high = row(f, 1)
	table.insert(places, { turn, high - 13, 0.1 })
	return Rope.over(
		w,
		places,
		{ low = -1.6 + 0.14 * math.abs(i) / MANY, wave = 0.03, seed = i * 1.9, out = 0.03 }
	)
end

-- A piece of it that lies on the head.
local function lying(w: any, hair: any, path: any, wide: any, lit: any)
	local middle = path[math.ceil(#path / 2)]
	Rope.put(w, hair, {
		name = "row",
		kind = "plait",
		path = path,
		wide = wide,
		turns = 3.5,
		rings = 6,
		sides = 5,
		flat = 0.72,
		up = (middle - w.M.head).Unit,
		bump = 0.12,
		lit = lit,
		deep = -0.1,
		lineWide = 0.02,
		ink = 0.02,
		far = false,
		blunt = false,
	})
end

-- The scalp between them: skin halfway between two rows, broad at the forehead, a fine line behind.
local function scalp(w: any, lift: number, o: any)
	local near = w.Head.near
	local function form(a: number, b: number, z: number): number
		return near(a, b, z) - lift
	end
	local strands = {}
	for i = -MANY - 1, MANY do
		local path = {}
		for k = 0, 8 do
			local turn, high = row((i + 0.5) * STEP, k / 8 * 0.94)
			path[k + 1] = { turn, high, lift }
		end
		-- Down over the edge: skin runs from the forehead into every row.
		table.insert(path, 1, { path[1][1], path[1][2] - 10, lift })
		table.insert(
			strands,
			{ path = path, wide = { 0.24, 0.13, 0.07, 0.04, 0.02 }, colour = w.colours.skin }
		)
	end
	o.form, o.line, o.edge, o.thin, o.soft = form, LINE, 0.05, 0.2, 0.6
	Shell.put(w, Shell.make(w, o), {
		name = "scalp",
		ink = o.ink,
		colour = Tone.mix(w, OWN, w.colours.hair, 0x08060E, 0.35),
		strands = strands,
		form = form,
	})
end

return {
	id = "beadbraids",
	slot = "hair",
	name = "Beaded Braids",
	tier = 2,
	channels = { "hair" },
	line = { front = 0.74, side = 0.18, shade = 0 },
	cap = { back = -0.5, lift = 0.02, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		local _, lit = look(w, hair)
		scalp(w, 0.07, { step = 15, back = 18, rows = 5, ink = false })
		for i = -MANY, MANY do
			local whole = way(w, i)
			lying(w, hair, table.move(whole, 6, 11, 1, {}), { 0.1, 0.106, 0.108, 0.108 }, lit)
			local chain, tube = Rope.put(w, hair, {
				name = "braid",
				kind = "plait",
				path = table.move(whole, 10, #whole, 1, {}),
				wide = { 0.1, 0.11, 0.108, 0.104, 0.095 },
				turns = 6.5,
				rings = 11,
				sides = 5,
				bump = 0.16,
				bones = 3,
				hold = 0.2,
				stiff = 0.34,
				damp = 0.36,
				heavy = 0.55,
				rise = false,
				lit = lit,
				deep = 0,
				lineWide = 0.02,
				blunt = false,
			})
			local last = tube.at(1)
			for k, colour in BEADS do
				local put = Small.on(w, last * CFrame.new(0, 0.07 + (k - 1) * 0.2, 0), w.Hair.pin(chain, 3))
				put.name, put.finish, put.line, put.far = "bead", "satin", 0.018, k == 2
				put.tones = false
				w:Put(Small.bead(w, 0.125, colour, { sides = 6, flat = 0.88 }), put)
			end
		end
	end,
	front = function(w, hair)
		local _, lit = look(w, hair)
		scalp(w, 0.085, { step = 12, rows = 5, from = -82, to = 82, top = 76, ink = false })
		for i = -MANY, MANY do
			lying(w, hair, table.move(way(w, i), 1, 6, 1, {}), { 0.05, 0.09, 0.106, 0.108 }, lit)
		end
	end,
}
