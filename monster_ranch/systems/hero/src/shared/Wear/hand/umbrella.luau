--!native
--[[
	Umbrella That Overreacts: over her head in every weather. When she falls, all its panels snap up; when she runs, they flutter.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "umbrella",
	slot = "hand",
	name = "Umbrella That Overreacts",
	tier = 3,
	sound = "flap",
	channels = { "accent", "second" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local PANELS = 8
		local TOP = 4.2
		local bones = { { at = V(0, 0.2, 0) } }
		for i = 1, PANELS do
			bones[i + 1] = { at = V(0, TOP, 0), from = 2 }
		end
		local held, level
		held = Held.new(w, {
			bones = bones,
			move = function(i, s)
				if i == 1 then
					return level(s)
				end
				local a = (i - 2) / PANELS * 2 * math.pi
				local own = s.own
				-- Air from below: down it goes, up they go.
				local fall =
					math.max(math.clamp((s.air.Y - 9) / 7, 0, 1), if Held.swell(s, 1.3) > 0.4 then 1 else 0)
				local up = Move.spring(own, "up" .. i, fall * 82, 15 + i % 3, 0.2, s.dt)
				local shake = math.min(s.speed, 22) * 0.24 * math.sin(s.time * 15 + i * 1.7)
					+ 1.4 * math.sin(s.time * 2 + i)
				return CFrame.fromAxisAngle(V(math.cos(a), 0, -math.sin(a)), math.rad(-up - shake))
			end,
		})
		level = function(s)
			return held:Level(s, 8, 0.4, 14) * Move.turn(2, 0, 10)
		end
		held:Rod(c.metal or 0xF2B63C, 0.1, TOP + 0.2, 0.04, { name = "shaft" }, 2)
		held:Rod(c.second, 0, 1, 0.075, {
			points = { V(0, 0.24, 0), V(0, -0.3, 0), V(0.05, -0.52, 0), V(0.2, -0.6, 0), V(0.33, -0.48, 0) },
			smooth = 3,
			name = "hook",
		}, 2)
		held:Put(
			Shape.lathe(
				{ { 0.11, TOP - 0.02 }, { 0.09, TOP + 0.1 }, { 0, TOP + 0.24 } },
				{ sides = 8, smooth = 2, colour = c.second }
			),
			{ name = "cap", finish = "matt", line = 0.024 },
			2
		)
		local R, DEEP = 1.62, 0.72
		local half = math.pi / PANELS
		for i = 1, PANELS do
			local a = (i - 1) / PANELS * 2 * math.pi
			local colour = if i % 2 == 0 then c.accent else mix(c.second, 0xFFFFFF, 0.72)
			local panel = Shape.sheet(1, 1, {
				cells = if far then { 2, 2 } else { 4, 5 },
				thick = 0.03,
				colour = colour,
				at = function(u, v)
					local b = (u - 0.5) * 2
					-- Its edge is cut in between the ribs.
					local out = R * (0.03 + 0.97 * v) * (1 - 0.1 * v * (1 - b * b))
					local turn = b * half * 1.02
					local drop = DEEP * (v ^ 1.9) - 0.05 * v * (1 - b * b)
					return math.sin(turn) * out, -drop, math.cos(turn) * out
				end,
			})
			if not far then
				Cut.split(panel, function(x, _, z)
					return math.sqrt(x * x + z * z) - R * 0.84
				end, mix(colour, c.second, 0.55))
			end
			panel:Turn(0, math.deg(a), 0):Move(0, TOP, 0)
			held:Put(panel, { name = "panel", finish = "matt", far = true, line = 0.03, thin = false }, i + 2)
			if not far then
				local rib = Shape.ball(0.09, 1, 2)
				rib:Paint(c.metal or 0xF2B63C)
				rib:Move(math.sin(a + half) * R, TOP - DEEP, math.cos(a + half) * R)
				held:Put(rib, { name = "bead", finish = "matt", line = 0.016 }, i + 2)
			end
		end
	end,
}
