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

		-- The turns: a soft roll, pulled down in front.
		local function roll(y: number, r: number, dip: number, turn: number)
			local points = {}
			for i = 0, 15 do
				local a = math.rad(i / 16 * 360)
				local front = math.max(0, math.cos(a))
				points[i + 1] = V(
					math.sin(a) * r,
					y - dip * front * front + 0.02 * math.sin(a * 3 + turn),
					-math.cos(a) * r * 0.92 + 0.01
				)
			end
			return points
		end
		local Form = w.Field
		local rolls = {}
		for k, one in { { 3.02, 0.41, 0.15, 0.13, 0 }, { 3.2, 0.37, 0.135, 0.07, 1.5 } } do
			local points = roll(one[1], one[2], one[4], one[5])
			local rods = {}
			for i, p in points do
				local q = points[i % #points + 1]
				rods[i] = Form.rod({ p.X, p.Y, p.Z }, { q.X, q.Y, q.Z }, one[3])
			end
			rolls[k] = Form.join(0.04, table.unpack(rods))
		end
		local both = Form.join(0.02, rolls[1], rolls[2])
		local cloth = w.Skin.over(both, { -0.64, 2.7, -0.64, 0.64, 3.42, 0.62 }, 0.125, { colour = c.accent })
		-- Between the two turns it is dark.
		Cut.split(cloth, function(x, y, z)
			local front = math.max(0, -z / math.max(math.sqrt(x * x + z * z), 1e-4))
			return 0.03 - math.abs(y - 3.125 + 0.1 * front * front)
		end, deep)
		w:Put(cloth, { name = "scarf", bind = "waist" })
		w:Cover(both)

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
				damp = 0.35,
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
