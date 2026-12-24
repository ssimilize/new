--[[
	The giant of the Block Meadow: the only round thing for miles. Wool like a cloud, a round face, round feet, round ears, and round
	cheeks that turn red when somebody looks. Pieces for client/Sheep.luau, the middle of his body at 0 (he rolls around it), front +z,
	62 across:
		sheep                        body, wool, feet, tail
		sheep_head                   head, fringe, ears; the same 0 as the body
		sheep_shy, sheep_joy         faces laid on: eyes that look aside and a crooked smile; a laugh
		corner                       one of the eight corners of foam he wears so that nobody notices, 15 wide, its outer corner at
		                             +x +y +z, with a bit of the string it hangs on
]]
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Cube = require(script.Parent.Parent.Cube)
local Skin = require(script.Parent.Parent.Skin)

local FACE, FACEDARK = 0xFFD2B0, 0xE59A84
local R = 26

-- Wool: small round lumps all over a ball, one skin.
local function wool(x: number, y: number, z: number): number
	local a = math.sin(x * 0.42 + 1.3) * math.sin(y * 0.42 + 0.4) * math.sin(z * 0.42 + 2.1)
	local b = math.cos(x * 0.31 + y * 0.3) * math.cos(y * 0.33 - z * 0.29)
	return 2.1 * math.abs(a) ^ 0.7 + 1.3 * b
end

local HEAD = Skin.field({
	{ 0, 1, 20, 12.4 },
	{ 0, -4.6, 24.4, 8.4 },
	{ -6.4, -4.4, 23, 5.6 },
	{ 6.4, -4.4, 23, 5.6 },
	{ 0, 5, 21, 10.4 },
}, 1.2)

local function sheep(make)
	local Shape = make.Shape
	local body = Shape.ball(2 * R, 14, 2)
	body:Paint(Cube.WOOL):Soft(180)
	body:Warp(function(x, y, z)
		local far = math.sqrt(x * x + y * y + z * z)
		local more = 1 + wool(x, y, z) / far
		return x * more, y * more, z * more
	end)
	body:Paint(function(x, y, z)
		-- Between the lumps the wool is warmer.
		return Shape.Colour.mix(0xF3CDBE, Cube.WOOL, math.clamp((wool(x, y, z) + 1) / 2.6, 0, 1))
	end)
	Cube.lit(body, { deep = 0.5 })
	local more = Shape.new()
	for side = -1, 1, 2 do
		for z = -1, 1, 2 do
			local foot = Shape.ball(Vector3.new(11.6, 10, 12.6), 4):Paint(0x7A4E4A):Soft(180)
			more:Add(foot, side * 11.4, -R - 1.6, z * 10.4 + 1)
		end
	end
	more:Add(Shape.ball(11, 4):Paint(Cube.WOOL):Soft(180), 0, 3, -R - 3.4)
	body:Add(Cube.lit(more, { deep = 0.5 }))
	return Cube.with(make, body)
end

local function sheephead(make)
	local Shape = make.Shape
	local head = Skin.make(Shape, HEAD, { detail = 10, centre = { 0, 0, 21 }, reach = 24, colour = FACE })
	Cube.lit(head, { deep = 0.42 })
	local more = Shape.new()
	-- A fringe of five curls.
	for i = -2, 2 do
		more:Add(
			Shape.ball(8.6 - math.abs(i) * 0.9, 4):Paint(Cube.WOOL):Soft(180),
			i * 4.6,
			13.4 - math.abs(i) * 1.5,
			26.6 - math.abs(i) * 1.7
		)
	end
	for side = -1, 1, 2 do
		-- Ears hang to the sides.
		local ear = Shape.ball(Vector3.new(15, 7.6, 5), 5):Paint(FACE):Soft(180)
		ear:Add(Shape.ball(Vector3.new(10.4, 4.6, 2.2), 4):Paint(FACEDARK):Soft(180), side * 0.6, -0.2, 1.9)
		more:Add(ear:Turn(0, side * 24, side * -24), side * 18.6, 5.4, 17.6)
	end
	head:Add(Cube.lit(more, { deep = 0.5 }))
	return Cube.with(make, head)
end

-- A flat round patch on the face at x, y.
local function patch(
	Shape: any,
	head: any,
	into: any,
	x: number,
	y: number,
	w: number,
	h: number,
	colour: any,
	lift: number,
	turn: number?
)
	local z, nx, ny, nz = head:Front(x, y)
	if not z then
		return
	end
	-- A flat dome, round like a button.
	local one = Shape.lathe({ { 0.5, -0.1 }, { 0.4, 0.32 }, { 0, 0.52 } }, {
		sides = if w > 4 then 26 else 16,
		smooth = 1,
		colour = colour,
		open = true,
	})
		:Outward()
		:Soft(180)
		:Turn(90, 0, 0)
		:Scale(w, h, 1)
	if turn then
		one:Turn(0, 0, turn)
	end
	one:Turn(-math.deg(math.asin(ny)), 0, 0):Turn(0, math.deg(math.atan2(nx, nz)), 0)
	into:Add(one, x + nx * lift, y + ny * lift, z + nz * lift)
end

local function face(joy: boolean)
	return function(make)
		local Shape = make.Shape
		local head = Skin.make(Shape, HEAD, { detail = 9, centre = { 0, 0, 21 }, reach = 24 })
		local out = Shape.new()
		local function line(points: { { number } }, thick: number, colour: any)
			local list = {}
			for i, p in points do
				list[i] = { p[1], p[2], (head:Front(p[1], p[2]) or 30) + 0.14 }
			end
			out:Add(Shape.tube(list, thick, { sides = 6, smooth = 3, colour = colour, cap = "round" }))
		end
		for side = -1, 1, 2 do
			if joy then
				line({
					{ side * 5.2 - 2.3, 3.4 },
					{ side * 5.2 - 1.4, 5.3 },
					{ side * 5.2, 6 },
					{ side * 5.2 + 1.4, 5.3 },
					{ side * 5.2 + 2.3, 3.4 },
				}, 0.62, Cube.INK)
			else
				-- Big and wet, and they look somewhere else.
				patch(Shape, head, out, side * 5.3, 4.2, 6.4, 7.6, 0xFFFFFF, 0.1)
				patch(Shape, head, out, side * 5.3 + 1.1, 3.9, 4.5, 5.8, 0x5A3C8E, 0.45)
				patch(Shape, head, out, side * 5.3 + 1.4, 3.7, 3, 4.2, Cube.INK, 0.72)
				patch(Shape, head, out, side * 5.3 + 0.5, 5.4, 1.5, 1.7, 0xFFFFFF, 1.05)
				patch(Shape, head, out, side * 5.3 + 2.1, 2.4, 0.8, 0.9, 0xFFFFFF, 1.05)
				-- Brows that rise in the middle.
				line({ { side * 2.9, 9.8 }, { side * 5, 9.7 }, { side * 7, 8.7 } }, 0.5, 0xA8604E)
			end
			patch(Shape, head, out, side * 8.4, -2.2, 5.8, 3.8, if joy then 0xFF9A92 else 0xFF6E78, 0.05)
		end
		patch(Shape, head, out, 0, -1, 4, 2.6, 0xE8707A, 0.35)
		patch(Shape, head, out, -0.7, -0.5, 1.2, 0.7, 0xFFC4C0, 0.8)
		if joy then
			patch(Shape, head, out, 0, -6.8, 9, 6.6, 0x7A2042, 0.1)
			patch(Shape, head, out, 0, -8.4, 5.6, 2.9, 0xFF7E8E, 0.45)
			patch(Shape, head, out, 0, -4.4, 6.2, 1.5, 0xFFFFFF, 0.45)
		else
			line({ { -3.4, -5.6 }, { -1.9, -4.9 }, { -0.4, -5.9 }, { 1.3, -5 }, { 3, -5.8 } }, 0.48, Cube.INK)
			-- A drop of sweat.
			patch(Shape, head, out, 10, 9.6, 2.2, 3.4, 0x9ADCF8, 0.5, -14)
		end
		return Cube.with(make, out)
	end
end

local function corner(make)
	local Shape = make.Shape
	local cells = {}
	-- Three walls of foam that meet.
	for x = 0, 3 do
		for y = 0, 3 do
			for z = 0, 3 do
				if (x == 3 or y == 3 or z == 3) and x + y + z > 3 then
					Cube.set(cells, x - 3, y - 3, z - 3, if (x + y + z) % 5 == 0 then 0xFFE9A8 else 0xFFDD88)
				end
			end
		end
	end
	local out = Cube.land(Shape, 3.75, cells):Move(-1.9, -3.75, -1.9)
	-- A strip of tape.
	out:Add(Cube.box(Shape, 0.6, 3.4, 9, 0xF07A6A, 0.1), 0.2, -5, -5)
	out:Add(Cube.box(Shape, 9, 3.4, 0.6, 0xF07A6A, 0.1), -5, -5, 0.2)
	return Cube.with(make, Cube.lit(out))
end

return Far.Recipes({
	["meadow/sheep"] = { landmark = true, make = sheep },
	["meadow/sheep_head"] = { landmark = true, make = sheephead },
	["meadow/sheep_shy"] = face(false),
	["meadow/sheep_joy"] = face(true),
	["meadow/corner"] = corner,
}, {}, { ["meadow/sheep"] = 0.002, ["meadow/sheep_head"] = 0.002 })
