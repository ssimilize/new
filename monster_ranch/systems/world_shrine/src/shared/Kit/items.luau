-- What a flight through Blossom Shrine meets: star, ring (a round red gate), glow ring of the dive, what gets in the way,
-- nest and weather cell. All of them face +z and wear a pale rim outside their ink line.
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Skin = require(script.Parent.Parent.Skin)
local Feast = require(script.Parent.Parent.Feast)
local Fox = require(script.Parent.Parent.Fox)

local V = Vector3.new
local cos, sin, pi = math.cos, math.sin, math.pi

local function sticker(pieces: any, plain: any, line: number, rim: number, colour: any?): any
	pieces[1].shape:Hull(line + rim, colour or 0xFFFFFF, { of = plain, uneven = 0, below = 0 })
	return pieces
end

local function ring(count: number, bend: (number) -> (number, number?)): { { number } }
	local points = {}
	for i = 1, count do
		local a = (i - 1) / count * 2 * pi
		local r, z = bend(a)
		points[i] = { cos(a) * r, sin(a) * r, z or 0 }
	end
	return points
end

return Far.Recipes(
	Skin.matte({
		-- 3.4 studs across: a star folded of gold paper, one side of each ray in the light.
		["shrine/star"] = function(make)
			local Shape = make.Shape
			local star = Shape.new()
			local colour = Shape.Colour.of
			local front, back = star:Vertex(0, 0, 0.75), star:Vertex(0, 0, -0.75)
			local rim = {}
			for i = 0, 9 do
				local a = math.rad(90 + i * 36)
				local r = if i % 2 == 0 then 1.78 else 0.86
				rim[i + 1] = star:Vertex(cos(a) * r, sin(a) * r, 0)
			end
			for i = 1, 10 do
				local a, b = rim[i], rim[i % 10 + 1]
				local bright = i % 2 == 0
				star:Triangle(
					front,
					a,
					b,
					colour(if bright then 0xFFE873 else 0xFFB62E),
					1,
					star:Part("ball")
				)
				star:Triangle(back, b, a, colour(0xFFB62E), 1, 0)
			end
			local face = Shape.new()
			face:Add(
				Feast.blossom(Shape, 1.25, { puff = 0.02, colour = 0xFF7FB0, deep = 0xFFFFFF }):Minor(),
				0,
				0,
				0.72
			)
			face:Hull(0.12, Feast.INK, { of = star, uneven = 0.2, below = 0.2 })
			face:Hull(0.24, 0xFFFFFF, { of = star, uneven = 0, below = 0 })
			return { make.Craft.lamp(star), make.Craft.piece(face, "SmoothPlastic") }
		end,

		-- A gate one flies through: a round one of red lacquer, 8 studs across, with the ears of a fox and a bell at its foot.
		["shrine/ring"] = function(make)
			local Shape = make.Shape
			local wood = Shape.tube(
				ring(26, function(a)
					return 4 + 0.05 * sin(a * 3)
				end),
				0.52,
				{ closed = true, sides = 4, smooth = 1, colour = Feast.LACQUER }
			)
			wood:Split(function(x, y)
				local a = math.atan2(y, x)
				return math.max(math.cos(a * 4) - 0.94, -1)
			end, Feast.GOLD)
			-- The two beams of a gate lie across its head.
			local top, low = {}, {}
			for i = 0, 8 do
				local u = i / 4 - 1
				local a = math.abs(u)
				local ear = if a > 0.75 then 1.5 * ((a - 0.75) / 0.25) ^ 1.5 else 0
				table.insert(low, { u * 5.1, 1.0 * a ^ 2.2 - 0.4 })
				table.insert(top, 1, { u * 5.5, 1.0 * a ^ 2.2 + 0.42 + ear })
			end
			for _, p in top do
				table.insert(low, p)
			end
			local crown = Shape.slab(low, 1.35, { colour = Feast.INDIGO })
			crown:Split(function(x)
				return math.abs(x) - 4.75
			end, Feast.GOLD)
			wood:Add(crown, 0, 4.75, 0)
			wood:Add(Shape.box(V(6.6, 0.66, 0.75), { colour = Feast.LACQUER }), 0, 3.35, 0)
			wood:Add(Shape.box(V(1.3, 1.25, 0.6), { colour = Feast.GOLD }), 0, 4.05, 0.4)
			local plain = wood:Clone()
			local pieces = make.Craft.toon(
				wood,
				{ unit = 7, line = 0.14, strokes = 0, shine = false, shade = 0.3, ink = Feast.INK }
			)
			sticker(pieces, plain, 0.14, 0.13, 0xFFF1DC)
			pieces[1].shape:Add(Feast.paw(Shape, 0.95, 0xFFFFFF), 0, 4.05, 0.86)
			-- Two small lanterns, and light along the inner edge: a ring that says: here.
			local light = Shape.tube(
				ring(24, function()
					return 3.42
				end),
				0.17,
				{ closed = true, sides = 3, smooth = 1, colour = 0xFFD257 }
			):Minor()
			for side = -1, 1, 2 do
				local lamp, cap = Feast.lantern(Shape, 1.5, { ribs = 1, sides = 6, tassel = false })
				light:Add(lamp, side * 4.75, 3.3, 0)
				pieces[1].shape:Add(cap:Minor(), side * 4.75, 3.3, 0)
			end
			return make.Craft.pieces(pieces, { make.Craft.piece(light, "Neon", { light = true }) })
		end,

		-- The ring of the dive, 9 studs across: a wreath of blossoms around light.
		["shrine/glow"] = function(make)
			local Shape = make.Shape
			local wreath = Shape.new()
			for i = 0, 7 do
				local a = i / 8 * 2 * pi
				local big = i % 2 == 0
				local size = if big then 3.7 else 2.6
				local x, y, z = cos(a) * 4.5, sin(a) * 4.5, if big then 0.3 else -0.1
				wreath:Add(
					Feast.flower(Shape, size * 1.2, Feast.INK, Feast.INK):Turn(0, 0, i * 45),
					x,
					y,
					z - 0.18
				)
				wreath:Add(
					Feast.flower(Shape, size, if big then Feast.BLOSSOM else Feast.PALE):Turn(0, 0, i * 45),
					x,
					y,
					z
				)
			end
			local light = Shape.tube(
				ring(20, function()
					return 3.75
				end),
				0.32,
				{ closed = true, sides = 5, smooth = 1, colour = 0xFFD257 }
			)
			return {
				make.Craft.piece(wreath, "SmoothPlastic"),
				make.Craft.piece(light, "Neon", { light = true }),
			}
		end,

		-- In the way: a lantern that has waited a hundred years for somebody to frighten. Radius 3.
		["shrine/hazard"] = function(make)
			local Shape = make.Shape
			local body = Shape.lathe({
				{ 0, -2.3 },
				{ 1.5, -2.3 },
				{ 2.4, -1.5 },
				{ 2.25, -1.3 },
				{ 2.85, -0.35 },
				{ 2.65, -0.15 },
				{ 2.85, 0.75 },
				{ 2.55, 0.95 },
				{ 2.3, 1.7 },
				{ 1.5, 2.3 },
				{ 0, 2.3 },
			}, { sides = 12, colour = 0xFF6A3C })
			body:Split(function(_, y)
				return 0.62 - math.abs(y - 0.25)
			end, 0xFFA24A)
			for side = -1, 1, 2 do
				body:Add(
					Shape.lathe(
						{ { 0, -0.3 }, { 1.7, -0.3 }, { 1.8, 0.3 }, { 0, 0.4 } },
						{ sides = 10, colour = Feast.NIGHT }
					),
					0,
					side * 2.5,
					0
				)
			end
			body:Add(
				Shape.tube(
					{ { 0, 2.8, 0 }, { 0, 3.5, 0 }, { 0.5, 3.8, 0 } },
					0.16,
					{ sides = 4, smooth = 1, colour = Feast.STRAW }
				)
			)
			local plain = body:Clone()
			local face = Shape.new()
			Fox.on(plain, Feast.eye(Shape, 1.75, { 0.5, -0.4 }, Feast.GOLD), -1, 0.55, face, 0.12)
			Fox.on(plain, Feast.eye(Shape, 1.25, { -0.6, -0.4 }, Feast.GOLD), 1.15, 0.75, face, 0.12)
			for side = -1, 1, 2 do
				face:Add(
					Shape.box(V(1.5, 0.32, 0.3), { round = 0.1, colour = Feast.INK })
						:Turn(0, side * 16, side * 20)
						:Minor(),
					side * 1.05,
					1.62,
					2.5
				)
			end
			Fox.on(plain, Feast.tongue(Shape, 2.6, 2.5), 0, -0.85, face, 0.14, 0.2)
			local pieces = make.Craft.toon(
				body,
				{ unit = 5, line = 0.15, strokes = 0, shine = false, shade = 0.26, ink = Feast.INK }
			)
			sticker(pieces, plain, 0.15, 0.13)
			pieces[1].shape:Add(face:Calm(0.9))
			return pieces
		end,

		-- Where a floor puts something one bounces off: a drum with a paw on its skin. Radius 3, its skin to +z.
		["shrine/drum_small"] = function(make)
			local Shape = make.Shape
			local drum = Shape.lathe(
				{ { 0, -1.4 }, { 2.6, -1.4 }, { 3, 0 }, { 2.7, 1.2 }, { 2.45, 1.5 }, { 0, 1.5 } },
				{ sides = 34, colour = Feast.LACQUER }
			):Turn(90, 0, 0)
			drum:Split(function(_, _, z)
				return z - 1.32 -- its back is never seen from near
			end, Feast.PAPER)
			local nails = Shape.new()
			for i = 0, 7 do
				local a = i / 8 * 2 * pi
				for side = 1, 1 do
					nails:Add(
						Feast.disc(Shape, 0.56, 0.56, Feast.GOLD, 6):Turn(0, 90, 0):Turn(0, 0, math.deg(a)),
						cos(a) * 3,
						sin(a) * 3,
						side * 0.9
					)
				end
			end
			local plain = drum:Clone()
			local pieces = make.Craft.toon(
				drum,
				{ unit = 5, line = 0.15, strokes = 0, shine = false, shade = 0.26, ink = Feast.INK }
			)
			sticker(pieces, plain, 0.15, 0.13)
			pieces[1].shape:Add(nails:Minor():Calm(0.8))
			-- A ring of gold around the paw: from near the skin fills the picture.
			local ring = Shape.lathe(
				{ { 2.2, 0.02 }, { 2.33, 0 } },
				{ sides = 34, open = true, colour = Feast.GOLD }
			)
			pieces[1].shape:Add(ring:Turn(90, 0, 0):Minor():Calm(0.9), 0, 0, 1.55)
			pieces[1].shape:Add(Feast.paw(Shape, 2.9, Feast.LACQUER, 24), 0, 0, 1.6)
			for i = 0, 11 do
				local a = (i + 0.5) / 12 * 2 * pi
				pieces[1].shape:Add(
					Feast.flower(Shape, if i % 2 == 0 then 0.62 else 0.44, 0xFFE9F1, Feast.DEEP)
						:Turn(0, 0, i * 31)
						:Minor()
						:Calm(0.8),
					cos(a) * 1.86,
					sin(a) * 1.86,
					1.58
				)
			end
			-- A light burns in it, as in a lantern: in the evening shade its skin would be a dull brown. Brighter in the middle.
			local skin = Feast.disc(Shape, 4.86, 4.86, 0x8E6038, 34)
			skin:Paint(function(x, y, _, _, _, _, colour)
				return Shape.Colour.mix(0xB08A5C, colour, math.clamp(math.sqrt(x * x + y * y) / 2.4, 0, 1))
			end)
			return make.Craft.pieces(
				pieces,
				{ make.Craft.piece(skin:Move(0, 0, 1.53), "Neon", { light = true }) }
			)
		end,

		-- A cushion of silk on a tray of lacquer, straw rope around it. 7 studs across, its bowl at height 1.2.
		["shrine/nest"] = function(make)
			local Shape = make.Shape
			local nest = Shape.lathe({
				{ 0, 0.2 },
				{ 2.4, 0 },
				{ 3.1, 0.5 },
				{ 3.5, 1.2 },
				{ 3.2, 2 },
				{ 2.5, 1.9 },
				{ 1.9, 1.3 },
				{ 0, 1.05 },
			}, {
				sides = 10,
				colour = Feast.LACQUER,
				wave = function(a)
					return 1 + 0.05 * math.abs(sin(a * 4))
				end,
			})
			nest:Paint(Feast.PALE, function(x, y, z, _, ny)
				return ny > 0.2 and x * x + z * z < 6 and y > 0.9
			end)
			local rope = Shape.tube(
				ring(12, function()
					return 3.4
				end),
				0.42,
				{ closed = true, sides = 4, smooth = 1, colour = Feast.STRAW }
			):Turn(90, 0, 0)
			rope:Split(function(x, y, z)
				return sin(math.atan2(z, x) * 14 + y * 4) - 0.3
			end, 0xD9A552)
			nest:Add(rope, 0, 1.15, 0)
			for i = 0, 3 do
				local a = math.rad(45 + i * 90)
				nest:Add(
					Shape.lathe({ { 0, 0.4 }, { 0.62, -0.7 }, { 0, -1.1 } }, {
						sides = 6,
						colour = Feast.GOLD,
					}):Minor(),
					cos(a) * 3.55,
					1.4,
					sin(a) * 3.55
				)
			end
			local pieces = make.Craft.toon(
				nest,
				{ unit = 5.5, line = 0.12, strokes = 0, shine = false, shade = 0.26, ink = Feast.INK }
			)
			pieces[1].shape:Add(Feast.blossom(Shape, 2, { puff = 0.03 }):Turn(-24, 0, 0), 0, 1.5, 3.85)
			return pieces
		end,

		-- The weather beside the way, before eggs dresses it: a wreath of petals that chase each other. Radius 5.
		["shrine/cell"] = function(make)
			local Shape = make.Shape
			local wreath = Shape.new()
			for i = 0, 11 do
				local a = i / 12 * 2 * pi
				local r = 4.5 + 0.7 * sin(i * 2.4)
				local petal = Shape.slab(Shape.Outline.leaf(2.9 + 0.5 * (i % 3), 1.8, 3), 0.14, {
					puff = 0.16,
					rings = 1,
					colour = if i % 3 == 0 then 0xFFFFFF elseif i % 3 == 1 then Feast.PALE else Feast.BLOSSOM,
				})
				wreath:Add(
					petal:Turn(30 * sin(i * 1.9), 24, math.deg(a) + 20),
					cos(a) * r,
					sin(a) * r,
					0.5 * sin(a * 3)
				)
			end
			return make.Craft.toon(
				wreath,
				{ unit = 7, line = 0.12, strokes = 0, shade = 0.16, shine = false, ink = Feast.INK }
			)
		end,
	}),
	{ { "shrine/drum_small", 0.03 } },
	{
		["shrine/drum_small"] = 0.002,
		["shrine/hazard"] = 0.003,
		["shrine/ring"] = 0.003,
		["shrine/nest"] = 0.003,
	}
)
