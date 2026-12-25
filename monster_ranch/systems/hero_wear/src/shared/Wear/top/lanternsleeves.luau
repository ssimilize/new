--!native
-- Lantern Sleeves: a short white wrap of a shrine fox with a vermilion collar; its sleeves hang wide and show their lining.
-- All places are read off the sheet (tools/cells.py foxlantern grid).
local Arm = require(script.Parent.Parent.Parent.Build.Arm)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Torso = require(script.Parent.Parent.Parent.Build.Torso)
local Sleeve = require(script.Parent.Parent.Parent.Build.Sleeve)

local INK = 0.034

return {
	id = "lanternsleeves",
	slot = "top",
	name = "Lantern Sleeves",
	set = "foxlantern",
	tier = 4,
	channels = { "main", "accent" },
	make = function(w)
		local Field, Cut = w.Field, w.Cut
		local c = w.colours
		local white, red = c.main, c.accent
		local dark = Lay.tone(red)

		local arm = Arm.make(w, {
			trunk = {
				{ 2.02, 0.42, 0.37, 0.31 },
				{ 2.2, 0.435, 0.42, 0.33 },
				{ 2.32, 0.46, 0.485, 0.37 },
				{ 2.45, 0.455, 0.5, 0.375 },
				{ 2.6, 0.45, 0.475, 0.37 },
				{ 2.76, 0.46, 0.425, 0.36 },
				{ 2.88, 0.46, 0.375, 0.345 },
				{ 2.97, 0.4, 0.33, 0.325 },
				{ 3.05, 0.32, 0.3, 0.31 },
				{ 3.09, 0.28, 0.27, 0.28 },
				{ 3.115, 0.15, 0.15, 0.15 },
			},
			long = 0.06,
			r = 0.19,
			r2 = 0.17,
		})
		local form, hole = arm.form, arm.hole
		-- Two panels cross in front, her left one on top: above 0 beside each of them, towards the neck; around the neck they are one.
		local function around(x: number, y: number, z: number, line: number): number
			local t = math.clamp((z + 0.13) / 0.17, 0, 1)
			if t == 0 then
				return line
			end
			local ring = (y - 3.05) * 0.65 + 0.3 - math.sqrt(x * x + z * z)
			return line + (ring - line) * t * t * (3 - 2 * t)
		end
		local function over(x: number, y: number, z: number): number
			local line = (x + 0.17) * 0.814 + (y - 3.06) * 0.581
			return if x > 0 then line else around(x, y, z, line)
		end
		local function under(x: number, y: number, z: number): number
			return around(x, y, z, (0.17 - x) * 0.91 + (y - 3.07) * 0.414)
		end
		local function edge(x: number, y: number, z: number): number
			return math.min(over(x, y, z), under(x, y, z))
		end
		local BAND = 0.125
		local function minus(field: any): any
			return function(x, y, z)
				return -field(x, y, z)
			end
		end
		local body = w.Skin.over(
			Lay.swell(w, form, function(x, y, z)
				return BAND / 2 - math.abs(edge(x, y, z) + BAND / 2)
			end, 0.02),
			{ -1.0, 2.0, -0.6, 1.0, 3.14, 0.55 },
			0.125,
			{ colour = white }
		)
		-- Her right panel first, then the left one over it.
		Lay.trim(w, body, minus(under), BAND, red, INK)
		Cut.split(body, minus(over), white)
		Lay.trim(w, body, minus(over), BAND, red, INK)
		-- The thin collar below it, and her skin, always in the shade of her head.
		Cut.split(body, function(x, y, z)
			return edge(x, y, z) - INK / 2
		end, white)
		local THIN = 0.062
		Cut.split(body, function(x, y, z)
			return if z < 0.05 then edge(x, y, z) - THIN else -1
		end, w.ink)
		Cut.split(body, function(x, y, z)
			return if z < 0.05 then edge(x, y, z) - THIN - INK else -1
		end, Cut.skin(c.skin))
		-- Where the sleeve hangs against the wrap.
		Cut.split(body, function(x, y, z)
			return if z < 0 and y < 2.66
				then 0.022 - math.abs(math.atan2(math.abs(x), -z) - 1.13) * 0.45
				else -1
		end, w.ink)
		-- A vermilion hem, tucked under the rope: it shows with other trousers, and from below in the dive.
		Cut.split(body, function(_, y, _)
			return 2.27 - y
		end, dark)
		w:Put(body, {
			name = "wrap",
			bind = Torso.bind(w, 2.5, 2.78),
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local e = edge(x, y, z)
					-- Under her chin, under the upper panel, above the rope, along the arms.
					local lap = if z < 0 then 0.03 - math.abs(over(x, y, z) + BAND + 0.03) else -1
					local low = 2.405 + 0.05 * math.sin(x * 7 + 0.6) - y
					local side = if hole(x, y, z) > 0 then 0.05 + 0.1 * (2.75 - y) - hole(x, y, z) else -1
					local neck = if e > 0 and e < THIN + INK then y - 2.93 else -1
					return math.max(lap, low, side, neck)
				end,
			},
		})

		local shape, sleeve = Sleeve.make(w, {
			rows = {
				{ -0.2, 0.05, 0.05, 0.05, 0.05 },
				{ -0.17, 0.12, 0.12, 0.12, 0.12 },
				{ -0.08, 0.195, 0.19, 0.195, 0.195 },
				{ 0.05, 0.23, 0.215, 0.225, 0.23 },
				{ 0.17, 0.235, 0.215, 0.23, 0.235 },
				{ 0.32, 0.245, 0.215, 0.235, 0.255 },
				{ 0.5, 0.285, 0.21, 0.265, 0.33 },
				{ 0.7, 0.37, 0.205, 0.325, 0.46 },
				{ 0.9, 0.47, 0.195, 0.385, 0.59 },
				{ 1.1, 0.555, 0.19, 0.43, 0.68 },
				{ 1.4, 0.59, 0.18, 0.46, 0.75 },
				{ 2, 0.59, 0.18, 0.46, 0.75 },
			},
			hem = { 1.47, 0.32, 0.42 },
			head = if w.far then { -0.19, -0.08, 0.05 } else { -0.2, -0.17, -0.08, 0.05 },
			from = 0.17,
			inner = { 0.45, 0.75 },
			border = { red, 0.05, INK },
			steps = if w.far then 4 else 6,
			sides = if w.far then 20 else 34,
			colour = white,
			inside = dark,
		})
		local inside, far = sleeve.inside, sleeve.far
		-- The border on the outer side; the sleeve carries it on into the lining.
		Lay.on(w, shape, function(x, y, z, a, _, k)
			return if inside(x, z, a, k) then -1 else 0.125 - far(x, y, z)
		end, red, INK)
		-- So wide a sleeve hangs from her arm to the elbow and never turns with the wrist: there it was drawn out when she ran.
		local index = w.Figure.INDEX
		local arms = { [1] = w.Bind.limb("arm", 1, 0.5), [-1] = w.Bind.limb("arm", -1, 0.5) }
		local function loose(x: number, y: number, z: number, out: { number }): number
			local side = if x < 0 then -1 else 1
			local wrist = if side > 0 then index.rightwrist else index.leftwrist
			local n = arms[side](x, y, z, out)
			for i = 1, n do
				if out[i * 2 - 1] == wrist then
					out[i * 2 - 1] = if side > 0 then index.rightelbow else index.leftelbow
				end
			end
			return n
		end
		w:Put(shape, {
			name = "sleeve",
			on = "arm",
			bind = loose,
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = Lay.own(w, "arm", function(x: number, y: number, _: number): number
					return 0.12 * (-y - 0.33) - 0.03 - x
				end),
			},
		})
		w:Cover(function(x, y, z)
			-- (Not up to her chin.)
			return math.max(form(x, y, z) - 0.07, y - 3.1)
		end)
		w:Cover(
			Field.pair(
				Field.put(Field.rod({ 0, 0, 0 }, { 0, -0.75, 0 }, 0.3, 0.3), w.Figure.bind("rightshoulder"))
			)
		)
	end,
}
