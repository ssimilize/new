--!native
-- Chick Feet: big soft orange boots with three round toes each. They say flap-flap on stone.
local Egg = require(script.Parent.Parent.Parent.Build.Egg)
local Foot = require(script.Parent.Parent.Parent.Build.Foot)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local V = Vector3.new

local INK = 0.036

return {
	id = "chickfeet",
	slot = "shoes",
	name = "Chick Feet",
	set = "hatched",
	tier = 2,
	channels = { "accent", "metal", "glow" },
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local c = w.colours
		local toe = w.Colour.mix(c.metal, c.glow, 0.5)
		local dark = Lay.tone(Lay.tone(c.accent))
		local rows = {
			-- (The ink stays off the middle: Build/Foot.)
			{ 0.015, 0.3, 0.55, 0.38, 0.41, 0, 2.5 },
			{ 0.03, 0.33, 0.63, 0.42, 0.41, 0, 2.5 },
			{ 0.12, 0.354, 0.68, 0.455, 0.41, 0, 2.45 },
			{ 0.26, 0.36, 0.7, 0.46, 0.41, 0, 2.4 },
			{ 0.4, 0.35, 0.675, 0.435, 0.402, 0, 2.3 },
			{ 0.51, 0.32, 0.6, 0.4, 0.378, 0, 2.2 },
			{ 0.6, 0.285, 0.475, 0.37, 0.352, 0, 2.1 },
			{ 0.68, 0.262, 0.37, 0.345, 0.337 },
			{ 0.78, 0.266, 0.338, 0.345, 0.328 },
			{ 0.865, 0.28, 0.35, 0.36, 0.326 },
			{ 0.9, 0.275, 0.345, 0.355, 0.326 },
			{ 0.9, 0.243, 0.31, 0.32, 0.324 },
			{ 0.8, 0.23, 0.295, 0.305, 0.322 },
		}
		local boot = Loft.make(rows, {
			sides = if w.far then 12 else 20,
			top = false,
			crisp = 60,
			colour = function(row)
				return if row >= 12 then dark else c.accent
			end,
		})
		-- Below, what makes the print in the snow.
		if not w.far then
			local PADS = {
				{ 0, 0.1, 0.16, 0.15 },
				{ -0.2, -0.22, 0.07, 0.13 },
				{ 0, -0.3, 0.075, 0.15 },
				{ 0.2, -0.22, 0.07, 0.13 },
			}
			Cut.split(boot, function(x, y, z)
				if y > 0.025 then
					return -0.1
				end
				local best = -0.3
				for _, o in PADS do
					best = math.max(
						best,
						(1 - math.sqrt(((x - 0.41 - o[1]) / o[3]) ^ 2 + ((z - o[2]) / o[4]) ^ 2)) * o[3]
					)
				end
				return best
			end, toe)
		end
		-- (Between the toes one looks into a dark gap: their lines.)
		Cut.split(boot, function(x, y, z)
			return math.min(-0.46 - z, 0.35 - y, 0.285 - math.abs(x - 0.415), y - 0.04)
		end, w.ink)
		local leg = w.Figure.bind("righthip"):Inverse()
		local follow = Foot.bind(w)
		local fold = Cut.strokes({ Lay.arc(0, 0.71, 0.34, -0.035, 0.018, 0.005) })
		w:Put(boot, {
			name = "boot",
			on = "leg",
			at = leg,
			bind = follow,
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					return math.max(
						0.13 + 0.015 * math.sin(z * 9) - y,
						0.385 - 0.27 - x + 0.1 * math.max(y - 0.5, 0),
						if z < 0 and not w.far then fold(x - 0.34, y, 0) else -0.1
					)
				end,
			},
		})
		local toes = Egg.make(w, {
			{
				at = V(0.65, 0.245, -0.52),
				r = { 0.112, 0.225, 0.2 },
				turn = CFrame.Angles(0, math.rad(-14), 0),
				top = 0.95,
			},
			{ at = V(0.413, 0.25, -0.65), r = { 0.126, 0.232, 0.25 }, top = 0.95 },
			{
				at = V(0.176, 0.245, -0.6),
				r = { 0.112, 0.223, 0.235 },
				turn = CFrame.Angles(0, math.rad(6), 0),
				top = 0.95,
			},
		}, { colour = toe, sides = if w.far then 6 else 10, rings = if w.far then 3 else 6 })
		w:Put(toes, {
			name = "toes",
			on = "leg",
			at = leg,
			bind = follow,
			line = 0.026,
			thin = false,
			tones = {
				tint = Lay.tone,
				drawn = function(_, y: number, z: number): number
					return 0.13 - y + 0.1 * (z + 0.6)
				end,
			},
		})
		w:Cover(Field.pair(Field.column({
			{ 0, 0.4, 0.7, 0.5, 0.385 },
			{ 0.5, 0.36, 0.62, 0.42, 0.37 },
			{ 0.84, 0.3, 0.36, 0.36, 0.32 },
		}, 0.02)))
	end,
}
