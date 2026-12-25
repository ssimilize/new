--!native
-- A head on fire: yellow at the skin, orange, red tongues that dance above it; two little flames at the ears.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Blaze = require(Build.Blaze)
local Shell = require(Build.Shell)
local Fire = require(script.Parent.Parent.Parent.Live.Fire)

local PEAK = Shell.line({
	{ 0, 0.33 },
	{ 7, 0.42 },
	{ 20, 0.48 },
	{ 38, 0.44 },
	{ 52, 0.22 },
	{ 62, -0.02 },
	{ 74, -0.04 },
	{ 90, 0.14 },
	{ 100, 0.12 },
})

local function start(w: any, hair: any): (any, number)
	local c = w.colours
	-- Yellow for a warm flame; every other one burns white in its own colour.
	local h, s = w.Cut.toHsl(c.hair)
	local warm = (h < 60 or h > 330) and s > 0.4
	local root = w.Colour.mix(c.hair, if warm then 0xFFF08A else w.Colour.mix(c.tip, 0xFFFFFF, 0.8), 0.8)
	return Blaze.begin(w, hair, {
		root = root,
		body = c.hair,
		tip = c.tip,
		line = w.Colour.mix(c.tip, 0x2A0614, 0.62),
		first = 0.3,
		second = 0.6,
		dance = { 24, 9.5 },
		teeth = 0.12,
	}),
		root
end

return {
	id = "blazehair",
	slot = "hair",
	name = "Campfire Crown",
	tier = 4,
	live = Fire,
	channels = { "hair", "tip" },
	line = { front = 0.8, side = 0.2, shade = 0.06 },
	cap = { back = -0.5, lift = 0.05, cell = 0.24, ink = false, ring = 200 },
	back = function(w, hair)
		local lick, root = start(w, hair)
		Blaze.scalp(w, hair, { line = Blaze.BEHIND, colour = root })
		lick({
			from = { 180, -48 },
			to = V(0.1, 2.3, 0.9),
			curl = V(-0.56, 0, 0),
			size = 1.08,
			along = 0.4,
			rings = 11,
		})
		for s = -1, 1, 2 do
			for _, one in
				{
					{ 160, -46, V(0.7, 1.96, 1.06), V(0.5, 0.1, 0), 1.0 },
					{ 140, -42, V(1.24, 1.46, 1.0), V(-0.4, 0.36, 0), 0.94 },
					{ 120, -36, V(1.5, 0.82, 0.82), V(-0.16, 0.5, 0), 0.84 },
					{ 106, -18, V(1.48, 0.28, 0.56), V(0, 0.42, 0), 0.66 },
					{ 108, 8, V(1.36, 1.24, 0.5), V(-0.3, 0.44, 0), 0.82 },
					{ 128, 32, V(0.86, 1.96, 0.52), V(0.5, 0.1, 0), 0.82 },
				}
			do
				lick({
					from = { one[1] * s, one[2] },
					to = V(one[3].X * s, one[3].Y, one[3].Z),
					curl = V(one[4].X * s, one[4].Y, one[4].Z),
					size = one[5],
				})
			end
			-- The little flame before the ear.
			Blaze.flame(w, {
				at = V(1.1 * s, -0.34, -0.42),
				out = V(0.75 * s, 0.05, -0.7),
				size = 0.78,
				turn = -s,
				root = root,
				body = w.colours.hair,
				tip = w.colours.tip,
			})
		end
		Blaze.sparks(w, {
			{ V(1.2, 2.1, 0.5), 0.34, -30 },
			{ V(-1.3, 1.96, 0.4), 0.3, 24 },
			{ V(0.42, 2.72, 0.7), 0.28, 10 },
		}, w.colours.tip, w.colours.hair)
	end,
	front = function(w, hair)
		local lick, root = start(w, hair)
		Blaze.scalp(w, hair, { line = PEAK, colour = root, from = -100, to = 100, step = 8, rows = 5 })
		lick({
			from = { 3, 40 },
			to = V(0.06, 2.04, 0.04),
			curl = V(-0.56, 0, 0),
			size = 0.9,
			along = 0.3,
			first = 0.2,
			second = 0.52,
		})
		for s = -1, 1, 2 do
			for _, one in
				{
					{ 21, 47, V(0.58, 1.9, 0.04), V(0.54, 0.1, 0), 0.8 },
					{ 42, 39, V(1.02, 1.46, 0.06), V(-0.44, 0.3, 0), 0.8 },
					{ 58, 24, V(1.34, 0.9, 0.12), V(-0.1, 0.5, 0), 0.76 },
				}
			do
				lick({
					from = { one[1] * s, one[2] },
					to = V(one[3].X * s, one[3].Y, one[3].Z),
					curl = V(one[4].X * s, one[4].Y, one[4].Z),
					size = one[5],
					along = 0.3,
					first = 0.2,
					second = 0.52,
				})
			end
		end
	end,
}
