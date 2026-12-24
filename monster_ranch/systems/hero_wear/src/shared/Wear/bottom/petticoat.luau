--!native
-- Secret Bloomers: magenta and puffy with a frill above the knee, over tights in the colour of her skin. One only sees them when
-- she flies over somebody: a queen is dressed from every side.
-- The legs are read off the sheet (tools/cells.py gemqueen grid 3.4 0); under the gown it shows nothing.
local Lay = require(script.Parent.Parent.Parent.Build.Lay)

local INK = 0.034
local X = 0.32

return {
	id = "petticoat",
	slot = "bottom",
	name = "Secret Bloomers",
	set = "gemqueen",
	tier = 2,
	channels = { "main", "glow", "skin" },
	seat = "own",
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local c = w.colours
		local cloth, done = Lay.night(w, c.main)
		local ribbon = c.glow
		local hips = Field.column({
			{ 1.36, 0.2, 0.2, 0.2 },
			{ 1.5, 0.43, 0.36, 0.36 },
			{ 1.66, 0.465, 0.4, 0.4 },
			{ 1.85, 0.45, 0.39, 0.38 },
			{ 1.99, 0.42, 0.35, 0.34 },
		}, 0.08)
		local leg = Field.column({
			{ 1.0, 0.305, 0.325, 0.325, X },
			{ 1.07, 0.296, 0.315, 0.315, X },
			{ 1.17, 0.27, 0.34, 0.34, X - 0.02 },
			{ 1.32, 0.26, 0.36, 0.36, X - 0.04 },
			{ 1.5, 0.235, 0.35, 0.35, X - 0.06 },
			{ 1.7, 0.21, 0.32, 0.32, X - 0.07 },
		}, 0.02)
		local half = Field.both(0.02, Field.join(0.05, hips, leg), Field.plane(-1, 0, 0, -0.013))
		local shape = w.Skin.over(half, { -0.06, 0.92, -0.55, 0.85, 2.05, 0.55 }, 0.145, { colour = cloth })
		Lay.on(w, shape, function(_, y)
			return 0.028 - math.abs(y - 1.075)
		end, ribbon, 0.022)
		-- A heart on each side behind, instead of a pocket.
		local heart = Cut.poly({
			{ 0, -0.12 },
			{ 0.085, -0.035 },
			{ 0.115, 0.03 },
			{ 0.09, 0.075 },
			{ 0.045, 0.08 },
			{ 0, 0.04 },
			{ -0.045, 0.08 },
			{ -0.09, 0.075 },
			{ -0.115, 0.03 },
			{ -0.085, -0.035 },
		})
		local function mark(x: number, y: number, z: number): number
			return if z < 0.1 then -0.3 else heart(x - 0.23, y - 1.5)
		end
		Cut.split(shape, mark, ribbon)
		Cut.line(shape, mark, if w.far then 0.044 else 0.026, w.ink)
		w:Put(shape, {
			name = "trousers",
			pair = true,
			bind = "half",
			line = INK,
			thin = 1.3,
			far = false,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local a = math.atan2(x - X, -z)
					local fold = 0.045 * math.clamp((1.3 - y) / 0.2, 0, 1)
						- 0.27 * math.abs((a * 7 / 6.2832) % 1 - 0.5)
					return math.max(if y > 1.1 then fold else 1.03 - y, 0.08 - x)
				end,
			},
		})

		-- ── The tights: her legs as round as the sheet has them ──
		local tights = Loft.make({
			{ 0.3, 0.2, 0.24, 0.22, X },
			{ 0.42, 0.235, 0.25, 0.245, X },
			{ 0.58, 0.25, 0.262, 0.262, X },
			{ 0.8, 0.255, 0.268, 0.268, X },
			{ 1.1, 0.258, 0.27, 0.27, X },
		}, {
			sides = if w.far then 8 else 14,
			bottom = false,
			top = false,
			crisp = 80,
			colour = c.skin,
		})
		w:Put(tights, {
			name = "tights",
			on = "leg",
			at = w.Figure.bind("righthip"):Inverse(),
			bind = "limb",
			finish = "skin",
			line = INK,
			far = true,
			tones = {
				tint = function(colour: number): number
					return w.Colour.mix(Cut.skin(colour), c.main, 0.16) -- the gown shines on them
				end,
				drawn = function(x: number, y: number, z: number): number
					-- What the gown throws on them.
					return math.max(y - 0.525 + 0.04 * math.cos(z * 5), 0.17 - x)
				end,
			},
		})
		w:Cover(Field.pair(Field.column({ { 0.2, 0.36, 0.4, 0.4, X }, { 1.75, 0.42, 0.44, 0.44, X } }, 0.02)))
		w:Cover(Field.both(0, Field.grow(hips, 0.14), Field.plane(0, 1, 0, 2.03)))
		done()
	end,
}
