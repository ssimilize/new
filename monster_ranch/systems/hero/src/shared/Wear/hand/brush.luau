--!native
--[[
	Masterpiece: a brush for walls as large as she is. It cannot decide on a colour and takes them all.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "brush",
	slot = "hand",
	name = "Masterpiece",
	tier = 3,
	sound = "splat",
	channels = { "accent", "second" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local far = w.far

		local held = Held.new(w, {
			lean = 4,
			bones = {
				{ at = V(0, 1.1, 0) },
				{ at = V(0, 1.42, 0), from = 2 },
				{ at = V(0, 1.55, 0), from = 2 },
				{ at = V(0, 1.55, 0), from = 2 },
				{ at = V(0, 1.55, 0), from = 2 },
			},
			move = function(i, s)
				local t, much = s.time, Held.swell(s, 1.2)
				if i < 3 then
					local x = Move.spring(
						s.own,
						"x" .. i,
						math.clamp(-s.jolt.Z * 0.1, -26, 26),
						10 - i * 2,
						0.16,
						s.dt
					)
					local z = Move.spring(
						s.own,
						"z" .. i,
						math.clamp(s.jolt.X * 0.1 + s.turn * 0.06, -26, 26),
						10 - i * 2,
						0.16,
						s.dt
					)
					return Move.turn(
						x + 24 * much * math.sin(s.since * 9 - i),
						0,
						z + 3 * i * math.sin(t * 1.8 - i) + 26 * much * math.cos(s.since * 9 - i)
					)
				end
				-- Three drops of paint that have left and keep near.
				local a = t * (1.5 + 5 * much) + i * 2.1
				local out = 0.3 + 0.3 * much
				return CFrame.new(math.cos(a) * out, 0.12 * math.sin(t * 2.3 + i), math.sin(a) * out)
					* Move.turn(0, 0, 12 * math.sin(t * 5 + i))
			end,
		})
		held:Rod(0xD9A25F, -0.62, 1.0, { 0.05, 0.075, 0.06 }, {
			name = "handle",
			points = { V(0, -0.62, 0), V(0, 0.2, 0), V(0, 1.0, 0) },
			smooth = 3,
			stripe = c.accent,
			pitch = 1.7,
			wide = 0.16,
		})
		local band = Shape.lathe(
			{ { 0, 0.92 }, { 0.09, 0.92 }, { 0.13, 1.0 }, { 0.19, 1.1 }, { 0.2, 1.2 }, { 0, 1.2 } },
			{ sides = if far then 8 else 16, smooth = 1, colour = 0xDADDEB }
		)
		Cut.split(band, function(_, y)
			return 0.02 - math.abs(y - 1.12)
		end, 0x9298B5)
		held:Put(band, { name = "band", finish = "satin", far = true, line = 0.024 })
		local COLOURS = { c.accent, 0xFFB52E, 0xFFE95C, 0x5CD67A, 0x4DB8FF, c.second }
		local hair = Shape.lathe({
			{ 0, 1.18 },
			{ 0.19, 1.18 },
			{ 0.26, 1.36 },
			{ 0.24, 1.56 },
			{ 0.13, 1.76 },
			{ 0.03, 1.92 },
			{ 0, 1.93 },
		}, { sides = if far then 8 else 18, smooth = if far then 1 else 3, colour = 0xFFF3DC })
		for n = 1, #COLOURS do
			Cut.split(hair, function(x, y, z)
				local a = math.atan2(z, x)
				return y - 1.34 - (n - 1) * 0.09 - 0.035 * math.sin(a * 3 + n * 1.3)
			end, COLOURS[n])
		end
		Held.face(
			w,
			hair,
			{ at = Vector2.new(0, 1.44), size = 0.28, eyes = "happy", mouth = "smile", cheeks = false }
		)
		held:Put(hair, { name = "bristles", finish = "satin", far = true, line = 0.032 }, 2)
		for i = 1, 3 do
			held:Put(
				Shape.lathe(
					{ { 0, -0.09 }, { 0.07, -0.05 }, { 0.065, 0.03 }, { 0, 0.13 } },
					{ sides = if far then 5 else 9, smooth = 2, colour = COLOURS[i * 2 - 1] }
				),
				{ name = "drop", finish = "shine", line = 0.018, at = CFrame.new(0, 1.55, 0) },
				i + 3
			)
		end
	end,
}
