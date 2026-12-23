--!native
-- Comet Scarf: two turns around the neck and two long ends that fly behind her, from the accent colour into light.
local V = Vector3.new

return {
	id = "comettail",
	slot = "neck",
	name = "Comet Scarf",
	set = "stormstar",
	tier = 3,
	channels = { "accent", "metal" },
	make = function(w)
		local Shape, Lock, Cut = w.Shape, w.Lock, w.Cut
		local c = w.colours
		local mix = Shape.Colour.mix
		local deep = Cut.shade(c.accent, 0.9)

		-- The turns: two soft rolls, pulled down in front, with folds that run a little askew.
		local Form = w.Field
		local rows = {
			{ 2.84, 0.4, 0.4, 0.38 },
			{ 2.88, 0.52, 0.52, 0.5 },
			{ 2.99, 0.58, 0.58, 0.55 },
			{ 3.09, 0.52, 0.52, 0.49 },
			{ 3.1, 0.47, 0.47, 0.44 },
			{ 3.13, 0.51, 0.5, 0.48 },
			{ 3.22, 0.53, 0.51, 0.49 },
			{ 3.31, 0.46, 0.44, 0.42 },
			{ 3.33, 0.36, 0.34, 0.33 },
		}
		local cloth = w.Loft.make(rows, {
			sides = 20,
			crisp = 50,
			bottom = false,
			top = false,
			colour = function(row)
				if row == 4 or row == 8 then
					return deep
				end
				return c.accent
			end,
			lift = function(degrees, row)
				local front = math.max(0, math.cos(math.rad(degrees)))
				local down = if row <= 4 then 0.13 else 0.08
				return -down * front * front + 0.018 * math.sin(math.rad(degrees * 3 + row * 40))
			end,
			wave = function(degrees, row)
				return 1 + 0.035 * math.sin(math.rad(degrees * 5 + row * 55))
			end,
		})
		w:Put(cloth, { name = "scarf", bind = "waist", thin = 0.25 })
		w:Cover(Form.column({ { 2.86, 0.48, 0.44, 0.44 }, { 3.32, 0.4, 0.38, 0.38 } }, 0.03))

		-- The ends: they grow out of a knot at the back of her left shoulder.
		local knot = w.Skin.over(
			Form.egg(-0.24, 3.06, 0.42, 0.15, 0.13, 0.13),
			{ -0.45, 2.88, 0.24, -0.04, 3.24, 0.6 },
			0.1,
			{ colour = c.accent }
		)
		w:Put(knot, { name = "scarf", bind = "waist" })
		local function tail(path: any, wide: number, twist: number)
			local shape, curve = Lock.make({
				path = path,
				wide = { wide * 0.5, wide * 0.92, wide, wide * 1.04, wide * 1.08, 0 },
				thick = { 0.36, 0.22, 0.18, 0.16, 0.16, 0.2 },
				out = V(0, 0.2, 1),
				rings = 8,
				flat = true,
				twist = twist,
				across = { -1, 1 },
				lines = { -0.62, 0.62 },
				lineWide = 0.07,
				lineTo = 0.95,
				colour = function(t)
					local share = math.clamp((t - 0.45) / 0.55, 0, 1)
					return mix(c.accent, c.metal, share * share)
				end,
				line = function(t)
					return mix(0xFFFFFF, c.metal, math.clamp(t * 0.6, 0, 1))
				end,
			})
			local chain = w:Chain({
				name = "scarf",
				kind = "cloth",
				above = "waist",
				points = Lock.along(curve, 6),
				stiff = 0.12,
				damp = 0.5,
				heavy = 0.5,
				wind = 1.6,
			})
			w:Put(shape, { name = "scarfend", bind = chain, home = "waist" })
		end
		tail({
			V(-0.26, 3.06, 0.46),
			V(-0.42, 2.8, 0.78),
			V(-0.62, 2.3, 0.98),
			V(-0.8, 1.7, 1.08),
			V(-0.92, 1.15, 1.3),
		}, 0.36, 14)
		tail({
			V(-0.2, 3.04, 0.46),
			V(-0.16, 2.72, 0.76),
			V(-0.14, 2.2, 0.9),
			V(-0.02, 1.62, 1.0),
			V(0.12, 1.28, 1.2),
		}, 0.32, -16)
	end,
}
