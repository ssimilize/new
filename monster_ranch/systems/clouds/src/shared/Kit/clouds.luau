--[[
	The clouds that hang over the lands, 60 wide, the middle at the origin, faces to +z. Each in three storeys, so that what it drinks
	can rise in it like in a glass (client/Puff tints them): `<land>/sky_1` its feet, `_2` its belly, `_3` its curls; and three faces in
	one place: `_sleep`, `_oh`, `_laugh`. Everything that is tinted is painted white.
	  toon    ink round it, one thread too many
	  plush   cotton with a seam round the belly and a thread that hangs out
	  jelly   a bag that sags, with a knot on top
]]
local Ink = require(game:GetService("ReplicatedStorage").Systems.WorldToon.Ink)

type Any = any

-- x, y, z, r
local STOREYS = {
	{ { -19, -9, 0, 9.5 }, { -7, -11, 3, 10 }, { 7, -11, 2, 10.5 }, { 19, -9, 0, 9.5 }, { 0, -9, -8, 10 } },
	{ { -15, 1, 0, 11.5 }, { 0, 1, 4, 14 }, { 15, 1, 0, 11.5 }, { 0, 2, -8, 12 } },
	{ { -9, 11, 0, 9.5 }, { 6, 13, 0, 11 }, { 15, 9, -2, 7.5 }, { -2, 10, -6, 9 } },
}

local function storey(Shape: Any, n: number, blend: number): Any
	return Shape.puff(STOREYS[n], { detail = 4, blend = blend, colour = 0xFFFFFF })
end

local function toon(n: number): (Any) -> Any
	return function(make)
		return make.Craft.toon(
			storey(make.Shape, n, 0.3),
			{ unit = 40, line = 0.8, strokes = 0, seed = 4 + n, shine = false, shade = 0.25, level = 0 }
		)
	end
end

local function plush(n: number): (Any) -> Any
	return function(make)
		local Shape = make.Shape
		local body = storey(Shape, n, 0.45)
		if n == 2 then -- the seam, and the thread that hangs out
			local plain, points = body:Clone(), {}
			for i = 0, 18 do
				local x = -19 + i / 18 * 38
				local y = -3.5 + math.sin(i * 0.9) * 0.4
				points[i + 1] = { x, y, (plain:Front(x, y) or 8) + 0.2 }
			end
			body:Add(Shape.tube(points, 0.5, { sides = 5, smooth = 1, colour = 0xF0E3EC, soft = 180 }))
		elseif n == 1 then
			body:Add(
				Shape.tube(
					{ { 12, -18, 4 }, { 14, -24, 5 }, { 11, -29, 5 }, { 14, -34, 4 } },
					0.55,
					{ sides = 5, smooth = 2, colour = 0xFFFFFF, soft = 180 }
				)
			)
		end
		return { make.Craft.piece(body:Soft(180), "Fabric") }
	end
end

local function jelly(n: number): (Any) -> Any
	return function(make)
		local Shape = make.Shape
		local body = storey(Shape, n, 0.6)
		if n == 3 then
			body:Add(
				Shape.torus and Shape.torus(3.2, 1.3, { colour = 0xFFFFFF })
					or Shape.ball(Vector3.new(6, 3, 6), 2),
				4,
				24,
				0
			)
			body:Add(Shape.ball(Vector3.new(4, 5, 4), 2):Paint(0xFFFFFF), 4, 27, 0)
		end
		return { make.Craft.piece(body:Soft(180), "SmoothPlastic", { reflectance = 0.06 }) }
	end
end

-- One face for all: large, simple, to be read from three lands away.
local function face(mood: string): (Any) -> Any
	return function(make)
		local Shape = make.Shape
		local body, into =
			Shape.puff(
				{ STOREYS[2][1], STOREYS[2][2], STOREYS[2][3], STOREYS[3][2], STOREYS[3][1] },
				{ detail = 4, blend = 0.45 }
			),
			Shape.new()
		for _, side in { -1, 1 } do
			local eye
			if mood == "oh" then
				eye = Ink.eye(Shape, 6.4, { look = { 0, 0.15 }, points = 14 })
			elseif mood == "sleep" then
				eye = Ink.line(Shape, { { -2.6, 0.8 }, { -1.2, -0.6 }, { 1.2, -0.6 }, { 2.6, 0.8 } }, 0.85)
			else
				eye = Ink.line(Shape, { { -2.6, -0.8 }, { -0.9, 1.1 }, { 0.9, 1.1 }, { 2.6, -0.8 } }, 0.95)
			end
			Ink.on(body, eye, side * 6.4, 3.4, into, 0.9)
			Ink.on(body, Ink.disc(Shape, 4, 2.5, Ink.CHEEK, 12), side * 11.4, -1.2, into, 0.9)
		end
		local mouth
		if mood == "oh" then
			mouth = Ink.disc(Shape, 3, 3.6, Ink.INK, 14)
		elseif mood == "sleep" then
			mouth = Ink.line(Shape, { { -1.4, 0.3 }, { 0, -0.5 }, { 1.4, 0.3 } }, 0.7)
		else
			mouth = Ink.disc(Shape, 6, 5, Ink.INK, 16)
			mouth:Add(Ink.disc(Shape, 3.6, 2, Ink.CHEEK, 10), 0, -1.2, 0.15)
		end
		Ink.on(body, mouth, 0, -1.4, into, 0.9)
		-- its plain version: a crumb behind the face, inside the body
		into:Add(Shape.box(Vector3.new(2, 2, 2), { colour = 0xFFFFFF }), 0, 0, -2)
		return { make.Craft.piece(into, "SmoothPlastic") }
	end
end

local Kit = {}
for land, how in { toon = toon, plush = plush, jelly = jelly } do
	for n = 1, 3 do
		Kit[land .. "/sky_" .. n] = how(n)
	end
end
for _, mood in { "sleep", "oh", "laugh" } do
	Kit["toon/sky_" .. mood] = face(mood)
end
return Kit
