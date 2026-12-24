--!native
-- A round golden bob with a plait that lies over the head like a crown, the fringe swept to the side.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Braid = require(Build.Braid)
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Tone = require(Build.Tone)

local OWN = 0xF2B82C -- the hair it was drawn in

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, c.hair, 0x6A2A08, 0.66),
		shade = Tone.mix(w, OWN, c.hair, 0xC06A10, 0.5),
		deep = Tone.mix(w, OWN, c.hair, 0xA85408, 0.62),
		light = Tone.glint(w, OWN),
		glint = Tone.glint(w, OWN),
	}, { tipMuch = 0 })
end

return {
	id = "bobbraid",
	slot = "hair",
	name = "Braided Bob",
	tier = 1,
	channels = { "hair", "tip" },
	line = { front = 0.78, side = 0.16, shade = 0.1 },
	cap = { back = -1.08, lift = 0.1, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		local lock = start(w, hair)
		local c = w.colours
		-- Full and round, its ends rolled under.
		local cuts, tips = {}, {}
		for i = 0, 8 do
			cuts[i + 1] = { 70 + i * 27.5, -0.9 }
			if i < 8 then
				tips[i + 1] = { 83.7 + i * 27.5, -1.0, 0, 0.5 }
			end
		end
		Fan.put(w, hair, {
			name = "bob",
			part = { 180, 88 },
			swing = { from = 0.1, many = 5, out = 0.36, stiff = 0.6, wind = 0.6 },
			cuts = cuts,
			tips = tips,
			crown = true,
			lift = 0.38,
			puff = 0.07,
			step = 0,
			hug = 0.9,
			rows = 9,
			across = 4,
			fade = 12,
			shade = hair.shadeOf,
			dark = 0.24,
			lines = 1,
			shine = Tone.glint(w, OWN),
			shineAt = 0.66,
			throw = false,
		})
		-- Flat under the plait, where fringe and bob part: no dark hole beside it.
		for s = -1, 1, 2 do
			lock("under", { 0.4, 0.62, 0.66, 0.5, 0.2 }, {
				{ 34 * s, 74, 0.1 },
				{ 60 * s, 62, 0.16 },
				{ 80 * s, 44, 0.2 },
				{ 92 * s, 24, 0.24 },
				{ 98 * s, 4, 0.24 },
			}, { bones = 0, rings = 7, thick = 0.3 })
		end
		-- The plait: from ear to ear over the crown, half sunk in.
		local path = {}
		for i = -7, 7 do
			local f = math.rad(i * 14.5)
			local way = V(math.sin(f), math.cos(f), 0.02 + 0.5 * (1 - math.cos(f))).Unit
			path[i + 8] = Mane.on(
				w,
				math.deg(math.atan2(way.X, -way.Z)),
				math.deg(math.asin(way.Y)),
				0.13 + 0.24 * math.sin(f) ^ 2
			)
		end
		local shape = Braid.make(w, {
			path = path,
			wide = { 0.26, 0.42, 0.48, 0.5, 0.48, 0.42, 0.26 },
			links = 9,
			colour = w.Colour.mix(c.hair, c.tip, 0.25),
			shade = hair.shadeOf,
			lit = Tone.glint(w, OWN),
			rings = 5,
		})
		w:Put(shape, {
			name = "plait",
			bind = "neck",
			home = "neck",
			finish = hair.finish,
			line = 0.024,
			tones = false,
			far = true,
		})
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		Fan.put(w, hair, {
			name = "fringe",
			part = { -20, 84 }, -- up to the plait and under it: lower, the dark of the cap shows between them
			cuts = { { -86, 0.06 }, { -38, 0.56 }, { -14, 0.6 }, { 10, 0.54 }, { 36, 0.42 }, { 86, 0.04 } },
			tips = {
				{ -66, -0.22, -4, 0.95 },
				{ -28, 0.24, -2, 1.05 },
				{ 2, 0.3, 10, 1.05 },
				{ 26, 0.16, 10, 1.05 },
				{ 64, -0.2, 6, 0.95 },
			},
			lift = 0.18,
			puff = 0.08,
			step = 0.03,
			hug = 0.4,
			sweep = 6,
			close = 0.3,
			across = 8,
			rows = 8,
			lines = 1,
			shine = Tone.glint(w, OWN),
			shineAt = 0.55,
			shade = hair.shadeOf,
			dark = 0.24,
		})
		-- The bob comes forward beside the cheeks and rolls in under them.
		for s = -1, 1, 2 do
			lock("cheek", { 0.04, 0.5, 0.66, 0.62, 0.36, 0 }, {
				{ 58 * s, 54, 0.05 },
				{ 72 * s, 18, 0.28 },
				{ 74 * s, -14, 0.36 },
				w.M.head + V(1.24 * s, -0.66, -0.4),
				w.M.head + V(1.04 * s, -0.98, -0.52),
				w.M.head + V(0.72 * s, -0.96, -0.62),
			}, { bones = 1, hold = 0.6, rings = 11, thick = 0.55, rise = false })
		end
	end,
}
