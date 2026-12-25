--[[
	Bath: the tub, what sticks in the fur and what grows on it, and what a giant has lost under it. Front +z, the ground at 0.
	Tub: the floor at 4, the water at 7.4, the rim at 9 and r 28 to 32: shared/Bath stands on these numbers. mud and foam lie on y = 0, 24 wide.
]]
local Skin = require(game:GetService("ReplicatedStorage").Systems.Hills.Skin)
local Sweet = require(game:GetService("ReplicatedStorage").Systems.Dusk.Sweet)

type Any = any

local BLUE, DEEPBLUE, CREAM, GOLD = 0x4FB6E8, 0x2F86C9, 0xFFF6E2, 0xFFCB4A
local MUD, WET = 0x8A5530, 0x6B3D22
local TAU = 2 * math.pi

local function eyes(Shape: Any, out: Any, body: Any, size: number, apart: number, y: number)
	for side = -1, 1, 2 do
		Sweet.on(body, Sweet.disc(Shape, size, size * 1.25, 0x4A2230, 14), side * apart, y, out, 0.08)
		Sweet.on(
			body,
			Sweet.disc(Shape, size * 0.36, size * 0.42, 0xFFFFFF, 8),
			side * apart + size * 0.16,
			y + size * 0.3,
			out,
			0.16
		)
		Sweet.on(
			body,
			Sweet.disc(Shape, size * 1.2, size * 0.7, 0xFF8C96, 10),
			side * (apart + size * 1.2),
			y - size * 0.9,
			out,
			0.08
		)
	end
end

local function tub(make: Any): Any
	local Shape = make.Shape
	local out = Shape.lathe({
		{ 0, 1.6 },
		{ 25, 1.6 },
		{ 29, 3.4 },
		{ 31, 7.2 },
		{ 32.4, 8.6 },
		{ 32, 9.8 },
		{ 29.4, 9.8 },
		{ 28.2, 8.6 },
		{ 27, 4.4 },
		{ 0, 4 },
	}, { sides = 44, smooth = 1, colour = BLUE })
	out:Paint(function(x, y, z, _, ny)
		local r = math.sqrt(x * x + z * z)
		if y > 8.2 then
			return CREAM
		elseif r < 28 and y > 3.8 then
			return 0xBFEAFB
		end
		-- a scalloped band round its belly
		local a = math.atan2(z, x)
		return if y > 5.2 + 0.9 * math.abs(math.sin(a * 9)) and ny < 0.8 then DEEPBLUE else BLUE
	end)
	-- four lion paws of gold
	for i = 0, 3 do
		local a = math.pi / 4 + i * TAU / 4
		out:Add(Shape.ball(Vector3.new(8, 6, 8), 2):Paint(GOLD), math.cos(a) * 27, 1.2, math.sin(a) * 27)
		for k = -1, 1 do
			local b = a + k * 0.09
			out:Add(Shape.ball(3.4, 1):Paint(GOLD), math.cos(b) * 30.6, 0.4, math.sin(b) * 30.6)
		end
	end
	local pieces = Skin.toon(make, out, 34, 0.42)
	-- the water, with what swims on it
	local water = Shape.lathe(
		{ { 0, 7.4 }, { 27.8, 7.4 }, { 27.8, 7 } },
		{ sides = 36, colour = 0x6FD6F2, open = true }
	)
	table.insert(
		pieces,
		make.Craft.piece(water, "SmoothPlastic", { transparency = 0.22, reflectance = 0.1, tile = false })
	)
	local float = Shape.new()
	for i = 0, 10 do
		local a, r = i * 2.4, 12 + 13 * ((i * 7) % 11) / 11
		local s = 3.4 + i % 3 * 1.6
		float:Add(
			Shape.ball(Vector3.new(s, s * 0.7, s), 2):Paint(0xFFFFFF),
			math.cos(a) * r,
			7.8,
			math.sin(a) * r
		)
		float:Add(
			Shape.ball(s * 0.6, 1):Paint(0xF0FBFF),
			math.cos(a) * r + s * 0.4,
			8.1,
			math.sin(a) * r + 0.6
		)
	end
	table.insert(pieces, make.Craft.piece(float, "SmoothPlastic", { tile = false }))
	return pieces
end

-- A splash that dried: a dome so flat that it lies on any back, with drops flown off it.
local function mud(make: Any): Any
	local Shape = make.Shape
	local out = Shape.lathe({ { 0, 1.9 }, { 5, 1.8 }, { 9, 1.3 }, { 11, 0.2 }, { 11.2, -2 } }, {
		sides = 26,
		smooth = 1,
		colour = MUD,
		open = true,
		wave = function(a)
			return 0.93 + 0.08 * math.sin(a * 5 + 1) + 0.05 * math.sin(a * 3)
		end,
	})
	for i = 0, 3 do
		local a = i * 1.63 + 0.4
		local r = 11.6 + i % 2 * 1.8
		out:Add(
			Shape.ball(Vector3.new(3.2 - i % 3 * 0.6, 2, 3), 2):Paint(MUD),
			math.cos(a) * r,
			0,
			math.sin(a) * r
		)
	end
	local more = Shape.new()
	for i, p in { { -3, 2, 3 }, { 3.4, -1, 3.6 }, { -1, -4.4, 2.6 }, { 4.6, 4.4, 2 } } do
		more:Add(
			Shape.ball(Vector3.new(p[3] * 1.5, 0.8, p[3]), 2):Paint(if i == 1 then 0xA56C40 else WET),
			p[1],
			1.8,
			p[2]
		)
	end
	return Skin.toon(make, out, 14, 0.3, more)
end

local function foam(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	out:Add(Shape.ball(Vector3.new(21, 7, 21), 2):Paint(0xFFFFFF), 0, 0.4, 0)
	for i = 0, 8 do
		local a, r = i * 2.4, 9.6 * math.sqrt((i + 0.4) / 9)
		local s = 9.4 - r * 0.36 + (i % 3) * 0.9
		out:Add(Shape.ball(s, 2):Paint(0xFFFFFF), math.cos(a) * r, 3.2 - r * 0.22, math.sin(a) * r)
	end
	out:Paint(function(_, y)
		return Shape.Colour.mix(0xBFE6FB, 0xFFFFFF, math.clamp((y + 0.6) / 4.4, 0, 1))
	end)
	local more = Shape.new()
	for _, p in { { -5, 5.6, 4, 2.4 }, { 6, 4.6, 5, 3 }, { 1, 7.8, -2, 2 } } do
		more:Add(Shape.ball(p[4], 2):Paint(0xCFF3FF), p[1], p[2], p[3])
		more:Add(
			Shape.ball(p[4] * 0.36, 1):Paint(0xFFFFFF),
			p[1] - p[4] * 0.2,
			p[2] + p[4] * 0.3,
			p[3] + p[4] * 0.32
		)
	end
	-- there may be fourteen of them: no ink, that would be as many triangles again
	return { make.Craft.piece(out:Add(more), "SmoothPlastic", { tile = false }) }
end

-- One paw print of mud on the meadow, 16 wide, its toes at +z.
local function track(make: Any): Any
	local Shape = make.Shape
	local out = Shape.ball(Vector3.new(12, 1.2, 10), 2):Paint(MUD)
	for i, p in { { -6, 5 }, { -2.2, 8 }, { 2.2, 8 }, { 6, 5 } } do
		out:Add(Shape.ball(Vector3.new(4, 1.1, 5), 2):Paint(MUD):Turn(0, (i - 2.5) * 12, 0), p[1], 0, p[2])
	end
	return { make.Craft.piece(out, "SmoothPlastic", { tile = false }) }
end

-- As large as a sparrow, round, and a nuisance.
local function fly(make: Any): Any
	local Shape = make.Shape
	local out = Shape.ball(Vector3.new(3.4, 3, 4), 2):Paint(0x4B4F7A)
	out:Add(Shape.ball(Vector3.new(2.6, 2.4, 2.2), 2):Paint(0x5B6094), 0, 0.3, 2.2)
	local more = Shape.new()
	for side = -1, 1, 2 do
		more:Add(Shape.ball(Vector3.new(1.5, 1.7, 1), 2):Paint(0xFFFFFF), side * 0.75, 0.8, 3)
		more:Add(Shape.ball(Vector3.new(0.7, 0.8, 0.5), 1):Paint(0x2A2140), side * 0.65, 0.8, 3.5)
		more:Add(
			Shape.ball(Vector3.new(4.4, 0.24, 2.2), 1):Paint(0xDDF4FF):Turn(0, side * 18, side * 28),
			side * 2.6,
			1.9,
			-0.6
		)
	end
	return Skin.toon(make, out, 5, 0.12, more)
end

-- Water that flies: a drop with a light in it.
local function drop(make: Any): Any
	local Shape = make.Shape
	local out = Shape.ball(Vector3.new(5, 5, 5), 2):Paint(0x5CCBF2)
	out:Add(Shape.ball(Vector3.new(3, 3, 3), 1):Paint(0x9AE4FF), 2.6, -1.4, 0.6)
	out:Add(Shape.ball(Vector3.new(1.6, 1.8, 1), 1):Paint(0xFFFFFF), -0.9, 1.2, 2.1)
	return { make.Craft.piece(out, "SmoothPlastic", { tile = false }) }
end

local function butterfly(make: Any): Any
	local Shape = make.Shape
	local out = Shape.ball(Vector3.new(0.9, 0.9, 4), 2):Paint(0x5A3A6B)
	for side = -1, 1, 2 do
		out:Add(
			Shape.ball(Vector3.new(4.2, 0.4, 4), 2):Paint(0xFFC23A):Turn(0, side * 24, side * 30),
			side * 2.3,
			1.2,
			1
		)
		out:Add(
			Shape.ball(Vector3.new(3, 0.4, 3), 2):Paint(0xF56FA1):Turn(0, side * -20, side * 24),
			side * 1.8,
			0.8,
			-1.4
		)
	end
	return Skin.toon(make, out, 5, 0.12)
end

-- What it had lost, and is glad to have again.
local function hat(make: Any): Any
	local Shape = make.Shape
	local out = Shape.lathe({
		{ 0, 0 },
		{ 13, 0 },
		{ 14, 0.9 },
		{ 13, 1.8 },
		{ 7.4, 2 },
		{ 7, 6 },
		{ 5.8, 8.6 },
		{ 0, 9.4 },
	}, { sides = 30, smooth = 1, colour = 0xFFD978 })
	out:Add(
		Shape.lathe(
			{ { 0, 4.5 }, { 7.3, 4.5 }, { 7.6, 4 }, { 7.8, 2.4 }, { 7.6, 1.9 }, { 0, 1.9 } },
			{ sides = 30, smooth = 1, colour = 0xE94B5C }
		)
	)
	out:Add(Shape.ball(Vector3.new(4, 4, 1.8), 2):Paint(0xFFFFFF), 4, 3.4, 7)
	out:Add(Shape.ball(Vector3.new(1.8, 1.8, 1.4), 1):Paint(0xFFB02E), 4, 3.4, 7.9)
	return Skin.toon(make, out, 14, 0.26)
end

local function duck(make: Any): Any
	local Shape = make.Shape
	local YELLOW = 0xFFD53A
	local out = Shape.ball(Vector3.new(11, 8, 13), 3):Paint(YELLOW):Move(0, 4, 0)
	local head = Shape.ball(8, 3):Paint(YELLOW):Move(0, 10.4, 3.4)
	out:Add(head)
	out:Add(Shape.ball(Vector3.new(5, 4, 5), 2):Paint(YELLOW):Turn(-35, 0, 0), 0, 6.4, -6)
	for side = -1, 1, 2 do
		out:Add(
			Shape.ball(Vector3.new(2, 4.4, 7), 2):Paint(0xFFC21F):Turn(-14, 0, side * 8),
			side * 5.3,
			5,
			-0.6
		)
	end
	local more = Shape.new()
	more:Add(Shape.ball(Vector3.new(4.6, 1.7, 3.6), 2):Paint(0xFF8A2A), 0, 9.7, 7.6)
	eyes(Shape, more, head, 1.5, 1.9, 11.6)
	return Skin.toon(make, out, 10, 0.2, more)
end

local function spoon(make: Any): Any
	local Shape = make.Shape
	local out = Shape.tube({ { 0, 0, 0 }, { 0.4, 7, 0 }, { 0, 14, 0 } }, function(t)
		return 1.5 - 0.5 * t
	end, { sides = 10, smooth = 1, colour = 0xF0A85A })
	out:Add(Shape.ball(Vector3.new(7.4, 9.4, 3.4), 3):Paint(0xF0A85A), 0, 17, 0)
	local more = Shape.new()
	more:Add(Sweet.disc(Shape, 5.2, 7, 0xB5652F, 18), 0, 17.2, 1.72)
	return Skin.toon(make, out, 12, 0.22, more)
end

-- Has lived in its fur since spring, and did not know it was being washed.
local function stowaway(make: Any): Any
	local Shape = make.Shape
	local PINK = 0xF7A9C4
	local out = Shape.ball(Vector3.new(9, 8.4, 8), 3):Paint(PINK):Move(0, 4.2, 0)
	local plain = out:Clone()
	for side = -1, 1, 2 do
		out:Add(Shape.ball(Vector3.new(5, 5, 1.8), 2):Paint(PINK), side * 4.2, 8.6, -0.6)
		out:Add(Shape.ball(Vector3.new(2.6, 1.6, 3.4), 2):Paint(PINK), side * 2.2, 0.6, 2.4)
	end
	-- a bathing cap with dots
	out:Add(
		Shape.lathe(
			{ { 0, 9.8 }, { 4, 8.6 }, { 4.9, 6.6 }, { 4.8, 6 } },
			{ sides = 20, smooth = 1, colour = 0x63C6E8, open = true }
		)
	)
	local more = Shape.new()
	eyes(Shape, more, plain, 1.5, 1.9, 4.6)
	for side = -1, 1, 2 do
		more:Add(Shape.ball(Vector3.new(3, 3, 0.8), 2):Paint(0xFFD3E0), side * 4.2, 8.6, 0.3)
	end
	more:Add(Shape.ball(Vector3.new(1, 0.8, 0.8), 1):Paint(0xE8508A), 0, 3.6, 4)
	for i = 0, 5 do
		local a = i * TAU / 6
		more:Add(Shape.ball(1, 1):Paint(0xFFFFFF), math.cos(a) * 4.1, 7.9, math.sin(a) * 4.1)
	end
	return Skin.toon(make, out, 8, 0.18, more)
end

return {
	["care/tub"] = { landmark = true, make = tub },
	["care/mud"] = mud,
	["care/foam"] = foam,
	["care/track"] = track,
	["care/fly"] = fly,
	["care/drop"] = drop,
	["care/butterfly"] = butterfly,
	["care/hat"] = hat,
	["care/duck"] = duck,
	["care/spoon"] = spoon,
	["care/stowaway"] = stowaway,
}
