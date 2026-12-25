--!native
-- Hair that has become pure energy: white where it leaves the head, then bright, then deep, blown up and back, with drops
-- of light above it.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Blaze = require(Build.Blaze)
local Shell = require(Build.Shell)
local Storm = require(script.Parent.Parent.Parent.Live.Storm)

-- The corners of a lock of the front, one less a side: any heavy back has to fit behind it.
local LEAN = { -1, -0.5, 0.5, 1 }

-- Its hair line: a point in the middle of the forehead, down before the ears.

local PEAK = Shell.line({
	{ 0, 0.33 },
	{ 7, 0.42 },
	{ 20, 0.48 },
	{ 38, 0.44 },
	{ 50, 0.22 },
	{ 60, -0.1 },
	{ 69, -0.44 },
	{ 80, -0.32 },
	{ 90, 0.06 },
	{ 100, 0.1 },
})

local function start(w: any, hair: any): (any, number)
	local c = w.colours
	local root = w.Colour.mix(c.hair, 0xFFFFFF, 0.93)
	return Blaze.begin(w, hair, {
		root = root,
		body = c.hair,
		tip = c.tip,
		line = w.Colour.mix(c.tip, 0x06103A, 0.6),
		first = 0.27,
		second = 0.6,
		dance = { 15, 17 },
	}),
		root
end

return {
	id = "stormhair",
	slot = "hair",
	name = "Living Lightning",
	tier = 4,
	live = Storm,
	channels = { "hair", "tip" },
	line = { front = 0.8, side = 0.2, shade = 0.06 },
	cap = { back = -0.5, lift = 0.05, cell = 0.24, ink = false, ring = 200 },
	back = function(w, hair)
		local lick, root = start(w, hair)
		Blaze.scalp(w, hair, { line = Blaze.BEHIND, colour = root })
		-- A fan out of the nape: long tongues over the whole head.
		lick({
			from = { 180, -48 },
			to = V(-0.12, 2.24, 1.0),
			curl = V(0.5, 0, 0),
			size = 1.14,
			along = 0.4,
			rings = 11,
		})
		for s = -1, 1, 2 do
			for _, one in
				{
					{ 160, -48, V(0.86, 1.9, 1.16), V(-0.3, 0.3, 0.1), 1.06 },
					{ 140, -44, V(1.44, 1.36, 1.1), V(-0.1, 0.46, 0), 1.0 },
					{ 120, -40, V(1.74, 0.72, 0.9), V(0, 0.46, 0), 0.9 },
					{ 104, -32, V(1.68, 0.1, 0.62), V(0, 0.36, 0), 0.7 },
					{ 108, -2, V(1.62, 1.12, 0.52), V(-0.1, 0.46, 0), 0.88 },
					{ 126, 30, V(1.1, 1.84, 0.62), V(-0.2, 0.4, 0), 0.88 },
				}
			do
				lick({
					from = { one[1] * s, one[2] },
					to = V(one[3].X * s, one[3].Y, one[3].Z),
					curl = V(one[4].X * s, one[4].Y, one[4].Z),
					size = one[5],
				})
			end
			lick({
				from = { 132 * s, -50 },
				to = V(1.0 * s, -0.62, 0.92),
				curl = V(0, 0.2, 0),
				size = 0.46,
				first = 0.55,
				second = 0.9,
				rings = 7,
			})
		end
		Blaze.sparks(w, {
			{ V(0.96, 2.06, 0.3), 0.42, -62 },
			{ V(-0.9, 2.16, 0.2), 0.4, 40 },
			{ V(-1.36, 1.74, 0.5), 0.34, 16 },
			{ V(1.5, 1.72, 0.9), 0.34, -30 },
		}, w.colours.tip, w.colours.hair)
	end,
	front = function(w, hair)
		local lick, root = start(w, hair)
		Blaze.scalp(w, hair, { line = PEAK, colour = root, from = -100, to = 100, step = 10, rows = 4 })
		-- Away from the forehead, up and back.
		lick({
			from = { 2, 40 },
			to = V(-0.1, 2.02, 0.2),
			curl = V(0.52, 0, 0.1),
			size = 0.94,
			along = 0.3,
			first = 0.16,
			second = 0.52,
			across = LEAN,
		})
		for s = -1, 1, 2 do
			for _, one in
				{
					{ 21, 47, V(0.66, 1.78, 0.16), V(-0.36, 0.2, 0.1), 0.84 },
					{ 42, 38, V(1.2, 1.34, 0.18), V(-0.14, 0.44, 0.06), 0.86 },
					{ 58, 22, V(1.58, 0.8, 0.24), V(0, 0.44, 0.04), 0.8 },
					{ 72, 0, V(1.58, 0.2, 0.26), V(0, 0.34, 0.04), 0.6 },
				}
			do
				lick({
					from = { one[1] * s, one[2] },
					to = V(one[3].X * s, one[3].Y, one[3].Z),
					curl = V(one[4].X * s, one[4].Y, one[4].Z),
					size = one[5],
					along = 0.3,
					first = 0.18,
					second = 0.52,
					across = LEAN,
				})
			end
			-- Before the ear it runs down, white.
			hair:Lock({
				name = "side",
				path = {
					{ 62 * s, 26, 0.02 },
					{ 72 * s, -2, 0.12 },
					{ 74 * s, -26, 0.14 },
					{ 70 * s, -46, 0.12 },
				},
				wide = { 0.2, 0.42, 0.34, 0 },
				thick = 0.4,
				rings = 7,
				bones = 0,
				flat = true,
				first = 0.7,
				second = 1.4,
				across = LEAN,
				base = root,
				tip = root,
			})
		end
	end,
}
