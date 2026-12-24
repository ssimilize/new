--!native
-- Hoard Mail: black armour of big round scales with golden rims, and a layered plate on each shoulder.
-- Places are read off the sheet, by eye: black cloth has few areas for tools/cells.py.
local Arm = require(script.Parent.Parent.Parent.Build.Arm)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Plate = require(script.Parent.Parent.Parent.Build.Plate)

local INK, RIM = 0.034, 0.19

return {
	id = "hoardmail",
	slot = "top",
	name = "Hoard Mail",
	set = "dragonlord",
	tier = 4,
	channels = { "main", "metal" },
	make = function(w)
		local Cut = w.Cut
		local c = w.colours
		local black, gold = c.main, c.metal

		local arm = Arm.make(w, {
			trunk = {
				{ 2.0, 0.46, 0.42, 0.37 },
				{ 2.2, 0.47, 0.445, 0.38 },
				{ 2.4, 0.49, 0.48, 0.4 },
				{ 2.62, 0.505, 0.505, 0.41 },
				{ 2.8, 0.49, 0.48, 0.4 },
				{ 2.92, 0.44, 0.4, 0.37 },
				{ 3.02, 0.365, 0.33, 0.34 },
				{ 3.1, 0.345, 0.32, 0.34 },
				{ 3.17, 0.335, 0.31, 0.335 },
			},
			long = 0.62,
			r = 0.225,
			r2 = 0.2,
		})
		local body = w.Skin.over(arm.form, { -1.2, 1.95, -0.65, 1.2, 3.2, 0.6 }, 0.15, { colour = black })
		Cut.line(body, arm.hole, INK, w.ink)

		-- ── The scales, from below to above ──
		local mail = Plate.new(w, { cloth = black, gold = gold, line = INK })
		local function around(x: number, z: number): number
			return Plate.around(x, z, 0.5, 0.48)
		end
		-- The same outline on her front and on her back.
		local function both(rule: (number, number) -> number): any
			return function(x, y, z)
				if arm.hole(x, y, z) < 0.02 then
					return -0.3
				end
				local u = math.abs(around(x, z))
				return rule(if u > 0.754 then 1.508 - u else u, y)
			end
		end
		local function front(rule: (number, number) -> number): any
			return function(x, y, z)
				return if z < 0 then rule(around(x, z), y) else -0.3
			end
		end
		mail.scale(body, both(Plate.shield(0, 2.46, 0.31, 0.265, 0.45)), function(_, y)
			return 0.13 * math.clamp((2.54 - y) / 0.1, 0, 1)
		end)
		mail.scale(body, both(Plate.oval(0.345, 2.735, 0.245, 0.3)), function(x, y, z)
			local u = math.abs(around(x, z))
			u = if u > 0.754 then 1.508 - u else u
			-- Broad at its outer and lower side, nothing towards the middle.
			return 0.105 * math.clamp((u - 0.27 - (y - 2.6) * 0.75) / 0.14, 0, 1)
		end)
		local heart = Plate.shield(0, 2.79, 0.165, 0.2, 0.4)
		mail.gold(
			body,
			front(function(u, v)
				return math.min(heart(u, v), 2.9 - v)
			end)
		)
		Lay.on(w, body, front(Plate.oval(0, 2.86, 0.095, 0.095)), black, INK * 0.7)
		-- The yoke, and over it the collar with a thin rim.
		mail.gold(
			body,
			front(function(u, v)
				local a = math.abs(u)
				return math.min(v - 2.85 - 0.13 * a, 2.905 + 0.46 * a - v)
			end)
		)
		if not w.far then
			mail.gold(
				body,
				front(function(u, v)
					return 0.024 - math.abs(v - 2.995 - 0.5 * math.abs(u)) * 0.89
				end)
			)
		end

		Lay.on(
			w,
			body,
			front(function(u, v)
				return v - 3.09 - 0.42 * math.abs(u)
			end),
			c.skin,
			INK
		)

		-- What lies on it: the shade under each plate.
		local cap, edge = Plate.cap(w, {
			at = { 0.7, 2.91, 0 },
			size = { 0.345, 0.3, 0.42 },
			way = { 0.63, 0.78 },
			cut = 0.12,
			bulge = 0.18,
		})
		local function near(x: number, y: number, z: number): number
			return cap(math.abs(x), y, z)
		end
		w:Put(body, {
			name = "mail",
			line = INK,
			thin = 1.3,
			tones = {
				tint = Lay.tone,
				drawn = mail.shade(function(x: number, y: number, z: number): number
					local hole = arm.hole(x, y, z)
					local under = 0.1 - near(x, y + 0.04, z)
					if hole < 0 then
						local _, p = arm.down(x, y, z)
						return math.max(under, -p.X - 0.1)
					end
					return math.max(under, 0.06 - hole)
				end),
			},
		})
		w:Cover(function(x, y, z)
			return math.max(arm.form(x, y, z) - 0.07, y - 3.12)
		end)

		-- ── A plate on the shoulder: three layers of scales, a thick golden rim ──
		local shell = w.Skin.over(cap, { 0.3, 2.5, -0.5, 1.1, 3.3, 0.5 }, 0.13, { colour = black })
		local layers = Plate.new(w, { cloth = black, gold = gold, line = INK })
		local function lies(rule: (number, number) -> number): any
			return function(x, y, z)
				local up, u, v = edge(x, y, z)
				return if up < 0.05 then -0.3 else rule(math.abs(u), v)
			end
		end
		if not w.far then
			layers.scale(shell, lies(Plate.oval(0.19, 0.38, 0.19, 0.22)))
			layers.scale(shell, lies(Plate.oval(0.34, 0.5, 0.19, 0.24)), function(x, y, z)
				local _, u, v = edge(x, y, z)
				return 0.075 * math.clamp((math.abs(u) - 0.27 + 0.4 * (0.45 - v)) / 0.05, 0, 1)
			end)
		end
		layers.scale(shell, lies(Plate.oval(0, 0.52, 0.23, 0.25)), 0.08)
		local function rim(x: number, y: number, z: number): number
			return RIM - (edge(x, y, z))
		end
		Lay.on(w, shell, rim, gold, INK)
		-- Its underside, seen when she lifts an arm.
		Lay.on(w, shell, function(x, y, z)
			return -(edge(x, y, z))
		end, Lay.tone(Lay.tone(black)), INK)
		local index = w.Figure.INDEX
		w:Put(shell, {
			name = "shoulder",
			pair = true,
			line = INK,
			bind = Plate.on(index.waist, index.rightshoulder, index.leftshoulder, 0.3),
			tones = {
				tint = Lay.tone,
				drawn = layers.shade(function(x, y, z)
					local up = edge(x, y, z)
					return if up < RIM then 0.035 - up else RIM + 0.05 - up
				end),
			},
		})
	end,
}
