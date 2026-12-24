--!native
--[[
	Pocket Universe: a planet with its ring and three moons, on a stick because she asked. Everything in it keeps its own time.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "galaxy",
	slot = "hand",
	name = "Pocket Universe",
	tier = 5,
	sound = "charge",
	channels = { "second", "accent", "glow", "metal" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local held
		local HIGH = 1.5
		held = Held.new(w, {
			lean = 15,
			bones = {
				{ at = V(0, HIGH, 0) },
				{ at = V(0, HIGH, 0), from = 2 },
				{ at = V(0, HIGH, 0), from = 2 },
				{ at = V(0, HIGH, 0), from = 2 },
				{ at = V(0, HIGH, 0), from = 2 },
				{ at = V(0, HIGH, 0), from = 2 },
			},
			move = function(i, s)
				local t = s.time
				if i == 1 then
					local hop =
						Move.spring(s.own, "hop", math.clamp(-s.jolt.Y * 0.004, -0.18, 0.18), 8, 0.18, s.dt)
					return CFrame.new(0, 0.06 * math.sin(t * 1.5) + hop, 0) * held:Level(s, 7, 0.4, 14)
				elseif i == 2 then
					return Move.turn(0, Held.round(s, 1.8, 2) + 9 * math.sin(t * 0.7), 14) -- the planet nods, its face stays with us
				elseif i == 3 then
					return Move.turn(-21 + 4 * math.sin(t * 0.8), 0, -16 + 5 * math.sin(t * 0.6))
						* Move.turn(0, t * 46 % 360 + Held.round(s, 1.8, -3), 0)
				end
				local n = i - 3
				return Move.turn(({ 14, -38, 64 })[n], ({ 0, 40, -30 })[n], ({ -20, 34, 8 })[n])
					* Move.turn(
						0,
						(t * ({ 120, -86, 150 })[n] + n * 100) % 360 + Held.round(s, 1.8, n + 1),
						0
					)
			end,
		})
		held:Rod(
			c.metal or 0xF2B63C,
			-0.66,
			0.78,
			{ 0.05, 0.065, 0.055, 0.075 },
			{ stripe = c.accent, pitch = 0.5, wide = 0.34 }
		)
		held:Put(
			Shape.lathe(
				{ { 0, 0.72 }, { 0.1, 0.74 }, { 0.26, 0.92 }, { 0.3, 1.02 }, { 0.22, 0.99 }, { 0, 0.88 } },
				{ sides = if far then 8 else 18, smooth = if far then 1 else 2, colour = c.metal or 0xF2B63C }
			),
			{ name = "cup", finish = "satin", far = true, line = 0.026 }
		)
		local deep = mix(c.second, 0x2A1A66, 0.45)
		local planet = Shape.ball(V(0.84, 0.84, 0.84), if far then 3 else 5, 2)
		planet:Paint(deep)
		-- Bands of weather that swirl into each other.
		Cut.split(planet, function(x, y, z)
			local a = math.atan2(z, x)
			return 0.055 - math.abs((y + 0.045 * math.sin(a * 3 + y * 9)) % 0.24 - 0.12)
		end, mix(c.accent, deep, 0.25))
		Cut.split(planet, function(x, y, z)
			local a = math.atan2(z, x)
			return 0.016 - math.abs((y + 0.045 * math.sin(a * 3 + y * 9)) % 0.24 - 0.12)
		end, mix(c.glow, 0xFFFFFF, 0.4))
		Held.face(
			w,
			planet,
			{ at = Vector2.new(0, 0.13), size = 0.4, eyes = "wide", mouth = "grin", wide = 0.4, grin = 0.26 }
		)
		held:Put(
			planet,
			{ name = "planet", finish = "satin", far = true, line = 0.034, at = CFrame.new(0, HIGH, 0) },
			3
		)
		local ring = Shape.lathe(
			{ { 0.52, -0.012 }, { 0.76, -0.012 }, { 0.76, 0.012 }, { 0.52, 0.012 }, { 0.52, -0.012 } },
			{ sides = if far then 14 else 34, smooth = 1, colour = mix(c.glow, 0xFFFFFF, 0.35) }
		)
		Cut.split(ring, function(x, _, z)
			local r = math.sqrt(x * x + z * z)
			return 0.03 - math.abs(r - 0.65)
		end, c.accent)
		Cut.split(ring, function(x, _, z)
			local r = math.sqrt(x * x + z * z)
			return 0.03
				- math.sqrt((r - 0.65) ^ 2 + (((math.atan2(z, x) / (2 * math.pi) * 9) % 1 - 0.5) * 0.5) ^ 2)
		end, 0xFFFFFF)
		held:Put(ring, {
			name = "ring",
			finish = "shine",
			far = true,
			tones = false,
			line = 0.022,
			at = CFrame.new(0, HIGH, 0),
		}, 4)
		local MOONS = {
			{ 0.9, 0.09, 0xFFF1C9 },
			{ 0.98, 0.065, c.accent },
			{ 0.86, 0.05, mix(c.glow, 0xFFFFFF, 0.3) },
		}
		for i, row in MOONS do
			local moon = Shape.ball(V(row[2] * 2, row[2] * 2, row[2] * 2), if far then 1 else 2, 2)
			moon:Paint(row[3])
			held:Put(
				moon,
				{ name = "moon", finish = "shine", line = 0.018, at = CFrame.new(row[1], HIGH, 0) },
				i + 4
			)
		end
		held:Spot("world", V(0, HIGH, 0), 2)
	end,
}
