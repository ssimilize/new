--!native
-- Honey blond in broad flat clumps, combed to one side like slices that lean, and one that stands off the brow.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Tone = require(Build.Tone)

local OWN = 0xF5CF62 -- the hair it was drawn in

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, c.hair, 0x5A2A0C, 0.62),
		shade = function(before)
			return Tone.mix(w, OWN, before, 0xB46A1C, 0.44)
		end,
		deep = function(before)
			return Tone.mix(w, OWN, before, 0xA05A18, 0.58)
		end,
		glint = Tone.glint(w, OWN, 0xFFF0B4),
	}, { stiff = 0.8, tipMuch = 0, thick = 0.4 })
end

return {
	id = "honeyloaf",
	slot = "hair",
	name = "Honey Slice",
	set = "toasted",
	tier = 1,
	channels = { "hair", "tip" },
	-- Honey: slowly, one drop after the other.
	live = require(Live.Dust)({
		spot = "honey",
		sprite = "drop",
		colour = { 0xFFE68A, 0xF0A020 },
		rate = 0.22,
		fast = 1.6,
		awake = 9,
		size = 0.26,
		gravity = 1.7,
		turn = 0,
		life = { 0.7, 1.3 },
		felt = { "gift", "love" },
		throw = 6,
	}),
	line = { front = 0.76, side = 0.16, shade = 0.1 },
	cap = { back = -0.5, lift = 0.12, cell = 0.26, ink = false, ring = 200 },
	back = function(w, hair)
		-- Where it comes loose: all along the lower edge.
		for i = 0, 5 do
			local a = math.rad(100 + i * 32.0)
			w:Spot("honey", "neck", w.M.head + V(math.sin(a) * 1.2, -0.82, -math.cos(a) * 1.2 + 0.1))
		end
		local lock = start(w, hair)
		local dusk = hair.shadeOf(w.colours.hair)
		Fan.put(w, hair, {
			name = "under",
			swing = { from = 0.1, many = 4, stiff = 0.6, wind = 0.6 },
			part = { 180, 88 },
			top = 16,
			colour = function(q, p)
				return if p > 0.32 + 0.05 * math.abs((q * 1.3) % 1 * 2 - 1) then dusk else w.colours.hair
			end,
			cuts = {
				{ 80, -0.5 },
				{ 108, -0.7 },
				{ 138, -0.78 },
				{ 168, -0.8 },
				{ 210, -0.8 },
				{ 234, -0.76 },
				{ 256, -0.68 },
				{ 280, -0.5 },
			},
			tips = {
				{ 96, -0.84, 5, 1 },
				{ 126, -0.98, 5, 1 },
				{ 156, -1.02, 5, 1 },
				{ 190, -1.04, 5, 1 },
				{ 223, -1.0, 5, 1 },
				{ 246, -0.94, 5, 1 },
				{ 270, -0.82, 3, 1 },
			},
			lift = 0.18,
			puff = 0.07,
			step = 0.05,
			fade = 6,
			rows = 5,
			shade = hair.shadeOf,
			lines = 0,
			dark = 0.24,
			throw = false,
		})
		-- Broad slices, all leaning the same way.
		Fan.put(w, hair, {
			name = "over",
			swing = { from = 0.1, many = 4, stiff = 0.6, wind = 0.6 },
			part = { 180, 88 },
			crown = true,
			hug = 0.4,
			cuts = {
				{ 80, -0.06 },
				{ 116, -0.24 },
				{ 156, -0.32 },
				{ 200, -0.32 },
				{ 242, -0.22 },
				{ 280, -0.06 },
			},
			tips = {
				{ 102, -0.52, 6, 0.95 },
				{ 140, -0.64, 7, 0.95 },
				{ 184, -0.68, 7, 0.95 },
				{ 226, -0.62, 6, 0.95 },
				{ 264, -0.48, 4, 0.95 },
			},
			lift = 0.25,
			puff = 0.12,
			step = 0.03,
			fade = 6,
			rows = 8,
			across = 6,
			shade = hair.shadeOf,
			dark = 0.18,
			lines = 0,
			shine = Tone.glint(w, OWN, 0xFFF0B4),
			shineAt = 0.62,
			throw = false,
		})
		for _, one in
			{
				{ 100, -26, 0.32, -0.06, 0.8 },
				{ 260, -26, 0.4, -0.02, 0.8 },
				{ 266, 10, 0.44, 0.04, 0.84 },
			}
		do
			Mane.flick(lock, w, {
				turn = one[1],
				high = one[2],
				reach = one[3],
				up = one[4],
				size = one[5],
				lift = 0.2,
				rings = 8,
				root = 30,
				twist = if one[1] > 98 and one[1] < 262 then -46 else 58,
				lit = if (one[1] > 98 and one[1] < 262) == (one[1] > 180) then 1 else -1,
				fine = 0,
			})
		end
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		local head = w.M.head
		for s = -1, 1, 2 do
			lock("side", { 0.1, 0.42, 0.5, 0.42, 0.28, 0 }, {
				{ 58 * s, 40, 0.06 },
				{ 70 * s, 14, 0.17 },
				{ 74 * s, -8, 0.18 },
				{ 73 * s, -26, 0.14 },
				head + V(0.86 * s, -0.78, -0.52),
			}, { bones = 1, hold = 0.5, rings = 10 })
		end
		Fan.put(w, hair, {
			name = "fringe",
			swing = true,
			sweep = -4,
			crown = true,
			cuts = {
				{ -78, 0.1 },
				{ -48, 0.48 },
				{ -30, 0.6 },
				{ -13, 0.74 },
				{ 14, 0.7 },
				{ 38, 0.52 },
				{ 78, 0.08 },
			},
			tips = {
				{ -62, -0.14, 3, 1.3 },
				{ -38, 0.16, 3, 1.2 },
				{ -21, 0.36, 3, 1.2 },
				{ 2, 0.2, 4, 1.2 },
				{ 27, 0.18, 4, 1.15 },
				{ 58, -0.12, 4, 1.3 },
			},
			lift = 0.21,
			puff = 0.09,
			step = 0.05,
			lines = 0,
			hug = 0.45,
			across = 6,
			rows = 6,
			shade = hair.shadeOf,
			dark = 0.24,
			shine = Tone.glint(w, OWN, 0xFFF0B4),
			shineAt = 0.58,
		})
		-- It stands off: a broad slice from the crown out over the brow, down between the eyes.
		lock("slice", { 0.1, 0.5, 0.7, 0.66, 0.48, 0.27, 0 }, {
			{ 5, 66, 0.2 },
			{ 4, 50, 0.28 },
			{ 3, 34, 0.34 },
			{ 1, 19, 0.31 },
			{ -2, 1, 0.18 },
		}, {
			bones = 1,
			hold = 0.5,
			rings = 11,
			thick = 0.6,
			stiff = 0.9,
			light = Tone.glint(w, OWN, 0xFFF0B4),
		})
	end,
}
