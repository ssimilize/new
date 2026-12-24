--!native
--[[
	Mister Squeak: a hammer of rubber with a face at both ends. It squashes when she lands and has never hurt anybody.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "hammer",
	slot = "hand",
	name = "Mister Squeak",
	tier = 3,
	sound = "honk",
	channels = { "accent", "second" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local held = Held.new(w, {
			lean = 4,
			bones = {
				{ at = V(0, 1.1, 0) },
				{ at = V(0.2, 1.36, 0), from = 2 },
				{ at = V(-0.2, 1.36, 0), from = 2 },
			},
			move = function(i, s)
				local own = s.own
				if i == 1 then
					local x = Move.spring(own, "x", math.clamp(s.jolt.Z * 0.09, -12, 12), 13, 0.16, s.dt)
					local z = Move.spring(
						own,
						"z",
						math.clamp(s.turn * 0.05 - s.jolt.X * 0.08, -12, 12),
						13,
						0.16,
						s.dt
					)
					return Move.turn(x - 34 * Held.swell(s, 0.5), 0, z + 1.4 * math.sin(s.time * 1.5))
				end
				-- The bellows: both ends come together and go apart.
				local side = if i == 2 then 1 else -1
				local much = Move.spring(
					own,
					"squash",
					math.clamp(math.abs(s.jolt.Y) * 0.006, 0, 0.17),
					22,
					0.12,
					s.dt
				)
				return CFrame.new(
					side
						* (
							0.02 * math.sin(s.time * 2.4)
							- much
							- 0.16 * Held.swell(s, 0.7) * math.abs(math.sin(s.since * 14))
						),
					0,
					0
				)
			end,
		})
		held:Rod(
			c.second,
			-0.62,
			1.2,
			0.07,
			{ stripe = mix(c.second, 0xFFFFFF, 0.55), pitch = 0.42, wide = 0.4 }
		)
		local hold = Shape.lathe({
			{ 0, -0.24 },
			{ 0.3, -0.24 },
			{ 0.36, -0.15 },
			{ 0.3, -0.06 },
			{ 0.37, 0.03 },
			{ 0.3, 0.12 },
			{ 0.36, 0.2 },
			{ 0, 0.24 },
		}, {
			sides = if far then 9 else 18,
			smooth = if far then 1 else 2,
			colour = mix(c.accent, w.ink, 0.22),
		})
		held:Put(
			hold:Turn(0, 0, 90):Move(0, 1.36, 0),
			{ name = "bellows", finish = "matt", far = true, line = 0.03 },
			2
		)
		for side = -1, 1, 2 do
			local drum = Shape.lathe({
				{ 0, 0.16 },
				{ 0.36, 0.16 },
				{ 0.46, 0.22 },
				{ 0.48, 0.5 },
				{ 0.42, 0.68 },
				{ 0.3, 0.74 },
				{ 0, 0.76 },
			}, { sides = if far then 10 else 22, smooth = if far then 1 else 2, colour = c.accent })
			drum:Turn(0, 0, -side * 90):Move(0, 1.36, 0)
			Cut.split(drum, function(x)
				return 0.045 - math.abs(math.abs(x) - 0.34)
			end, c.metal or 0xFFD34D)
			-- Its face looks ahead from the side of the drum.
			if side == 1 then
				Held.face(w, drum, {
					at = Vector2.new(0.56, 1.38),
					size = 0.3,
					eyes = "happy",
					mouth = "smile",
					front = -0.1,
					cheeks = true,
				})
			else
				Held.face(w, drum, {
					at = Vector2.new(-0.52, 1.38),
					size = 0.25,
					eyes = "wide",
					mouth = "open",
					front = -0.1,
					cheeks = false,
				})
			end
			held:Put(
				drum,
				{ name = "drum", finish = "satin", far = true, line = 0.034 },
				if side == 1 then 3 else 4
			)
		end
	end,
}
