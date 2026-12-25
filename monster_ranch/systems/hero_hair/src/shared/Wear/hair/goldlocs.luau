--!native
-- Thick round locs from a middle parting, their ends in gold; the upper ones tied up into a knot, golden cuffs on two.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Curl = require(Build.Curl)
local Mane = require(Build.Mane)
local Rope = require(Build.Rope)
local Small = require(Build.Small)
local Tone = require(Build.Tone)

local OWN = 0x4A2A20 -- the hair it was drawn in

local function start(w: any, hair: any): any
	hair.ring = false
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, w.colours.hair, 0x140608, 0.7),
		dusk = 0x2A1010,
		much = 0.5,
		lines = 0,
	})
end

-- One loc over the head and down. turn = where it hangs, low = where it ends, first and top = where it begins.
local function loc(w: any, hair: any, o: any): (any, any)
	local s = if o.turn > 180 or o.turn < 0 then -1 else 1
	local turn = if o.turn > 180 then 360 - o.turn else math.abs(o.turn)
	local first, top = o.first, o.top
	local places = {
		{ first * s, top, 0.11 },
		{ (first * 0.6 + turn * 0.4) * s, top * 0.76 + 5, 0.2 },
		{ (first * 0.25 + turn * 0.75) * s, 38, 0.21 },
		{ turn * s, 12, 0.21 },
		{ turn * s, -12, 0.24 },
	}
	if o.short then
		-- One that ends on the forehead, above the brow.
		places = {
			{ first * s, top, 0.1 },
			{ turn * 0.55 * s, 53, 0.19 },
			{ turn * 0.9 * s, 39, 0.18 },
			{ turn * 1.5 * s, 26, 0.13 },
		}
	end
	local path =
		Rope.over(w, places, { low = o.low, wave = 0.04, seed = turn * 0.31 + s, out = o.out or 0.24 })
	return Rope.put(w, hair, {
		name = "loc",
		kind = "loc",
		path = path,
		wide = { 0.1, 0.15, 0.17, 0.176, 0.172, 0.16 },
		turns = 7,
		rings = 9,
		sides = 6,
		bones = 2,
		hold = 0.45,
		stiff = 0.5,
		damp = 0.45,
		heavy = 0.45,
		rise = false,
		tipFrom = 0.6,
		tipMuch = if o.short then 0 else 1,
		shade = function(before)
			return Tone.mix(w, OWN, before, 0x4A1408, 0.42)
		end,
		lit = Tone.glint(w, OWN, w.Colour.mix(w.colours.hair, 0xC98A60, 0.3)),
		deep = 0.02,
	})
end

-- A golden cuff around a loc.
local function cuff(w: any, chain: any, tube: any, t: number)
	local place, r = tube.at(t)
	local put = Small.on(w, place, w.Hair.pin(chain, 1))
	put.name, put.finish, put.line, put.far = "cuff", "gold", 0.018, false
	w:Spot("gold", chain, place.Position, 1)
	w:Put(
		Small.ring(w, r + 0.02, 0.05, w.colours.metal, { sides = 10, high = 1.7, around = 5, half = true }),
		put
	)
end

-- Three rolled locs on the crown and a golden ring that holds them.
local function knot(w: any, hair: any)
	local middle = Mane.on(w, 180, 58, 0.42)
	local up = (middle - w.M.head).Unit
	local side = V(1, 0, 0)
	local back = side:Cross(up)
	local function loop(
		at: Vector3,
		a: Vector3,
		b: Vector3,
		r: number,
		wide: number,
		from: number,
		much: number
	)
		local path = {}
		for i = 0, 9 do
			local f = math.rad(from + much * i / 9)
			path[i + 1] = at + a * (math.cos(f) * r) + b * (math.sin(f) * r)
		end
		Curl.put(hair, {
			name = "knot",
			away = 1,
			path = path,
			wide = { wide * 0.8, wide, wide, wide * 0.7 },
			sides = 7,
			rings = 12,
			lines = { 0.15 },
			deep = -0.1,
			tipMuch = 0,
			blunt = true,
			glow = Tone.glint(w, OWN, w.Colour.mix(w.colours.hair, 0xC98A60, 0.4)),
		})
	end
	-- One to each side, one over the top.
	loop(middle + side * 0.3 - up * 0.04, side, (back + up * 0.3).Unit, 0.25, 0.19, 150, 340)
	loop(middle - side * 0.3, side, (back - up * 0.2).Unit, 0.25, 0.19, -20, 340)
	loop(middle + up * 0.24 + back * 0.02, (side * 0.9 + back * 0.4).Unit, up, 0.24, 0.18, -30, 250)
	local put = Small.on(
		w,
		CFrame.fromMatrix(middle + up * 0.36 - back * 0.08, up, (side * 0.9 + back * 0.4).Unit),
		"neck"
	)
	put.name, put.finish, put.line = "ring", "gold", 0.022
	w:Put(Small.ring(w, 0.2, 0.05, w.colours.metal, { sides = 14, high = 1.8, around = 5 }), put)
end

return {
	id = "goldlocs",
	slot = "hair",
	name = "Golden Locs",
	tier = 2,
	channels = { "hair", "tip", "metal" },
	-- One cuff after the other catches the light.
	live = require(Live.Glint)({ spot = "gold", every = 2.6, size = 0.6, colour = "metal" }),
	line = { front = 0.62, side = 0.16, shade = 0.12 },
	cap = { back = -0.5, lift = 0.05, cell = 0.24, ink = false, ring = 200 },
	back = function(w, hair)
		start(w, hair)
		for i = 0, 13 do
			loc(w, hair, {
				turn = 87 + i * 14.3,
				low = -1.14 - 0.1 * math.cos(i * 1.7),
				top = 80,
				first = 60 + math.min(i, 13 - i) * 18,
			})
		end
		knot(w, hair)
	end,
	front = function(w, hair)
		start(w, hair)
		for s = -1, 1, 2 do
			local chain, tube = loc(w, hair, { turn = 74 * s, low = -1.12, top = 78, first = 46 })
			if not w.far then
				cuff(w, chain, tube, 0.6)
			end
			loc(w, hair, { turn = 60 * s, low = -1.04, top = 72, first = 24 })
			loc(w, hair, { turn = 47 * s, low = -0.36, top = 66, first = 9, out = 0.1 })
			-- A short one that turns away from the parting and ends over the brow: the forehead is not bare up to the crown.
			if not w.far then
				loc(w, hair, { turn = 17 * s, low = 0.36, top = 68, first = 4, out = 0.1, short = true })
			end
		end
	end,
}
