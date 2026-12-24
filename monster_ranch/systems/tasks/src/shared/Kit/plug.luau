-- The steam that carries the washing away: the hole it comes out of, two pieces of washing, and the line they belong on.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ink = require(ReplicatedStorage.Systems.WorldToon.Ink)

return {
	-- A cracked lump of earth with a hot mouth, 10 wide.
	["toon/task_vent"] = function(make)
		local Shape = make.Shape
		local out = Shape.lathe({ { 1.8, 0.2 }, { 2.4, 1.7 }, { 3.6, 1.4 }, { 5.4, -0.3 } }, {
			sides = 10,
			colour = 0xBE7A4A,
			open = true,
			wave = function(a)
				return 1 + 0.12 * math.sin(a * 4)
			end,
		})
		out:Split(function(x, y, z)
			return 1.15 - y + math.sin(x * 2 + z) * 0.2
		end, 0x8CC56A)
		out:Add(Ink.disc(Shape, 4.2, 4.2, 0xFF9A5C, 10):Turn(-90, 0, 0), 0, 0.7, 0)
		return make.Craft.toon(out, { unit = 5, line = 0.18, strokes = 0, shade = 0.22 })
	end,

	-- 6 high, hanging from 0 down.
	["toon/task_sock"] = function(make)
		local Shape = make.Shape
		local sock = Shape.slab({
			{ -1.2, 0 },
			{ -1.2, -3.8 },
			{ -3.4, -4.6 },
			{ -3.4, -6 },
			{ 0.6, -6 },
			{ 1.3, -4.6 },
			{ 1.3, 0 },
		}, 0.8, { round = 0.3, steps = 1, colour = 0xFF7FB0 })
		sock:Split(function(_, y)
			return math.sin(y * 2.6) - 0.1
		end, 0xFFF6DF)
		return make.Craft.toon(sock, { unit = 5, line = 0.15, strokes = 0, shade = 0.18 })
	end,

	["toon/task_shirt"] = function(make)
		local Shape = make.Shape
		local shirt = Shape.slab({
			{ -1, 0 },
			{ -2.4, 0 },
			{ -4.8, -2.2 },
			{ -3.6, -3.8 },
			{ -2.4, -2.9 },
			{ -2.5, -6.6 },
			{ 2.5, -6.6 },
			{ 2.4, -2.9 },
			{ 3.6, -3.8 },
			{ 4.8, -2.2 },
			{ 2.4, 0 },
			{ 1, 0 },
		}, 0.9, { round = 0.3, steps = 1, colour = 0x5CC6FF })
		local pieces = make.Craft.toon(shirt, { unit = 5, line = 0.16, strokes = 0, shade = 0.18 })
		local heart = Shape.slab(Shape.Outline.heart(2.2), 0.2, { colour = 0xFFE066 })
		pieces[1].shape:Add(heart, 0, -3.6, 0.55)
		return pieces
	end,

	-- Two posts and a rope between them, 26 wide; what hangs there hangs at a height of 8.
	["toon/task_line"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for _, side in { -1, 1 } do
			out:Add(
				Shape.tube(
					{ { side * 13, 0, 0 }, { side * 13.2, 5, 0 }, { side * 13, 10, 0 } },
					0.5,
					{ sides = 6, smooth = 1, colour = Ink.BARK }
				)
			)
			out:Add(Shape.ball(1.7, 1):Paint(0xE8365A), side * 13, 10.2, 0)
		end
		out:Add(
			Shape.tube(
				{ { -13, 9.4, 0 }, { -5, 8.2, 0 }, { 5, 8.2, 0 }, { 13, 9.4, 0 } },
				0.16,
				{ sides = 4, smooth = 2, colour = Ink.CREAM }
			)
		)
		return make.Craft.toon(out, { unit = 6, line = 0.14, strokes = 0, shade = 0.2 })
	end,
}
