-- Who is at the feast. All look along +z and stand on 0; a face finds the flyer by itself (Place:Watch).
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Feast = require(script.Parent.Parent.Feast)
local Fox = require(script.Parent.Parent.Fox)
local Skin = require(script.Parent.Parent.Skin)

local V = Vector3.new
local cos, sin, pi = math.cos, math.sin, math.pi

-- White fur is toned by hand (Fox.tone), so the craft adds only the ink.
local INKED = { unit = 6, line = 0.15, strokes = 0, shine = false, shade = 0.1, level = -3, ink = Feast.INK }
local LOOK = { unit = 6, line = 0.15, strokes = 0, shine = false, shade = 0.2, ink = Feast.INK }

-- A flame of cold fire, 1 high: { solid, light }.
local function foxfire(Shape: any, size: number): any
	local line = {
		{ 0, -0.42 },
		{ 0.3, -0.34 },
		{ 0.42, -0.06 },
		{ 0.3, 0.22 },
		{ 0.14, 0.36 },
		{ 0.1, 0.62 },
		{ -0.12, 0.3 },
		{ -0.32, 0.16 },
		{ -0.42, -0.1 },
		{ -0.28, -0.34 },
	}
	for _, p in line do
		p[1], p[2] = p[1] * size, p[2] * size
	end
	return Feast.leaf(Shape, line, Feast.FOXFIRE, size * 0.2)
end

--[[
	A carp of cloth in the wind. One for all: white, the colour comes with the thing (Place:Put, colour). Its mouth is a ring
	at +z, its body lies in a wave, its tail is a thing of its own that follows a moment later. 24 long.
]]
local function snake(z: number): number
	return 1.5 * sin((10 - z) * 0.24) * math.clamp((10 - z) / 9, 0, 1)
end

local function carp(make: any): any
	local Shape = make.Shape
	local body = Shape.lathe({
		{ 3.3, 10 },
		{ 3.9, 7.5 },
		{ 4, 4.5 },
		{ 3.7, 1 },
		{ 3.1, -3 },
		{ 2.3, -7 },
		{ 1.6, -10.4 },
		{ 1.1, -10 },
		{ 2.6, 0 },
		{ 3.2, 6 },
		{ 2.9, 9.6 },
		{ 3.3, 10 },
	}, { sides = 12, open = true, colour = 0xF2EEF8, soft = 180 }):Turn(90, 0, 0)
	body:Split(function(_, y)
		return -y - 1.7
	end, 0xFFFFFF)
	body:Split(function(_, y, z)
		-- The back is deeper, down to a line that waves.
		return if z < 5 then y - 2.1 - 0.5 * sin(z * 1.3) else -1
	end, 0xB9ACD0)
	body:Add(
		Shape.lathe({ { 3, 0.6 }, { 3.8, 0.5 }, { 3.7, -0.6 }, { 2.9, -0.5 }, { 3, 0.6 } }, {
			sides = 12,
			open = true,
			colour = 0xFFFFFF,
			soft = 180,
		}):Turn(90, 0, 0),
		0,
		0,
		10
	)
	-- The fin on its back, and one on each side.
	body:Add(
		Shape.slab(
			{ { 3, 0 }, { -4, 0 }, { -6.4, 2.6 }, { -2.4, 3 }, { 1.4, 2 } },
			0.35,
			{ colour = 0xD8CDEA }
		)
			:Turn(0, -90, 0),
		0,
		3.5,
		1
	)
	for side = -1, 1, 2 do
		local fin = Shape.slab(
			{ { 0, 1.5 }, { 0, -1.5 }, { 3.4, -4.6 }, { 5, -4.2 }, { 4, -1.4 } },
			0.3,
			{ colour = 0xD8CDEA }
		)
			:Turn(90, 0, 0)
			:Turn(0, 0, -28)
		if side < 0 then
			fin:Mirror("x")
		end
		body:Add(fin, side * 3.3, -1.2, 3)
	end
	local pieces = make.Craft.toon(body, INKED)
	local face = pieces[1].shape
	-- Scales: painted moons, row behind row.
	for row = 0, 3 do
		local z = 2.6 - row * 2.7
		local r = 3.86 - 0.19 * row - 0.05 * row * row
		for k = 0, 9 do
			local a = (k + 0.5 * (row % 2)) / 10 * 2 * pi
			if sin(a) > -0.72 then
				face:Add(
					Feast.leaf(
						Shape,
						{ { -1.05, 0.5 }, { -0.85, -0.7 }, { 0, -1.3 }, { 0.85, -0.7 }, { 1.05, 0.5 } },
						if (row + k) % 3 == 0 then 0xFFFFFF else 0xA99BC6
					)
						:Turn(-90, 0, 0)
						:Turn(0, 0, 0)
						:Turn(-6, 0, 0)
						:Turn(0, 0, math.deg(a) - 90)
						:Minor(),
					cos(a) * (r + 0.05),
					sin(a) * (r + 0.05),
					z
				)
			end
		end
	end
	for side = -1, 1, 2 do
		face:Add(Feast.eye(Shape, 2.6, { 0, 0 }):Turn(0, side * 84, 0), side * 3.95, 0.9, 6.7)
	end
	face:Warp(function(x, y, z)
		return x + snake(z), y, z
	end)
	return pieces
end

return Far.Recipes(
	Skin.matte({
		-- A small fox with a red bib who rides on cold fire. 7 high.
		["shrine/foxlet"] = {
			landmark = true,
			make = function(make)
				local Shape = make.Shape
				local body = Shape.lathe(
					{ { 0, 0.4 }, { 1.7, 0.6 }, { 1.8, 1.4 }, { 1.2, 3 }, { 0.8, 3.8 }, { 0, 4 } },
					{
						sides = 9,
						smooth = 1,
						colour = Feast.SNOW,
						soft = 180,
					}
				)
				for side = -1, 1, 2 do
					body:Add(Shape.ball(V(1.1, 0.9, 1.6), 1):Paint(Feast.LACQUER), side * 0.75, 0.75, 1.4)
				end
				body:Add(
					Shape.tube(
						{ { 0, 1, -1.2 }, { 1.6, 1.4, -2.6 }, { 2.9, 3, -2.8 }, { 2.7, 5, -2.2 } },
						function(share)
							return 0.35 + 1.05 * sin(math.min(share * 1.1, 1) ^ 1.3 * pi) ^ 0.8
						end,
						{ sides = 5, smooth = 1, cap = "point", colour = Feast.SNOW, soft = 180 }
					)
				)
				body:Split(function(_, y, z)
					return if z < -1.4 then y - 3.8 else -1
				end, 0x7FE0FF)
				-- The bib, a knot at its side.
				body:Add(Shape.lathe({ { 0.7, 3.7 }, { 1.7, 2.5 }, { 1.75, 2.3 }, { 0.9, 3.2 } }, {
					sides = 9,
					open = true,
					colour = Feast.LACQUER,
				}):Minor())
				local head, marks, field = Fox.head(Shape, 0.21, { small = true, ears = 20 })
				Fox.tone(Shape, body, 0.25, false)
				body:Add(head, 0, 5.3, 0.6)
				local pieces = make.Craft.toon(body, INKED)
				Skin.smooth(pieces[1].shape, function(x, y, z)
					return field(x, y - 5.3, z - 0.6)
				end, 0.14)
				pieces[1].shape:Add(marks, 0, 5.3, 0.6)
				local fire = Shape.new()
				for i = 0, 3 do
					local a = i / 4 * 2 * pi
					fire:Add(
						foxfire(Shape, 1.9 + 0.5 * (i % 2)):Turn(0, 90 - math.deg(a), 0),
						cos(a) * 1.5,
						-0.2,
						sin(a) * 1.5
					)
				end
				return make.Craft.pieces(pieces, { make.Craft.piece(fire, "Neon", { light = true }) })
			end,
		},
		-- An umbrella that has learned to hop: one eye, one leg, one wooden shoe. 9 high.
		["shrine/umbrella"] = function(make)
			local Shape = make.Shape
			local body = Shape.lathe(
				{ { 0, 8.8 }, { 0.5, 8.4 }, { 1.4, 6.4 }, { 2.7, 3 }, { 2.1, 2.7 }, { 0, 3.4 } },
				{
					sides = 12,
					colour = Feast.LACQUER,
					wave = function(a)
						return 1 + 0.07 * math.abs(sin(a * 4))
					end,
				}
			)
			body:Split(function(_, y)
				return 0.42 - math.abs(y - 5.7)
			end, Feast.PAPER)
			body:Split(function(_, y)
				return y - 8
			end, Feast.GOLD)
			body:Add(
				Shape.tube(
					{ { 0, 3.6, 0 }, { 0.15, 2, 0.1 }, { 0, 0.7, 0 } },
					0.46,
					{ sides = 4, smooth = 1, colour = 0xFFD9B8 }
				)
			)
			body:Add(Shape.ball(V(1.1, 0.7, 1.9), 1):Paint(0xFFD9B8), 0, 0.85, 0.35)
			body:Add(Shape.box(V(1.5, 0.28, 2.6), { colour = Feast.WOOD }), 0, 0.45, 0.35)
			for z = 0.35, 0.35 do
				body:Add(Shape.box(V(1.4, 0.45, 0.4), { colour = Feast.WOOD }), 0, 0.1, z)
			end
			for side = -1, 1, 2 do
				body:Add(
					Shape.tube(
						{ { side * 1.8, 4.7, 0.3 }, { side * 3, 4.6, 0.8 }, { side * 3.5, 5.5, 1 } },
						0.24,
						{
							sides = 4,
							smooth = 1,
							colour = 0xFFD9B8,
						}
					)
				)
			end
			local plain = body:Clone()
			local pieces = make.Craft.toon(body, LOOK)
			Fox.on(plain, Feast.eye(Shape, 2, { 0, 0 }, 0x59C9A5), 0, 5.35, pieces[1].shape, 0.16, 0.6)
			Fox.on(plain, Feast.tongue(Shape, 1.7, 2.1), 0, 3.95, pieces[1].shape, 0.2, 0.2)
			return pieces
		end,
		-- A round raccoon with a straw hat who drums on whatever is there, his own belly if need be. 8 high.
		["shrine/drummer"] = {
			landmark = true,
			make = function(make)
				local Shape = make.Shape
				local FUR, DARK, BELLY = 0xB9764F, 0x5B3345, 0xFFE8C8
				local bodies = {
					{ 0, 2.7, 0, 2.7 },
					{ 0, 5.4, 0.3, 1.95 },
					{ -1.3, 5, 0.9, 0.95 },
					{ 1.3, 5, 0.9, 0.95 },
					{ 0, 4.85, 1.6, 0.85 },
				}
				local field = Skin.field(bodies, 0.16)
				local body = Skin.make(
					Shape,
					field,
					{ detail = 4, centre = { 0, 3.9, 0.2 }, reach = 12, near = 0.1, colour = FUR }
				)
				body:Split(function(x, y, z)
					return if z > 0 and y < 4.2 then 1.75 - math.sqrt(x * x + (y - 2.4) ^ 2) else -1
				end, BELLY)
				body:Split(function(x, y, z)
					return if z > 0.4 and y > 4.2
						then 0.62 - math.sqrt(
							((math.abs(x) - 1.05) / 1.5) ^ 2 + ((y - 5.5 + math.abs(x) * 0.25) / 0.95) ^ 2
						)
						else -1
				end, DARK)
				local skin = body:Clone()
				for side = -1, 1, 2 do
					body:Add(Shape.ball(V(1.7, 1.2, 2.2), 2):Paint(DARK), side * 1.5, 0.5, 1.1)
					body:Add(
						Shape.lathe(
							{ { 0, -0.2 }, { 0.75, 0 }, { 0.62, 0.7 }, { 0, 1.1 } },
							{ sides = 7, smooth = 1, colour = DARK }
						)
							:Scale(1, 1, 0.5)
							:Turn(0, 0, -side * 28),
						side * 1.5,
						6.6,
						0.2
					)
					-- Arms up, a stick in each.
					body:Add(
						Shape.tube(
							{ { side * 1.9, 3.8, 0.4 }, { side * 3.2, 4.3, 1.2 }, { side * 3.3, 5.7, 1.7 } },
							{ 0.75, 0.6, 0.55 },
							{ sides = 6, smooth = 1, colour = DARK }
						)
					)
					body:Add(Shape.tube({ { side * 3.6, 5.2, 1.4 }, { side * 2.6, 8, 2.4 } }, { 0.2, 0.32 }, {
						sides = 5,
						colour = Feast.PAPER,
					}))
				end
				body:Add(
					Shape.tube({ { 0, 1.2, -2 }, { 0.8, 1.6, -3.6 }, { 1.4, 3, -4.4 } }, { 0.8, 1.35, 0.6 }, {
						sides = 6,
						smooth = 1,
						colour = FUR,
					}):Split(function(_, y)
						return sin(y * 5) - 0.2
					end, DARK)
				)
				-- The hat hangs on his back, its rim behind the ears.
				body:Add(
					Shape.lathe(
						{ { 0, 1.5 }, { 2.7, 0 }, { 2.6, -0.2 }, { 0, 0.9 } },
						{ sides = 12, colour = Feast.STRAW }
					):Turn(-14, 0, 6),
					0,
					7,
					-0.5
				)
				local pieces = make.Craft.toon(body, LOOK)
				Skin.smooth(pieces[1].shape, field, 0.12)
				local face = pieces[1].shape
				for side = -1, 1, 2 do
					Fox.on(skin, Feast.eye(Shape, 0.8, { 0, 0.2 }), side * 0.78, 5.65, face, 0.1, 0.7)
					Fox.on(
						skin,
						Feast.disc(Shape, 0.7, 0.42, 0xFF8FA6, 9):Minor(),
						side * 1.6,
						4.75,
						face,
						0.06
					)
				end
				face:Add(Shape.ball(V(0.62, 0.46, 0.4), 2):Paint(Feast.INK):Minor():Calm(0.7), 0, 5.2, 2.45)
				Fox.on(skin, Feast.tongue(Shape, 1.1, 0.5), 0, 4.62, face, 0.1, 0.3)
				Fox.on(skin, Feast.paw(Shape, 1.6, 0xFFB48A), 0, 2.4, face, 0.05)
				return pieces
			end,
		},
		-- A cat of porcelain, as high as a house, that waves everybody in. 20 high; its arm is a thing of its own.
		["shrine/cat"] = {
			landmark = true,
			make = function(make)
				local Shape = make.Shape
				local field = Skin.field({
					{ 0, 5.2, 0, 6.1 },
					{ 0, 2.8, 0.4, 5.2 },
					{ 0, 14, 0.6, 5.4 },
					{ -2.2, 12.6, 3, 2.9 },
					{ 2.2, 12.6, 3, 2.9 },
					{ -4.2, 2.6, 3.4, 2.7 },
					{ 4.2, 2.6, 3.4, 2.7 },
				}, 0.4)
				local body = Skin.make(
					Shape,
					field,
					{ detail = 5, centre = { 0, 9, 0.4 }, reach = 26, near = 0.2, colour = Feast.SNOW }
				)
				body:Split(function(x, y, z)
					return 2.6
						- math.sqrt((x + 4.4) ^ 2 + (y - 17.4) ^ 2 + (z - 1) ^ 2)
						+ 0.5 * math.noise(x, y, 3)
				end, 0xFFA24A)
				body:Split(function(x, y, z)
					return 3 - math.sqrt((x - 5) ^ 2 + (y - 7) ^ 2 + (z + 2) ^ 2) + 0.6 * math.noise(x, y, 7)
				end, 0x54407A)
				local skin = body:Clone()
				for side = -1, 1, 2 do
					local ear = Shape.lathe(
						{ { 0, -0.6 }, { 2.3, 0 }, { 1.4, 2.6 }, { 0, 4.4 } },
						{ sides = 8, smooth = 1, colour = Feast.SNOW }
					):Scale(1, 1, 0.55)
					ear:Add(
						Shape.slab(
							{ { -1.2, 0.5 }, { 1.2, 0.5 }, { 0, 3.2 } },
							0.3,
							{ colour = Feast.LACQUER }
						)
							:Minor(),
						0,
						0,
						1.05
					)
					body:Add(ear:Turn(-6, side * 16, -side * 22), side * 3.3, 17.8, 0.6)
				end
				-- Left paw holds the coin of the house, with a paw on it.
				body:Add(
					Shape.tube({ { 4.4, 8.6, 2 }, { 5.6, 7.6, 4.6 }, { 3.2, 7.2, 6.4 } }, { 2, 1.9, 1.8 }, {
						sides = 8,
						smooth = 2,
						colour = Feast.SNOW,
					})
				)
				local coin =
					Shape.slab(Shape.Outline.rect(5, 7.4, 2.4, 3), 0.8, { round = 0.2, colour = Feast.GOLD })
				body:Add(coin:Turn(-6, 0, 8), 0.4, 5.6, 7.1)
				local collar = {}
				for i = 1, 10 do
					local a = i / 10 * 2 * pi
					collar[i] = { cos(a) * 4.5, 10 + 0.5 * sin(a), 0.5 + sin(a) * 4.4 }
				end
				body:Add(
					Shape.tube(collar, 0.62, { closed = true, sides = 5, smooth = 1, colour = Feast.LACQUER })
				)
				body:Add(Shape.ball(2.4, 2):Paint(Feast.GOLD), 0, 9.3, 5.6)
				Fox.tone(Shape, body, 0.3, false)
				local pieces = make.Craft.toon(body, {
					unit = 12,
					line = 0.26,
					strokes = 0,
					shine = false,
					shade = 0.1,
					level = -3,
					ink = Feast.INK,
				})
				Skin.smooth(pieces[1].shape, field, 0.25)
				local face = pieces[1].shape
				for side = -1, 1, 2 do
					Fox.on(skin, Feast.smile(Shape, 2.7, 0.34), side * 2.4, 14.8, face, 0.2)
					Fox.on(
						skin,
						Feast.disc(Shape, 1.9, 1.2, 0xFF9DB4, 10):Minor(),
						side * 3.8,
						13,
						face,
						0.12
					)
					for k = 0, 1 do
						Fox.stroke(Shape, skin, {
							{ side * 3.4, 13.3 - k * 1 },
							{ side * 4.6, 13.5 - k * 1.3 },
							{ side * 5.2, 13.5 - k * 1.5 },
						}, 0.2, Feast.INK, face)
					end
				end
				Fox.on(skin, Feast.disc(Shape, 1.1, 0.8, Feast.LACQUER, 8):Minor(), 0, 13.6, face, 0.25)
				for side = -1, 1, 2 do
					Fox.stroke(Shape, skin, {
						{ 0, 13.1 },
						{ side * 0.9, 12.3 },
						{ side * 2, 12.7 },
					}, 0.28, Feast.INK, face)
				end
				face:Add(Feast.paw(Shape, 3.4, 0xD98A20):Turn(-6, 0, 8), 0.4, 5.6, 7.62)
				return pieces
			end,
		},
		-- The arm that waves: held at the shoulder, up. 8 long.
		["shrine/cat_arm"] = function(make)
			local Shape = make.Shape
			local arm = Shape.tube(
				{ { 0, -1.4, 0 }, { 0, 2, 0.2 }, { 0, 5, 0.6 }, { 0, 7.6, 1.6 } },
				{ 1.7, 1.9, 2, 2.1 },
				{
					sides = 8,
					smooth = 2,
					colour = Feast.SNOW,
					soft = 180,
				}
			)
			local pieces = make.Craft.toon(
				arm,
				{ unit = 9, line = 0.26, strokes = 0, shine = false, shade = 0.17, ink = Feast.INK }
			)
			pieces[1].shape:Add(Feast.paw(Shape, 2.8, Feast.BLOSSOM):Turn(8, 0, 0), 0, 6.9, 3.35)
			return pieces
		end,
		["shrine/carp"] = carp,
		-- Its tail, held where it is sewn on, 9 long to -z.
		["shrine/carp_tail"] = function(make)
			local Shape = make.Shape
			local tail = Shape.sheet(1, 1, {
				cells = { 4, 3 },
				thick = 0.3,
				colour = 0xF2EEF8,
				at = function(u, v)
					local y = (u - 0.5) * 2
					local fork = 1 - 0.42 * (1 - math.abs(y)) * v
					return 1.1 * sin(v * 3.4), y * (1.4 + 4.6 * v ^ 1.2), -9.4 * v * fork
				end,
			})
			tail:Split(function(_, y, z)
				return sin(y * 2.2 / (0.4 - z * 0.09)) - 0.35
			end, 0xB9ACD0)
			return make.Craft.toon(tail, LOOK)
		end,
		-- A crane folded of paper, wings apart: its body, 9 long. Every fold is a tone of its own.
		["shrine/crane"] = function(make)
			local Shape = make.Shape
			local bird = Shape.new()
			local of = Shape.Colour.of
			-- A facet on both sides: a, b, c as { x, y, z }, mirrored over x.
			local function fold(a: any, b: any, c: any, light: any, dark: any)
				for side = -1, 1, 2 do
					local p = {}
					for i, q in { a, b, c } do
						p[i] = bird:Vertex(q[1] * side, q[2], q[3])
					end
					if side < 0 then
						bird:Triangle(p[1], p[2], p[3], of(light), -1, 0)
					else
						bird:Triangle(p[1], p[3], p[2], of(dark), -1, 0)
					end
				end
			end
			local WHITE, PALE, SHADE = 0xFFFFFF, 0xFFD9EA, 0xC9B4EE
			local breast, back, keel, root = { 0, 0.2, 2 }, { 0, 1.3, 0 }, { 0, -1.5, 0 }, { 0, 0.2, -2 }
			local side = { 1, 0, 0 }
			fold(back, side, breast, WHITE, PALE)
			fold(breast, side, keel, SHADE, SHADE)
			fold(root, side, back, WHITE, PALE)
			fold(keel, side, root, SHADE, SHADE)
			-- Neck and tail: long, folded over their upper edge.
			local crown = { 0, 4.6, 4.6 }
			fold({ 0, 0.6, 1.3 }, { 0.5, -0.2, 1.4 }, crown, WHITE, PALE)
			fold(crown, { 0.5, -0.2, 1.4 }, { 0, 0, 2.3 }, SHADE, SHADE)
			fold(crown, { 0.34, 3.8, 4.5 }, { 0, 3.1, 6.7 }, Feast.LACQUER, 0xFF8A6A)
			fold({ 0.34, 3.8, 4.5 }, { 0, 3.6, 4.2 }, { 0, 3.1, 6.7 }, 0xB3203E, 0xB3203E)
			local tip = { 0, 4, -5.4 }
			fold(tip, { 0.6, -0.2, -1.2 }, { 0, 0.7, -0.8 }, WHITE, PALE)
			fold(tip, { 0, -0.5, -2 }, { 0.6, -0.2, -1.2 }, SHADE, SHADE)
			bird:Plain("ball")
			local pieces = make.Craft.toon(bird, {
				unit = 4,
				line = 0.13,
				strokes = 0,
				shine = false,
				shade = 0.1,
				level = -3,
				ink = Feast.INK,
			})
			return pieces
		end,
		-- A wing, held at its root, to +x, 7 long: three folds of paper.
		["shrine/crane_wing"] = function(make)
			local Shape = make.Shape
			local wing = Shape.new()
			for i, part in
				{
					{ { { 0, 1.7 }, { 0, 0 }, { 7.4, 0.5 } }, 0xFFFFFF, 14 },
					{ { { 0, 0 }, { 0, -1.5 }, { 7.4, 0.5 } }, 0xE3D2F8, -12 },
					{ { { 0, -1.5 }, { 1.2, -3 }, { 7.4, 0.5 } }, 0xFFD9EA, 8 },
				}
			do
				wing:Add(Shape.slab(part[1], 0.16, { colour = part[2] }), 0, 0, 0.05 * i)
			end
			wing:Warp(function(x, y, z)
				-- Folded along the lines between the parts.
				return x, y, z + 0.5 * math.abs(((y + 3) * 0.62) % 2 - 1)
			end)
			return make.Craft.toon(wing:Turn(90, 0, 0), {
				unit = 4,
				line = 0.13,
				strokes = 0,
				shine = false,
				shade = 0.1,
				level = -3,
				ink = Feast.INK,
			})
		end,
	}),
	{
		{ "shrine/foxlet", 0.03 },
		"shrine/umbrella",
		{ "shrine/drummer", 0.03 },
		{ "shrine/cat", 0.03 },
		"shrine/cat_arm",
	},
	{ ["shrine/carp"] = 0.006, ["shrine/foxlet"] = 0.006, ["shrine/drummer"] = 0.006, ["shrine/cat"] = 0.006 }
)
