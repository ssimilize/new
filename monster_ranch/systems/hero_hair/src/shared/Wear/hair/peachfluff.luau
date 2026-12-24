--!native
-- A fluffy short bob: peach over cream, every end turned out as if she had just got up.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Tone = require(Build.Tone)

local OWN = 0xFA9A92 -- the hair it was drawn in
local wide = Mane.wide

local function start(w: any, hair: any): any
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, w.colours.hair, 0x8A2A48, 0.55),
		dusk = 0xC04A6A,
		much = 0.3,
		glint = w.Colour.mix(w.colours.hair, 0xFFFFFF, 0.4),
	}, { stiff = 0.8, tipMuch = 0, thick = 0.46 })
end

return {
	id = "peachfluff",
	slot = "hair",
	name = "Just Woke Up",
	set = "streamcat",
	tier = 2,
	channels = { "hair", "tip" },
	line = { front = 0.78, side = 0.2, shade = 0.1 },
	cap = { back = -0.5, lift = 0.12, cell = 0.24, ring = 200 },
	back = function(w, hair)
		local lock = start(w, hair)
		local c = w.colours
		local cream = c.tip
		-- The cream inside: ragged, down to the neck.
		local cuts, tips = {}, {}
		for i = 0, 9 do
			local t = 84 + i * 21.4
			cuts[i + 1] = { t, -0.62 }
			if i < 9 then
				tips[i + 1] = { t + 10.7, -1.02 + 0.07 * (i % 2), if t < 170 then -4 else 4, 1 }
			end
		end
		Fan.put(w, hair, {
			name = "under",
			part = { 180, 88 },
			cuts = cuts,
			tips = tips,
			top = 20,
			lift = 0.2,
			puff = 0.1,
			step = 0.04,
			fade = 6,
			rows = 5,
			colour = cream,
			shade = w.Colour.mix(cream, 0xD08A6A, 0.36),
			line = w.Colour.mix(cream, 0x9A4A3A, 0.6),
			throw = false,
		})
		-- Ends that stand off, cream below, peach above.
		for s = -1, 1, 2 do
			for _, one in
				{
					{ 98, -30, 0.36, 0.02, 0.8, cream },
					{ 126, -36, 0.34, 0.02, 0.8, cream },
					{ 156, -38, 0.3, 0, 0.76, cream },
					{ 110, 4, 0.6, 0.12, 0.96, c.hair },
					{ 116, 32, 0.56, 0.16, 1, c.hair },
					{ 138, 18, 0.5, 0.1, 1, c.hair },
				}
			do
				Mane.flick(lock, w, {
					turn = 180 - s * (180 - one[1]),
					high = one[2],
					reach = one[3],
					up = one[4],
					size = one[5],
					base = one[6],
					tip = one[6],
					lift = if one[6] == cream then 0.14 else 0.24,
				})
			end
		end
		-- The peach over it, cut like petals.
		cuts, tips = {}, {}
		for i = 0, 7 do
			local t = 82 + i * 28
			cuts[i + 1] = { t, -0.02 - 0.1 * math.sin(math.pi * i / 7) }
			if i < 7 then
				tips[i + 1] = { t + 14, -0.42 - 0.12 * ((i + 1) % 2), if t < 170 then -5 else 5, 1.05 }
			end
		end
		Fan.put(w, hair, {
			name = "over",
			part = { 180, 88 },
			cuts = cuts,
			tips = tips,
			lift = 0.26,
			puff = 0.12,
			step = 0.05,
			fade = 6,
			rows = 7,
			shade = hair.shadeOf,
			dark = 0.24,
			throw = false,
		})
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		local head, cream = w.M.head, w.colours.tip
		for s = -1, 1, 2 do
			-- Cream comes out from under the peach.
			lock("side", wide("leaf", 0.84), {
				{ 76 * s, 16, 0.02 },
				{ 78 * s, 4, 0.1 },
				{ 77 * s, -12, 0.16 },
				{ 75 * s, -30, 0.14 },
				head + V(0.84 * s, -0.9, -0.42),
				head + V(0.64 * s, -1.1, -0.56),
			}, { base = cream, tip = cream, bones = 1, hold = 0.5 })
			lock("side", wide("leaf", 0.62), {
				{ 50 * s, 24, 0.02 },
				{ 58 * s, 12, 0.08 },
				{ 66 * s, 2, 0.16 },
				{ 73 * s, -3, 0.26 },
				{ 79 * s, -1, 0.4 },
			}, { base = cream, tip = cream, bones = 0, flat = true })
		end
		Fan.put(w, hair, {
			cuts = { { -92, 0.24 }, { -70, 0.46 }, { -14, 0.7 }, { 7, 0.7 }, { 68, 0.46 }, { 92, 0.24 } },
			tips = {
				{ -80, 0.02, -2, 1.2 },
				{ -57, 0.18, -3, 0.95 },
				{ -4, 0.04, 3, 1.05 },
				{ 55, 0.18, 3, 0.95 },
				{ 80, 0.02, 2, 1.2 },
			},
			fade = 5,
			across = 8,
			lift = 0.2,
			puff = 0.09,
			step = 0.04,
			shade = hair.shadeOf,
			shine = w.Colour.mix(w.colours.hair, 0xFFFFFF, 0.4),
			shineAt = 0.6,
		})
		lock("wisp", { 0.15, 0.2, 0.18, 0.12, 0 }, {
			{ 0, 84, 0.06 },
			head + V(-0.1, 1.42, -0.3),
			head + V(-0.34, 1.62, -0.46),
			head + V(-0.66, 1.62, -0.58),
			head + V(-0.94, 1.42, -0.64),
		}, { lines = {}, stiff = 0.7, rings = 9, thick = 0.6 })
	end,
}
