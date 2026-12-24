-- Who lives in a mouse hole (tasks Config, `inside`; what they do there: tasks client/Insides). Each has a room, a wall with the way
-- through it, and its things. A room goes from z = 0 to LONG; put the other way round it looks like another one. Studs as Kinds/Hole.
--   parlour  a mouse, her family on the wall and her bed in a matchbox
--   library  a worm who lives in his books
--   socks    whoever it is that takes the left ones
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ink = require(ReplicatedStorage.Systems.WorldToon.Ink)
local Plan = require(ReplicatedStorage.Systems.Tasks.Kinds.Hole)

local V = Vector3.new
local L, W, T, D = Plan.LONG, Plan.WIDE, Plan.TALL, Plan.DOOR
local WOOD, DARK, CREAM, GOLD = 0xB9784A, 0x8A5234, 0xFFF1DC, 0xFFC84A
local BOOKS = { 0xE8576B, 0x4FA7E8, 0x5DBB63, 0xF2B33D, 0x9A6BFF, 0xF08A4B, 0x3FB4A8 }
local SOCKS = { 0xFF7A8A, 0x6FC3F2, 0xFFD25E, 0x8FDB7A, 0xC79BFF, 0xFFA66B }

local function box(Shape: any, x: number, y: number, z: number, colour: number): any
	return Shape.box(V(x, y, z), { colour = colour })
end

-- Four flat sides, seen from inside.
local function room(Shape: any, wall: number, floor: number, path: number, roof: number): any
	local out = Shape.new()
	for _, side in { -1, 1 } do
		out:Add(box(Shape, 1, T + 1, L, wall), side * W / 2, T / 2, L / 2)
	end
	out:Add(box(Shape, W, 1, L, floor), 0, -0.5, L / 2)
	out:Add(box(Shape, 8, 0.12, L, path), 0, 0.06, L / 2)
	out:Add(box(Shape, W, 1, L, roof), 0, T + 0.5, L / 2)
	return out
end

local function way(colour: number, rim: number): any
	return function(make)
		local Shape = make.Shape
		local out = Shape.new()
		local function piece(x0: number, x1: number, y0: number, y1: number)
			out:Add(box(Shape, x1 - x0, y1 - y0, 1.6, colour), (x0 + x1) / 2, (y0 + y1) / 2, 0)
		end
		piece(-W / 2 - 1, -D / 2, 0, T + 1)
		piece(D / 2, W / 2 + 1, 0, T + 1)
		piece(-D / 2, D / 2, D, T + 1)
		out:Add(Shape.tube({
			{ -D / 2 - 0.2, 0, 0 },
			{ -D / 2 - 0.4, D * 0.7, 0 },
			{ 0, D + 0.7, 0 },
			{ D / 2 + 0.4, D * 0.7, 0 },
			{ D / 2 + 0.2, 0, 0 },
		}, 1, { sides = 6, smooth = 2, colour = rim }))
		return { make.Craft.piece(out, "SmoothPlastic") }
	end
end

-- ─── The mouse ───────────────────────────────────────────────────────────────────────

-- A frame with a grandmother in it, its back at x = 0, looks to +x; her eyes come from elsewhere (task_in_eyes).
local function portrait(Shape: any, fur: number, dress: number): any
	local out = Shape.new()
	out:Add(box(Shape, 0.5, 6.4, 5.4, GOLD), 0.25, 0, 0)
	out:Add(box(Shape, 0.3, 5.2, 4.2, 0xCFE8E0), 0.5, 0, 0)
	out:Add(Shape.ball(V(0.5, 2, 3), 1):Paint(dress), 0.7, -1.8, 0)
	out:Add(Shape.ball(V(0.6, 2.7, 2.6), 1):Paint(fur), 0.8, 0.2, 0)
	for _, side in { -1, 1 } do
		out:Add(Shape.ball(V(0.4, 1.5, 1.5), 1):Paint(fur), 0.7, 1.7, side * 1.15)
		out:Add(Shape.ball(V(0.2, 0.8, 0.7), 1):Paint(0xFFFFFF), 1.1, 0.5, side * 0.55)
	end
	out:Add(Shape.ball(0.45, 1):Paint(0xFF8FA3), 1.2, -0.25, 0)
	return out
end

local function parlour(make)
	local Shape = make.Shape
	local out = room(Shape, 0xFFE3D6, 0xC98F5A, 0xE8576B, 0xFFF6EA)
	for n = 0, 9 do
		for _, side in { -1, 1 } do
			-- the paper has stripes, and below them there is wood
			out:Add(box(Shape, 0.2, T - 4, 1.7, 0xFFB9B0), side * (W / 2 - 0.55), 4 + (T - 4) / 2, 2 + n * 4)
		end
	end
	for _, side in { -1, 1 } do
		out:Add(box(Shape, 0.4, 4, L, WOOD), side * (W / 2 - 0.6), 2, L / 2)
		out:Add(box(Shape, 0.8, 0.5, L, DARK), side * (W / 2 - 0.7), 4.1, L / 2)
	end
	out:Add(portrait(Shape, 0xB9B4C8, 0x4FA7E8), -W / 2 + 0.7, 9, 20)
	-- a bed in a matchbox
	local bed = Shape.new()
	bed:Add(box(Shape, 5, 1.8, 8, 0x4FA7E8), 0, 0.9, 0)
	bed:Add(box(Shape, 4.4, 0.5, 7.4, CREAM), 0, 1.9, 0)
	bed:Add(Shape.ball(V(4.3, 1.5, 4.8), 2, 2.6):Paint(0xFFD25E), 0, 2.3, 1.1)
	bed:Add(Shape.ball(V(3.2, 1.2, 1.7), 1):Paint(0xFFFFFF), 0, 2.6, -2.6)
	bed:Add(box(Shape, 0.12, 1.2, 5, 0xE8576B), 2.56, 0.9, 0)
	out:Add(bed, 9.4, 0, 11)
	-- a spool as a table, a thimble to sit on, a cup that steams no more
	local spool = Shape.lathe(
		{ { 0, 0 }, { 2, 0 }, { 2, 0.5 }, { 1.2, 0.6 }, { 1.2, 2.2 }, { 2.2, 2.3 }, { 2.2, 2.8 }, { 0, 2.8 } },
		{
			sides = 12,
			colour = WOOD,
		}
	)
	spool:Split(function(x, y, z)
		return if y > 0.55 and y < 2.25 and math.sqrt(x * x + z * z) < 1.5 then 1 else -1
	end, 0x5DBB63)
	spool:Add(
		Shape.lathe(
			{ { 0, 0 }, { 0.5, 0 }, { 0.75, 0.9 }, { 0.6, 0.9 }, { 0, 0.3 } },
			{ sides = 9, colour = CREAM }
		),
		0.4,
		2.8,
		0.3
	)
	out:Add(spool, 9.2, 0, 26)
	out:Add(
		Shape.lathe(
			{ { 1.5, 0 }, { 1.6, 0.3 }, { 1.2, 1.9 }, { 0, 2.1 } },
			{ sides = 11, smooth = 1, colour = 0xC3CCDC }
		),
		8.6,
		0,
		30.4
	)
	-- a button as a clock, a pin as a coat hook with a scarf
	local clock = Shape.lathe(
		{ { 0, 0 }, { 2, 0 }, { 2.1, 0.5 }, { 1.6, 0.6 }, { 0, 0.5 } },
		{ sides = 14, colour = 0x9A6BFF }
	)
	out:Add(clock:Turn(0, 0, 90), W / 2 - 0.6, 10, 20)
	out:Add(box(Shape, 0.2, 1.4, 0.25, CREAM), W / 2 - 1.3, 10.5, 20)
	out:Add(box(Shape, 0.2, 0.25, 1.1, CREAM), W / 2 - 1.3, 10, 20.4)
	local scarf = Shape.tube(
		{ { 0, 2, 0 }, { 0.5, 0.4, 0.4 }, { 0.3, -1.6, 0.2 }, { 0.5, -3.4, 0.6 } },
		0.55,
		{ sides = 6, smooth = 1, colour = 0xE8576B }
	)
	out:Add(scarf, -W / 2 + 1.2, 7.4, 32)
	-- a chest of drawers made of three more matchboxes
	for n = 0, 2 do
		out:Add(box(Shape, 3.4, 1.7, 6, BOOKS[n * 2 + 1]), -10.6, 0.9 + n * 1.8, 8)
		out:Add(Shape.ball(0.5, 0):Paint(GOLD), -8.8, 0.9 + n * 1.8, 8)
	end
	return { make.Craft.piece(out, "SmoothPlastic") }
end

-- ─── The worm ────────────────────────────────────────────────────────────────────────

local function library(make)
	local Shape = make.Shape
	local out = room(Shape, 0x7A4B32, 0x9C6843, 0x3FB4A8, 0x6B402A)
	for _, side in { -1, 1 } do
		for row = 0, 2 do
			local y = 0.6 + row * 4.7
			out:Add(box(Shape, 3, 0.4, L, WOOD), side * (W / 2 - 1.9), y - 0.2, L / 2)
			local z, n = 0.8, 0
			while z < L - 1.6 do
				n += 1
				local k = (n * 7 + row * 5 + (if side > 0 then 3 else 0)) % 11
				local thick, high = 1 + (k % 4) * 0.35, 2.9 + (k % 3) * 0.55
				if k ~= 4 then -- one is being read
					local book = box(Shape, 2.2, high, thick, BOOKS[(k + n) % #BOOKS + 1])
					if k == 9 then
						book:Turn(11, 0, 0)
					end
					out:Add(book, side * (W / 2 - 1.9 + (k % 2) * 0.25), y + high / 2, z + thick / 2)
				end
				z += thick + 0.25
			end
		end
	end
	-- a book to sit on, and one that lies open
	out:Add(box(Shape, 4, 1.1, 5.4, BOOKS[1]):Turn(0, 14, 0), 6.9, 0.6, 10)
	out:Add(box(Shape, 3.7, 0.8, 5.1, CREAM):Turn(0, 14, 0), 7.1, 0.65, 10)
	out:Add(box(Shape, 4.2, 1, 5.6, BOOKS[2]):Turn(0, -9, 0), 6.7, 1.65, 10.2)
	for _, side in { -1, 1 } do
		out:Add(box(Shape, 3.4, 0.5, 4.8, CREAM):Turn(0, 0, side * 9), -6.8 + side * 1.65, 0.5, 27)
		for line = -1, 1 do
			out:Add(
				box(Shape, 2.4, 0.1, 0.3, 0xB9A58C):Turn(0, 0, side * 9),
				-6.8 + side * 1.65,
				0.8,
				27 + line * 1.2
			)
		end
	end
	-- a ladder of two pencils
	local ladder = Shape.new()
	for _, side in { -1, 1 } do
		ladder:Add(
			Shape.tube({ { 0, 0, side * 1.3 }, { 0, 12, side * 1.3 } }, 0.32, { sides = 6, colour = GOLD })
		)
		ladder:Add(Shape.lathe({ { 0.32, 0 }, { 0, 1 } }, { sides = 6, colour = CREAM }), 0, 12, side * 1.3)
	end
	for rung = 1, 5 do
		ladder:Add(box(Shape, 0.4, 0.4, 2.6, 0xF08A4B), 0, rung * 2, 0)
	end
	out:Add(ladder:Turn(0, 0, 16), 7.6, 0, 31)
	return { make.Craft.piece(out, "SmoothPlastic") }
end

-- He looks to +x and comes out of the shelf from x = 0; 5 long.
local function worm(make)
	local Shape = make.Shape
	local out = Shape.tube(
		{ { -2, -0.2, 0 }, { 0.5, -0.3, 0 }, { 2.4, -0.2, 0 }, { 3.3, 0.9, 0 }, { 3.5, 2.3, 0 } },
		function(u)
			return 0.85 + 0.12 * math.sin(u * 26)
		end,
		{ sides = 9, smooth = 2, colour = 0xA8DE6B }
	)
	out:Add(Shape.ball(V(2.5, 2.4, 2.5), 2):Paint(0xBCEB7E), 3.7, 3.1, 0)
	local face = Shape.new()
	for _, side in { -1, 1 } do
		face:Add(Ink.disc(Shape, 0.36, 0.46, Ink.INK, 10):Turn(0, 90 - side * 22, 0), 4.9, 3.3, side * 0.62)
		-- his glasses
		face:Add(
			Shape.lathe(
				{ { 0.62, -0.08 }, { 0.82, -0.08 }, { 0.82, 0.08 }, { 0.62, 0.08 }, { 0.62, -0.08 } },
				{
					sides = 10,
					colour = 0xE8576B,
				}
			)
				:Turn(0, 0, 90)
				:Turn(0, -side * 22, 0),
			4.95,
			3.3,
			side * 0.72
		)
	end
	face:Add(Ink.disc(Shape, 0.3, 0.14, 0x8C2F45, 8):Turn(0, 90, 0), 5, 2.5, 0)
	local pieces = make.Craft.toon(out, { unit = 3, line = 0.12, strokes = 0, shade = 0.2 })
	pieces[1].shape:Add(face)
	return pieces
end

-- ─── Whoever takes the left ones ─────────────────────────────────────────────────────

local function sock(Shape: any, colour: number, other: number): any
	local out = Shape.tube(
		{ { 0, 0, 0 }, { 0, -1.8, 0 }, { 0.1, -3.2, 0 }, { 0.9, -3.9, 0 }, { 2.3, -4, 0 } },
		function(u)
			return 0.8 + 0.14 * math.sin(u * math.pi)
		end,
		{ sides = 7, smooth = 1, colour = colour }
	)
	out:Split(function(x, y)
		return if y > -0.7 or x > 1.6 then 1 else math.sin(y * 4.4) - 0.5
	end, other)
	return out
end

local function socks(make)
	local Shape = make.Shape
	local profile = {}
	for i = 0, 8 do
		profile[i + 1] = { W / 2 + 0.4 + 0.5 * math.cos(i * math.pi), -0.5 + i * (L + 1) / 8 }
	end
	local out = Shape.lathe(profile, { sides = 14, smooth = 1, open = true, colour = 0x7C6BD6 })
		:Turn(90, 0, 0)
		:Scale(1, T / W * 1.14, 1)
		:Move(0, T * 0.42, 0)
	out:Split(function(_, _, z)
		return math.sin(z * math.pi / 5) - 0.2 -- knitted, in rings
	end, 0x9C8CF0)
	out:Add(box(Shape, W, 1, L + 1, 0x4B3E99), 0, -0.5, L / 2)
	out:Add(box(Shape, 7, 0.12, L + 1, 0xFFD25E), 0, 0.06, L / 2)
	for n = 0, 6 do
		out:Add(box(Shape, 7, 0.14, 1.4, 0xFFF1DC), 0, 0.08, 3 + n * 5.7)
	end
	-- on two lines, under the ceiling, each with a peg: all of them left ones
	for line = 0, 1 do
		local x = if line == 0 then -5.6 else 5.6
		out:Add(
			Shape.tube(
				{ { x, 13, 0 }, { x, 12.2, L / 2 }, { x, 13, L } },
				0.14,
				{ sides = 4, smooth = 2, colour = CREAM }
			)
		)
		for n = 0, 4 do
			local z = 4 + n * 7.6 + line * 3
			local y = 12.9 - 0.7 * math.sin(z / L * math.pi)
			local k = n * 2 + line
			out:Add(
				sock(Shape, SOCKS[k % 6 + 1], SOCKS[(k + 2) % 6 + 1]):Turn(0, if line == 0 then 0 else 180, 0),
				x,
				y,
				z
			)
			out:Add(box(Shape, 0.4, 1, 0.5, GOLD), x, y + 0.2, z)
		end
	end
	-- and heaps of them at the walls
	for n = 0, 9 do
		local side = if n % 2 == 0 then 1 else -1
		local size = 2.6 + (n * 3 % 4) * 0.4
		out:Add(
			Shape.ball(V(size, size * 0.8, size), 1):Paint(SOCKS[(n * 5) % 6 + 1]):Turn(0, n * 50, 0),
			side * (8.6 + (n % 3) * 0.6),
			size * 0.3,
			4 + n * 3.4
		)
	end
	return { make.Craft.piece(out, "SmoothPlastic") }
end

-- Two rolled into one, 2.6 high, stands on y = 0.
local function roll(colour: number, other: number): any
	return function(make)
		local Shape = make.Shape
		local ball = Shape.ball(V(2.9, 2.6, 2.9), 2, 2.3):Paint(colour)
		ball:Split(function(x, y, z)
			return math.sin((x + y * 0.5) * 3.4 + math.sin(z * 2) * 0.4) - 0.4
		end, other)
		ball:Add(Shape.ball(V(1.5, 1, 1.5), 1):Paint(other), 0.2, 1.1, 0.2)
		return make.Craft.toon(ball:Move(0, 1.3, 0), { unit = 3, line = 0.13, strokes = 0, shade = 0.22 })
	end
end

return {
	["toon/task_in_parlour"] = parlour,
	["toon/task_in_parlour_wall"] = way(0xFFD9CC, WOOD),
	-- both pupils, for a frame that looks to +x: the middle between them is 0, 0, 0
	["toon/task_in_eyes"] = function(make)
		local out = make.Shape.new()
		for _, side in { -1, 1 } do
			out:Add(make.Shape.ball(V(0.16, 0.42, 0.36), 1):Paint(Ink.INK), 0, 0, side * 0.55)
		end
		return { make.Craft.piece(out, "SmoothPlastic") }
	end,
	-- what is stuck in her way: the cork of a bottle, 8 high, on its side
	["toon/task_in_cork"] = function(make)
		local cork = make.Shape.lathe(
			{ { 0, -4 }, { 3.4, -4 }, { 3.7, -3.5 }, { 4, 3.5 }, { 3.7, 4 }, { 0, 4 } },
			{
				sides = 16,
				smooth = 1,
				colour = 0xE2B47C,
			}
		)
		cork:Split(function(x, y, z)
			return math.sin(x * 2.1 + y * 1.7) * math.sin(z * 2.3 - y) - 0.62
		end, 0xB9824E)
		return make.Craft.toon(
			cork:Turn(90, 0, 0):Move(0, 4, 0),
			{ unit = 6, line = 0.18, strokes = 0, shade = 0.22 }
		)
	end,
	-- a candle end on a bottle top, 8 high
	["toon/task_in_candle"] = function(make)
		local Shape = make.Shape
		local out = Shape.lathe(
			{ { 0, 0 }, { 3, 0 }, { 3.2, 0.9 }, { 2.7, 0.8 }, { 0, 0.5 } },
			{ sides = 14, colour = 0x4FA7E8 }
		)
		out:Add(
			Shape.lathe({ { 1.9, 0.5 }, { 1.7, 1.4 }, { 1.7, 4.6 }, { 1.9, 5 }, { 1.1, 5.3 }, { 0, 5 } }, {
				sides = 12,
				smooth = 1,
				colour = 0xFFF6E0,
			})
		)
		out:Add(Shape.ball(V(0.9, 2, 0.8), 1):Paint(0xFFF6E0), 1.7, 3.8, 0.5)
		local flame = Shape.lathe(
			{ { 0, 5.2 }, { 0.7, 6 }, { 0.55, 6.9 }, { 0, 8 } },
			{ sides = 9, smooth = 1, colour = 0xFFB83D }
		)
		local pieces = make.Craft.toon(out, { unit = 6, line = 0.18, strokes = 0, shade = 0.2 })
		table.insert(pieces, make.Craft.piece(flame, "Neon"))
		return pieces
	end,
	-- two halves of a curtain with a rod, from y = 0 down to -DOOR; it goes up when there is light
	["toon/task_in_curtain"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i = -3, 3 do
			out:Add(
				Shape.tube(
					{ { i * 0.85, 0.4, 0 }, { i * 0.85, -D * 0.6, 0.2 * (i % 2) }, { i * 0.9, -D - 0.1, 0 } },
					function(u)
						return 0.5 + 0.12 * u
					end,
					{ sides = 6, colour = if i % 2 == 0 then 0xD9486B else 0xF0687F }
				)
			)
		end
		out:Add(Shape.tube({ { -3.5, 0.5, 0 }, { 3.5, 0.5, 0 } }, 0.3, { sides = 6, colour = GOLD }))
		return { make.Craft.piece(out, "SmoothPlastic") }
	end,

	["toon/task_in_library"] = library,
	["toon/task_in_library_wall"] = way(0x7A4B32, GOLD),
	["toon/task_in_worm"] = worm,
	["toon/task_in_socks"] = socks,
	["toon/task_in_socks_wall"] = way(0x9C8CF0, 0xFFD25E),
	["toon/task_in_roll1"] = roll(SOCKS[1], CREAM),
	["toon/task_in_roll2"] = roll(SOCKS[2], SOCKS[3]),
	["toon/task_in_roll3"] = roll(SOCKS[4], SOCKS[5]),
}
