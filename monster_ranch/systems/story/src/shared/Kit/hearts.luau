--[[
	The hearts of the Plush Hills and of the Jelly Lagoon, as one sees them from everywhere (client/Bloom, places in Config.BEDS): the same
	ten colours as on the dog in Toon.

	  plush/bed_1 .. plush/bed_10     a heart that is a cushion, 24 high, on a heap of pompoms; the tenth is sewn of nine patches, 34 high.
	                                  Origin on the ground, front +z
	  plush/bed_bud                   the same one before somebody has filled it: flat, pale, fast asleep
	  jelly/bed_1 .. jelly/bed_10     a heart of jelly with a light in it, 20 high, in a ring of cake that swims. Origin = the water
	  jelly/bed_bud                   a small dark one that sleeps in its ring
	  plush/bed_silver, jelly/bed_silver     seven silver stars in a ring 36 wide, see beds.luau
]]
local replicated = game:GetService("ReplicatedStorage")
local Goo = require(replicated.Systems.WorldJelly.Goo)
local Plush = require(replicated.Systems.WorldPlush.Plush)

local HUES = { 0xFF4A5C, 0xFF8328, 0xFFC21F, 0xFFF0F6, 0xFF6DB4, 0xD65BFF, 0x8757F2, 0x4A84FF, 0x35CDF2 }
local sin, cos, pi = math.sin, math.cos, math.pi

-- A puffed heart, its point down, front +z.
local function heart(Shape: any, high: number, thick: number, puff: number, colour: any): any
	return Shape.slab(
		Shape.Outline.heart(high, 26),
		thick,
		{ round = thick * 0.3, steps = 1, puff = puff, rings = 2, colour = colour }
	)
end

local function heap(Shape: any, out: any, hue: number, wide: number)
	for i = 0, 6 do
		local a = i / 7 * 2 * pi
		local size = 5.4 + 1.8 * sin(i * 2.3)
		out:Add(
			Plush.pompom(
				Shape,
				size,
				if i % 3 == 0
					then hue
					elseif i % 3 == 1 then 0xFFFFFF
					else Shape.Colour.mix(hue, 0xFFFFFF, 0.55),
				i,
				2
			),
			cos(a) * wide,
			size * 0.32,
			sin(a) * wide * 0.8
		)
	end
end

local recipes: { [string]: any } = {}

local function cushion(n: number, hue: number, high: number): (any) -> any
	return function(make)
		local Shape = make.Shape
		local body = heart(Shape, high, 4, high * 0.19, hue)
		if n == 10 then -- all the colours of the others, three by three
			body:Paint(function(x, y)
				local column = math.clamp(math.floor(x / (high * 0.32) + 1.5), 0, 2)
				local line = math.clamp(math.floor(y / (high * 0.3) + 1.5), 0, 2)
				return HUES[line * 3 + column + 1]
			end)
		end
		local face = Plush.face(Shape, body, 0, high * 0.1, high * 0.17, {
			mouth = if n % 3 == 0 then "laugh" else "smile",
			apart = 0.95,
			cheeks = if n == 1 or n == 5 then 0xFFC2D6 else nil,
		})
		local up = CFrame.new(0, high * 0.56, 0) * CFrame.Angles(math.rad(-9), 0, math.rad(6 * sin(n * 2.1)))
		local out = Shape.new()
		out:Add(body, up)
		heap(Shape, out, hue, high * 0.36)
		return Plush.done(make, out, Shape.new():Add(face, up), { seams = {} })
	end
end

local function lamp(n: number, hue: number, high: number): (any) -> any
	return function(make)
		local Shape = make.Shape
		local body = heart(Shape, high, 5, high * 0.17, hue)
		if n == 10 then
			body:Paint(function(_, y)
				return HUES[math.clamp(math.floor((0.55 - y / high) * 9) + 1, 1, 9)]
			end)
		end
		local solid = Shape.new()
		Goo.look(body, solid, Shape, {
			y = high * 0.1,
			apart = high * 0.17,
			size = high * 0.13,
			mood = if n % 3 == 0 then "laugh" else "smile",
			white = true,
			low = high * 0.05,
		})
		local up = CFrame.new(0, high * 0.6, 0) * CFrame.Angles(math.rad(-7), 0, math.rad(5 * sin(n * 1.7)))
		local float = Shape.tube(
			Goo.arc(18, function()
				return high * 0.46
			end),
			high * 0.13,
			{ closed = true, sides = 6, smooth = 1, colour = Goo.CARAMEL, soft = 180 }
		):Turn(90, 0, 0)
		float:Paint(Goo.CREAM, function(_, y)
			return y > high * 0.03
		end)
		for i = 0, 13 do -- sugar strewn on the icing
			local a = i / 14 * 2 * pi + 0.2 * sin(i * 5)
			float:Add(
				Shape.box(Vector3.new(0.5, 0.5, 1.7), { colour = HUES[i % 9 + 1] }):Turn(0, i * 53, 0),
				cos(a) * high * 0.46,
				high * 0.12,
				sin(a) * high * 0.46
			)
		end
		local whole, front = Shape.new(), Shape.new()
		whole:Add(body, up)
		front:Add(solid, up)
		front:Add(float, 0, high * 0.03, 0)
		local pieces =
			Goo.clear(make, whole, front, { unit = high, clear = 0.22, glow = hue, gloss = 3, wobble = 0 })
		local core =
			Shape.new()
				:Add(heart(Shape, high * 0.42, 2, high * 0.08, Shape.Colour.mix(hue, 0xFFFFFF, 0.45)), up)
		table.insert(pieces, make.Craft.piece(core, "Neon", { light = true }))
		return pieces
	end
end

for n, hue in HUES do
	recipes["plush/bed_" .. n] = cushion(n, hue, 24)
	recipes["jelly/bed_" .. n] = lamp(n, hue, 20)
end
recipes["plush/bed_10"] = cushion(10, 0xFF6DB4, 34)
recipes["jelly/bed_10"] = lamp(10, 0xFF6DB4, 28)

local function stars(Shape: any, star: (number) -> any): any
	local out = Shape.new()
	for i = 0, 6 do
		local a = i / 7 * 2 * pi
		out:Add(star(i):Turn(0, 90 - math.deg(a), 0), cos(a) * 18, 1.6 * sin(a * 2), sin(a) * 18)
	end
	return out
end

recipes["plush/bed_silver"] = function(make)
	return Plush.done(
		make,
		stars(make.Shape, function(i)
			return Plush.star(make.Shape, 2.3 + 0.5 * (i % 2), 0xE4ECFF, 1.1)
		end),
		nil,
		{ seams = {} }
	)
end

recipes["jelly/bed_silver"] = function(make)
	local Shape = make.Shape
	return Goo.glaze(
		make,
		stars(Shape, function(i)
			return Shape.slab(
				Shape.Outline.star(5, 2.3 + 0.5 * (i % 2), 1.3 + 0.25 * (i % 2)),
				0.9,
				{ colour = 0xE4ECFF, puff = 0.6, rings = 1 }
			)
		end),
		nil,
		{ unit = 5, gloss = 2, wobble = 0 }
	)
end

recipes["plush/bed_bud"] = function(make)
	local Shape = make.Shape
	local body = heart(Shape, 21, 1.6, 1.2, 0xD8C6D6)
	local face = Plush.face(Shape, body, 0, 2, 3.2, { mouth = false, sleep = true, apart = 0.95 })
	-- It lies there on its back, one corner up, and waits.
	local lies = CFrame.new(0, 3, 0) * CFrame.Angles(math.rad(-68), 0, math.rad(8))
	local out = Shape.new():Add(body, lies)
	heap(Shape, out, 0xD8C6D6, 8)
	return Plush.done(make, out, Shape.new():Add(face, lies), { seams = {} })
end

recipes["jelly/bed_bud"] = function(make)
	local Shape = make.Shape
	local body = heart(Shape, 11, 3, 2, 0x5B4B8A)
	local solid = Shape.new()
	Goo.look(body, solid, Shape, { y = 1, apart = 1.9, size = 1.6, mood = "sleep" })
	local lies = CFrame.new(0, 3.4, 0) * CFrame.Angles(math.rad(-35), 0, 0.12)
	local float = Shape.tube(
		Goo.arc(16, function()
			return 7.6
		end),
		2.1,
		{ closed = true, sides = 6, smooth = 1, colour = 0x9A86B8, soft = 180 }
	):Turn(90, 0, 0)
	local out, front = Shape.new():Add(body, lies), Shape.new():Add(solid, lies)
	out:Add(float, 0, 0.6, 0)
	return Goo.glaze(make, out, front, { unit = 11, gloss = 1, wobble = 0 })
end

return recipes
