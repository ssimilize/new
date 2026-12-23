--!native
-- Short, messy and dark, slept in: parted over her left eye, every end flicks outwards and burns violet.
local Mane = require(script.Parent.Parent.Parent.Build.Mane)
local wide = Mane.wide

local function start(w: any, hair: any): any
	local dark, tip = w.colours.hair, w.colours.tip
	hair.line = w.Colour.mix(dark, tip, 0.16)
	-- No ring of light: strokes of violet, as if a lamp stood behind her.
	Mane.glints(hair, w.Colour.mix(dark, tip, 0.72), {
		{ 5, { -12, 62 }, { 8, 53 }, { 27, 41 } },
		{ 4.5, { 24, 60 }, { 42, 48 }, { 54, 36 } },
		{ 3, { 38, 63 }, { 56, 53 }, { 66, 43 } },
		{ 4, { -36, 60 }, { -50, 48 }, { -58, 36 } },
		{ 4, { 84, 58 }, { 96, 44 }, { 101, 30 } },
		{ 4, { -86, 56 }, { -98, 42 }, { -103, 28 } },
		{ 5, { 134, 58 }, { 144, 42 }, { 146, 28 } },
		{ 5, { 196, 60 }, { 202, 44 }, { 203, 28 } },
		{ 4, { 228, 52 }, { 236, 38 }, { 238, 26 } },
	})
	Mane.strand(hair, function(colour)
		return w.Colour.mix(colour, tip, 0.55)
	end)
	return Mane.set(hair, { stiff = 0.75, tipFrom = 0.36, thick = 0.5 })
end

-- What lies lower has more of the violet.
local function low(w: any, much: number): number
	return w.Colour.mix(w.colours.hair, w.colours.tip, much)
end

return {
	id = "catnap",
	slot = "hair",
	name = "Catnap",
	set = "shadowking",
	tier = 2,
	channels = { "hair", "tip" },
	line = { front = 0.72, side = 0.3, shade = 0.34 },
	cap = { back = -0.5, lift = 0.1, cell = 0.24, ink = false, ring = 200 },
	back = function(w, hair)
		local lock = start(w, hair)
		-- The nape: short points in the neck.
		Mane.row(lock, "nape", {
			turns = { 116, 144, 172, 200, 228, 250 },
			wide = wide("broad", 0.92),
			path = function(t, i)
				local more = if i % 2 == 0 then 6 else 0
				return {
					{ t, 0, 0.04 },
					{ t + 1, -26, 0.14 },
					{ t + 5, -46, 0.24 },
					{ t + 12, -56 - more, 0.4 },
					{ t + 18, -58 - more, 0.66 },
				}
			end,
			options = { dark = 0.35, rings = 8, bones = 0, tipFrom = 0.3, base = low(w, 0.2) },
		})
		-- Over it a row that flicks up at the ends.
		Mane.row(lock, "back", {
			turns = { 112, 136, 160, 184, 208, 232, 254 },
			wide = function(_, i)
				return wide("leaf", if i % 2 == 0 then 1.05 else 0.9)
			end,
			path = function(t, i)
				local low = if i % 2 == 0 then -8 else 2
				local s = if t > 180 then -1 else 1
				return {
					{ 180 + (t - 180) * 0.86, 44, 0.08 },
					{ t, 24, 0.26 },
					{ t - s * 2, 4 + low * 0.4, 0.34 },
					{ t - s * 6, -16 + low, 0.42 },
					{ t - s * 11, -24 + low, 0.62 },
					{ t - s * 15, -24 + low, 0.86 },
				}
			end,
			options = function(_, i)
				return {
					lines = { if i % 2 == 0 then 0.25 else -0.25 },
					base = low(w, 0.1),
					tipFrom = 0.4,
					rise = false,
				}
			end,
		})
		-- The crown: from the whorl in all directions, close to the head.
		Mane.row(lock, "crown", {
			turns = { 92, 124, 156, 190, 224, 262 },
			wide = function(_, i)
				return wide("broad", if i % 2 == 0 then 1.22 else 1.08)
			end,
			path = function(t, i)
				local low = if i % 2 == 0 then 4 else 0
				return {
					{ 170, 86, 0.16 },
					{ t, 68, 0.26 },
					{ t + 3, 46 - low, 0.34 },
					{ t + 6, 24 - low, 0.44 },
					{ t + 9, 10 - low, 0.7 },
				}
			end,
			options = function()
				return { lines = { 0.2, -0.3 }, stiff = 0.85, tipFrom = 0.55, rings = 8, tipMuch = 0.75 }
			end,
		})
		-- The sides: three steps over each ear.
		for s = -1, 1, 2 do
			lock("side", wide("leaf", 0.9), {
				{ 84 * s, 52, 0.1 },
				{ 94 * s, 32, 0.32 },
				{ 99 * s, 12, 0.42 },
				{ 104 * s, -6, 0.48 },
				{ 109 * s, -17, 0.62 },
				{ 114 * s, -18, 0.9 },
			}, { lines = { 0.2 * s }, tipFrom = 0.45 })
			lock("side", wide("broad", 0.95), {
				{ 98 * s, 14, 0.14 },
				{ 100 * s, -8, 0.28 },
				{ 103 * s, -26, 0.32 },
				{ 109 * s, -38, 0.46 },
				{ 116 * s, -40, 0.74 },
			}, { lines = { -0.2 * s }, dark = 0.2, base = low(w, 0.15), tipFrom = 0.3, rise = false })
		end
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		local part = -20
		-- Before the ears: ends that turn outwards.
		for s = -1, 1, 2 do
			lock("side", wide("leaf", 0.86), {
				{ 58 * s, 50, 0.1 },
				{ 72 * s, 30, 0.22 },
				{ 78 * s, 8, 0.22 },
				{ 78 * s, -14, 0.18 },
				{ 80 * s, -30, 0.2 },
				{ 86 * s, -38, 0.34 },
			}, { lines = { -0.2 * s }, tipFrom = 0.32 })
		end
		-- From the parting to her right: long and heavy, one over the other.
		lock("fringe", wide("leaf", 0.98), {
			{ part + 12, 74, 0.14 },
			{ 34, 58, 0.32 },
			{ 56, 36, 0.32 },
			{ 65, 16, 0.26 },
			{ 68, -2, 0.2 },
			{ 71, -20, 0.24 },
		}, { lines = { -0.2, 0.3 } })
		lock("fringe", wide("leaf", 0.9), {
			{ part + 10, 74, 0.12 },
			{ 27, 56, 0.26 },
			{ 44, 36, 0.27 },
			{ 50, 18, 0.22 },
			{ 53, 0, 0.17 },
			{ 55, -16, 0.13 },
			{ 58, -32, 0.12 },
		}, { lines = { -0.2, 0.3 }, dark = 0.25 })
		lock("fringe", wide("leaf", 1.06), {
			{ part + 8, 74, 0.16 },
			{ 18, 58, 0.36 },
			{ 34, 40, 0.36 },
			{ 43, 25, 0.28 },
			{ 47, 12, 0.2 },
			{ 48, 1, 0.15 },
		}, { lines = { 0.22, -0.36 } })
		lock("fringe", wide("leaf", 1.04), {
			{ part + 3, 74, 0.18 },
			{ 0, 58, 0.4 },
			{ 18, 38, 0.38 },
			{ 26, 23, 0.28 },
			{ 27, 12, 0.18 },
			{ 24, 4, 0.12 },
		}, { lines = { 0.2, -0.3 } })
		lock("fringe", wide("leaf", 0.92), {
			{ part, 73, 0.2 },
			{ -12, 56, 0.4 },
			{ 0, 36, 0.36 },
			{ 5, 20, 0.26 },
			{ 4, 5, 0.16 },
			{ 0, -6, 0.11 },
		}, { lines = { 0.2, -0.36 } })
		-- And to her left.
		lock("fringe", wide("leaf", 0.92), {
			{ part - 10, 74, 0.14 },
			{ -46, 56, 0.28 },
			{ -62, 34, 0.26 },
			{ -68, 14, 0.2 },
			{ -70, -4, 0.16 },
			{ -74, -16, 0.24 },
		}, { lines = { 0.2 } })
		lock("fringe", wide("leaf", 0.78), {
			{ part - 5, 74, 0.16 },
			{ -34, 56, 0.32 },
			{ -46, 38, 0.3 },
			{ -54, 24, 0.22 },
			{ -58, 12, 0.16 },
			{ -61, 4, 0.18 },
		}, { lines = { -0.2, 0.36 } })
		-- One that stands off the crown.
		lock("wisp", wide("slim", 0.95), {
			{ part + 20, 76, 0.24 },
			{ 40, 66, 0.44 },
			{ 58, 52, 0.56 },
			{ 68, 41, 0.72 },
		}, { rings = 8, tipFrom = 0.3, bones = 0 })
	end,
}
