-- What a ranch is made of: lawn, paths, fence, gate and bell, the hill, the flower that catches a flyer, wind socks.
local replicated = game:GetService("ReplicatedStorage")
local Ink = require(replicated.Systems.WorldToon.Ink)
local Ranch = require(replicated.Content.Ranch)

local CREAM, WHITE, RED, PINK = 0xFFF3DC, 0xFFFDF5, 0xFF5A5F, 0xFF7FC0
local SKY, TEAL, WOOD, DARK = 0x5CC6FF, 0x25E0D0, 0xE0A45C, 0xB5703F

local function dress(make: any, shape: any, unit: number, line: number, more: any?): any
	local options = { unit = unit, line = line, strokes = 0, shine = false, shade = 0.28 }
	for key, value in more or {} do
		options[key] = value
	end
	return make.Craft.toon(shape, options)
end

-- One panel, 20 along x, as if children had sawn and painted it. `odd` = the plank with something special.
local function fence(make: any, seed: number, paint: any): (any, number)
	local Shape = make.Shape
	local panel = Shape.new()
	for _, y in { 1.5, 3.4 } do
		panel:Add(
			Shape.box(Vector3.new(20.4, 0.62, 0.45), { colour = CREAM }):Turn(0, 0, 0.8 * math.sin(seed + y)),
			0,
			y,
			-0.38
		)
	end
	for i = 0, 6 do
		local w = 1.02 + 0.13 * math.sin(i * 2.7 + seed)
		local h = 4.5 + 0.55 * math.sin(i * 1.9 + seed * 2)
		local plank = Shape.slab({
			{ -w, 0 },
			{ w, 0 },
			{ w * 1.04, h - 0.7 },
			{ w * 0.5, h },
			{ -w * 0.5, h + 0.06 },
			{ -w * 1.04, h - 0.65 },
		}, 0.5, { colour = paint[i] or WHITE })
		panel:Add(plank:Turn(0, 0, 2.6 * math.sin(i * 3.3 + seed)), -8.6 + i * 2.87, 0, 0)
	end
	return panel, 4.5
end

local function stone(Shape: any, size: number, colour: any, seed: number): any
	return Shape.lathe({ { 0, 0.42 }, { size * 0.44, 0.36 }, { size * 0.5, -0.1 } }, {
		sides = 7,
		colour = colour,
		wave = function(a)
			return 1 + 0.12 * math.sin(a * 2 + seed) + 0.05 * math.sin(a * 5 + seed)
		end,
	})
end

return {
	-- Mown in stripes that point at the tower; 0.2 thick, its top at 0.14.
	["toon/lawn"] = function(make)
		local Shape = make.Shape
		local lawn = Shape.slab(Shape.Outline.rect(119, 119, 9, 3), 0.2, { colour = 0x72D64C })
		lawn:Split(function(x)
			return math.sin(x * math.pi / 8.5)
		end, 0x93EC66)
		return { make.Craft.piece(lawn:Turn(-90, 0, 0):Move(0, 0.04, 0), "SmoothPlastic") }
	end,

	-- Blades and daisies that stand in the lawn, about 6 across, nothing higher than 1.6.
	["toon/daisies"] = function(make)
		local Shape = make.Shape
		local all = Shape.new()
		for i = 0, 4 do
			local a, r = i * 2.4, 0.7 + i * 0.5
			local x, z = math.cos(a) * r, math.sin(a) * r
			for k = -1, 1 do
				local blade = Shape.slab(
					{ { -0.2, 0 }, { 0.2, 0 }, { 0.28 * k, 1.2 - 0.3 * math.abs(k) } },
					0.12,
					{ colour = if k == 0 then 0x4FBF3F else 0x66D14A }
				)
				all:Add(blade:Turn(0, a * 40, -k * 16), x + k * 0.22, 0, z)
			end
		end
		for i = 0, 3 do
			local a, r = i * 1.75 + 0.6, 1.1 + 0.55 * i
			local tall = 0.9 + 0.35 * (i % 2)
			local daisy = Shape.slab(Shape.Outline.star(6, 0.62, 0.34), 0.16, { colour = WHITE })
			daisy:Add(Ink.disc(Shape, 0.5, 0.5, 0xFFD23F, 6), 0, 0, 0.1)
			local x, z = math.cos(a) * r, math.sin(a) * r
			all:Add(Shape.tube({ { x, 0, z }, { x, tall, z } }, 0.07, { sides = 3, colour = 0x3FA63A }))
			all:Add(daisy:Turn(-50, 25 * math.sin(i * 3), 0):Minor(), x, tall, z)
		end
		return dress(make, all, 3, 0.07)
	end,

	-- All paths of a ranch in one piece, in the frame of the plot.
	["toon/paths"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local all = Shape.new()
			local index = 0
			local function path(points: { { number } })
				local list = {}
				for i, p in points do
					list[i] = { p[1], 0, p[2] }
				end
				-- Even steps along a soft line.
				local count = 0
				local last
				for i = 1, #list - 1 do
					local a, b = list[math.max(1, i - 1)], list[i]
					local c, d = list[i + 1], list[math.min(#list, i + 2)]
					for step = 0, 30 do
						local t = step / 30
						local function mix(k: number): number
							return b[k]
								+ (c[k] - a[k]) / 2 * t
								+ (a[k] - 2.5 * b[k] + 2 * c[k] - d[k] / 2) * t * t
								+ ((d[k] - a[k]) / 2 + 1.5 * (b[k] - c[k])) * t * t * t
						end
						local x, z = mix(1), mix(3)
						if not last or (x - last[1]) ^ 2 + (z - last[2]) ^ 2 > 4.3 ^ 2 then
							index += 1
							count += 1
							local side = if count % 2 == 0 then 0.8 else -0.8
							local tx, tz = c[1] - b[1], c[3] - b[3]
							local long = math.sqrt(tx * tx + tz * tz)
							local tone = index % 5
							all:Add(
								stone(
									Shape,
									4.1 + 0.8 * math.sin(index * 2.3),
									if tone == 0 then 0xFFB9A0 elseif tone % 2 == 1 then CREAM else 0xFFE3A8,
									index
								),
								x - tz / long * side,
								0,
								z + tx / long * side
							)
							last = { x, z }
						end
					end
				end
			end
			local pad, pile = Ranch.PAD, Ranch.PILE
			path({ { 0, -57 }, { 9, -49 }, { 32, -46 }, { 41, -32 }, { pad.X, pad.Z - 8 } })
			path({ { pad.X - 8, pad.Z + 5 }, { 24, 21 }, { pile.X + 3, pile.Z - 14 } })
			path({ { 19, 23 }, { 2, 12 }, { -14, 4 }, { -27, -3 } })
			path({ { -9, 8 }, { -17, 20 }, { -23, 27 } })
			return dress(make, all, 6, 0.2)
		end,
	},

	["toon/fence"] = function(make)
		local panel = fence(make, 1, { [2] = PINK, [5] = SKY })
		return dress(make, panel, 6, 0.17)
	end,

	-- Somebody looks through a knothole; nobody knows who.
	["toon/fence_peep"] = function(make)
		local Shape = make.Shape
		local panel = fence(make, 4, { [3] = TEAL, [6] = 0xFFD23F })
		local face = Shape.new()
		face:Add(Ink.disc(Shape, 1.5, 1.25, 0x3A2B4F, 10), -8.6 + 4 * 2.87, 2.5, 0.32)
		face:Add(Ink.eye(Shape, 0.52, { look = { 0.7, 0.1 } }), -8.6 + 4 * 2.87 - 0.3, 2.5, 0.38)
		face:Add(Ink.eye(Shape, 0.52, { look = { 0.7, 0.1 } }), -8.6 + 4 * 2.87 + 0.3, 2.5, 0.38)
		local heart = Shape.slab(Shape.Outline.heart(0.9, 6), 0.1, { colour = RED })
		face:Add(heart:Turn(0, 0, 14):Minor(), -8.6 + 2.87, 2.7, 0.3)
		local pieces = dress(make, panel, 6, 0.17)
		pieces[1].shape:Add(face)
		return pieces
	end,

	-- The gate is a cat who is glad to see everybody. 16 wide, one walks through under its chin; the same from both sides.
	-- The board it holds in its teeth hangs from (0, 11, 0): 10 wide, 2.8 high, for the name.
	["toon/gate"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local gate = Shape.new()
			for _, side in { -1, 1 } do
				local post = Shape.tube(
					{ { side * 7.6, 0, 0 }, { side * 7.1, 6, 0 }, { side * 7.4, 12.6, 0 } },
					function(t)
						return 1.25 - 0.3 * t
					end,
					{ sides = 8, smooth = 1, colour = WHITE }
				)
				post:Split(function(x, y, z)
					return math.sin(y * 1.35 + math.atan2(z, x - side * 7.3) * side)
				end, RED)
				gate:Add(post)
				-- Paws on the ground.
				gate:Add(Shape.ball(Vector3.new(4, 2, 4.4), 2, 2.4):Paint(0xFFB45C), side * 7.6, 0.6, 0)
			end
			local head = Shape.ball(Vector3.new(18.4, 7.2, 5), 3, 2.6):Paint(0xFFB45C)
			head:Split(function(x, y)
				return math.sin(x * 1.5) * 1.1 + y - 2.7
			end, 0xF08A3C)
			for _, side in { -1, 1 } do
				local ear = Shape.slab(
					{ { -2, 0 }, { 2, 0 }, { 0.7 * side, 4.2 } },
					1.5,
					{ colour = 0xFFB45C }
				)
				ear:Paint(PINK, function(_, _, _, _, _, nz)
					return math.abs(nz) > 0.9
				end)
				head:Add(ear:Turn(0, 0, -side * 12), side * 5.8, 2.5, 0)
			end
			gate:Add(head, 0, 15.2, 0)
			gate:Add(
				Shape.slab(Shape.Outline.rect(11, 3.2, 0.7, 1), 0.7, { colour = 0xFFD98A }):Turn(0, 0, -1.6),
				0,
				10.8,
				0
			)
			for _, x in { -3.4, 3.4 } do
				gate:Add(
					Shape.tube({ { x, 12, 0 }, { x * 0.9, 13.4, 0 } }, 0.24, { sides = 4, colour = DARK })
				)
			end
			local face = Shape.new()
			for _, side in { -1, 1 } do
				face:Add(Ink.eye(Shape, 2.1, { look = { 0, -0.7 } }), side * 3.7, 16, 2.55)
				face:Add(Ink.disc(Shape, 1.8, 1.1, 0xFF8FA3, 9):Minor(), side * 6, 14.2, 2.2)
			end
			face:Add(
				Shape.slab(Shape.Outline.heart(1.5, 6), 0.3, { colour = PINK }):Turn(0, 0, 180):Minor(),
				0,
				15.3,
				2.75
			)
			face:Add(
				Ink.line(Shape, { { -2, 0.7 }, { -1.1, -0.2 }, { 0, 0.5 }, { 1.1, -0.2 }, { 2, 0.7 } }, 0.2),
				0,
				13.9,
				2.72
			)
			local pieces = dress(make, gate, 12, 0.26)
			pieces[1].shape:Add(face:Clone():Turn(0, 180, 0))
			pieces[1].shape:Add(face)
			return pieces
		end,
	},

	-- Hangs from the origin; 3.4 tall.
	["toon/bell"] = function(make)
		local Shape = make.Shape
		local bell = Shape.lathe({
			{ 0, -0.4 },
			{ 0.7, -0.5 },
			{ 1, -1.3 },
			{ 1.15, -2.2 },
			{ 1.75, -2.9 },
			{ 1.7, -3.1 },
			{ 0, -2.9 },
		}, { sides = 10, smooth = 1, colour = 0xFFD23F })
		bell:Add(Shape.ball(0.95, 2):Paint(DARK), 0, -3.3, 0)
		bell:Add(Shape.tube({ { 0, 0.1, 0 }, { 0, -0.6, 0 } }, 0.2, { sides = 4, colour = DARK }))
		bell:Split(function(_, y)
			return 0.2 - math.abs(y + 2.2)
		end, RED)
		return dress(make, bell, 3, 0.13, { shine = true })
	end,

	-- Where Big Mama sleeps: 36 across, 6 high, its top flat enough for her.
	["toon/hill"] = function(make)
		local Shape = make.Shape
		local hill = Shape.lathe({
			{ 0, 6 },
			{ 9, 5.8 },
			{ 13.4, 4.6 },
			{ 16.4, 2 },
			{ 18, -0.3 },
		}, {
			sides = 18,
			colour = 0x7BDD55,
			wave = function(a)
				return 1 + 0.035 * math.sin(a * 5) + 0.02 * math.sin(a * 3 + 1)
			end,
		})
		hill:Split(function(x, y, z)
			local a = math.atan2(z, x)
			return y - 4.4 + 0.8 * math.sin(a * 7) + 0.3 * math.sin(a * 11 + 1)
		end, 0xA6F07A)
		for i = 0, 9 do
			local a = i / 10 * 2 * math.pi + 0.3 * math.sin(i * 2)
			local r = 15.2 + 0.8 * math.sin(i * 5)
			local y = 2.9
			local petal = Shape.slab(
				Shape.Outline.star(5, 0.95, 0.6),
				0.25,
				{ colour = ({ WHITE, PINK, 0xFFD23F })[i % 3 + 1] }
			)
			petal:Add(Ink.disc(Shape, 0.7, 0.7, if i % 3 == 2 then RED else 0xFFD23F, 6), 0, 0, 0.15)
			hill:Add(petal:Turn(-42, 90 - math.deg(a), 0):Minor(), math.cos(a) * r, y, math.sin(a) * r)
		end
		return dress(make, hill, 18, 0.3)
	end,

	-- The middle of the flower that catches a flyer: 7 across, it smiles at the sky, its chin towards +z.
	["toon/pad"] = function(make)
		local Shape = make.Shape
		local pad = Shape.lathe({
			{ 0, 0.9 },
			{ 2.6, 0.85 },
			{ 3.3, 0.55 },
			{ 3.5, 0 },
		}, { sides = 16, colour = 0xFFD23F })
		pad:Split(function(x, _, z)
			return math.sqrt(x * x + z * z) - 2.75
		end, 0xFFB52E)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Ink.disc(Shape, 0.62, 1.05, Ink.INK, 10), side * 0.95, 0.55, 0)
			face:Add(Ink.disc(Shape, 0.24, 0.32, 0xFFFFFF, 6), side * 0.95 + 0.1, 0.8, 0.03)
			face:Add(Ink.disc(Shape, 0.8, 0.5, 0xFF9A5A, 8):Minor(), side * 1.75, -0.35, 0)
		end
		face:Add(Ink.mouth(Shape, 1.5, 0.95), 0, -0.2, 0)
		local pieces = dress(make, pad, 5, 0.16)
		pieces[1].shape:Add(face:Turn(-90, 0, 0), 0, 0.93, 0.1)
		return pieces
	end,

	-- One of its nine petals: held at the origin, reaches 4.4 to +z, lies flat.
	["toon/petal"] = function(make)
		local Shape = make.Shape
		local petal = Shape.slab({
			{ -0.7, 0 },
			{ 0.7, 0 },
			{ 1.65, 2 },
			{ 1.5, 3.7 },
			{ 0.6, 4.4 },
			{ 0, 4.1 },
			{ -0.6, 4.4 },
			{ -1.5, 3.7 },
			{ -1.65, 2 },
		}, 0.34, { colour = 0xFFFFFF })
		petal:Split(function(x, y)
			return 0.42 - math.abs(x) - math.max(0, y - 2.6) * 0.5
		end, 0xE3D0DC)
		return dress(make, petal:Turn(90, 0, 0):Move(0, 0.35, 0), 4, 0.14)
	end,

	-- The post of a wind sock, 9 high, with an arm to +x; the sock hangs from (1.6, 8.6, 0).
	["toon/sock_pole"] = function(make)
		local Shape = make.Shape
		local pole = Shape.tube(
			{ { 0, 0, 0 }, { 0.15, 4.5, 0 }, { 0, 9, 0 } },
			0.36,
			{ sides = 6, smooth = 1, colour = WOOD }
		)
		pole:Add(Shape.tube({ { 0, 8.6, 0 }, { 1.7, 8.75, 0 } }, 0.24, { sides = 5, colour = WOOD }))
		pole:Add(Shape.ball(1.3, 2):Paint(0xFFD23F), 0, 9.3, 0)
		pole:Add(Shape.ball(Vector3.new(2.4, 0.9, 2.4), 1):Paint(0x86EC58), 0, 0.1, 0)
		return dress(make, pole, 5, 0.14)
	end,

	-- A sock, as it comes from the foot of a giant: held at its opening, hangs 5.4 down. Whiter than it will be: tint it.
	["toon/sock"] = function(make)
		local Shape = make.Shape
		local sock = Shape.tube({
			{ 0, 0.1, 0 },
			{ 0, -1.3, 0 },
			{ 0, -3, 0 },
			{ 0, -4.3, 0.25 },
			{ 0, -4.9, 1.4 },
			{ 0, -5, 2.6 },
		}, function(t)
			return 0.92 + 0.14 * math.sin(t * 9)
		end, { sides = 8, smooth = 1, cap = "round", colour = 0xFFFFFF })
		sock:Split(function(_, y, z)
			return math.sin((y - z * 0.6) * 3.4)
		end, 0xB9B4CC)
		sock:Paint(0xFFFFFF, function(_, y)
			return y > -0.7
		end)
		return dress(make, sock, 4, 0.14)
	end,
}
