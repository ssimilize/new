--!native
--[[
	Behind the Ear: a short bob that is wet: heavy locks that hold together, blunt where they drip. Her right side is tucked behind the
	ear, the left one hangs to the jaw, and at the back two locks have parted from the rest. Made to be worn under the foam of
	`rubberduck`; without it one sees the parting.
	Page: notes/anime_heads.md.
]]
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Tone = require(Build.Tone)

local OWN = 0xB98A5A -- the hair it was drawn in

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, c.hair, 0x4A2A1E, 0.62),
		shade = Tone.mix(w, OWN, c.hair, 0x7E5236, 0.5),
		deep = Tone.mix(w, OWN, c.hair, 0x6A4330, 0.66),
		glint = Tone.glint(w, OWN),
		lines = 1,
	}, { tipFrom = 0.6, tipMuch = 0.8 })
end

return {
	id = "undercut",
	slot = "hair",
	name = "Behind the Ear",
	set = "pawcorps",
	tier = 2,
	channels = { "hair", "tip" },
	line = { front = 0.76, side = 0.16, shade = 0.1 },
	cap = { back = -0.7, lift = 0.05, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		local lock = start(w, hair)
		local HEAD = w.M.head
		Fan.put(w, hair, {
			name = "bob",
			part = { 180, 88 },
			cuts = {
				{ 76, 0.06 },
				{ 108, -0.5 },
				{ 146, -0.8 },
				{ 178, -0.86 },
				{ 210, -0.86 },
				{ 242, -0.84 },
				{ 270, -0.74 },
				{ 294, -0.5 },
			},
			tips = {
				{ 93, -0.2, 6, 0.7 },
				{ 128, -0.84, 6, 0.6 },
				{ 162, -1.02, 4, 0.55 },
				{ 194, -1.06, -3, 0.55 },
				{ 226, -1.06, -5, 0.55 },
				{ 256, -1.02, -6, 0.55 },
				{ 282, -0.92, -7, 0.65 },
			},
			lift = 0.15,
			puff = 0.09,
			step = 0.03,
			rows = 7,
			fade = 5,
			fall = 0.98,
			lining = true,
			shade = hair.shadeOf,
			dark = 0.34,
			lines = 1,
			shine = Tone.glint(w, OWN),
			shineAt = 0.44,
			throw = false,
		})
		-- Two that have parted from the rest: they stand off, and drip.
		for _, one in
			{
				{ 148, V(0.66, -0.62, 1.16), V(0.94, -0.86, 1.3), 0.5 },
				{ 232, V(-0.92, -0.56, 0.98), V(-1.3, -0.74, 1.0), 0.54 },
			}
		do
			lock("wet", { one[4] * 0.5, one[4] * 0.9, one[4], one[4] * 0.6, 0 }, {
				{ one[1], 26, 0.2 },
				{ one[1], -8, 0.26 },
				HEAD + one[2],
				HEAD + one[3],
			}, { bones = 1, hold = 0.6, rings = 8, thick = 0.5, rise = false, stiff = 0.5, heavy = 0.5 })
		end
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		local HEAD = w.M.head
		-- Parted at her right; the wide half lies wet over her brow to the left.
		Fan.put(w, hair, {
			name = "fringe",
			part = { 26, 82 },
			sweep = -8,
			cuts = { { -80, 0.06 }, { -46, 0.42 }, { -16, 0.5 }, { 14, 0.62 }, { 30, 0.76 } },
			tips = {
				{ -64, -0.2, -8, 0.7 },
				{ -31, 0.2, -10, 0.75 },
				{ -2, 0.26, -10, 0.75 },
				{ 22, 0.42, -8, 0.9 },
			},
			lift = 0.18,
			puff = 0.07,
			step = 0.03,
			hug = 0.42,
			rows = 6,
			lines = 1,
			shade = hair.shadeOf,
			dark = 0.28,
			shine = Tone.glint(w, OWN),
			shineAt = 0.46,
		})
		-- Behind the ear: one lock that runs from the parting back over the temple.
		lock("tucked", { 0.3, 0.52, 0.56, 0.44, 0.2, 0 }, {
			{ 28, 70, 0.06 },
			{ 46, 44, 0.16 },
			{ 66, 28, 0.17 },
			{ 88, 18, 0.2 },
			{ 108, -2, 0.22 },
			{ 116, -24, 0.2 },
		}, { bones = 1, hold = 1, rings = 11, thick = 0.4, rise = false })
		-- To the jaw at her left, blunt.
		lock("side", { 0.26, 0.5, 0.52, 0.48, 0.38, 0.1 }, {
			{ -60, 44, 0.1 },
			{ -74, 12, 0.21 },
			{ -77, -14, 0.21 },
			HEAD + V(-1.06, -0.72, -0.34),
			HEAD + V(-0.94, -0.98, -0.42),
		}, { bones = 1, hold = 0.5, rings = 10, thick = 0.42, rise = false, heavy = 0.5 })
	end,
}
