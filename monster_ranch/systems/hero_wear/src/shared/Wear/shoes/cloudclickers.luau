--!native
-- Cloud Clickers: sneakers as fat as two clouds, a patch of colour at the heel, and socks with two stripes.
-- All places are read off the sheet (tools/cells.py streamcat grid 3.4 0).
local Lay = require(script.Parent.Parent.Parent.Build.Lay)

local INK = 0.034

return {
	id = "cloudclickers",
	slot = "shoes",
	name = "Cloud Clickers",
	set = "streamcat",
	tier = 2,
	channels = { "second", "accent", "main" },
	make = function(w)
		local Field, Cut = w.Field, w.Cut
		local c = w.colours
		local white, pink = c.second, c.accent
		local X, L = 0.345, 0.3
		local shoe = Field.column({
			{ 0.02, 0.27, 0.61, 0.38, X, 0, 2.3 },
			{ 0.08, 0.322, 0.67, 0.435, X, 0, 2.35 },
			{ 0.2, 0.335, 0.69, 0.45, X, 0, 2.35 },
			{ 0.32, 0.326, 0.67, 0.435, X, 0, 2.3 },
			{ 0.42, 0.312, 0.64, 0.415, X, 0, 2.2 },
			{ 0.51, 0.292, 0.565, 0.385, X, 0, 2.1 },
			{ 0.58, 0.268, 0.45, 0.34, X, 0, 2 },
			{ 0.63, 0.24, 0.33, 0.29, X, 0, 2 },
		}, 0.05)
		local tongue = Field.egg(X - 0.01, 0.68, -0.3, 0.2, 0.15, 0.15)
		local form = Field.join(0.02, shoe, tongue)
		local shape = w.Skin.over(
			form,
			{ X - 0.46, -0.02, -0.8, X + 0.46, 0.95, 0.6 },
			0.105,
			{ colour = white, net = if w.far then nil else 0.93 }
		)
		if not w.far then
			Cut.line(shape, Lay.part(tongue, shoe), INK, w.ink)
		end
		-- The sock: two stripes, its edge a line.
		local sock = w.Loft.make({
			{ 0.5, 0.225, 0.23, 0.24, L },
			{ 0.75, 0.243, 0.25, 0.26, L },
			{ 1.0, 0.268, 0.276, 0.286, L },
			{ 1.035, 0.262, 0.27, 0.28, L },
			{ 1.03, 0.24, 0.25, 0.26, L },
		}, { sides = if w.far then 10 else 22, bottom = false, top = false, crisp = 60, colour = white })
		Cut.split(sock, function(_, y)
			return 0.036 - math.abs(y - 0.905)
		end, pink)
		Cut.split(sock, function(_, y)
			return y - 0.992
		end, w.Colour.mix(pink, w.ink, 0.2))
		w:Put(sock, {
			name = "sock",
			on = "leg",
			at = w.Figure.bind("righthip"):Inverse(),
			bind = "limb",
			line = function(_, y)
				return if y > 0.99 then INK * 0.5 else INK
			end,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number): number
					return math.max(L - 0.13 - x, 0.69 - y)
				end,
			},
		})
		-- The sole goes up around the toes like a bumper.
		local function sole(_: number, y: number, z: number): number
			local up = math.clamp((-z - 0.36) / 0.09, 0, 1)
			return 0.27 + 0.13 * up * up * (3 - 2 * up) + 0.02 * math.max(0, z) - y
		end
		-- The patch at the heel, on the outer side.
		local function patch(x: number, y: number, z: number): number
			return math.min(sole(x, y, z) * -1, 0.475 - y + 0.03 * z, z + 0.13, x - X - 0.17)
		end
		Cut.split(shape, patch, pink)
		if not w.far then
			Cut.line(shape, patch, 0.028, w.ink)
			Cut.line(shape, function(x, y, z)
				return if y < 0.5 then sole(x, y, z) else 1
			end, 0.03, w.ink)
			-- Two folds where the toes bend.
			local folds = Cut.strokes({
				{
					{ Vector3.new(X - 0.2, 0.52, -0.42), Vector3.new(X - 0.12, 0.55, -0.44) },
					{ 0.005, 0.015 },
				},
				{
					{ Vector3.new(X + 0.2, 0.52, -0.42), Vector3.new(X + 0.12, 0.55, -0.44) },
					{ 0.005, 0.015 },
				},
			}, shoe)
			Cut.split(shape, folds, w.ink)
		end
		-- Under it: a heart.
		Cut.split(shape, function(x: number, y: number, z: number): number
			if y > 0.045 then
				return -1
			end
			local u, v = (x - X) / 0.2, (-z - 0.15) / 0.2
			u = math.abs(u)
			local lobe = 0.52 - math.sqrt((u - 0.46) ^ 2 + (v - 0.35) ^ 2)
			local tip = math.min(0.98 - (u - (v + 0.02) * 0.93) * 1 - 0.02, v + 1 - u * 1.05, 0.35 - v)
			return math.max(lobe, math.min(tip, 0.96 - u)) * 0.2
		end, pink)
		w:Put(shape, {
			name = "shoe",
			on = "leg",
			at = w.Figure.bind("righthip"):Inverse(),
			bind = "limb",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					if y < 0.05 then
						return -1
					elseif y > 0.62 then
						return X - 0.13 - x
					end
					local heel = if z > 0 then math.min(y - 0.29, 0.6 - y, z - 0.33) else -1
					return math.max(0.085 - y, X - 0.26 - x, heel * 0.8)
				end,
			},
		})
		w:Cover(Field.pair(Field.grow(shoe, 0.03)))
	end,
}
