--!native
-- A silver mane in layers over a dark one, spikes on the crown, one hair that stands off.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Tone = require(Build.Tone)

local OWN = 0xDCDCF8 -- the hair it was drawn in

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, c.hair, 0x1E1A48, 0.6),
		shade = Tone.mix(w, OWN, c.hair, 0x6A66B4, 0.44),
		deep = Tone.mix(w, OWN, c.hair, 0x5A56A4, 0.6),
		light = Tone.glint(w, OWN),
		glint = Tone.glint(w, OWN),
	}, { tipMuch = 0, thick = 0.4 })
end

return {
	id = "wolfcut",
	slot = "hair",
	name = "Silver Wolf Cut",
	tier = 2,
	channels = { "hair", "tip" },
	line = { front = 0.76, side = 0.16, shade = 0.1 },
	cap = { back = -0.5, lift = 0.1, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		local lock = start(w, hair)
		local head = w.M.head
		local dark = Tone.under(w, OWN, 0x363A60)
		local deep = w.Colour.mix(dark, 0x0A0820, 0.5)
		-- The dark hair below, ragged, on the shoulders.
		Fan.put(w, hair, {
			name = "under",
			part = { 180, 60 },
			top = 10,
			cuts = {
				{ 70, -0.7 },
				{ 94, -0.95 },
				{ 116, -1.0 },
				{ 138, -1.08 },
				{ 160, -1.12 },
				{ 180, -1.1 },
				{ 202, -1.12 },
				{ 224, -1.06 },
				{ 246, -1.0 },
				{ 268, -0.95 },
				{ 290, -0.7 },
			},
			tips = {
				{ 80, -1.12, 4, 1.1 },
				{ 104, -1.34, -4, 1.1 },
				{ 128, -1.4, 4, 1.1 },
				{ 150, -1.52, -3, 1.1 },
				{ 171, -1.58, 3, 1.1 },
				{ 190, -1.56, -3, 1.1 },
				{ 213, -1.5, 4, 1.1 },
				{ 234, -1.42, -4, 1.1 },
				{ 256, -1.32, 4, 1.1 },
				{ 280, -1.12, -4, 1.1 },
			},
			lift = 0.14,
			puff = 0.07,
			fall = 0.94,
			lining = true,
			rows = 4,
			across = 4,
			fade = 8,
			colour = dark,
			shade = deep,
			line = deep,
			dark = 0.36,
			lines = 1,
			throw = false,
		})
		for _, one in if w.far then {} else { { 100, -1.36, 1.42 }, { 260, -1.36, 1.42 } } do
			local a = math.rad(one[1])
			local x, z = math.sin(a), -math.cos(a)
			lock("under", { 0.3, 0.42, 0.36, 0 }, {
				{ one[1], -20, 0.14 },
				head + V(x * 1.08, -0.78, z * 1.0 + 0.06),
				head + V(x * 1.18, (one[2] - 0.78) / 2 - 0.1, z * 1.06 + 0.1),
				head + V(x * one[3], one[2], z * 1.1 + 0.12),
			}, { base = dark, tip = dark, bones = 1, rings = 8, hold = 0.4, rise = false })
		end
		-- The silver layers: leaves that lie over each other, the lower ones hang, the upper ones stand off.
		for i, one in
			{
				{ 108, -26, 0.4, -0.24, 1.2 },
				{ 146, -26, 0.24, -0.4, 1.3 },
				{ 182, -30, 0.18, -0.44, 1.35 },
				{ 216, -26, 0.26, -0.38, 1.3 },
				{ 254, -26, 0.4, -0.24, 1.2 },
				{ 94, 0, 0.64, 0.02, 1.2 },
				{ 128, 2, 0.46, -0.16, 1.3 },
				{ 164, 4, 0.26, -0.34, 1.35 },
				{ 200, 4, 0.26, -0.34, 1.35 },
				{ 234, 2, 0.48, -0.16, 1.3 },
				{ 266, 2, 0.64, 0.02, 1.2 },
				{ 110, 28, 0.74, 0.22, 1.2 },
				{ 182, 32, 0.3, -0.24, 1.4 },
				{ 146, 30, 0.42, -0.04, 1.35 },
				{ 218, 32, 0.44, -0.02, 1.35 },
				{ 254, 30, 0.74, 0.24, 1.2 },
			}
		do
			if w.far and i == 3 then
				continue -- between its neighbours nobody misses it from there
			end
			Mane.flick(lock, w, {
				name = "layer",
				turn = one[1],
				high = one[2],
				reach = one[3],
				up = one[4],
				size = one[5] * 0.98,
				lift = 0.2,
				root = 44,
				bones = if i <= 11 then 1 else 0, -- the wind ruffles all but the top ones
				hold = 0.42,
				stiff = 0.7,
				wind = 0.8,
				rings = 7,
				twist = 58 * math.abs(math.sin(math.rad(one[1]))),
			})
		end
		-- The crown: spikes that lean to her right, the last one stands up.
		for i, one in
			{
				{ 90, 58, V(1.24, 1.16, 0.1), 0.62 },
				{ 104, 70, V(0.84, 1.62, 0.16), 0.66 },
				{ 170, 78, V(0.1, 1.98, 0.3), 0.66 },
				{ 256, 68, V(-0.62, 1.66, 0.3), 0.6 },
				{ 180, 56, V(0.24, 1.5, 1.12), 0.64 },
			}
		do
			if w.far and i == 5 then
				continue
			end
			local root = w.Hair.at(one[1], one[2], 0.02) - head
			local way = one[3] - root
			lock("spike", { 0.3, one[4], one[4] * 0.9, one[4] * 0.55, 0 }, {
				head + root,
				head + root + way * 0.3 + V(0, 0.1, 0),
				head + root + way * 0.65 + V(0, 0.09, 0),
				head + one[3],
			}, { bones = 1, rings = 8, thick = 0.4, stiff = 0.9, flat = true, out = V(0, 0.35, -1) })
		end
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		local head = w.M.head
		for s = -1, 1, 2 do
			lock("cheek", { 0.04, 0.4, 0.46, 0.34, 0 }, {
				{ 56 * s, 52, 0.04 },
				{ 68 * s, 22, 0.18 },
				{ 72 * s, -6, 0.2 },
				head + V(1.0 * s, -0.46, -0.4),
				head + V(0.94 * s, -0.86, -0.5),
			}, { bones = 1, hold = 0.5, rings = 10, rise = false })
			Mane.flick(lock, w, {
				turn = 80 * s,
				high = 8,
				reach = 0.46,
				up = -0.02,
				size = 0.95,
				lift = 0.22,
				bones = 0,
				rings = 7,
			})
		end
		Fan.put(w, hair, {
			name = "fringe",
			cuts = {
				{ -76, 0.12 },
				{ -46, 0.44 },
				{ -26, 0.58 },
				{ -8, 0.62 },
				{ 9, 0.6 },
				{ 26, 0.56 },
				{ 46, 0.44 },
				{ 76, 0.12 },
			},
			tips = {
				{ -64, -0.2, -6, 1.1 },
				{ -36, 0.14, -8, 1.15 },
				{ -16, 0.2, -8, 1.15 },
				{ 0, -0.02, -5, 1.15 },
				{ 16, 0.22, 5, 1.15 },
				{ 34, 0.12, 8, 1.15 },
				{ 64, -0.2, 6, 1.1 },
			},
			lift = 0.19,
			puff = 0.08,
			step = 0.03,
			hug = 0.4,
			across = 6,
			rows = 6,
			lines = 1,
			shine = Tone.glint(w, OWN),
			shineAt = 0.6,
			shade = hair.shadeOf,
			dark = 0.26,
		})
		-- One long hair from the crown.
		lock("feeler", { 0.05, 0.14, 0.12, 0.08, 0 }, {
			{ 10, 74, 0.02 },
			head + V(0.02, 1.42, -0.42),
			head + V(-0.3, 1.66, -0.56),
			head + V(-0.72, 1.66, -0.66),
			head + V(-0.98, 1.46, -0.7),
		}, { bones = 1, rings = 10, stiff = 0.4, damp = 0.25 })
	end,
}
