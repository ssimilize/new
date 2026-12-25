--[[
	The cord of a land (shared/Cords, client/Cord): ten threads twisted into one, and at its end a tassel in the stuff of the land. The origin of a
	tassel is its knot, it hangs down to y = -15; front +z. A piece of rope stands on y = 0 and is 12 long.
]]
local Cords = require(script.Parent.Parent.Cords)
local Skin = require(script.Parent.Parent.Skin)

type Any = any

local look, line, tidy = Skin.look, Skin.line, Skin.tidy
local TAU = 2 * math.pi
local LONG = 15 -- as they are modelled here
local GROW = Cords.LONG / LONG -- and so many times as large they hang in the land
local INK, GOLD = 0x3E2A50, 0xFFC13B
local HUES =
	{ 0xFF4A5C, 0xFF8328, 0xFFC21F, 0xB9E34B, 0x4FD07A, 0x35CDF2, 0x4A84FF, 0x8757F2, 0xD65BFF, 0xFF6DB4 }

-- Five thick strands of two colours each; it goes on without a seam after 12 studs.
local function rope(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	for n = 0, 4 do
		local points = {}
		for i = 0, 6 do
			local a = (n / 5 + i / 6) * TAU
			points[i + 1] = { math.cos(a) * 0.85, i * 2, math.sin(a) * 0.85 }
		end
		out:Add(Shape.tube(points, 0.72, { sides = 5, cap = "none", colour = HUES[n * 2 + 1], soft = 180 }))
		local thin = {}
		for i = 0, 6 do
			local a = ((n + 0.5) / 5 + i / 6) * TAU
			thin[i + 1] = { math.cos(a) * 1.3, i * 2, math.sin(a) * 1.3 }
		end
		out:Add(Shape.tube(thin, 0.3, { sides = 3, cap = "none", colour = HUES[n * 2 + 2], soft = 180 }))
	end
	return { make.Craft.piece(out:Scale(1.6, 1, 1.6), "SmoothPlastic", { tile = "plush" }) }
end

-- Where the ten of them meet: a bow one sees from the edge of the land.
local function knot(make: Any): Any
	local Shape = make.Shape
	local out = Shape.ball(Vector3.new(7, 6, 7), 3):Paint(GOLD):Soft(180)
	for i, colour in HUES do
		local a = i / 10 * TAU
		out:Add(
			Shape.ball(Vector3.new(5.4, 3, 1.7), 2, 3)
				:Paint(colour)
				:Soft(180)
				:Turn(0, 0, 24)
				:Turn(0, math.deg(-a), 0),
			math.cos(a) * 5,
			1.6 + (i % 2) * 1.2,
			math.sin(a) * 5
		)
	end
	return { make.Craft.piece(out:Scale(1.4), "SmoothPlastic", { reflectance = 0.05 }) }
end

local function smile(Shape: Any, out: Any, y: number, z: number, wide: number)
	out:Add(
		line(
			Shape,
			{ { -wide, y, z - 0.06 }, { 0, y - wide * 0.8, z }, { wide, y, z - 0.06 } },
			wide * 0.28,
			INK,
			5
		)
	)
end

-- Toon: a bell flower that has drawn itself, with a clapper.
local function toon(make: Any): Any
	local Shape = make.Shape
	local out = Shape.lathe({
		{ 0, 0.6 },
		{ 1.6, 0.2 },
		{ 2.9, -2 },
		{ 3.5, -5 },
		{ 4.3, -8.4 },
		{ 5.8, -10.6 },
		{ 5.2, -10.8 },
		{ 3.6, -8.4 },
		{ 0, -6 },
	}, {
		sides = 16,
		smooth = 1,
		colour = 0xFF5C78,
		soft = 180,
		wave = function(a: number, at: number?)
			return 1 + 0.05 * math.sin(a * 6) * (at or 1)
		end,
	})
	out:Paint(function(_, y, _, _, ny)
		return if ny < -0.45 and y > -10.4 and y < -5 then 0xFFD35A elseif y < -9.6 then 0xFFF3DF else 0xFF5C78
	end)
	for i = 0, 5 do -- leaves over its shoulders
		local a = i / 6 * TAU
		out:Add(
			Shape.ball(Vector3.new(3.8, 0.6, 1.8), 2, 3)
				:Paint(0x57BE45)
				:Soft(180)
				:Turn(0, 0, -34)
				:Turn(0, math.deg(-a), 0),
			math.cos(a) * 2,
			0,
			math.sin(a) * 2
		)
	end
	local face = Shape.new() -- no ink round it
	look(Shape, face, 1.35, -4.3, 3.35, 0.95)
	smile(Shape, face, -5.6, 3.68, 0.6)
	out:Add(Shape.tube({ { 0, -6, 0 }, { 0, -11.6, 0 } }, 0.4, { sides = 6, colour = 0x3F9E42 }))
	out:Add(Shape.ball(2.8, 2):Paint(GOLD):Soft(180), 0, -LONG + 1.4, 0)
	local pieces = make.Craft.toon(
		tidy(out):Scale(GROW),
		{ unit = 7 * GROW, line = 0.4, strokes = 0, shine = false, shade = 0.2 }
	)
	pieces[1].shape:Add(face:Scale(GROW))
	return pieces
end

-- Plush: a pompom with a skirt of wool, and it blushes because somebody is going to pull it.
local function plush(make: Any): Any
	local Shape = make.Shape
	local out = Shape.ball(6.6, 4, 2):Paint(0xFFB1CF):Soft(180):Move(0, -3, 0)
	out:Paint(function(x, y, z)
		return if math.sin(math.atan2(z, x) * 7 + y * 0.8) > 0.35 then 0xFF8FBA else 0xFFB1CF
	end)
	out:Add(
		Shape.lathe(
			{ { 2.4, -5.4 }, { 3, -6 }, { 3, -6.8 }, { 2.4, -7.3 } },
			{ sides = 18, open = true, colour = GOLD, soft = 180 }
		)
	)
	for i = 0, 13 do
		local a = i / 14 * TAU
		local x, z = math.cos(a), math.sin(a)
		local low = -LONG + (i % 3) * 0.7
		out:Add(
			Shape.tube(
				{ { x * 1.9, -6.6, z * 1.9 }, { x * 2.9, -10, z * 2.9 }, { x * 3.4, low, z * 3.4 } },
				0.82,
				{
					sides = 6,
					smooth = 1,
					colour = if i % 2 == 0 then 0xFFF1E0 else 0xFF8FBA,
					soft = 180,
				}
			)
		)
	end
	out:Add(
		Shape.lathe(
			{ { 0, -7 }, { 2.4, -7.2 }, { 2.9, -13 }, { 0, -13 } },
			{ sides = 12, colour = 0xFFD9C2, soft = 180 }
		)
	)
	look(Shape, out, 1.25, -2.5, 3.1, 0.95)
	smile(Shape, out, -3.8, 3.2, 0.5)
	for _, side in { -1, 1 } do -- ears; nobody knows why
		out:Add(Shape.ball(Vector3.new(1.9, 1.9, 1.2), 2):Paint(0xFF8FBA):Soft(180), side * 2.2, 0, 0.3)
	end
	return { make.Craft.piece(tidy(out):Scale(GROW), "SmoothPlastic", { tile = "plush" }) }
end

-- Jelly: a drop with a light in it, that would like to be a jellyfish.
local function jelly(make: Any): Any
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 0, 0.8 }, { 1.4, 0.6 }, { 1.7, -0.2 }, { 1.2, -0.9 }, { 0, -0.9 } },
		{ sides = 16, colour = GOLD, soft = 180 }
	)
	look(Shape, out, 1.4, -5, 3.9, 0.95)
	smile(Shape, out, -6.3, 4.1, 0.55)
	-- Low and far back: beside her it must never lie behind one of the eyes.
	local glow = Shape.ball(2.5, 3):Paint(0xFFF2B0):Soft(180):Move(0, -7, -1.3)
	local shell = Shape.lathe(
		{ { 0, -0.4 }, { 1.3, -0.9 }, { 3.2, -3.4 }, { 4.2, -6.4 }, { 3.7, -8.2 }, { 2, -8.8 }, { 0, -8.4 } },
		{
			sides = 26,
			smooth = 2,
			colour = 0x4FE0D2,
			soft = 180,
		}
	)
	for i = 0, 6 do
		local a = i / 7 * TAU
		local x, z = math.cos(a) * 2.3, math.sin(a) * 2.3
		out:Add(Shape.tube(
			{
				{ x, -8, z },
				{ x * 1.4, -10, z * 1.2 },
				{ x * 0.9, -12.2, z * 1.3 },
				{ x * 1.3, -LONG + i % 2, z },
			},
			0.5,
			{
				sides = 6,
				smooth = 2,
				colour = if i % 2 == 0 then 0x8FF2E6 else 0xFF9ED2,
				soft = 180,
			}
		))
	end
	return {
		make.Craft.piece(tidy(out):Scale(GROW), "SmoothPlastic", { reflectance = 0.06 }),
		make.Craft.piece(glow:Scale(GROW), "Neon"),
		make.Craft.piece(
			shell:Scale(GROW),
			"SmoothPlastic",
			{ transparency = 0.35, reflectance = 0.1, tile = false }
		),
	}
end

-- Whoever has pulled while the land still rests: her mitten stays there.
local function hand(make: Any): Any
	local Shape = make.Shape
	local out = Shape.ball(Vector3.new(4.4, 3.6, 2.4), 3):Paint(0xFFF3E2):Soft(180)
	for i = 0, 2 do -- fingers round the rope
		out:Add(
			Shape.ball(Vector3.new(2.2, 1.25, 2.6), 2, 3):Paint(0xFFF3E2):Soft(180):Turn(0, -30, 0),
			2,
			1.1 - i * 1.1,
			-0.9
		)
	end
	out:Add(Shape.ball(Vector3.new(1.4, 2.2, 1.6), 2):Paint(0xFFF3E2):Soft(180):Turn(0, 0, 24), -0.4, 2, -0.3)
	out:Add(
		Shape.lathe(
			{ { 1.1, 0 }, { 1.6, 0.3 }, { 1.7, 1 }, { 1.4, 1.5 }, { 0.9, 1.4 } },
			{ sides = 12, open = true, colour = 0xFF7DAE, soft = 180 }
		):Turn(0, 0, 90),
		-1.7,
		0,
		0
	)
	for _, side in { -1, 1 } do -- a heart on its back
		out:Add(
			Shape.ball(Vector3.new(0.85, 0.85, 0.4), 2):Paint(0xFF5C8A):Soft(180),
			0.3 + side * 0.34,
			0.35,
			1.12
		)
	end
	out:Add(Shape.ball(Vector3.new(0.85, 0.85, 0.4), 2):Paint(0xFF5C8A):Soft(180), 0.3, -0.05, 1.14)
	return { make.Craft.piece(tidy(out):Turn(0, 0, 14), "SmoothPlastic") }
end

-- What a guest leaves: she was here.
local function flower(make: Any): Any
	local Shape = make.Shape
	local out = Shape.tube(
		{ { 0, -0.2, 0 }, { 0.3, 1.4, 0 }, { 0, 2.8, 0 } },
		0.24,
		{ sides = 6, smooth = 2, colour = 0x4FB04A, soft = 180 }
	)
	for i = 0, 5 do
		local a = i / 6 * TAU
		out:Add(
			Shape.ball(Vector3.new(1.2, 1.2, 0.55), 2)
				:Paint(if i % 2 == 0 then 0xFFF3FA else 0xFFC2DE)
				:Soft(180),
			math.cos(a) * 0.85,
			3.2 + math.sin(a) * 0.85,
			0.1
		)
	end
	out:Add(Shape.ball(Vector3.new(1.1, 1.1, 0.8), 2):Paint(GOLD):Soft(180), 0, 3.2, 0.3)
	look(Shape, out, 0.22, 3.3, 0.68, 0.16)
	for _, side in { -1, 1 } do
		out:Add(
			Shape.ball(Vector3.new(1.4, 0.3, 0.7), 1, 3):Paint(0x63C85A):Soft(180):Turn(0, 0, side * 24),
			side * 0.8,
			0.8,
			0
		)
	end
	out:Add(Shape.ball(Vector3.new(3, 0.5, 3), 2):Paint(0x63C85A):Soft(180), 0, -0.1, 0)
	return { make.Craft.piece(tidy(out), "SmoothPlastic") }
end

-- Won against a Hill by one that stood there alone: its paw, in gold, before the door.
local function paw(make: Any): Any
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 0, 0.5 }, { 2.7, 0.42 }, { 3, 0 }, { 2.9, -0.8 } },
		{ sides = 20, colour = 0xC98A2B, soft = 60 }
	)
	out:Add(Shape.ball(Vector3.new(2.3, 0.9, 1.9), 2):Paint(0xFFD658):Soft(180), 0, 0.5, -0.7)
	for i = 0, 3 do
		local a = math.rad(-54 + i * 36)
		out:Add(
			Shape.ball(Vector3.new(0.95, 0.8, 1.2), 2):Paint(0xFFD658):Soft(180),
			math.sin(a) * 1.75,
			0.5,
			math.cos(a) * 1.75 - 0.4
		)
	end
	return { make.Craft.piece(out, "SmoothPlastic", { reflectance = 0.22, tile = false }) }
end

return {
	["cord/paw"] = paw,
	["cord/rope"] = rope,
	["cord/knot"] = knot,
	["cord/toon"] = toon,
	["cord/plush"] = plush,
	["cord/jelly"] = jelly,
	["cord/hand"] = hand,
	["cord/flower"] = flower,
}
