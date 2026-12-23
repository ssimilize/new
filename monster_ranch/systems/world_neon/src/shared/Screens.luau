--[[
	Screens: the pictures on the walls of light, drawn flat in studs on 44 x 33, their middle at 0. Our own pets are the
	stars. The sky has its own (core/client/Stage/Sky/Painters/neon).
]]

local Lux = require(script.Parent.Lux)

type Any = any

local Screens = {}

-- Big round eyes with two lights in them, cheeks, a mouth wide open.
local function face(Shape: Any, out: Any, y: number, apart: number, options: Any)
	for side = -1, 1, 2 do
		if options.wink and side == 1 then
			out:Add(
				Lux.line(Shape, { { -2.6, -0.8 }, { -1.4, 1.2 }, { 1.4, 1.2 }, { 2.6, -0.8 } }, 1.2),
				side * apart,
				y,
				0.3
			)
		else
			out:Add(Lux.eye(Shape, 6, { iris = options.iris, points = 20 }), side * apart, y, 0.2)
		end
		out:Add(Lux.disc(Shape, 4, 2.4, options.cheek or Lux.CHEEK, 14), side * (apart + 4), y - 4.8, 0.2)
	end
	local mouth = Lux.bowl(Shape, 6, 5.2, Lux.MOUTH, 14)
	mouth:Add(Lux.disc(Shape, 3.8, 2.4, Lux.TONGUE, 12), 0, -3.4, 0.1)
	out:Add(mouth, 0, options.mouth or y - 3.8, 0.2)
end

function Screens.kitten(Shape: Any): Any
	local out = Shape.new()
	for side = -1, 1, 2 do
		out:Add(
			Lux.flat(
				Shape,
				Lux.round({ { side * 14, 3 }, { side * 12.5, 15.4 }, { side * 3, 9 } }, 1.6),
				0xFF5CB4
			)
		)
		out:Add(
			Lux.flat(
				Shape,
				Lux.round({ { side * 12, 5 }, { side * 11.2, 12 }, { side * 5.8, 8 } }, 1),
				0xFFC2E4
			),
			0,
			0,
			0.06
		)
	end
	out:Add(Lux.disc(Shape, 33, 25, 0xFF5CB4, 32), 0, -1.6, 0.08)
	out:Add(Lux.disc(Shape, 15, 11, 0xFFC2E4, 24), 0, -6.6, 0.14)
	face(Shape, out, 0.6, 7.2, { iris = 0x2F7BFF, cheek = 0xFFD9EE })
	return out
end

function Screens.frog(Shape: Any): Any
	local out = Shape.new()
	out:Add(Lux.disc(Shape, 36, 21, 0x37D696, 32), 0, -3.6, 0.04)
	out:Add(Lux.disc(Shape, 24, 9, 0xC8FFE4, 24), 0, -8.4, 0.1)
	for side = -1, 1, 2 do
		out:Add(Lux.disc(Shape, 11.5, 11.5, 0x37D696, 24), side * 9, 7, 0.06)
	end
	face(Shape, out, 7.4, 9, { iris = 0xFF9A2E, mouth = -1.6 })
	return out
end

function Screens.chick(Shape: Any): Any
	local out = Shape.new()
	for i = -1, 1 do
		out:Add(Lux.disc(Shape, 3, 6, 0xFF9A2E, 14):Turn(0, 0, -i * 28), i * 2.4, 13, 0.02)
	end
	out:Add(Lux.disc(Shape, 28, 26, 0xFFD84A, 32), 0, -1.4, 0.06)
	out:Add(Lux.disc(Shape, 16, 9, 0xFFF3B8, 24), 0, -9, 0.12)
	face(Shape, out, 1.4, 6.8, { iris = 0x8A5BFF, cheek = 0xFFA06A, wink = true, mouth = -3.4 })
	out:Add(Lux.flat(Shape, Lux.round({ { -2.6, 0 }, { 2.6, 0 }, { 0, 2.6 } }, 0.6), 0xFF8A2A), 0, -3.2, 0.5)
	return out
end

function Screens.heart(Shape: Any): Any
	local out = Shape.new()
	out:Add(Lux.flat(Shape, Shape.Outline.heart(27, 32), 0xFF2E7A), 0, -0.5, 0.05)
	out:Add(Lux.flat(Shape, Shape.Outline.heart(20, 28), 0xFF6FB6), 0, 0, 0.12)
	out:Add(Lux.disc(Shape, 4.6, 3.4, 0xFFFFFF, 16):Turn(0, 0, 40), -6, 5, 0.2)
	return out
end

return Screens
