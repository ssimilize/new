--!native
-- Crown Toes: heavy round boots with a cap and a band of silver on a thick sole; under each sole lies a crown, and in the flight
-- it is what one sees.
-- All places are read off the sheet (tools/cells.py shadowking grid 3.4 0).
local Lay = require(script.Parent.Parent.Parent.Build.Lay)

local INK = 0.034

return {
	id = "crowntoes",
	slot = "shoes",
	name = "Crown Toes",
	set = "shadowking",
	tier = 3,
	channels = { "main", "metal", "accent" },
	make = function(w)
		local Field, Cut = w.Field, w.Cut
		local c = w.colours
		local cloth, done = Lay.night(w, c.main)
		local X = 0.325
		-- Boot and sole are one round form with a soft step between them.
		local boot = Field.column({
			{ 0.02, 0.275, 0.59, 0.34, X, 0, 2.4 },
			{ 0.06, 0.312, 0.64, 0.385, X, 0, 2.45 },
			{ 0.13, 0.318, 0.65, 0.392, X, 0, 2.45 },
			{ 0.17, 0.306, 0.632, 0.378, X, 0, 2.4 },
			{ 0.24, 0.3, 0.622, 0.366, X, 0, 2.35 },
			{ 0.32, 0.292, 0.603, 0.352, X, 0, 2.25 },
			{ 0.39, 0.28, 0.562, 0.338, X, 0, 2.15 },
			{ 0.455, 0.265, 0.475, 0.322, X, 0, 2.05 },
			{ 0.52, 0.252, 0.3, 0.3, X, 0, 2 },
			{ 0.66, 0.242, 0.26, 0.28, X, 0, 2 },
		}, 0.05)
		local upper = w.Skin.over(
			boot,
			{ X - 0.42, -0.02, -0.75, X + 0.42, 0.8, 0.5 },
			0.1,
			{ colour = cloth, net = if w.far then nil else 1 }
		)
		-- The cap is a round of silver over the toes; a band runs from it around the heel.
		local function cap(x: number, y: number, z: number): number
			local u = (x - X) / 0.31
			return -z
				- 0.315
				+ 0.02 * u * u
				- 0.55 * math.max(0, y - 0.3) ^ 1.2
				- 0.12 * math.max(0, 0.32 - y)
		end
		local function silver(x: number, y: number, z: number): number
			local band = math.min(0.258 - y, y - 0.172)
			local h = math.max(0.03 - math.abs(cap(x, y, z) - band), 0)
			return math.min(math.max(cap(x, y, z), band) + h * h / 0.12, y - 0.172)
		end
		Lay.on(w, upper, silver, c.metal, INK)
		-- The step of the sole: its line all around.
		Cut.line(upper, function(_, y)
			return y - 0.166
		end, INK, w.ink)
		-- The gap before the heel.
		Cut.split(upper, function(x, y, z)
			return if math.abs(x - X) < 0.2 then -1 else 0.075 - y - 1.6 * math.abs(z - 0.03)
		end, w.ink)
		local shine = Cut.strokes({
			{ { Vector3.new(X + 0.06, 0.405, -0.47), Vector3.new(X + 0.15, 0.37, -0.5) }, { 0.022, 0.016 } },
		}, boot)
		Cut.split(upper, function(x, y, z)
			return if z < 0 then shine(x, y, z) else -1
		end, 0xFFFFFF)
		-- Under it: a crown, and a round heel.
		local crown = Cut.poly({
			{ -0.15, -0.12 },
			{ 0.15, -0.12 },
			{ 0.2, 0.15 },
			{ 0.085, 0.03 },
			{ 0, 0.2 },
			{ -0.085, 0.03 },
			{ -0.2, 0.15 },
		})
		Cut.split(upper, function(x: number, y: number, z: number): number
			return if y > 0.045 then -1 else crown(x - X, -z - 0.24)
		end, c.metal)
		Cut.split(upper, function(x: number, y: number, z: number): number
			return if y > 0.045 then -1 else 0.13 - math.sqrt((x - X) ^ 2 + (z - 0.15) ^ 2)
		end, c.accent)
		w:Put(upper, {
			name = "boot",
			on = "leg",
			at = w.Figure.bind("righthip"):Inverse(),
			bind = "limb",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					if y < 0.05 then
						return -1
					end
					local low = if y > 0.17 then 0.235 - y - 0.35 * math.max(0, x - X) else 0.07 - y
					return math.max(low, X - 0.215 - x - 0.25 * math.max(0, -z - 0.25))
				end,
			},
		})
		w:Cover(Field.pair(Field.grow(boot, 0.03)))
		done()
	end,
}
