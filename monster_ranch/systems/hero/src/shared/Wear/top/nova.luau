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

		-- The yoke over the shoulders in the second colour, then the piping along it.
		local function yoke(x: number, y: number, z: number): number
			return y - 2.66 - 0.12 * math.abs(x) + (if z < 0 then 0.12 else 0)
		end
		Cut.split(cloth, function(x, y, z)
			return math.min(yoke(x, y, z), 0.74 - math.abs(x))
		end, c.second)
		-- The shade, drawn: under the collar, under the arms, along the inside of the sleeves, over the hem; two short folds
		-- where the elbow bends.
		local strokes = {
			{ { V(0, 3.0, -0.06), V(0, 2.98, 0.06) }, { 0.52, 0.5 }, true },
		}
		local shoulder = bind("rightshoulder")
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
			{ sides = 20, colour = c.second }
		)
		w:Put(hem, { name = "hem" })
		local cuff = Loft.ring(
			{ y = -1.17, wide = 0.19, high = 0.17, thick = 0.05 },
			{ sides = 12, colour = c.second }
		)
		w:Put(cuff, { name = "cuff", on = "arm", bind = "limb" })
		local band = Loft.ring(
			{ y = -0.84, wide = 0.27, high = 0.09, thick = 0.04 },
			{ sides = 14, colour = c.accent, bottom = false, top = false }
		)
		w:Put(band, { name = "band", on = "arm", bind = "limb" })

		-- The collar: high behind, open in front, its inside in the accent colour.
		local collar = Loft.make({
			{ 2.94, 0.36, 0.33, 0.34 },
			{ 3.1, 0.44, 0.4, 0.42 },
			{ 3.26, 0.5, 0.46, 0.48 },
			{ 3.29, 0.47, 0.43, 0.45 },
			{ 3.1, 0.37, 0.33, 0.35 },
		}, {
			sides = 18,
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

		-- Zip and piping.
		local zip = Patch.strip(jacket, {
			path = { V(0.0, 2.98, -0.5), V(0.02, 2.7, -0.6), V(0.02, 2.4, -0.6), V(0.0, 2.1, -0.6) },
			wide = 0.075,
			lift = 0.02,
			colour = c.second,
			steps = 8,
		})
		w:Put(zip, { name = "zip", line = 0.014 })
		for side = -1, 1, 2 do
			local pipe = Patch.strip(jacket, {
				path = {
					V(0.03 * side, 2.55, -0.6),
					V(0.3 * side, 2.58, -0.55),
					V(0.56 * side, 2.64, -0.3),
					V(0.66 * side, 2.74, 0.0),
					V(0.56 * side, 2.74, 0.32),
					V(0.3 * side, 2.7, 0.55),
					V(0, 2.67, 0.6),
				},
				wide = 0.055,
				lift = 0.022,
				colour = c.accent,
				steps = 16,
			})
			w:Put(pipe, { name = "piping", line = 0.012 })
		end

		-- The star on the back, and two small ones as buttons in front.
		local star = Patch.star(0.34, 0.48, 5)
		w:Put(
			Patch.on(jacket, {
				at = V(0, 2.4, 1),
				way = V(0, 0, -1),
				outline = star,
				lift = 0.045,
				bevel = 0.84,
				colour = c.accent,
			}),
			{ name = "star", finish = "satin", line = 0.018 }
		)
		local small = Patch.star(0.2, 0.48, 5)
		w:Put(
			Patch.on(jacket, {
				at = V(0, 2.4, 1.0),
				way = V(0, 0, -1),
				outline = small,
				lift = 0.07,
				bevel = 0.8,
				colour = c.metal,
			}),
			{ name = "star", finish = "gold", line = 0.012 }
		)
		w:Put(
			Patch.on(jacket, {
				at = V(-0.3, 2.42, -1),
				way = V(0, 0, 1),
				outline = Patch.star(0.12, 0.5, 5, 8),
				lift = 0.04,
				bevel = 0.8,
				colour = c.metal,
			}),
			{ name = "star", finish = "gold", line = 0.014 }
		)
	end,
}
