-- The thirsty chick (tasks, kind wetrun): a chick of chalk that looks straight up with its beak open, white and cracked, 6 high; it looks to
-- +z. `_quenched` has got its water and is the colour of it: beak shut, chest out, three feathers up. One for each stuff of a bath.
local Ink = require(game:GetService("ReplicatedStorage").Systems.WorldToon.Ink)

local V = Vector3.new
local CHALK, PALE, CRACK = 0xF3EEE4, 0xDDD5C6, 0xA79C8A
local GOLD, DEEP, TONGUE = 0xFFB62E, 0x9C2B47, 0xFF8FA3

local function feet(Shape: any, into: any, colour: number)
	for _, side in { -1, 1 } do
		for n = -1, 1 do
			into:Add(
				Shape.ball(V(0.42, 0.34, 1.3), 1):Paint(colour):Move(0, 0, 0.5):Turn(0, n * 32, 0),
				side * 0.95,
				0.17,
				0.5
			)
		end
	end
end

local function wings(Shape: any, into: any, colour: number, lift: number)
	for _, side in { -1, 1 } do
		into:Add(
			Shape.ball(V(0.7, 2.2, 1.7), 2):Paint(colour):Move(0, -1, 0):Turn(0, 0, side * lift),
			side * 1.95,
			3,
			-0.1
		)
	end
end

local function thirsty(make)
	local Shape = make.Shape
	local body = Shape.ball(V(4.4, 3.9, 4.2), 2):Paint(CHALK):Move(0, 2.1, 0)
	-- the head hangs back, the beak is a funnel to the sky
	body:Add(Shape.ball(V(3, 2.6, 2.9), 2):Paint(CHALK), 0, 4.3, 0.2)
	wings(Shape, body, PALE, 12)
	feet(Shape, body, PALE)
	local beak = Shape.lathe({
		{ 0, 0.5 },
		{ 0.55, 0.62 },
		{ 0.95, 1.55 },
		{ 1.15, 1.6 },
		{ 0.85, 0.3 },
		{ 0.7, 0 },
	}, { sides = 12, smooth = 1, colour = PALE })
	beak:Split(function(x, y, z)
		return 0.92 - math.sqrt(x * x + z * z) - (1.5 - y) * 0.36
	end, DEEP)
	body:Add(beak:Turn(14, 0, 0), 0, 5.2, 0.35)
	local face = Shape.new()
	for _, side in { -1, 1 } do
		-- eyes pressed shut: how long this takes
		face:Add(
			Ink.line(Shape, { { -0.32, 0.12 }, { 0, -0.1 }, { 0.32, 0.12 } }, 0.09):Turn(-12, side * 30, 0),
			side * 0.72,
			4.75,
			1.42
		)
	end
	for _, crack in
		{
			{ { -1.1, 3.1 }, { -0.7, 2.5 }, { -0.95, 2 }, { -0.4, 1.4 } },
			{ { 1.3, 2.7 }, { 0.9, 2.2 }, { 1.1, 1.7 } },
			{ { 0.1, 3.3 }, { 0.3, 2.8 }, { 0.05, 2.4 } },
		}
	do
		local points = {}
		for _, p in crack do
			local z = body:Front(p[1], p[2])
			table.insert(points, { p[1], p[2], (z or 1.9) + 0.03 })
		end
		face:Add(Ink.line(Shape, points, 0.1, CRACK))
	end
	local pieces = make.Craft.toon(body, { unit = 3, line = 0.12, strokes = 0, shade = 0.16 })
	pieces[1].shape:Add(face)
	return pieces
end

local function quenched(main: number, light: number, dark: number): any
	return function(make)
		local Shape = make.Shape
		local body = Shape.ball(V(4.7, 4, 4.4), 2):Paint(main):Move(0, 2.2, 0)
		body:Split(function(x, y, z)
			return z - 0.9 - (x * x + (y - 1.9) ^ 2) * 0.24
		end, light)
		body:Add(Shape.ball(V(3.1, 2.8, 3), 2):Paint(main), 0, 4.7, 0.1)
		wings(Shape, body, dark, 58)
		feet(Shape, body, GOLD)
		for n = -1, 1 do
			body:Add(
				Shape.ball(V(0.5, 1.5, 0.5), 1):Paint(dark):Move(0, 0.6, 0):Turn(-14, 0, n * -26),
				n * 0.2,
				5.8,
				-0.1
			)
		end
		body:Add(
			Shape.lathe(
				{ { 0, 0 }, { 0.62, 0.05 }, { 0.42, 0.5 }, { 0, 1.05 } },
				{ sides = 10, smooth = 1, colour = GOLD }
			):Turn(84, 0, 0),
			0,
			4.5,
			1.4
		)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			Ink.on(body, Ink.disc(Shape, 0.62, 0.86, Ink.INK, 12), side * 0.82, 4.95, face, 0.04)
			Ink.on(body, Ink.disc(Shape, 0.24, 0.26, 0xFFFFFF, 8), side * 0.76, 5.14, face, 0.09)
			Ink.on(body, Ink.disc(Shape, 0.62, 0.4, TONGUE, 10), side * 1.14, 4.35, face, 0.04)
		end
		local pieces = make.Craft.toon(body, { unit = 3, line = 0.12, strokes = 0, shade = 0.18 })
		pieces[1].shape:Add(face)
		return pieces
	end
end

return {
	["toon/task_thirsty"] = thirsty,
	["toon/task_quenched_ink"] = quenched(0x3D7BFF, 0xBFE0FF, 0x2552C9),
	["toon/task_quenched_plush"] = quenched(0xFF7FA8, 0xFFE3EC, 0xE0527F),
	["toon/task_quenched_jelly"] = quenched(0x2FD9A6, 0xD2FFE9, 0x14A97E),
}
