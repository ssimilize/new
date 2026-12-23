--!native
-- Nova Jacket: short and puffy, a high collar, piping in the accent colour, a big star on the back (that is what the sky sees).
local V = Vector3.new

return {
	id = "nova",
	slot = "top",
	name = "Nova Jacket",
	set = "stormstar",
	tier = 2,
	channels = { "main", "second", "accent", "metal" },
	make = function(w)
		local Field, Loft, Patch, Cut = w.Field, w.Loft, w.Patch, w.Cut
		local c = w.colours
		local bind = w.Figure.bind

		local trunk = Field.column({
			{ 2.02, 0.56, 0.45, 0.45 },
			{ 2.16, 0.62, 0.49, 0.49 },
			{ 2.42, 0.61, 0.48, 0.48 },
			{ 2.68, 0.56, 0.44, 0.44 },
			{ 2.88, 0.45, 0.37, 0.38 },
			{ 3.02, 0.35, 0.31, 0.33 },
		}, 0.09)
		local sleeve = Field.join(
			0.08,
			Field.rod({ 0, 0.02, 0 }, { 0, -0.6, 0 }, 0.255, 0.275),
			Field.rod({ 0, -0.6, 0 }, { 0, -0.94, 0 }, 0.285, 0.29)
		)
		local right = Field.put(sleeve, bind("rightshoulder"))
		local jacket = Field.join(0.14, trunk, right, Field.flip(right))
		local cloth = w.Skin.over(jacket, { -1.45, 1.9, -0.62, 1.45, 3.15, 0.62 }, 0.135, { colour = c.main })

		local ink = w.ink
		local shoulder = bind("rightshoulder")
		local back = shoulder:Inverse()
		-- How far down the arm a place lies, for either arm.
		local function down(x: number, y: number, z: number): number
			return -(back * V(math.abs(x), y, z)).Y
		end
		-- Drawn on the cloth. The yoke over the shoulders in the second colour, with piping along its edge.
		local function yoke(x: number, y: number, z: number): number
			return math.min(y - 2.66 - 0.12 * math.abs(x) + (if z < 0 then 0.12 else 0), 0.74 - math.abs(x))
		end
		Cut.split(cloth, yoke, c.second)
		Cut.line(cloth, yoke, 0.085, ink)
		Cut.line(cloth, yoke, 0.058, c.accent)
		-- The seam where the sleeve is set in, below the yoke.
		Cut.line(cloth, function(x, y, z)
			return if yoke(x, y, z) > -0.05 or math.abs(x) < 0.56 then 1 else down(x, y, z) - 0.2
		end, 0.013, ink)
		-- A band around the puff of the sleeve.
		Cut.line(cloth, function(x, y, z)
			return down(x, y, z) - 0.82
		end, 0.125, ink)
		Cut.line(cloth, function(x, y, z)
			return down(x, y, z) - 0.82
		end, 0.098, c.accent)
		Cut.line(cloth, function(x, y, z)
			return down(x, y, z) - 0.82
		end, 0.02, w.Colour.mix(c.accent, 0xFFFFFF, 0.65))
		-- The zip: a dark tape with teeth of metal, and its two seams.
		local function middle(x: number, _: number, z: number): number
			return if z < 0 then x else 1
		end
		Cut.line(cloth, middle, 0.105, ink)
		Cut.line(cloth, middle, 0.08, c.second)
		Cut.split(cloth, function(x, y, z)
			local step = (y * 21) % 1
			return if z < 0 then math.min(0.022 - math.abs(x), (0.27 - math.abs(step - 0.5)) / 21) else -1
		end, c.metal)
		-- Two slanting pockets with an edge in the accent colour.
		local function slit(x: number, y: number, z: number): number
			local u, v = math.abs(x) - 0.3, y - 2.27
			local along, over = u * 0.62 - v * 0.78, u * 0.78 + v * 0.62
			return if z < 0 then math.min(0.026 - math.abs(over), 0.1 - math.abs(along)) else -1
		end
		Cut.split(cloth, function(x, y, z)
			return slit(x, y, z) + 0.013
		end, ink)
		Cut.split(cloth, slit, c.accent)
		-- The back: a star with a tail of three strokes.
		local big, small = Cut.poly(Cut.star(0.25, 0.5, 5, 12)), Cut.poly(Cut.star(0.13, 0.5, 5, 12))
		local function on(field: any, more: number): any
			return function(x: number, y: number, z: number): number
				return if z > 0 then field(-x - 0.06, y - 2.38) + more else -1
			end
		end
		local streaks = Cut.strokes({
			{ { V(-0.02, 2.26, 0), V(0.18, 2.19, 0), V(0.4, 2.2, 0) }, { 0.035, 0.03, 0 } },
			{ { V(-0.05, 2.36, 0), V(0.2, 2.3, 0), V(0.5, 2.33, 0) }, { 0.04, 0.035, 0 } },
			{ { V(-0.02, 2.46, 0), V(0.18, 2.43, 0), V(0.38, 2.48, 0) }, { 0.035, 0.028, 0 } },
		})
		Cut.split(cloth, function(x, y, z)
			return if z > 0 then streaks(x, y, 0) else -1
		end, c.metal)
		Cut.split(cloth, on(big, 0.032), ink)
		Cut.split(cloth, on(big, 0.016), 0xFFFFFF)
		Cut.split(cloth, on(big, 0), c.accent)
		Cut.split(cloth, on(small, 0), c.metal)
		-- The shade, drawn: under the collar, under the arms, along the inside of the sleeves, over the hem; two short folds
		-- where the elbow bends.
		local strokes = {
			{ { V(0, 3.0, -0.06), V(0, 2.98, 0.06) }, { 0.52, 0.5 }, true },
		}
		for side = -1, 1, 2 do
			local function at(x: number, y: number, z: number): Vector3
				local p = shoulder * V(x, y, z)
				return V(p.X * side, p.Y, p.Z)
			end
			local function trunkAt(x: number, y: number, z: number): Vector3
				return V(x * side, y, z)
			end
			for _, one in
				{
					{
						{ trunkAt(0.62, 2.62, 0), trunkAt(0.7, 2.36, 0), trunkAt(0.6, 2.06, 0) },
						{ 0.12, 0.27, 0.12 },
						true,
					},
					{
						{ at(-0.3, -0.24, 0), at(-0.34, -0.5, 0), at(-0.33, -0.82, 0) },
						{ 0.06, 0.19, 0.16 },
						true,
					},
					{
						{ at(-0.2, -0.5, -0.2), at(-0.02, -0.6, -0.3), at(0.2, -0.56, -0.2) },
						{ 0.05, 0.034, 0 },
					},
					{
						{ at(-0.2, -0.72, -0.2), at(-0.04, -0.74, -0.3), at(0.1, -0.69, -0.26) },
						{ 0.045, 0.03, 0 },
					},
					{ { at(-0.2, -0.56, 0.2), at(0, -0.63, 0.3), at(0.18, -0.6, 0.2) }, { 0.045, 0.034, 0 } },
				}
			do
				table.insert(strokes, one)
			end
			-- Gathers: the cloth is pulled together over the hem and over the cuff.
			for i, one in { { 0.12, 0.2 }, { 0.26, 0.13 }, { 0.38, 0.22 }, { 0.5, 0.15 } } do
				local x, high = one[1], one[2]
				for front = -1, 1, 2 do
					local z = 0.5 * front
					table.insert(strokes, {
						{
							trunkAt(x, 2.1, z),
							trunkAt(x + 0.02, 2.1 + high * 0.5, z),
							trunkAt(x + 0.01 * i, 2.1 + high, z),
						},
						{ 0.024, 0.017, 0 },
					})
				end
			end
			for i = 0, 5 do
				local a = i * 1.05
				local u, v = math.sin(a) * 0.29, math.cos(a) * 0.29
				local high = 0.1 + 0.07 * (i * 2 % 3)
				table.insert(strokes, {
					{ at(u, -1.02, v), at(u, -0.99 + high * 0.4, v), at(u, -0.97 + high * 0.8, v) },
					{ 0.022, 0.016, 0 },
				})
			end
		end
		local folds = Cut.strokes(strokes, jacket)
		w:Put(cloth, {
			name = "jacket",
			tones = {
				drawn = function(x: number, y: number, z: number): number
					-- Over the hem it is broader on her left, where the light does not come from.
					local hem = if math.abs(x) < 0.66 then 2.125 - 0.1 * x - y else -1
					return math.max(folds(x, y, z), hem)
				end,
			},
		})
		w:Cover(jacket)

		-- Hem and cuffs: ribbed bands that hold the puffs together.
		local hem = Loft.ring(
			{ y = 2.0, wide = 0.5, front = 0.4, back = 0.4, high = 0.17, thick = 0.06 },
			{ sides = 28, colour = c.second }
		)
		Cut.split(hem, Cut.ribs(34, 0.45, 0.016), Cut.shade(c.second, 1.1))
		w:Put(hem, { name = "hem" })
		local cuff = Loft.ring(
			{ y = -1.17, wide = 0.19, high = 0.17, thick = 0.05 },
			{ sides = 20, colour = c.second }
		)
		Cut.split(cuff, Cut.ribs(16, 0.19, 0.015), Cut.shade(c.second, 1.1))
		w:Put(cuff, { name = "cuff", on = "arm", bind = "limb" })

		-- The collar: high behind, open in front, its inside in the accent colour.
		local collar = Loft.make({
			{ 2.94, 0.36, 0.33, 0.34 },
			{ 3.1, 0.44, 0.4, 0.42 },
			{ 3.26, 0.5, 0.46, 0.48 },
			{ 3.29, 0.47, 0.43, 0.45 },
			{ 3.1, 0.37, 0.33, 0.35 },
		}, {
			sides = 24,
			from = 26,
			to = 334,
			bottom = false,
			top = false,
			crisp = 60,
			colour = { c.main, c.main, c.accent, c.accent },
			lift = function(degrees, row)
				return if row >= 2 then 0.05 * (1 - math.cos(math.rad(degrees))) - 0.05 else 0
			end,
		})
		w:Put(collar, { name = "collar", bind = "waist" })

		-- A badge of metal over the heart.
		w:Put(
			Patch.on(jacket, {
				at = V(-0.33, 2.5, -1),
				way = V(0, 0, 1),
				outline = Patch.star(0.12, 0.5, 5, 8),
				lift = 0.04,
				bevel = 0.8,
				colour = c.metal,
			}),
			{ name = "star", far = true, finish = "gold", line = 0.014 }
		)
	end,
}
