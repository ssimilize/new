--!native
--[[
	Weather to Go: a small cloud in a jar, in a bad mood. It rains on nothing, and every few seconds it says so with a flash.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "stormjar",
	slot = "hand",
	name = "Weather to Go",
	tier = 4,
	sound = "thunder",
	channels = { "glow", "accent", "second" },
	make = function(w)
		local c, Shape, Move = w.colours, w.Shape, w.Move
		local mix, far = Shape.Colour.mix, w.far

		local DROPS = if far then 2 else 5
		local bones =
			{ { at = V(0, 0.62, 0) }, { at = V(0, 0.98, 0), from = 2 }, { at = V(0.02, 0.86, 0), from = 2 } }
		for i = 1, DROPS do
			bones[i + 3] = { at = V((i - (DROPS + 1) / 2) * 0.11, 0.84, 0.05 * (-1) ^ i), from = 2 }
		end
		local held, level
		held = Held.new(w, {
			bones = bones,
			move = function(i, s)
				local t = s.time
				if i == 1 then
					return level(s)
				elseif i == 2 then
					local shy = math.max(0, 1 - (t % 3.1) / 0.3) + Held.swell(s, 1.3)
					return CFrame.new(0.05 * math.sin(t * 1.1), 0.03 * math.sin(t * 1.9) + 0.03 * shy, 0)
						* Move.turn(
							0,
							9 * math.sin(t * 0.8),
							5 * math.sin(t * 1.4) + 14 * Held.swell(s, 1.3) * math.sin(t * 34)
						)
				elseif i == 3 then
					-- The flash: there for a moment, else inside the cloud.
					local now = t % 3.1
					local seen = now < 0.09
						or (now > 0.16 and now < 0.3)
						or (Held.swell(s, 1.3) > 0 and s.since % 0.22 < 0.12)
					return CFrame.new(0, if seen then -0.04 else 0.14, if seen then -0.06 else 0.05)
				end
				local n = i - 3
				local fall = (t * 1.35 + n * 0.37) % 1
				return CFrame.new(0, -0.44 * fall, 0)
			end,
		})
		level = function(s)
			return held:Level(s, 9, 0.16, 20)
		end
		-- A handle of wire over her fist, and the jar standing on it.
		held:Rod(c.accent, -0.4, 0.44, 0.07, { stripe = mix(c.accent, 0xFFFFFF, 0.5), pitch = 0.3 })
		local lid = c.metal or 0xF2B63C
		held:Put(
			Shape.lathe(
				{ { 0, 0.36 }, { 0.3, 0.38 }, { 0.42, 0.44 }, { 0.42, 0.52 }, { 0, 0.54 } },
				{ sides = if far then 9 else 20, smooth = 1, colour = lid }
			),
			{ name = "foot", finish = "satin", far = true, line = 0.028 },
			2
		)
		held:Put(
			Shape.lathe(
				{ { 0.26, 1.34 }, { 0.32, 1.36 }, { 0.32, 1.48 }, { 0.2, 1.52 }, { 0, 1.53 } },
				{ sides = if far then 9 else 20, smooth = 1, colour = lid }
			),
			{ name = "lid", finish = "satin", far = true, line = 0.028 },
			2
		)
		held:Put(
			Shape.ball(V(0.13, 0.13, 0.13), if far then 1 else 3, 2):Paint(c.accent):Move(0, 1.58, 0),
			{ name = "knob", finish = "matt", line = 0.02 },
			2
		)
		held:Put(
			Shape.lathe({ { 0.36, 0.53 }, { 0.44, 0.62 }, { 0.46, 0.9 }, { 0.42, 1.2 }, { 0.3, 1.35 } }, {
				sides = if far then 9 else 20,
				smooth = if far then 1 else 3,
				colour = 0xDFF6FF,
				open = true,
			}),
			{ name = "jar", finish = "glass", far = true, line = false },
			2
		)
		-- What makes glass glass: two strokes of light.
		for i, a in { -38, -52 } do
			local x, z = math.sin(math.rad(a)) * 0.465, -math.cos(math.rad(a)) * 0.465
			held:Put(
				Shape.tube({
					V(x * 0.96, 0.68, z * 0.96),
					V(x, if i == 1 then 0.9 else 0.8, z),
					V(x * 0.95, if i == 1 then 1.16 else 0.92, z * 0.95),
				}, { 0.01, 0.026, 0.01 }, { sides = 4, smooth = 2, flat = 0.4, colour = 0xFFFFFF }),
				{ name = "gleam", finish = "night", line = false },
				2
			)
		end
		local grey = mix(0x8C93C8, c.second, 0.25)
		local cloud = Shape.puff({
			{ 0, 0, 0, 0.17 },
			{ -0.17, -0.03, 0.01, 0.13 },
			{ 0.18, -0.02, 0, 0.14 },
			{ 0.07, 0.1, 0.02, 0.13 },
			{ -0.08, 0.09, 0, 0.11 },
		}, { detail = if far then 2 else 5, blend = 0.05 })
		cloud:Paint(grey)
		Held.face(w, cloud, {
			at = Vector2.new(0, -0.02),
			size = 0.22,
			eyes = "angry",
			mouth = "wave",
			cheeks = false,
			wide = 0.4,
		})
		held:Put(
			cloud,
			{ name = "cloud", finish = "matt", far = true, line = 0.022, at = CFrame.new(0, 1.04, 0) },
			3
		)
		local bolt = Shape.slab({
			{ 0.02, 0.02 },
			{ -0.1, -0.2 },
			{ -0.01, -0.19 },
			{ -0.07, -0.42 },
			{ 0.12, -0.13 },
			{ 0.03, -0.14 },
			{ 0.12, 0.02 },
		}, 0.04, { colour = mix(c.glow, 0xFFF38A, 0.6) })
		held:Put(bolt, { name = "bolt", finish = "glow", line = false, at = CFrame.new(0, 0.94, 0) }, 4)
		for i = 1, DROPS do
			local drop = Shape.ball(V(0.035, 0.1, 0.035), 1, 2)
			drop:Paint(0x9FE3FF)
			held:Put(drop, {
				name = "drop",
				finish = "night",
				line = false,
				at = CFrame.new((i - (DROPS + 1) / 2) * 0.11, 0.93, 0.05 * (-1) ^ i),
			}, i + 4)
		end
	end,
}
