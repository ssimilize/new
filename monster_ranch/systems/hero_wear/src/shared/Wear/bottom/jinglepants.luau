--!native
-- Jingle Trousers: very wide dark red trousers, gathered at the ankle, and a twisted golden rope with a round bell.
-- All places are read off the sheet (tools/cells.py foxlantern grid).
local Sweep = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Sweep)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Torso = require(script.Parent.Parent.Parent.Build.Torso)
local V = Vector3.new

local INK = 0.034

return {
	id = "jinglepants",
	slot = "bottom",
	name = "Jingle Trousers",
	set = "foxlantern",
	tier = 3,
	channels = { "second", "metal", "accent" },
	seat = "own", -- pockets lower than those the kit draws: the cloth over the hips covers their place
	make = function(w)
		local Field, Cut, Loft = w.Field, w.Cut, w.Loft
		local c = w.colours
		local wine, gold = c.second, c.metal
		local flap = w.Colour.mix(wine, c.accent, 0.42)
		local pale = w.Colour.mix(gold, 0xFFFFFF, 0.55)

		local hips = Field.column({
			{ 1.5, 0.3, 0.3, 0.3 },
			{ 1.62, 0.5, 0.44, 0.44 },
			{ 1.8, 0.565, 0.47, 0.465 },
			{ 1.95, 0.53, 0.45, 0.43 },
			{ 2.1, 0.47, 0.41, 0.38 },
			{ 2.22, 0.43, 0.38, 0.35 },
		}, 0.08)
		local pillow = Field.column({
			{ 0.61, 0.225, 0.27, 0.32, 0.315 },
			{ 0.68, 0.245, 0.315, 0.37, 0.32 },
			{ 0.76, 0.3, 0.39, 0.44, 0.345 },
			{ 0.85, 0.345, 0.47, 0.51, 0.365 },
			{ 0.95, 0.362, 0.53, 0.55, 0.385 },
			{ 1.06, 0.365, 0.555, 0.565, 0.388 },
			{ 1.22, 0.35, 0.56, 0.56, 0.372 },
			{ 1.4, 0.318, 0.55, 0.535, 0.34 },
			{ 1.58, 0.315, 0.52, 0.5, 0.305 },
			{ 1.75, 0.3, 0.485, 0.47, 0.285 },
			{ 1.9, 0.26, 0.42, 0.41, 0.27 },
		}, 0.05)
		local function leg(x: number, y: number, z: number): number
			return pillow(x, y, z) * 0.75
		end
		local half = Field.both(0.02, Field.join(0.08, hips, leg), Field.plane(-1, 0, 0, -0.013)) -- (the ink of both halves fills the gap)
		-- A shorter red cloth over the hips, open in front.
		local function cloth(x: number, y: number, z: number): number
			local side = math.deg(math.atan2(math.abs(x), -z))
			return math.min(y - 1.8 - 0.03 * math.sin(side * 0.09), (side - 32) * 0.008)
		end
		local shape = w.Skin.over(
			Lay.swell(w, half, cloth, 0.03),
			{ -0.06, 0.55, -0.62, 0.85, 2.3, 0.65 },
			0.165,
			{ colour = wine }
		)
		Lay.on(w, shape, cloth, flap, INK)
		local function side(x: number, z: number): number
			return 0.022 - math.abs(math.atan2(math.abs(x), -z) - 1.2) * 0.5
		end
		-- A slit at the side, where the sleeve hangs against her hip.
		Cut.split(shape, function(x, y, z)
			return if z < 0 and y > 1.5 then side(x, z) else -1
		end, w.ink)
		-- Two pockets behind.
		local function pocket(x: number, y: number, z: number): number
			if z < 0.1 then
				return -1
			end
			local off = math.abs(x - 0.29)
			return math.min(0.145 - off, 1.62 - y, y - 1.33 - 0.32 * off)
		end
		Cut.split(shape, pocket, Cut.shade(wine, 0.8))
		Cut.line(shape, pocket, if w.far then 0.04 else 0.028, w.ink)
		-- Creases from there, and a hem.
		if not w.far then
			Cut.split(
				shape,
				Cut.strokes({
					{
						{ V(0.01, 1.64, -0.5), V(0.07, 1.585, -0.52), V(0.16, 1.57, -0.54) },
						{ 0.011, 0.01, 0 },
					},
				}),
				w.ink
			)
		end
		w:Put(shape, {
			name = "trousers",
			pair = true,
			bind = "half",
			thin = 1.7,
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					-- Round below, along the inside of the leg, under the rope and the cloth of the hips.
					local low = 0.85 + 1.1 * (x - 0.39) ^ 2 + 0.4 * z * z - y
					local inner = if y < 1.6 then 0.09 - x + 0.12 * math.max(0, 1.1 - y) else -1
					local under = math.min(1.8 - y, y - 1.74, cloth(x, 1.85, z))
					return math.max(low, inner, under, y - 1.99)
				end,
			},
		})
		-- Closes the gap between both halves: from below, in the dive, one looked through it.
		w:Put(
			Loft.make(
				{ { 1.48, 0.02, 0.38, 0.38 }, { 1.62, 0.02, 0.43, 0.42 }, { 2.1, 0.02, 0.36, 0.33 } },
				{ sides = 6, top = false, colour = w.ink }
			),
			{ name = "gusset", bind = Torso.bind(w), line = false, tones = false, thin = false }
		)
		w:Cover(Field.grow(Field.join(0.08, hips, Field.pair(pillow)), 0.05))
		w:Cover(Field.both(0, Field.grow(hips, 0.13), Field.plane(0, 1, 0, 2.03)))

		-- The rope: two turns, one above the other, their strands painted; it sinks into the cloth, so its line is painted too.
		local LOW, HIGH, MANY = { 2.06, 0.06 }, { 2.215, 0.088 }, 15
		local rope = Loft.make({
			{ 1.985, 0.49, 0.45, 0.4 },
			{ 2.02, 0.55, 0.505, 0.465 },
			{ 2.085, 0.56, 0.515, 0.475 },
			{ 2.13, 0.52, 0.49, 0.45 },
			{ 2.18, 0.545, 0.53, 0.465 },
			{ 2.255, 0.545, 0.53, 0.465 },
			{ 2.325, 0.465, 0.47, 0.4 },
		}, {
			sides = if w.far then 14 else 26,
			bottom = false,
			top = false,
			crisp = 80,
			colour = gold,
		})
		-- Studs to the nearest line between two strands; which side of it.
		local function strand(x: number, y: number, z: number): number
			local turn, lean = if y > 2.127 then HIGH else LOW, if y > 2.127 then 1 else -1
			local v = (y - turn[1]) / turn[2]
			local a = math.atan2(x, -z) * MANY / 6.2832 + lean * 0.6 * v + 0.5
			return ((a + 0.5) % 1 - 0.5) * 6.2832 / MANY * 0.53
		end
		if not w.far then
			Cut.split(rope, function(x, y, z)
				return 0.013 - math.abs(strand(x, y, z)) * 0.8
			end, w.ink)
		end
		Cut.split(rope, function(x, y, z)
			-- Each strand is round: narrow at the lines between them.
			local neck = 0.02 * math.max(0, 1 - math.abs(strand(x, y, z)) / 0.08) ^ 2
			return math.min(math.abs(y - HIGH[1]) - HIGH[2], math.abs(y - LOW[1]) - LOW[2]) + neck
		end, w.ink)
		Cut.split(rope, function(x, _, z)
			return if z < 0 then 0.035 - math.abs(math.atan2(math.abs(x), -z) - 1.3) * 0.5 else -1
		end, w.ink)
		w:Put(rope, {
			name = "rope",
			bind = Torso.bind(w), -- (a raised arm would pull at it)
			-- At the sides, where the sleeves hang through it, its line is the painted one.
			line = if w.far
				then INK
				else function(x: number): number
					return INK * math.clamp((0.51 - math.abs(x)) / 0.06, 0, 1)
				end,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local turn = if y > 2.127 then HIGH else LOW
					return math.max(turn[1] - turn[2] * 0.4 - y, 0.022 - math.abs(strand(x, y, z) - 0.03))
				end,
			},
		})
		w:Cover(Field.column({ { 1.98, 0.56, 0.5, 0.46 }, { 2.34, 0.55, 0.5, 0.45 } }, 0.02))

		-- Two ends hang from the knot, each closed with a tassel.
		local function finish(path: { Vector3 })
			local WIDE = { 0.05, 0.056, 0.056, 0.056, 0.05, 0.088, 0.1, 0.085 }
			local rope, curve = Sweep.make({
				path = path,
				wide = WIDE,
				out = V(0, 0, -1),
				sides = if w.far then 5 else 8,
				rings = if w.far then 7 else 14,
				ends = { 0, 0.6 },
				colour = gold,
				wave = function(t, degrees)
					return if t < 0.6 then 1 + 0.12 * math.cos(math.rad(2 * degrees + 1100 * t)) else 1
				end,
			})
			local top, tie = path[1].Y, path[4].Y
			local function middle(y: number): (number, number)
				for i = 2, #curve do
					if curve[i].Y <= y then
						local p, q = curve[i - 1], curve[i]
						local k = math.clamp((p.Y - y) / math.max(p.Y - q.Y, 1e-6), 0, 1)
						return p.X + (q.X - p.X) * k, p.Z + (q.Z - p.Z) * k
					end
				end
				return curve[#curve].X, curve[#curve].Z
			end
			local function around(x: number, y: number, z: number): number
				local mx, mz = middle(y)
				return math.atan2(x - mx, -(z - mz))
			end
			if not w.far then
				Cut.split(rope, function(x, y, z)
					if y < tie then
						return 0.011 - (tie - y)
					end
					local a = around(x, y, z) + (y - top) * 21
					return 0.011 - math.abs((a / math.pi + 0.5) % 1 - 0.5) * 0.105
				end, w.ink)
				-- Threads of the tassel.
				Cut.split(rope, function(x, y, z)
					return math.min(
						0.007 - math.abs((around(x, y, z) / 0.8 + 0.2) % 1 - 0.5) * 0.075,
						tie - 0.13 - y
					)
				end, w.ink)
			end
			local chain = w:Chain({
				name = "rope",
				kind = "cloth",
				above = "root",
				points = w.Lock.along(curve, 3),
				stiff = 0.35,
				damp = 0.5,
				heavy = 0.8,
				wind = 0.7,
			})
			w:Put(rope, {
				name = "end",
				bind = chain,
				home = "waist",
				line = INK,
				tones = {
					tint = Lay.tone,
					drawn = function(x: number, y: number, _: number): number
						local mx = middle(y)
						return if y > tie
							then mx - x - 0.012
							else math.max(mx - x - 0.045, path[5].Y + 0.05 - y)
					end,
				},
			})
		end
		finish({
			V(0.05, 2.14, -0.5),
			V(0.21, 2.07, -0.57),
			V(0.31, 1.9, -0.62),
			V(0.365, 1.68, -0.65),
			V(0.4, 1.4, -0.665),
		})
		finish({
			V(-0.05, 2.14, -0.5),
			V(-0.2, 2.07, -0.57),
			V(-0.3, 1.9, -0.62),
			V(-0.35, 1.69, -0.65),
			V(-0.385, 1.42, -0.665),
		})

		-- The knot.
		local K = V(0, 2.185, -0.575)
		local knot = w.Skin.over(
			Field.egg(K.X, K.Y, K.Z, 0.11, 0.13, 0.085),
			{ -0.2, K.Y - 0.2, K.Z - 0.15, 0.2, K.Y + 0.2, K.Z + 0.15 },
			0.085,
			{ colour = gold }
		)
		for i = -1, 1, 2 do
			Cut.line(knot, function(x, y)
				return x - i * (0.036 - 0.6 * (y - K.Y) ^ 2)
			end, 0.02, w.ink)
		end
		-- Its line above, where the cloth lies in front of the ink.
		Cut.split(knot, function(x, y)
			return math.min(math.sqrt((x - K.X) ^ 2 + (y - K.Y) ^ 2) - 0.12, y - K.Y - 0.02)
		end, w.ink)
		w:Put(knot, {
			name = "knot",
			bind = Torso.bind(w),
			far = false,
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(_, y)
					return K.Y - 0.06 - y
				end,
			},
		})

		-- The bell hangs from it and swings.
		local B, R = V(0, 1.905, -0.72), 0.235
		local bell = w.Skin.over(
			Field.ball(B.X, B.Y, B.Z, R),
			{ B.X - R, B.Y - R, B.Z - R, B.X + R, B.Y + R, B.Z + R },
			if w.far then 0.14 else 0.12,
			{ colour = gold }
		)
		local function belt(y: number, z: number): number
			return y - B.Y - 0.045 + 0.12 * (z - B.Z + R) -- it leans to the front
		end
		if not w.far then
			Cut.line(bell, function(_, y, z)
				return belt(y, z)
			end, 0.018, w.ink)
			Cut.line(bell, function(_, y, z)
				return belt(y, z) - 0.045
			end, 0.014, w.ink)
		end
		-- The slot: a round hole and a cut below it.
		Cut.split(bell, function(x, y, z)
			if z > B.Z then
				return -1
			end
			local hole = 0.05 - math.sqrt((x * 0.85) ^ 2 + ((y - B.Y + 0.065) * 1.35) ^ 2)
			local slot = math.min(0.017 - math.abs(x), B.Y - 0.065 - y, y - B.Y + 0.2)
			return math.max(hole, slot)
		end, w.ink)
		Cut.split(bell, function(x, y, z)
			return if z > B.Z
				then -1
				else 0.034 - math.sqrt(((x - 0.09) * 0.8) ^ 2 + ((y - B.Y - 0.145) * 1.4) ^ 2)
		end, pale)
		local swing = w:Chain({
			name = "bell",
			kind = "cloth",
			above = "root",
			points = { V(0, 2.16, -0.56), V(0, 1.66, -0.74) },
			stiff = 0.45,
			damp = 0.35,
			heavy = 0.9,
			wind = 0.4,
		})
		swing.rigid = true
		w:Put(bell, {
			name = "bell",
			bind = swing,
			home = "waist",
			far = true,
			thin = not w.far and 1,
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					-- A crescent below, on the side away from the light.
					return math.sqrt((x - 0.05) ^ 2 + (y - B.Y - 0.06) ^ 2 + (z - B.Z + 0.03) ^ 2) - R * 0.98
				end,
			},
		})
	end,
}
