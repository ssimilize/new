--[[
	Breakfast: a pan as wide as a pond, what stands round it and what comes out of it. All front +z (the handle, where everybody stands), the ground
	at 0. Made in the hand of Toon; the other lands dress it in their own stuff ("care/pan@plush").
	Pan: the floor at 7, the rim at 10, the handle from z 33 (high 9.5) to 94 (2.5): shared/Breakfast stands on these numbers.
]]
local Skin = require(game:GetService("ReplicatedStorage").Systems.Hills.Skin)
local Sweet = require(game:GetService("ReplicatedStorage").Systems.Dusk.Sweet)

type Any = any

local RED, CREAM, PLUM, WOOD, DARKWOOD = 0xE94B3C, 0xFFF1D8, 0x4B3565, 0xF0A85A, 0xB5652F
local GOLD, BROWN, CRUST = 0xFFCB62, 0xD9822B, 0xB55A1E
local BERRY, LEAF = 0xF2417A, 0x4FAE4A
local TAU = 2 * math.pi

local function lines(n: number, fn: (number) -> ())
	for i = 0, n - 1 do
		fn(i)
	end
end

local function pan(make: Any): Any
	local Shape = make.Shape
	local out = Shape.lathe({
		{ 0, 2.6 },
		{ 24, 2.8 },
		{ 30.5, 4.6 },
		{ 34, 8 },
		{ 35.6, 9.6 },
		{ 35.4, 10.7 },
		{ 33.6, 10.8 },
		{ 32.4, 9.4 },
		{ 31, 7.4 },
		{ 0, 7 },
	}, { sides = 48, smooth = 1, colour = RED })
	out:Paint(function(x, y, z, _, ny)
		local r = math.sqrt(x * x + z * z)
		if y > 6.6 and r < 32.6 and (ny > 0.2 or r < 31.6) then
			return Shape.Colour.mix(PLUM, 0x7A55A0, math.clamp(r / 31, 0, 1) ^ 3)
		end
		return if y > 9.3 then CREAM else RED
	end)
	-- the handle: a red sleeve, then wood one can run on
	local neck = Shape.box(Vector3.new(27, 5, 14), { colour = RED, round = 2 }):Move(0, 6.4, 39)
	out:Add(neck)
	local wood = Shape.box(Vector3.new(31, 5.4, 52), { colour = WOOD, round = 2.4 })
	wood:Turn(6.6, 0, 0):Move(0, 3.1, 68)
	out:Add(wood)
	local more = Shape.new()
	local function on(x: number, z: number): number
		return 9.5 - 7 * (z - 33) / 61 + 0.25
	end
	-- its grain, a paw burnt into it: here the houses land
	for _, x in { -11, -6.4, 7, 11.4 } do
		local points = {}
		for k = 0, 6 do
			local z = 46 + k * 7
			points[k + 1] = { x + math.sin(k * 1.3 + x) * 0.8, on(x, z), z }
		end
		more:Add(Shape.tube(points, 0.24, { sides = 4, smooth = 1, colour = DARKWOOD }))
	end
	local paw = Shape.new()
	paw:Add(Sweet.disc(Shape, 11, 8.8, CRUST, 20))
	for i, p in { { -6.8, 5.6 }, { -2.5, 8.6 }, { 2.5, 8.6 }, { 6.8, 5.6 } } do
		paw:Add(Sweet.disc(Shape, 4, 5.2, CRUST, 12):Turn(0, 0, (2.5 - i) * 9), p[1], p[2], 0)
	end
	more:Add(paw:Turn(-90 + 6.6, 0, 0):Move(0, on(0, 72) + 0.12, 72))
	-- two rivets
	for side = -1, 1, 2 do
		more:Add(Shape.ball(Vector3.new(3.6, 2, 3.6), 2):Paint(CREAM), side * 8, 9.2, 38)
	end
	return Skin.toon(make, out, 34, 0.42, more)
end

-- One of those it stands on: it glows from below.
local function mushroom(make: Any): Any
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 1.8, 1.6 }, { 1.9, 0 }, { 2.4, -7 }, { 0, -7 } },
		{ sides = 14, smooth = 1, colour = 0xFFF3DC, open = true }
	)
	local cap = Shape.lathe(
		{ { 1.6, 1.5 }, { 4.6, 1.2 }, { 5.2, 2 }, { 4, 3.9 }, { 1.8, 5 }, { 0, 5.2 } },
		{ sides = 18, smooth = 1, colour = 0xFF8A3D }
	)
	cap:Paint(function(_, y)
		return if y < 1.55
			then 0xFFE27A
			else Shape.Colour.mix(0xFF7A35, 0xFFB03E, math.clamp((y - 2) / 3, 0, 1))
	end)
	out:Add(cap)
	local more = Shape.new()
	for i, p in { { 0.9, 4.9 }, { 2.9, 4.15 }, { 3.3, 3.9 }, { 2.7, 4.3 } } do
		local a = i * 1.9
		more:Add(
			Shape.ball(Vector3.new(1.5, 0.6, 1.5), 1):Paint(0xFFF7D6),
			math.cos(a) * p[1],
			p[2],
			math.sin(a) * p[1]
		)
	end
	local pieces = Skin.toon(make, out, 6, 0.14, more)
	table.insert(
		pieces,
		make.Craft.piece(
			Shape.ball(Vector3.new(7, 0.8, 7), 2):Paint(0xFFC23A):Move(0, 1.1, 0),
			"Neon",
			{ light = true }
		)
	)
	return pieces
end

local function cake(Shape: Any, radius: number, high: number, seed: number, rough: boolean?): Any
	local out = Shape.lathe({
		{ 0, 0 },
		{ radius * 0.93, 0 },
		{ radius * 0.985, high * 0.24 },
		{ radius, high * 0.5 },
		{ radius * 0.985, high * 0.76 },
		{ radius * 0.93, high },
		{ radius * 0.6, high * 1.04 },
		{ 0, high * 1.02 },
	}, {
		sides = if rough then 26 else 40,
		smooth = 1,
		colour = GOLD,
		wave = function(a)
			return 1 + 0.018 * math.sin(a * 3 + seed) + 0.012 * math.sin(a * 7 + seed * 2)
		end,
	})
	if not rough then
		out:Fine(radius * 0.2)
	end
	out:Paint(function(x, y, z)
		local r = math.sqrt(x * x + z * z) / radius
		if y > high * 0.2 and y < high * 0.8 and r > 0.9 then
			return 0xFFE7A6 -- the pale girdle
		end
		local cloud = math.noise(x / radius * 2.2, z / radius * 2.2, seed) * 0.7
		return Shape.Colour.mix(BROWN, GOLD, math.clamp((r - 0.72 + cloud * 0.4) * 5, 0, 1) * 0.75)
	end)
	return out
end

-- Burnt into its lower side, so that nobody knows it before it turns: a laugh, or the paw of whoever waits for it.
local function pancake(face: string): any
	return function(make: Any): Any
		local Shape = make.Shape
		local out = cake(Shape, 30, 5, #face)
		local mask, dark = Shape.new(), 0x7A3512
		if face == "smile" then
			for side = -1, 1, 2 do
				mask:Add(Sweet.disc(Shape, 6.4, 9.6, dark, 20), side * 9, 6, 0)
				mask:Add(Sweet.disc(Shape, 2.2, 3, 0xFFD98C, 10), side * 9 + 1.2, 8, 0.12)
				mask:Add(Sweet.disc(Shape, 7, 4.4, 0xE8693A, 16), side * 17.5, -2.4, 0)
			end
			mask:Add(Sweet.bowl(Shape, 19, 11.5, dark, 24), 0, -3, 0)
			mask:Add(Sweet.disc(Shape, 9, 4.6, 0xF07A52, 16), 0, -10.6, 0.12)
		else
			mask:Add(Sweet.disc(Shape, 21, 17, dark, 28), 0, -5.5, 0)
			for i, p in { { -13.5, 5.4 }, { -5, 11.6 }, { 5, 11.6 }, { 13.5, 5.4 } } do
				mask:Add(Sweet.disc(Shape, 7, 9, dark, 18):Turn(0, 0, (2.5 - i) * 12), p[1], p[2], 0)
			end
		end
		-- below: looks down; its up is +z once it has turned over sideways
		local more = Shape.new()
		more:Add(mask:Turn(90, 0, 0):Move(0, -0.16, 0))
		return Skin.toon(make, out, 30, 0.34, more)
	end
end

local function dough(make: Any): Any
	local Shape = make.Shape
	local out = Shape.lathe({ { 0, 2.1 }, { 22, 2.2 }, { 28.4, 2 }, { 30.2, 0.9 }, { 30, 0 } }, {
		sides = 36,
		smooth = 1,
		colour = 0xFFE59A,
		open = true,
		wave = function(a)
			return 1 + 0.03 * math.sin(a * 4) + 0.025 * math.sin(a * 7 + 1)
		end,
	})
	out:Fine(6)
	out:Paint(function(x, _, z)
		local r = math.sqrt(x * x + z * z)
		-- stirred: a spiral of darker dough
		local a = math.atan2(z, x)
		local swirl = math.sin(a + r * 0.32)
		return Shape.Colour.mix(0xFFEDB0, 0xFFD676, math.clamp(swirl * 1.6, 0, 1) * 0.8)
	end)
	local more = Shape.new()
	lines(16, function(i)
		local a, r = i * 2.4, 5 + 21 * math.sqrt((i + 0.5) / 16)
		local wide = 1.6 + (i % 3) * 0.8
		if i % 4 == 3 then
			more:Add(
				Shape.ball(Vector3.new(4, 2.6, 4), 2):Paint(BERRY),
				math.cos(a) * r,
				2.4,
				math.sin(a) * r
			)
		else
			more:Add(
				Shape.ball(Vector3.new(wide * 1.6, 0.9, wide * 1.6), 1):Paint(0xFFF6D2),
				math.cos(a) * r,
				2.2,
				math.sin(a) * r
			)
		end
	end)
	return Skin.toon(make, out, 28, 0.26, more)
end

-- What is left for whoever comes later, and what it dreams of: three of them, butter, syrup, a berry.
local function stack(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	for i, p in { { 14, 0, 0, 0 }, { 13.2, 3.6, 0.6, -0.5 }, { 12.4, 7.2, -0.5, 0.4 } } do
		out:Add(cake(Shape, p[1], 3.8, i * 3, true):Turn(0, i * 70, 0), p[3], p[2], p[4])
	end
	local top = 11.2
	local syrup = Shape.lathe(
		{ { 0, top + 0.9 }, { 8, top + 0.9 }, { 11, top + 0.5 }, { 11.4, top - 0.4 } },
		{
			sides = 36,
			smooth = 1,
			colour = 0xA8481A,
			open = true,
			wave = function(a)
				return 0.86 + 0.17 * math.sin(a * 5) * math.sin(a * 2 + 1)
			end,
		}
	)
	out:Add(syrup)
	for _, d in { { 0.5, 7 }, { 1.7, 4.4 }, { 2.7, 8 }, { 4.1, 5 }, { 5.4, 6.6 } } do
		local a, long = d[1], d[2]
		local x, z = math.sin(a), math.cos(a)
		out:Add(Shape.tube({
			{ x * 9, top + 0.4, z * 9 },
			{ x * 12.7, top, z * 12.7 },
			{ x * 13.8, top - long * 0.5, z * 13.8 },
			{ x * 14.3, top - long, z * 14.3 },
		}, function(t)
			return 1 + 0.9 * t
		end, { sides = 8, flat = 0.55, smooth = 2, colour = 0xA8481A }))
	end
	out:Add(
		Shape.box(Vector3.new(7, 2.6, 7), { colour = 0xFFF08A, round = 0.8 })
			:Turn(4, 24, -3)
			:Move(-1, top + 2, 0.6)
	)
	out:Add(Shape.ball(Vector3.new(5, 5, 5), 3):Paint(BERRY), 1.4, top + 5.2, 0.8)
	local more = Shape.new()
	more:Add(Shape.ball(Vector3.new(1.3, 1, 0.5), 1):Paint(0xFFD3E2), 0.4, top + 6.6, 2.7)
	for i = 0, 4 do
		more:Add(
			Shape.ball(Vector3.new(2.6, 0.5, 1.2), 1):Paint(LEAF):Turn(0, i * 72, 0),
			1.4 + math.cos(-i * 1.257) * 1.2,
			top + 7.7,
			0.8 + math.sin(-i * 1.257) * 1.2
		)
	end
	return Skin.toon(make, out, 14, 0.24, more)
end

-- Two eyes, a laugh, a blush. upright: on a slope the eyes would look angry.
local function face(Shape: Any, out: Any, body: Any, o: Any)
	local function on(thing: Any, x: number, y: number, lift: number)
		if o.upright then
			out:Add(thing, x, y, (body:Front(x, y - o.size * 0.5) or 0) + lift)
		else
			Sweet.on(body, thing, x, y, out, lift)
		end
	end
	local size = o.size
	for side = -1, 1, 2 do
		local x = side * o.apart
		on(Sweet.disc(Shape, size, size * 1.25, 0x4A2230, 16), x, o.y, 0.1)
		on(Sweet.disc(Shape, size * 0.36, size * 0.42, 0xFFFFFF, 8), x + size * 0.16, o.y + size * 0.3, 0.2)
		on(
			Sweet.disc(Shape, size * 1.3, size * 0.8, 0xFF8C96, 14),
			x + side * size * 1.15,
			o.y - size * 0.8,
			0.1
		)
	end
	on(Sweet.bowl(Shape, size * 1.3, size * 0.85, 0x7A1E38, 14), 0, o.y - size * 0.45, 0.14)
end

local function egg(make: Any): Any
	local Shape = make.Shape
	local rows = {}
	for i = 0, 12 do
		local t = i / 12 * math.pi
		local y = -math.cos(t)
		rows[i + 1] = { math.sin(t) * 7.6 * (1 - 0.13 * y), y * 9.2 }
	end
	local out = Shape.lathe(rows, { sides = 30, smooth = 1, colour = 0xFFF4E0 })
	local plain = out:Clone()
	local more = Shape.new()
	for _, p in
		{
			{ 0.6, 5, 3.6, 0x63C6E8 },
			{ 1.25, -0.4, 4.6, 0xFFB94F },
			{ 0.75, -5.2, 3.4, 0xF27BA6 },
			{ 1.9, 4.4, 4, 0xF27BA6 },
			{ 2.4, -2.6, 4.6, 0x63C6E8 },
			{ 3.1, 3, 4.8, 0xFFB94F },
			{ 3.7, -4, 4, 0xF27BA6 },
			{ 4.2, 2.6, 4.4, 0x63C6E8 },
			{ 5, -1.6, 4.6, 0xFFB94F },
			{ 5.6, 4.8, 3.4, 0xF27BA6 },
		}
	do
		local spot, turned =
			Sweet.disc(Shape, p[3], p[3] * 1.1, p[4], 16), plain:Clone():Turn(0, -math.deg(p[1]), 0)
		local flat = Shape.new()
		Sweet.on(turned, spot, 0, p[2], flat, 0.08)
		more:Add(flat:Turn(0, math.deg(p[1]), 0))
	end
	face(Shape, more, plain, { size = 2.1, apart = 2.9, y = 0.8 })
	return Skin.toon(make, out, 9, 0.2, more)
end

local function yolk(make: Any): Any
	local Shape = make.Shape
	local out = Shape.ball(Vector3.new(13, 9, 13), 4):Paint(0xFFA91F):Move(0, 3.4, 0)
	out:Flat(0)
	local white = Shape.lathe({ { 0, 1.7 }, { 10, 1.5 }, { 13, 0.8 }, { 13, 0 } }, {
		sides = 30,
		smooth = 1,
		colour = 0xFFFDF4,
		open = true,
		wave = function(a)
			return 1 + 0.12 * math.sin(a * 3) + 0.07 * math.sin(a * 5 + 1)
		end,
	})
	local body = out:Clone()
	out:Add(white)
	local more = Shape.new()
	face(Shape, more, body, { size = 1.9, apart = 2.5, y = 4 })
	return Skin.toon(make, out, 10, 0.2, more)
end

-- Of flour, on its side: the roof one jumps on.
local function sack(make: Any): Any
	local Shape = make.Shape
	local out = Shape.lathe({
		{ 0, 0 },
		{ 14, 0 },
		{ 16.8, 2.6 },
		{ 17.4, 6.6 },
		{ 16, 11 },
		{ 11, 14.2 },
		{ 5, 15 },
		{ 0, 15 },
	}, {
		sides = 20,
		smooth = 1,
		colour = 0xF7E3BE,
		wave = function(a)
			return 1 + 0.03 * math.cos(a * 4) + 0.012 * math.sin(a * 9)
		end,
	})
	out:Paint(function(_, y)
		return Shape.Colour.mix(0xEBCB98, 0xFBEBCB, math.clamp(y / 9, 0, 1))
	end)
	local body = out:Clone()
	-- four corners tied like ears
	for i = 0, 3 do
		local a = math.pi / 4 + i * math.pi / 2
		local x, z = math.sin(a), math.cos(a)
		out:Add(Shape.ball(Vector3.new(5, 6.4, 5), 2):Paint(0xF9E7C6), x * 16.4, 12.4, z * 16.4)
		out:Add(Shape.ball(Vector3.new(3.8, 1.8, 3.8), 1):Paint(0xE8584A), x * 15.4, 10.4, z * 15.4)
	end
	local more = Shape.new()
	face(Shape, more, body, { size = 3.2, apart = 4.6, y = 8.4, upright = true })
	for _, row in { { 2.5, 0.75 }, { 4, 0.36 } } do
		local ring = {}
		for i = 0, 18 do
			local a = i / 18 * TAU
			local wide = 1 + 0.03 * math.cos(a * 4)
			local r = (if row[1] < 3 then 16.75 else 17.15) * wide
			ring[i + 1] = { math.cos(a) * r, row[1], math.sin(a) * r }
		end
		more:Add(Shape.tube(ring, row[2], { sides = 3, colour = 0xE8584A }))
	end
	-- a dusting of flour on its roof
	more:Add(Shape.lathe({ { 0, 15.4 }, { 6, 15.3 }, { 9.4, 14.6 } }, {
		sides = 14,
		colour = 0xFFFFFF,
		open = true,
		wave = function(a)
			return 1 + 0.16 * math.sin(a * 5)
		end,
	}))
	return Skin.toon(make, out, 15, 0.26, more)
end

local function fruit(Shape: Any, size: number, sides: number?): Any
	local k = size / 4
	return Shape.lathe({
		{ 0, 0 },
		{ 0.75 * k, 0.15 * k },
		{ 1.75 * k, 1.5 * k },
		{ 2.1 * k, 2.8 * k },
		{ 1.5 * k, 3.6 * k },
		{ 0, 3.7 * k },
	}, { sides = sides or 14, smooth = 1, colour = BERRY })
end

local function crown(Shape: Any, k: number): Any
	local out = Shape.new()
	for i = 0, 4 do
		local a = i * TAU / 5
		local leaf = Shape.ball(Vector3.new(2.4, 0.5, 1.2), 1):Paint(LEAF):Move(1.1, 0, 0):Turn(0, 0, 6)
		out:Add(leaf:Turn(0, -math.deg(a), 0))
	end
	out:Add(
		Shape.tube(
			{ { 0, 0, 0 }, { 0.1, 0.8, 0 }, { 0.5, 1.4, 0 } },
			0.24,
			{ sides = 5, smooth = 1, colour = LEAF }
		)
	)
	return out:Scale(k, k, k)
end

local function berry(make: Any): Any
	local Shape = make.Shape
	local out = fruit(Shape, 4)
	local body = out:Clone()
	out:Add(crown(Shape, 1), 0, 3.75, 0)
	local more = Shape.new()
	for i = 0, 8 do
		local a = 0.9 + i * TAU / 9 * 0.82
		local turned, flat = body:Clone():Turn(0, -math.deg(a), 0), Shape.new()
		Sweet.on(turned, Sweet.disc(Shape, 0.26, 0.4, 0xFFE08A, 6), 0, 1.2 + (i % 3) * 0.75, flat, 0.05)
		more:Add(flat:Turn(0, math.deg(a), 0))
	end
	face(Shape, more, body, { size = 0.72, apart = 0.78, y = 2.3 })
	return Skin.toon(make, out, 4, 0.1, more)
end

local function bush(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	local function clump(x: number, y: number, z: number, r: number)
		out:Add(Shape.ball(Vector3.new(r * 2, r * 1.8, r * 2), 2):Paint(LEAF), x, y, z)
	end
	for i = 0, 6 do
		local a = i * TAU / 7
		clump(math.sin(a) * 5.6, 3 + (i % 2) * 0.8, math.cos(a) * 5.6, 3.7 + (i % 3) * 0.3)
	end
	for i = 0, 3 do
		local a = i * TAU / 4 + 0.5
		clump(math.sin(a) * 2.8, 7.2 + (i % 2) * 0.7, math.cos(a) * 2.8, 3.4)
	end
	clump(0, 9.4, 0, 2.8)
	out:Paint(function(_, y)
		return Shape.Colour.mix(0x2C8A50, 0x8AD653, math.clamp(y / 11, 0, 1))
	end)
	out:Flat(0)
	for i, a in { 0.1, 0.95, 1.9, 2.8, 3.7, 4.6, 5.5 } do
		local y, far = 2.2 + (i % 3) * 2.3, 8.6 - (i % 3) * 1.7
		local one = fruit(Shape, 3.1, 8):Add(crown(Shape, 0.72), 0, 2.9, 0)
		out:Add(one:Turn(16, 0, 0):Turn(0, math.deg(a), 0), math.sin(a) * far, y, math.cos(a) * far)
	end
	out:Add(fruit(Shape, 4, 10):Add(crown(Shape, 1), 0, 3.7, 0):Turn(0, 0, 12), 0.4, 11, 0.3)
	return Skin.toon(make, out, 10, 0.22)
end

-- Wide open, for one bite; laid on the giant where its own mouth is. 20 wide, its upper lip at 0.
local function mouth(make: Any): Any
	local out = make.Craft.Faces.mouth(20, { kind = "laugh", tall = 17, teeth = 2, tongue = 0xF2707C })
	return { make.Craft.piece(out, "SmoothPlastic") }
end

-- A lick: 10 wide and 26 long, its root at 0, towards +z, its tip bent up.
local function tongue(make: Any): Any
	local Shape = make.Shape
	local out = Shape.tube(
		{ { 0, 0, -3 }, { 0, -1.4, 6 }, { 0, 0.6, 14 }, { 0, 6, 20 }, { 0, 12, 23 } },
		function(t)
			return 5 * math.min(1, 0.72 + t * 0.5) * (if t > 0.86 then 1 - (t - 0.86) * 2.4 else 1)
		end,
		{ sides = 14, smooth = 3, colour = 0xF2707C }
	)
	out:Scale(1, 0.45, 1)
	local more = Shape.new()
	more:Add(
		Shape.tube(
			{ { 0, 2.1, -2 }, { 0, 1.7, 6 }, { 0, 2.7, 13 }, { 0, 4.6, 18 } },
			0.42,
			{ sides = 5, smooth = 2, colour = 0xC94862 }
		)
	)
	return Skin.toon(make, out, 12, 0.24, more)
end

return {
	["care/mouth"] = mouth,
	["care/tongue"] = tongue,
	["care/pan"] = { landmark = true, make = pan },
	["care/mushroom"] = mushroom,
	["care/pancake_smile"] = { landmark = true, make = pancake("smile") },
	["care/pancake_paw"] = { landmark = true, make = pancake("paw") },
	["care/dough"] = dough,
	["care/stack"] = { landmark = true, make = stack },
	["care/egg"] = egg,
	["care/yolk"] = yolk,
	["care/sack"] = sack,
	["care/berry"] = berry,
	["care/bush"] = { landmark = true, make = bush },
}
