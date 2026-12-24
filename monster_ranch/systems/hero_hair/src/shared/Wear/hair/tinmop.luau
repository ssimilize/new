--!native
-- Wound up too far: thick spikes to the sides and up, smooth behind, a parted fringe, one long feeler that nods.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Curl = require(Build.Curl)
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Tone = require(Build.Tone)

local OWN = 0x7C2B19 -- the hair it was drawn in

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, c.hair, 0x1C0606, 0.7),
		shade = Tone.mix(w, OWN, c.hair, 0x3A0C0C, 0.42),
		deep = Tone.mix(w, OWN, c.hair, 0x340A0C, 0.6),
		light = Tone.glint(w, OWN, 0xC97458),
		lines = 0,
	}, { tipMuch = 0, bones = 0, thick = 0.62, stiff = 0.85 })
end

-- One clean band of light around the head, as on polished wood: { from turn, to turn, height in the middle }.
local function band(w: any, lock: any, from: number, to: number, high: number)
	local path = {}
	for i = 0, 6 do
		local t = i / 6
		path[i + 1] = { from + (to - from) * t, high - 9 * (2 * t - 1) ^ 2, 0.25 }
	end
	local bright = Tone.glint(w, OWN, 0xE09C82)
	lock("band", { 0, 0.15, 0.22, 0.24, 0.22, 0.15, 0 }, path, {
		base = bright,
		tip = bright,
		thick = 0.12,
		ink = false,
		light = false,
		calm = 9,
		rings = 14,
	})
end

return {
	id = "tinmop",
	slot = "hair",
	name = "Overwound",
	set = "windup",
	tier = 2,
	channels = { "hair", "tip" },
	-- Wound too tight: the feeler gives off sparks.
	live = require(Live.Dust)({
		spot = "feeler",
		sprite = "spark",
		colour = { 0xFFFFFF, 0xFFD23C },
		rate = 0.3,
		fast = 2.5,
		awake = 16,
		size = 0.26,
		gravity = 0.9,
		speed = { 1, 2.4 },
		life = { 0.35, 0.8 },
		felt = { "star", "gift", "bump" },
		throw = 12,
		glow = 0.8,
	}),
	line = { front = 0.76, side = 0.16, shade = 0.1 },
	cap = { back = -0.6, lift = 0.12, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		local lock = start(w, hair)
		local head = w.M.head
		-- Smooth down to the neck, in few broad points.
		Fan.put(w, hair, {
			name = "over",
			part = { 180, 88 },
			cuts = {
				{ 82, -0.3 },
				{ 112, -0.5 },
				{ 140, -0.62 },
				{ 166, -0.66 },
				{ 194, -0.66 },
				{ 220, -0.62 },
				{ 248, -0.5 },
				{ 278, -0.3 },
			},
			tips = {
				{ 98, -0.76, -4, 1 },
				{ 126, -0.88, -4, 1 },
				{ 153, -0.98, -2, 1 },
				{ 180, -1.04, 0, 1 },
				{ 207, -0.98, 2, 1 },
				{ 234, -0.88, 4, 1 },
				{ 262, -0.76, 4, 1 },
			},
			lift = 0.22,
			puff = 0.07,
			step = 0.03,
			hug = 0.6,
			crown = true,
			throw = false,
			swing = { from = 0, many = 3, stiff = 0.6, wind = 0.6 },
			lines = 0,
			shade = hair.shadeOf,
			dark = 0.24,
		})
		band(w, lock, 142, 218, 45)
		-- A spike: thick at its root, straight out, its light side above. { x, y, z } of root and tip, width, how much it bends up.
		local function spike(s: number, a: Vector3, b: Vector3, size: number, bend: number)
			local from, to = head + V(a.X * s, a.Y, a.Z), head + V(b.X * s, b.Y, b.Z)
			local up = V(0, bend, 0)
			lock("spike", { 0.62 * size, 0.86 * size, 0.88 * size, 0.7 * size, 0.38 * size, 0 }, {
				from,
				from:Lerp(to, 0.34) + up,
				from:Lerp(to, 0.7) + up * 0.9,
				to,
			}, {
				out = V(-0.3 * s, 1, 0), -- its upper half in the light, the lower one in the shade
				flat = true,
				thick = 0.92,
				rings = 9,
				bones = if w.far then 0 else 1,
				hold = 0.4,
				stiff = 0.7,
				rise = false,
				tip = Tone.glint(w, OWN, 0xC97458),
				tipFrom = 0.2,
				tipMuch = 0.5,
			})
		end
		for s = -1, 1, 2 do
			spike(s, V(0.7, 0.78, 0.5), V(1.52, 1.94, 0.92), 0.66, -0.04)
			spike(s, V(0.62, 0.6, 0.5), V(1.9, 1.22, 1.16), 0.72, 0.1)
			spike(s, V(0.7, 0.28, 0.56), V(1.92, 0.42, 1.28), 0.74, 0.16)
			spike(s, V(0.72, 0.0, 0.5), V(1.76, -0.34, 0.98), 0.7, 0.18)
		end
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		local head = w.M.head
		-- Before the ears long points to the jaw, and one that stands off beside them.
		for s = -1, 1, 2 do
			lock("side", { 0.4, 0.62, 0.66, 0.56, 0.34, 0 }, {
				{ 66 * s, 52, 0.08 },
				{ 80 * s, 30, 0.26 },
				{ 86 * s, 6, 0.32 },
				{ 88 * s, -14, 0.36 },
				{ 90 * s, -32, 0.42 },
			}, { rings = 9, bones = if w.far then 0 else 1, hold = 0.4 })
			lock("side", { 0.3, 0.5, 0.54, 0.46, 0.28, 0 }, {
				{ 56 * s, 50, 0.06 },
				{ 66 * s, 26, 0.16 },
				{ 69 * s, 0, 0.18 },
				{ 68 * s, -24, 0.13 },
				head + V(0.86 * s, -0.8, -0.42),
				head + V(0.74 * s, -0.96, -0.5),
			}, { rings = 9 })
		end
		Fan.put(w, hair, {
			name = "fringe",
			cuts = {
				{ -76, 0.14 },
				{ -47, 0.44 },
				{ -31, 0.56 },
				{ -17, 0.62 },
				{ 13, 0.52 },
				{ 30, 0.46 },
				{ 50, 0.42 },
				{ 76, 0.14 },
			},
			tips = {
				{ -60, -0.06, -2, 1.1 },
				{ -40, 0.22, -3, 1.1 },
				{ -25, 0.3, 4, 1.1 },
				{ 2, 0.06, 3, 1.05 },
				{ 21, 0.26, 3, 1.1 },
				{ 38, 0.22, 3, 1.1 },
				{ 60, -0.06, 2, 1.1 },
			},
			across = 6,
			lift = 0.2,
			puff = 0.08,
			step = 0.04,
			lines = 0,
			shade = hair.shadeOf,
			dark = 0.26,
		})
		band(w, lock, 40, -40, 47)
		-- The feeler: out from under the cap, over and down at its end.
		local feeler = Curl.put(hair, {
			name = "feeler",
			path = {
				head + V(-0.68, 0.92, -0.48),
				head + V(-0.84, 1.2, -0.58),
				head + V(-1.1, 1.42, -0.62),
				head + V(-1.44, 1.52, -0.6),
				head + V(-1.76, 1.46, -0.56),
				head + V(-1.96, 1.3, -0.54),
			},
			wide = { 0.07, 0.1, 0.105, 0.095, 0.075, 0.03 },
			sides = 7,
			rings = 14,
			bones = 2,
			stiff = 0.35,
			damp = 0.2,
			heavy = 0.2,
			lines = {},
			tipMuch = 0,
			glow = Tone.glint(w, OWN, 0xD08468),
			rise = false,
		})
		w:Spot("feeler", feeler, head + V(-1.96, 1.3, -0.54))
	end,
}
