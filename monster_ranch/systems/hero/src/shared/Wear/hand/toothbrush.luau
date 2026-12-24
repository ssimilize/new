--!native
--[[
	Gulp's Toothbrush: somebody has to. The paste on it has eyes and is not sure about this.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "toothbrush",
	slot = "hand",
	name = "Gulp's Toothbrush",
	tier = 3,
	sound = "sweep",
	channels = { "accent", "second", "glow" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local held = Held.new(w, {
			bones = { { at = V(0, 0.5, 0) }, { at = V(-0.42, 1.5, 0), from = 2 } },
			move = function(i, s)
				local own = s.own
				if i == 1 then
					local z = Move.spring(
						own,
						"z",
						math.clamp(s.turn * 0.04 - s.jolt.X * 0.06, -8, 8),
						14,
						0.16,
						s.dt
					)
					-- Up and down, as one is told to.
					return CFrame.new(0, 0.13 * Held.swell(s, 1.5) * math.sin(s.since * 22), 0)
						* Move.turn(0, 0, z + math.sin(s.time * 1.4))
				end
				local wob = Move.spring(
					own,
					"wob",
					math.clamp(s.jolt.Y * 0.12 + s.jolt.X * 0.1, -26, 26),
					11,
					0.1,
					s.dt
				)
				return Move.turn(5 * math.sin(s.time * 2.1), 0, wob + 5 * math.sin(s.time * 1.7))
			end,
		})
		held:Rod(c.accent, 0, 1, { 0.09, 0.1, 0.085, 0.07, 0.08 }, {
			points = { V(0, -0.7, 0), V(0, -0.2, 0), V(0, 0.3, 0), V(0.03, 0.62, 0) },
			smooth = 3,
			stripe = mix(c.accent, 0xFFFFFF, 0.6),
			pitch = 0.7,
			wide = 0.3,
		})
		held:Rod(c.accent, 0, 1, { 0.08, 0.075, 0.1, 0.11, 0.1 }, {
			points = { V(0.03, 0.56, 0), V(0.03, 0.85, 0), V(0, 1.1, 0), V(-0.02, 1.5, 0), V(-0.02, 1.86, 0) },
			smooth = 3,
			name = "head",
		}, 2)
		-- Bristles in three blocks, cut like waves.
		for i = 0, 2 do
			local white = i % 2 == 0
			local block = Shape.box(V(0.34, 0.25, 0.24), {
				round = 0.05,
				steps = if far then 1 else 2,
				colour = if white then 0xFFFFFF else mix(c.second, 0xFFFFFF, 0.25),
			})
			Cut.split(block, function(x, y)
				return if x > 0.05 then -1 else 0.011 - math.abs((y / 0.07 + 0.5) % 1 - 0.5) * 0.07
			end, 0xC9D4EA)
			held:Put(block, {
				name = "bristle",
				finish = "matt",
				far = true,
				line = 0.024,
				at = CFrame.new(-0.25, 1.2 + i * 0.26, 0),
			}, 2)
		end
		-- The paste: a fat curl with a tip.
		local paste = Shape.lathe({
			{ 0, -0.36 },
			{ 0.13, -0.32 },
			{ 0.19, -0.18 },
			{ 0.15, -0.06 },
			{ 0.18, 0.06 },
			{ 0.13, 0.18 },
			{ 0.13, 0.26 },
			{ 0.06, 0.36 },
			{ 0, 0.46 },
		}, { sides = if far then 8 else 16, smooth = if far then 1 else 3, colour = 0xF4FFFB })
		Cut.split(paste, function(x, y, z)
			local turn = (math.atan2(z, x) / (2 * math.pi) + y * 1.4) % 1
			return (0.14 - math.abs(turn - 0.5)) * 0.8
		end, mix(c.glow, 0xFFFFFF, 0.25))
		Held.face(w, paste, {
			at = Vector2.new(0, 0.02),
			size = 0.2,
			eyes = "wide",
			mouth = "wave",
			cheeks = false,
			wide = 0.36,
		})
		held:Put(
			paste,
			{ name = "paste", finish = "satin", far = true, line = 0.028, at = CFrame.new(-0.52, 1.46, 0) },
			3
		)
	end,
}
