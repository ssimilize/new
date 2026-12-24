--!native
--[[
	Boo-mallow: the ghost of a marshmallow. It haunts campfires, very politely.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "mallow",
	slot = "friend",
	name = "Boo-mallow",
	tier = 2,
	sound = "giggle",
	channels = { "accent" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local held = Held.friend(w, {
			bones = { { at = V(0, -0.16, 0) }, { at = V(0.3, -0.02, -0.06) }, { at = V(-0.3, -0.02, -0.06) } },
			move = function(i, s)
				local t = s.time
				if i == 1 then
					local x = Move.spring(s.own, "x", math.clamp(s.air.Z * 1.6, -34, 34), 7, 0.25, s.dt)
					return Move.turn(-x + 7 * math.sin(t * 2.6), 0, 9 * math.sin(t * 2.1))
				end
				local side = if i == 2 then 1 else -1
				return Move.turn(0, 0, side * (18 + 14 * math.sin(t * 3 + i)))
			end,
		})
		local white, toasted = 0xFFFBF4, 0xE3A765
		local top = Shape.lathe(
			{ { 0, 0.38 }, { 0.2, 0.36 }, { 0.31, 0.25 }, { 0.33, 0.05 }, { 0.32, -0.2 } },
			{ sides = if far then 8 else 18, smooth = if far then 1 else 3, colour = white, open = true }
		)
		Cut.split(top, function(x, y, z)
			return y - 0.27 + 0.05 * math.sin(math.atan2(z, x) * 5)
		end, toasted)
		Held.face(
			w,
			top,
			{ at = Vector2.new(0, 0.05), size = 0.4, eyes = "big", mouth = "open", wide = 0.36 }
		)
		held:Put(top, { name = "ghost", finish = "satin", far = true, line = 0.028 })
		local hem = Shape.lathe(
			{ { 0.32, -0.16 }, { 0.33, -0.3 }, { 0.27, -0.44 }, { 0.2, -0.42 }, { 0, -0.34 } },
			{
				sides = if far then 8 else 20,
				smooth = if far then 1 else 2,
				colour = mix(white, c.accent, 0.22),
				wave = function(degrees, share)
					return 1 + (if share > 0.3 then 0.13 * math.sin(math.rad(degrees) * 5) else 0)
				end,
			}
		)
		held:Put(hem, { name = "hem", finish = "satin", far = true, line = 0.026 }, 2)
		for side = -1, 1, 2 do
			held:Put(
				Shape.ball(V(0.2, 0.12, 0.13), if far then 1 else 3, 2):Paint(white),
				{ name = "arm", finish = "satin", line = 0.02, at = CFrame.new(side * 0.38, -0.02, -0.08) },
				if side == 1 then 3 else 4
			)
		end
	end,
}
