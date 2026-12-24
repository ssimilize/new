--!native
-- Pale and ragged: a fringe of points, two of which cross between the eyes, side locks that kick out, a shaggy short back.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Tone = require(Build.Tone)

local OWN = 0xD3B2F2 -- the hair it was drawn in

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, c.hair, 0x2E1050, 0.64),
		shade = function(before)
			return Tone.mix(w, OWN, before, 0x7A4AB4, 0.42)
		end,
		deep = function(before)
			return Tone.mix(w, OWN, before, 0x6A3AA0, 0.56)
		end,
		glint = Tone.glint(w, OWN, 0xF0E2FF),
	}, { stiff = 0.8, tipMuch = 0, thick = 0.44 })
end

return {
	id = "patchlocks",
	slot = "hair",
	name = "Patchwork Locks",
	set = "stitches",
	tier = 2,
	channels = { "hair", "tip" },
	line = { front = 0.76, side = 0.16, shade = 0.1 },
	cap = { back = -0.5, lift = 0.12, cell = 0.26, ink = false, ring = 200 },
	back = function(w, hair)
		local lock = start(w, hair)
		Fan.put(w, hair, {
			name = "under",
			swing = { from = 0.1, many = 4, stiff = 0.6, wind = 0.6 },
			part = { 180, 88 },
			top = 16,
			cuts = {
				{ 74, -0.46 },
				{ 104, -0.66 },
				{ 128, -0.72 },
				{ 154, -0.76 },
				{ 178, -0.78 },
				{ 206, -0.76 },
				{ 232, -0.72 },
				{ 256, -0.66 },
				{ 286, -0.46 },
			},
			tips = {
				{ 90, -0.86, -5, 1.1 },
				{ 114, -0.98, -5, 1.1 },
				{ 139, -1.08, -4, 1.1 },
				{ 164, -1.02, -3, 1.1 },
				{ 194, -1.12, 4, 1.1 },
				{ 220, -1.02, 4, 1.1 },
				{ 245, -1.0, 5, 1.1 },
				{ 270, -0.86, 5, 1.1 },
			},
			lift = 0.16,
			puff = 0.08,
			step = 0.04,
			fade = 6,
			rows = 5,
			shade = hair.shadeOf,
			dark = 0.4,
			throw = false,
		})
		Fan.put(w, hair, {
			name = "over",
			swing = { from = 0.1, many = 4, stiff = 0.6, wind = 0.6 },
			part = { 180, 88 },
			crown = true,
			cuts = {
				{ 74, 0.04 },
				{ 110, -0.14 },
				{ 142, -0.2 },
				{ 172, -0.16 },
				{ 206, -0.22 },
				{ 246, -0.14 },
				{ 286, 0.04 },
			},
			tips = {
				{ 92, -0.42, -6, 1.1 },
				{ 124, -0.62, -6, 1.1 },
				{ 160, -0.52, -4, 1.1 },
				{ 186, -0.66, 4, 1.1 },
				{ 228, -0.56, 6, 1.1 },
				{ 266, -0.42, 6, 1.1 },
			},
			lift = 0.26,
			puff = 0.12,
			step = 0.05,
			fade = 6,
			rows = 8,
			shade = hair.shadeOf,
			dark = 0.26,
			shine = Tone.glint(w, OWN, 0xF0E2FF),
			shineAt = 0.62,
			throw = false,
		})
		for s = -1, 1, 2 do
			for _, one in
				{
					{ 104, -30, 0.4, 0.02, 0.72 },
					{ 134, -36, 0.32, -0.02, 0.72 },
					{ 100, 2, 0.52, 0.1, 0.84 },
					{ 134, 16, 0.4, 0.04, 0.84 },
				}
			do
				Mane.flick(lock, w, {
					turn = 180 - s * (180 - one[1]),
					high = one[2],
					reach = one[3],
					up = one[4],
					size = one[5],
					lift = 0.22,
					rings = 8,
					root = 30,
					twist = if one[1] > 101 then -46 else 58,
					lit = if one[1] > 101 then -s else s,
					fine = 0,
				})
			end
		end
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		local head = w.M.head
		for s = -1, 1, 2 do
			lock("side", { 0.08, 0.4, 0.47, 0.42, 0.28, 0 }, {
				{ 58 * s, 38, 0.06 },
				{ 66 * s, 12, 0.17 },
				{ 68 * s, -14, 0.16 },
				head + V(0.97 * s, -0.6, -0.56),
				head + V(0.8 * s, -1.0, -0.62),
			}, { bones = 1, hold = 0.5, rings = 10, fine = 0 })
			-- It kicks out in front of the ear.
			lock("kick", { 0.16, 0.44, 0.46, 0.34, 0 }, {
				{ 50 * s, 44, 0.1 },
				{ 62 * s, 24, 0.24 },
				{ 68 * s, 8, 0.34 },
				{ 74 * s, -2, 0.48 },
				{ 80 * s, -5, 0.68 },
			}, { bones = 0, flat = true, rings = 9, fine = 0 })
		end
		Fan.put(w, hair, {
			name = "fringe",
			swing = true,
			crown = true,
			cuts = {
				{ -76, 0.14 },
				{ -46, 0.5 },
				{ -32, 0.52 },
				{ -16, 0.72 },
				{ 14, 0.62 },
				{ 29, 0.56 },
				{ 46, 0.46 },
				{ 76, 0.12 },
			},
			tips = {
				{ -61, -0.04, -6, 1.35 },
				{ -40, 0.14, -5, 1.35 },
				{ -23, 0.34, -4, 1.35 },
				{ -4, 0.06, -4, 1.35 },
				{ 20, 0.34, 5, 1.35 },
				{ 38, 0.12, 6, 1.35 },
				{ 62, -0.06, 6, 1.35 },
			},
			lift = 0.21,
			puff = 0.08,
			step = 0.04,
			lines = 0,
			hug = 0.45,
			across = 4,
			rows = 6,
			shade = hair.shadeOf,
			dark = 0.3,
			shine = Tone.glint(w, OWN, 0xF0E2FF),
			shineAt = 0.56,
		})
		-- Two that cross between the eyes.
		lock("cross", { 0.1, 0.3, 0.34, 0.24, 0 }, {
			{ 16, 64, 0.2 },
			{ 10, 46, 0.26 },
			{ 1, 30, 0.26 },
			{ -7, 14, 0.24 },
		}, { bones = 0, rings = 8, thick = 0.34, fine = 0 })
		lock("cross", { 0.12, 0.36, 0.4, 0.28, 0 }, {
			{ -18, 64, 0.26 },
			{ -12, 46, 0.34 },
			{ -2, 28, 0.34 },
			{ 8, 11, 0.3 },
		}, { bones = 0, rings = 9, thick = 0.36, fine = 0 })
	end,
}
