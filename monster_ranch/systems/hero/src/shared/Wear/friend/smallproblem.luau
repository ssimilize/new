--!native
--[[
	Small Problem: a black hole, still a baby. It has eaten the remote, two socks and a Tuesday.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "smallproblem",
	slot = "friend",
	name = "Small Problem",
	tier = 5,
	sound = "gulp",
	channels = { "accent", "glow", "second" },
	way = { kind = "book", n = 200 },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local BITS = if far then 2 else 5
		local bones = { { at = V(0, 0, 0) } }
		for i = 1, BITS do
			bones[i + 1] = { at = V(0, 0, 0), from = 1 }
		end
		local held = Held.friend(w, {
			size = 1.15, -- its ring is wide
			bones = bones,
			move = function(i, s)
				local t = s.time
				if i == 1 then
					return Move.turn(-20 + 5 * math.sin(t * 0.9), 0, 17 + 5 * math.sin(t * 0.7))
						* Move.turn(0, (t * 130) % 360, 0)
				end
				-- Round and round and in.
				local life = (t * 0.32 + i / BITS) % 1
				local far2 = 0.66 * (1 - life) ^ 0.7 + 0.12
				local a = 520 * life + i * 131
				return Move.turn(-20, 0, 17)
					* Move.turn(0, a, 0)
					* CFrame.new(far2, 0, 0)
					* Move.turn(t * 300, 0, t * 210)
			end,
		})
		local hole = Shape.ball(V(0.62, 0.62, 0.62), if far then 2 else 5, 2)
		hole:Paint(0x150C2B)
		Cut.split(hole, function(x, y, z)
			-- What light is left goes round its edge.
			local r = math.sqrt(x * x + y * y)
			return if z > 0.16
				then -1
				else 0.016 - math.abs(r - 0.284 - 0.008 * math.sin(math.atan2(y, x) * 5))
		end, mix(c.glow, c.accent, 0.35))
		Held.face(w, hole, {
			at = Vector2.new(0, 0),
			size = 0.42,
			eyes = "wide",
			mouth = false,
			ink = 0x2A1A4F,
			cheek = c.accent,
			wide = 0.32,
		})
		Held.face(w, hole, {
			at = Vector2.new(0, 0),
			size = 0.42,
			eyes = "none",
			mouth = "open",
			ink = 0xFF8FA3,
			cheeks = false,
		})
		held:Put(hole, { name = "hole", finish = "satin", far = true, line = 0.024 })
		local ring = Shape.lathe(
			{ { 0.4, -0.01 }, { 0.66, -0.006 }, { 0.66, 0.006 }, { 0.4, 0.01 }, { 0.4, -0.01 } },
			{ sides = if far then 12 else 30, smooth = 1, colour = mix(c.accent, 0xFFFFFF, 0.1) }
		)
		Cut.split(ring, function(x, _, z)
			local r, a = math.sqrt(x * x + z * z), math.atan2(z, x) / (2 * math.pi)
			return 0.02 - math.abs((r / 0.1 - a * 2) % 1 - 0.5) * 0.07
		end, mix(c.glow, 0xFFFFFF, 0.55))
		Cut.split(ring, function(x, _, z)
			return 0.44 - math.sqrt(x * x + z * z)
		end, 0xFFF6D8)
		held:Put(ring, { name = "ring", finish = "shine", far = true, tones = false, line = 0.018 }, 2)
		local COLOURS = { c.accent, 0xFFE27A, mix(c.glow, 0xFFFFFF, 0.3), c.second, 0xFFFFFF }
		for i = 1, BITS do
			held:Put(
				Shape.box(V(0.075, 0.075, 0.075), { round = 0.015, steps = 1, colour = COLOURS[i] }),
				{ name = "bit", finish = "shine", line = 0.014 },
				i + 2
			)
		end
	end,
}
