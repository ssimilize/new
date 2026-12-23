--!native
-- Breeze Wrap: a white wrap without sleeves over a pine green undersuit, mint borders, and a sash whose two ends play in the
-- wind.
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Skirt = require(script.Parent.Parent.Parent.Build.Skirt)
local V = Vector3.new

return {
	id = "breezewrap",
	slot = "top",
	name = "Breeze Wrap",
	set = "paperwind",
	tier = 3,
	channels = { "main", "second", "tip" },
	make = function(w)
		local Field, Cut, Loft, Lock, Patch = w.Field, w.Cut, w.Loft, w.Lock, w.Patch
		local c = w.colours
		local white, pine, mint = c.main, c.second, c.tip
		local tint = Lay.tinted(w)
		local bind = w.Figure.bind
		local arm = bind("rightshoulder"):Inverse()
		local function down(x: number, y: number, z: number): number
			return if math.abs(x) > 0.38 then -(arm * V(math.abs(x), y, z)).Y else -1
		end

		local trunk = Field.column({
			{ 1.86, 0.49, 0.385, 0.405 },
			{ 2.1, 0.485, 0.38, 0.39 },
			{ 2.4, 0.53, 0.415, 0.41 },
			{ 2.68, 0.54, 0.41, 0.41 },
			{ 2.88, 0.44, 0.355, 0.365 },
			{ 3.04, 0.345, 0.31, 0.32 },
		}, 0.1)
		local right =
			Field.put(Field.rod({ 0, 0.02, 0 }, { 0, -1.16, 0 }, 0.24, 0.215), bind("rightshoulder"))
		local suit = Field.join(0.07, trunk, right, Field.flip(right))
		-- Where the vest lies: up to the armhole. Two panels cross in front, her left one on top.
		local function vest(x: number, y: number, z: number): number
			-- The sleeve is where the arm is nearer than the trunk.
			return math.max(0.09 - down(x, y, z), (right(math.abs(x), y, z) - trunk(x, y, z)) * 0.8)
		end
		local function slope(x: number, y: number): number
			return (x + 0.25) * 0.842 + (y - 2.98) * 0.539 -- above 0 beside the panel, towards the neck
		end
		local function neck(x: number, y: number, z: number): number
			return if z < 0 then math.min(slope(x, y), slope(-x, y)) else y - 2.985
		end
		local form = Lay.swell(w, suit, vest, 0.055)
		local body = w.Skin.over(form, { -1.6, 1.88, -0.6, 1.6, 3.16, 0.6 }, 0.13, { colour = white })
		-- The panel below, then the one over it, each with its border.
		Lay.trim(w, body, function(x, y, z)
			return if z < 0 then -slope(-x, y) else -0.4
		end, 0.085, mint)
		Cut.split(body, function(x, y, z)
			return if z < 0 then math.min(-slope(x, y), 0.2) else -0.4
		end, white)
		Lay.trim(w, body, function(x, y, z)
			return if z < 0 then -slope(x, y) else 2.985 - y
		end, 0.085, mint)
		Cut.split(body, neck, pine)
		Lay.on(w, body, function(x, y, z)
			return -vest(x, y, z)
		end, pine)
		-- A seam near the armhole, folds where the arm bends.
		Cut.line(body, function(x, y, z)
			return vest(x, y, z) - 0.075
		end, 0.013, Cut.shade(white, 1.1))
		local folds = Cut.strokes({
			{ { V(-0.6, 2.56, 0), V(-0.62, 2.3, 0), V(-0.56, 1.95, 0) }, { 0.04, 0.14, 0.13 }, true },
			{ { V(0.6, 2.56, 0), V(0.62, 2.36, 0), V(0.56, 2.05, 0) }, { 0.03, 0.06, 0.03 }, true },
			{ { V(0.32, 2.12, -0.42), V(0.34, 2.22, -0.43), V(0.4, 2.36, -0.42) }, { 0.03, 0.02, 0 } },
			{ { V(-0.3, 2.12, 0.42), V(-0.3, 2.22, 0.43), V(-0.34, 2.36, 0.42) }, { 0.03, 0.02, 0 } },
			{ { V(0.24, 2.12, 0.42), V(0.25, 2.2, 0.43), V(0.29, 2.32, 0.43) }, { 0.026, 0.018, 0 } },
		}, form)
		local sleeve = Lay.shade(vest, function(x, y, z)
			-- Along the under side of the sleeve.
			local far = down(x, y, z)
			if far < 0.1 then
				return -1
			end
			return -(arm * V(math.abs(x), y, z)).X - 0.1
		end)
		w:Put(body, {
			name = "vest",
			-- No outline in the fold of the armpit: it would stick out in shreds.
			line = if w.far
				then nil
				else function(x, y, z)
					local far = down(x, y, z)
					if
						far > 0.12
						and right(math.abs(x), y, z) - trunk(x, y, z) < 0.12
						and trunk(x, y, z) < 0.09
					then
						return 0
					end
					return 0.03
				end,
			tones = {
				tint = tint,
				drawn = function(x: number, y: number, z: number): number
					return math.max(
						if vest(x, y, z) < 0.03 then sleeve(x, y, z) else folds(x, y, z),
						math.min(y - 2.95, 0.42 - math.abs(x)),
						if z < 0 and math.abs(x) < 0.45 and slope(x, y) > 0 then 0.045 - slope(x, y) else -1
					)
				end,
			},
		})
		w:Cover(suit)

		-- Below the sash: short, its two panels crossed as above, each corner a little lower.
		local HEM = 1.5
		local function hang(degrees: number): number
			-- 0 = front, 90 = her right: the corner of the upper panel lies on her right thigh.
			local a = (degrees + 180) % 360 - 180
			return -0.11 * math.exp(-((a - 24) / 26) ^ 2) - 0.05 * math.exp(-((math.abs(a) - 180) / 40) ^ 2)
		end
		local tails, over = Skirt.make(w, {
			rows = {
				{ 2.02, 0.515, 0.41, 0.425 },
				{ 1.86, 0.555, 0.455, 0.47 },
				{ 1.68, 0.655, 0.53, 0.55 },
				{ HEM, 0.72, 0.58, 0.6 },
			},
			sides = 40,
			folds = { 6, 0.016 },
			colour = white,
			inside = Cut.shade(white, 1.1),
			thick = 0.04,
			lift = function(degrees, i)
				return if i == 4 then hang(degrees) elseif i == 3 then hang(degrees) * 0.4 else 0
			end,
		})
		local inside = Skirt.inside
		local function low(x: number, y: number, z: number): number
			return y - HEM - hang(math.deg(math.atan2(x, -z * 1.19)))
		end
		-- The edge of the upper panel runs on under the sash.
		local function flap(x: number, y: number, z: number): number
			return if z < 0 then (0.33 - x) * 0.96 + (y - 1.9) * 0.28 else -0.4
		end
		Lay.trim(w, tails, function(x, y, z, a, _, k)
			return if inside(x, z, a, k) then -0.4 else low(x, y, z) + 0.012
		end, 0.085, mint)
		Cut.split(tails, function(x, y, z, a, _, k)
			return if inside(x, z, a, k)
					or z > 0
					or x < 0
				then -0.4
				else math.min(flap(x, y, z), low(x, y, z) - 0.085)
		end, white)
		Lay.trim(w, tails, function(x, y, z, a, _, k)
			return if inside(x, z, a, k)
					or z > 0
					or x < 0
				then -0.4
				else math.min(flap(x, y, z), low(x, y, z) + 0.02)
		end, 0.085, mint)
		local pleat = Cut.strokes({
			{ { V(-0.44, 1.5, -0.42), V(-0.41, 1.68, -0.38), V(-0.38, 1.86, -0.34) }, { 0.05, 0.03, 0 } },
			{ { V(-0.6, 1.5, 0.22), V(-0.56, 1.66, 0.2), V(-0.53, 1.84, 0.18) }, { 0.055, 0.03, 0 } },
			{ { V(0.2, 1.48, 0.57), V(0.19, 1.66, 0.52), V(0.17, 1.84, 0.46) }, { 0.045, 0.03, 0 } },
			{ { V(-0.22, 1.48, 0.57), V(-0.2, 1.64, 0.53), V(-0.19, 1.8, 0.47) }, { 0.045, 0.028, 0 } },
		}, over)
		w:Put(tails, {
			name = "tails",
			bind = Skirt.bind(w, 1.98, HEM),
			line = function(_, y)
				return if y > 1.97 then 0 else 0.026
			end,
			tones = {
				tint = tint,
				drawn = function(x, y, z, a, _, k): number
					return if inside(x, z, a, k) then -1 else math.max(pleat(x, y, z), y - 1.855)
				end,
			},
		})

		-- The sash: two turns, a knot on her left, two ends.
		local sash = Loft.make({
			{ 1.875, 0.52, 0.42, 0.44 },
			{ 1.885, 0.572, 0.468, 0.485 },
			{ 1.99, 0.578, 0.472, 0.488 },
			{ 2.09, 0.56, 0.455, 0.468 },
			{ 2.1, 0.5, 0.4, 0.41 },
		}, { sides = 30, bottom = false, top = false, crisp = 70, colour = mint })
		local deep = Cut.shade(mint, 1.1)
		Cut.line(sash, function(x, y, z)
			return y - 2.005 - 0.03 * math.sin(math.atan2(x, -z) * 2 + 0.6)
		end, 0.018, deep)
		w:Put(sash, {
			name = "sash",
			tones = {
				drawn = Cut.strokes({
					{
						{ V(-0.34, 1.98, -0.42), V(-0.44, 2.03, -0.36), V(-0.54, 2.05, -0.24) },
						{ 0.036, 0.022, 0 },
					},
					{
						{ V(-0.06, 1.95, -0.5), V(0.08, 1.92, -0.5), V(0.26, 1.93, -0.46) },
						{ 0.036, 0.022, 0 },
					},
				}),
			},
		})
		local knot =
			Patch.on(Field.column({ { 1.8, 0.575, 0.47, 0.485 }, { 2.2, 0.575, 0.47, 0.485 } }, 0.02), {
				at = V(-0.2, 1.995, -1),
				way = V(0, 0, 1),
				outline = Patch.oval(0.1, 0.12, 14),
				lift = 0.08,
				dome = 0.045,
				bevel = 0.72,
				rings = 2,
				colour = mint,
			})
		Cut.line(knot, function(x, y)
			return x + 0.21 + 0.25 * (y - 1.99)
		end, 0.018, deep)
		w:Put(knot, { name = "sash", far = false, line = 0.022 })
		local function ribbon(path: any, wide: number, twist: number)
			local shape, curve = Lock.make({
				path = path,
				wide = { wide * 0.6, wide * 0.95, wide * 1.05, wide * 1.12, wide * 0.25 },
				thick = { 0.3, 0.2, 0.18, 0.16, 0.16 },
				out = V(0, 0, -1),
				rings = 8,
				flat = true,
				twist = twist,
				across = { -1, 1 },
				colour = mint,
			})
			local half = wide / 2
			shape.rules = {
				{
					field = function(_, _, _, _, _, _, p, q)
						return (-0.35 - q + 0.3 * math.sin(p * 9 + twist)) * half
					end,
					inside = deep,
				},
			}
			local chain = w:Chain({
				name = "sash",
				kind = "cloth",
				above = "root",
				points = Lock.along(curve, 4),
				stiff = 0.22,
				damp = 0.5,
				heavy = 0.6,
				wind = 1.3,
			})
			w:Put(shape, { name = "sashend", far = false, bind = chain, home = "waist", tones = false })
		end
		ribbon(
			{ V(-0.2, 1.97, -0.6), V(-0.24, 1.7, -0.7), V(-0.3, 1.42, -0.74), V(-0.38, 1.16, -0.76) },
			0.23,
			8
		)
		ribbon(
			{ V(-0.24, 1.97, -0.58), V(-0.38, 1.76, -0.64), V(-0.5, 1.56, -0.66), V(-0.62, 1.38, -0.66) },
			0.2,
			-12
		)
	end,
}
