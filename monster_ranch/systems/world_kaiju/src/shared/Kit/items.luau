-- What a flight through Kaiju Bay meets: star, ring (a swimming ring), glow ring of the dive, what gets in the way, what one bounces
-- off, nest and weather cell. All of them face +z and wear a pale rim outside their ink line.
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Bay = require(script.Parent.Parent.Bay)
local Skin = require(script.Parent.Parent.Skin)

local V = Vector3.new
local cos, sin, pi = math.cos, math.sin, math.pi

local TEAL = 0x24A89E

local function sticker(pieces: any, plain: any, line: number, rim: number, colour: any?): any
	pieces[1].shape:Hull(line + rim, colour or 0xFFFFFF, { of = plain, uneven = 0, below = 0 })
	return pieces
end

local function look(unit: number, line: number, shade: number): any
	return Bay.look(unit, line, { shade = shade })
end

return Far.Recipes(
	Skin.matte({
		-- 3.4 studs across: a star with two fangs; it plays a monster too.
		["kaiju/star"] = function(make)
			local Shape = make.Shape
			local star = Shape.new()
			local colour = Shape.Colour.of
			local front, back = star:Vertex(0, 0, 0.75), star:Vertex(0, 0, -0.75)
			local rim = {}
			for i = 0, 9 do
				local a = math.rad(90 + i * 36)
				local r = if i % 2 == 0 then 1.78 else 0.9
				rim[i + 1] = star:Vertex(cos(a) * r, sin(a) * r, 0)
			end
			for i = 1, 10 do
				local a, b = rim[i], rim[i % 10 + 1]
				star:Triangle(
					front,
					a,
					b,
					colour(if i % 2 == 0 then 0xFFE873 else 0xFFB62E),
					1,
					star:Part("ball")
				)
				star:Triangle(back, b, a, colour(0xFFB62E), 1, 0)
			end
			local face = Shape.new()
			for side = -1, 1, 2 do
				face:Add(Bay.disc(Shape, 0.3, 0.42, Bay.INK, 8):Minor(), side * 0.34, 0.2, 0.74)
				face:Add(
					Bay.leaf(Shape, { { -0.13, 0 }, { 0, -0.3 }, { 0.13, 0 } }, 0xFFFFFF),
					side * 0.2,
					-0.2,
					0.8
				)
			end
			face:Add(Bay.pane(Shape, 0.86, 0.12, Bay.INK):Minor(), 0, -0.17, 0.77)
			face:Hull(0.12, Bay.INK, { of = star, uneven = 0.2, below = 0.2 })
			face:Hull(0.24, 0xFFFFFF, { of = star, uneven = 0, below = 0 })
			return { make.Craft.lamp(star), make.Craft.piece(face, "SmoothPlastic") }
		end,

		-- 8 studs across: a swimming ring, striped, a duck in front.
		["kaiju/ring"] = function(make)
			local Shape = make.Shape
			local ring = Shape.tube(
				Bay.ring(24, function()
					return 4.1
				end),
				0.86,
				{ closed = true, sides = 6, smooth = 1, colour = Bay.RED, soft = 180 }
			)
			ring:Split(function(x, y)
				return sin(math.atan2(y, x) * 4 + 0.6)
			end, Bay.CREAM)
			ring:Add(Shape.ball(V(2.5, 2.4, 2.3), 3):Paint(0xFFD23E), 0, 5.2, 0.5)
			ring:Add(
				Shape.lathe({ { 0, 0 }, { 0.62, 0.05 }, { 0, 0.9 } }, { sides = 8, colour = 0xFF7A2E })
					:Scale(1.3, 1, 0.6)
					:Turn(90, 0, 0),
				0,
				5,
				1.5
			)
			local plain = ring:Clone()
			local pieces = make.Craft.toon(ring, look(7, 0.14, 0.24))
			sticker(pieces, plain, 0.14, 0.13, 0xFFF6E0)
			for side = -1, 1, 2 do
				pieces[1].shape:Add(
					Bay.disc(Shape, 0.42, 0.54, Bay.INK, 8):Turn(-6, side * 22, 0):Minor(),
					side * 0.6,
					5.52,
					1.62
				)
			end
			local light = Shape.tube(
				Bay.ring(22, function()
					return 3.14
				end),
				0.15,
				{ closed = true, sides = 3, smooth = 1, colour = 0xFFD65A }
			):Minor()
			return make.Craft.pieces(pieces, { make.Craft.piece(light, "Neon", { light = true }) })
		end,

		-- The ring of the dive, 9 studs across: light with sirens on it, red and blue.
		["kaiju/glow"] = function(make)
			local Shape = make.Shape
			local light = Shape.tube(
				Bay.ring(22, function()
					return 3.85
				end),
				0.34,
				{ closed = true, sides = 5, smooth = 1, colour = 0xFFD65A }
			)
			local boards, red, blue = Shape.new(), Shape.new(), Shape.new()
			for i = 0, 7 do
				local a = i / 8 * 2 * pi
				boards:Add(
					Shape.box(V(2, 0.8, 1.5), { colour = Bay.CREAM }):Turn(0, 0, i * 45 - 90),
					cos(a) * 4.5,
					sin(a) * 4.5,
					0
				)
				local dome = Shape.lathe(
					{ { 0.85, 0 }, { 0.8, 0.7 }, { 0.45, 1.2 }, { 0, 1.35 } },
					{ sides = 8, open = true, colour = if i % 2 == 0 then 0xFF4A34 else 0x3FA4FF }
				)
				local into = if i % 2 == 0 then red else blue
				into:Add(dome:Turn(0, 0, i * 45 - 90), cos(a) * 4.9, sin(a) * 4.9, 0)
			end
			local pieces = make.Craft.toon(boards, look(5, 0.13, 0.1))
			return make.Craft.pieces(pieces, {
				make.Craft.piece(light, "Neon", { light = true }),
				make.Craft.piece(red, "Neon", { light = true, blink = 1 }),
				make.Craft.piece(blue, "Neon", { light = true, blink = 2 }),
			})
		end,

		-- In the way: a tank out of the toy box who takes its work very seriously. Radius 3.
		["kaiju/hazard"] = function(make)
			local Shape = make.Shape
			local body = Shape.new()
			body:Add(Shape.box(V(5.4, 2.4, 4.6), { round = 0.9, steps = 1, colour = 0x6FA83E }), 0, -1.1, 0)
			body:Add(Shape.ball(V(4.4, 3.6, 4.2), 3):Paint(0x86C24A), 0, 1, 0)
			for side = -1, 1, 2 do
				body:Add(
					Shape.slab(
						Shape.Outline.smooth({
							{ 2.6, 0 },
							{ 1.8, 1.1 },
							{ -1.8, 1.1 },
							{ -2.6, 0 },
							{ -1.8, -1.1 },
							{ 1.8, -1.1 },
						}, 1),
						1.3,
						{ colour = Bay.PIPE }
					):Turn(0, 90, 0),
					side * 2.6,
					-1.9,
					0
				)
			end
			body:Add(
				Shape.lathe(
					{ { 0.62, 0 }, { 0.62, 1.9 }, { 0.92, 1.9 }, { 0.92, 2.7 }, { 0, 2.6 } },
					{ sides = 9, colour = Bay.GOLD }
				):Turn(90, 0, 0),
				0,
				0.2,
				1.4
			)
			body:Add(
				Shape.tube({ { 1.3, 2.2, -0.6 }, { 1.7, 4, -0.8 } }, 0.14, { sides = 4, colour = Bay.CREAM })
			)
			body:Add(
				Shape.slab({ { 0, 0 }, { 1.5, 0.45 }, { 0, 0.95 } }, 0.16, { colour = Bay.RED }),
				1.7,
				3.2,
				-0.8
			)
			local plain = body:Clone()
			local pieces = make.Craft.toon(body, look(5, 0.15, 0.26))
			sticker(pieces, plain, 0.15, 0.13)
			local face = pieces[1].shape
			for side = -1, 1, 2 do
				face:Add(
					Bay.eye(Shape, 1.25, { -side * 0.6, -0.3 }):Turn(-14, side * 20, 0),
					side * 0.95,
					1.6,
					2.06
				)
				face:Add(
					Shape.box(V(1.5, 0.36, 0.3), { colour = Bay.INK }):Turn(0, side * 18, side * 22):Minor(),
					side * 1,
					2.45,
					1.9
				)
				face:Add(
					Bay.disc(Shape, 1.1, 1.1, Bay.CREAM, 9):Turn(0, 0, 0):Minor(),
					side * 1.9,
					-1.2,
					2.36
				)
			end
			return pieces
		end,

		-- Where a floor puts something one bounces off: a ball of the beach, a paw on it. Radius 3, its paw to +z.
		["kaiju/ball"] = function(make)
			local Shape = make.Shape
			local ball = Shape.ball(6, 4):Paint(Bay.CREAM)
			ball:Split(function(x, y)
				return sin(math.atan2(y, x) * 3)
			end, Bay.CORAL)
			local plain = ball:Clone()
			local pieces = make.Craft.toon(ball, look(5, 0.15, 0.24))
			sticker(pieces, plain, 0.15, 0.13)
			local paw = Shape.new()
			paw:Add(Bay.disc(Shape, 3.6, 3.6, Bay.CREAM, 18))
			paw:Add(Bay.disc(Shape, 1.7, 1.4, TEAL, 12), 0, -0.45, 0.04)
			for k = -1, 1 do
				paw:Add(Bay.disc(Shape, 0.72, 0.84, TEAL, 9), k * 0.82, 0.78 - 0.24 * math.abs(k), 0.04)
			end
			pieces[1].shape:Add(paw:Minor(), 0, 0, 3.05)
			return pieces
		end,

		-- A box somebody has sent, a cushion in it, its flaps open. 7 studs across, its bowl at height 1.2.
		["kaiju/nest"] = function(make)
			local Shape = make.Shape
			local box = Shape.new()
			for i = 0, 3 do
				box:Add(
					Bay.board(Shape, { { 2.7, -0.4 }, { 2.7, 2 }, { -2.7, 2 }, { -2.7, -0.4 } }, 0.3)
						:Move(0, 0, 2.6)
						:Turn(0, i * 90, 0)
				)
				box:Add(
					Bay.board(Shape, { { 2.6, 0 }, { 2.1, 1.7 }, { -2.1, 1.7 }, { -2.6, 0 } }, 0.24)
						:Turn(if i % 2 == 0 then 104 else 78, 0, 0)
						:Move(0, 1.95, 2.65)
						:Turn(0, i * 90, 0)
				)
			end
			box:Add(
				Shape.lathe(
					{ { 0, 1.1 }, { 1.6, 1.3 }, { 2.5, 1.9 }, { 2.6, 0.6 }, { 0, 0 } },
					{ sides = 12, smooth = 1, colour = Bay.RED }
				)
			)
			local pieces = make.Craft.toon(box, look(5.5, 0.12, 0.22))
			pieces[1].shape:Add(Bay.arrows(Shape, 1.6), -1, 0.75, 2.8)
			pieces[1].shape:Add(Bay.tape(Shape, 1.9, 0.6, 14), 1.4, 1, 2.8)
			return pieces
		end,

		-- The weather beside the way, before eggs dresses it: a wreath of smoke out of the film. Radius 5.
		["kaiju/cell"] = function(make)
			local Shape = make.Shape
			local wreath = Shape.new()
			for i = 0, 7 do
				local a = i / 8 * 2 * pi
				local r = 4.4 + 0.5 * sin(i * 2.4)
				wreath:Add(
					Shape.ball(3 + 0.9 * ((i * 0.618) % 1), 2)
						:Paint(({ Bay.CREAM, 0xFFB36A, 0xFF8A4A })[i % 3 + 1]),
					cos(a) * r,
					sin(a) * r,
					0.6 * sin(a * 3)
				)
			end
			return make.Craft.toon(wreath, look(7, 0.12, 0.2))
		end,
	}),
	{},
	{ ["kaiju/ball"] = 0.003, ["kaiju/ring"] = 0.003, ["kaiju/hazard"] = 0.004 }
)
