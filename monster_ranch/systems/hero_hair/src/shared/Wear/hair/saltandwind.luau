--!native
--[[
	Salt and Wind: short, thick and stiff with salt, and all of it blown to one side: the wind has always come from her left, and by now
	the hair believes it. Under a cloth (hat `knottedcloth`) the top lies flat; what counts is the flag at her right.
	Page: notes/anime_heads.md.
]]
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Tone = require(Build.Tone)

local OWN = 0x3FA58E -- the hair it was drawn in

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, c.hair, 0x0F4A4C, 0.62),
		shade = Tone.mix(w, OWN, c.hair, 0x1B6E70, 0.5),
		deep = Tone.mix(w, OWN, c.hair, 0x155A62, 0.66),
		glint = Tone.glint(w, OWN),
		lines = 1,
	}, { tipFrom = 0.5, tipMuch = 1 })
end

return {
	id = "saltandwind",
	slot = "hair",
	name = "Salt and Wind",
	set = "grandvoyage",
	tier = 3,
	channels = { "hair", "tip" },
	line = { front = 0.74, side = 0.16, shade = 0.1 },
	cap = { back = -0.7, lift = 0.05, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		local lock = start(w, hair)
		local HEAD = w.M.head
		-- Close to the head all round, its points already leaning.
		Fan.put(w, hair, {
			name = "nape",
			part = { 180, 88 },
			cuts = {
				{ 68, -0.3 },
				{ 106, -0.62 },
				{ 144, -0.74 },
				{ 182, -0.74 },
				{ 218, -0.68 },
				{ 254, -0.5 },
				{ 292, -0.1 },
			},
			tips = {
				{ 82, -0.66, -10, 0.9 },
				{ 120, -0.88, -12, 0.95 },
				{ 158, -0.98, -13, 0.95 },
				{ 194, -0.98, -13, 0.95 },
				{ 230, -0.88, -12, 0.95 },
				{ 268, -0.6, -10, 0.9 },
			},
			lift = 0.16,
			puff = 0.07,
			step = 0.04,
			rows = 6,
			fade = 6,
			shade = hair.shadeOf,
			dark = 0.3,
			lines = 1,
			throw = false,
		})
		-- The flag: from the back of the head out to her right, one over the other, the highest rises.
		for _, one in
			{
				-- root turn, root height, then where it goes and its point; how wide
				{ 214, 30, V(0.5, 0.5, 1.3), V(1.42, 0.62, 1.0), V(2.02, 0.98, 0.78), 0.82 },
				{ 222, 6, V(0.4, 0.06, 1.36), V(1.4, 0.16, 1.12), V(2.16, 0.42, 0.9), 0.88 },
				{ 226, -16, V(0.36, -0.34, 1.28), V(1.34, -0.3, 1.1), V(2.08, -0.14, 0.94), 0.86 },
				{ 224, -34, V(0.34, -0.68, 1.06), V(1.18, -0.74, 0.98), V(1.8, -0.68, 0.9), 0.76 },
				{ 150, 42, V(1.02, 0.66, 0.74), V(1.5, 0.78, 0.5), V(1.9, 1.24, 0.34), 0.7 },
				{ 128, 8, V(1.3, 0.12, 0.62), V(1.72, 0.12, 0.5), V(2.18, 0.0, 0.42), 0.74 },
				{ 122, -20, V(1.2, -0.46, 0.56), V(1.58, -0.56, 0.5), V(1.96, -0.44, 0.46), 0.68 },
			}
		do
			lock("flag", { one[6] * 0.5, one[6] * 0.86, one[6], one[6] * 0.84, one[6] * 0.46, 0 }, {
				{ one[1], one[2], 0.16 },
				HEAD + one[3],
				HEAD + one[3]:Lerp(one[4], 0.6) + V(0, 0.04, 0.05),
				HEAD + one[4],
				HEAD + one[5],
			}, {
				bones = 1,
				hold = 0.45,
				stiff = 0.6,
				damp = 0.26,
				heavy = 0.2,
				wind = 0.9,
				rings = 12,
				thick = 0.46,
				rise = false,
			})
		end
		-- At her left it lies on the head: two short ones that point backwards.
		for _, one in
			{
				{ 286, 18, V(-1.16, -0.02, 0.5), V(-0.78, 0.1, 1.18) },
				{ 282, -14, V(-1.08, -0.5, 0.44), V(-0.7, -0.52, 1.1) },
			}
		do
			lock("lee", { 0.3, 0.56, 0.58, 0.4, 0 }, {
				{ one[1], one[2], 0.14 },
				HEAD + one[3],
				HEAD + one[3]:Lerp(one[4], 0.6) + V(-0.1, 0, 0.08),
				HEAD + one[4],
			}, { bones = 1, hold = 0.6, rings = 9, thick = 0.42, rise = false })
		end
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		local HEAD = w.M.head
		Fan.put(w, hair, {
			name = "fringe",
			part = { -38, 82 },
			sweep = 10,
			cuts = { { -82, 0.12 }, { -54, 0.46 }, { -26, 0.56 }, { 4, 0.56 }, { 34, 0.46 }, { 76, 0.02 } },
			tips = {
				{ -64, 0.06, 8, 1 },
				{ -34, 0.3, 11, 1.05 },
				{ -4, 0.27, 12, 1.05 },
				{ 28, 0.25, 12, 1.05 },
				{ 66, -0.18, 13, 1 },
			},
			lift = 0.2,
			puff = 0.07,
			step = 0.03,
			hug = 0.42,
			rows = 6,
			lines = 1,
			shade = hair.shadeOf,
			dark = 0.26,
			shine = Tone.glint(w, OWN),
			shineAt = 0.42,
		})
		-- Before her right ear two more join the flag; before the left one a short one goes past the cheek.
		for _, one in
			{
				{ { 60, 36, 0.14 }, V(1.3, 0.26, -0.3), V(1.66, 0.3, -0.12), V(2.02, 0.58, 0.02), 0.62 },
				{ { 72, 4, 0.18 }, V(1.32, -0.24, -0.24), V(1.64, -0.36, -0.1), V(1.98, -0.24, 0.06), 0.58 },
				{
					{ -66, 22, 0.16 },
					V(-1.12, -0.26, -0.44),
					V(-1.02, -0.6, -0.36),
					V(-0.8, -0.86, -0.4),
					0.42,
				},
			}
		do
			lock("side", { one[5] * 0.5, one[5] * 0.9, one[5], one[5] * 0.6, 0 }, {
				one[1],
				HEAD + one[2],
				HEAD + one[2]:Lerp(one[3], 0.6),
				HEAD + one[3],
				HEAD + one[4],
			}, { bones = 1, hold = 0.5, rings = 10, thick = 0.44, rise = false, stiff = 0.55, wind = 0.9 })
		end
	end,
}
