--[[
	What lies on the floor of the lagoon, seen through the water, and stood on for eight minutes once a week: the tea things of
	whoever lived here before Medusa lay down, and the first road.
]]
local Goo = require(game:GetService("ReplicatedStorage").Systems.WorldJelly.Goo)

-- 12 tall: a tower for a kitten, a tub for a horse. It sleeps.
local function cup(make: any, lies: boolean): any
	local Shape = make.Shape
	local body = Shape.lathe({
		{ 0, 0 },
		{ 3.2, 0 },
		{ 3.4, 0.7 },
		{ 5.2, 3.2 },
		{ 6, 7 },
		{ 6.3, 11.6 },
		{ 5.7, 12 },
		{ 5.2, 7.4 },
		{ 3.6, 3 },
		{ 0, 2.2 },
	}, {
		sides = 20,
		smooth = 1,
		colour = Goo.TEAL,
		wave = function(a)
			return 1 + 0.025 * math.sin(a * 5)
		end,
	})
	body:Add(
		Shape.tube(
			{ { 5.4, 9.6, 0 }, { 8.6, 10, 0 }, { 9.3, 6.6, 0 }, { 7, 4, 0 }, { 5, 4.3, 0 } },
			0.8,
			{ sides = 7, smooth = 2, cap = "round", colour = Goo.PINK }
		)
	)
	local solid = Shape.new()
	Goo.look(body, solid, Shape, { y = 7.4, apart = 1.9, size = 1.5, wide = 1.6, low = 1.5, mood = "sleep" })
	-- What grew on it since: three drops of gold, a bubble at the rim.
	for i, a in { 2.4, 3.4, 4.3 } do
		solid:Add(
			Shape.ball(Vector3.new(1.5, 1.2, 1.5), 1):Paint(Goo.GOLD),
			math.cos(a) * 6.1,
			11.8 - i * 0.2,
			math.sin(a) * 6.1
		)
	end
	if lies then
		for _, shape in { body, solid } do
			shape:Turn(0, 0, 78):Move(0, 4, 0)
		end
	end
	return Goo.deep(make, body, solid, { unit = 12, gap = 0.34, glow = Goo.TEAL, bubbles = 9, dusk = 0.75 })
end

-- The five toes in the sock of the hippo, 18 long, the tip up, the face to +z. Each has a nail in the colour of its day and something
-- of its own: the big one sleeps, then a plaster, a ring, a loose thread, and a bow on the little one.
local NAILS = { 0xFF5C7A, 0xFFC846, 0x6EE896, 0x5ABEFF, 0xE278FF }
local WIDE = { 8.4, 7, 6.8, 6.4, 6 }
local MOODS = { "sleep", "smile", "oh", "smile", "laugh" }
local function toe(make: any, n: number): any
	local Shape = make.Shape
	local wide = WIDE[n]
	local body = Shape.ball(Vector3.new(wide, 18, wide), 4, 2.3):Paint(0xFFC79B)
	local solid = Shape.new()
	Goo.look(
		body,
		solid,
		Shape,
		{ y = 0.4, apart = wide * 0.2, size = 1.35, wide = 1.7, low = 1.1, mood = MOODS[n], white = n > 1 }
	)
	local z = body:Front(0, 5.4) or wide / 2
	solid:Add(
		Shape.ball(Vector3.new(wide * 0.62, 5, 1.1), 3):Paint(NAILS[n]):Turn(-14, 0, 0),
		0,
		5.4,
		z - 0.05
	)
	solid:Add(Goo.disc(Shape, 0.7, 1.3, 0xFFFFFF, 8):Turn(-14, 0, 24):Minor(), -wide * 0.14, 6.4, z + 0.5)
	if n == 2 then
		local side = Shape.box(Vector3.new(0.5, 1.7, 4.4), { colour = Goo.CREAM, round = 0.2, steps = 1 })
		solid:Add(side:Turn(24, 0, 0), wide * 0.49, 1.4, 0)
	elseif n == 3 then
		local ring = {}
		for i = 0, 12 do
			local a = i / 12 * 2 * math.pi
			ring[i + 1] = { math.cos(a) * wide * 0.5, -3.6, math.sin(a) * wide * 0.5 }
		end
		solid:Add(Shape.tube(ring, 0.5, { sides = 6, smooth = 1, colour = Goo.GOLD }))
		solid:Add(Shape.ball(1.8, 2):Paint(Goo.TEAL), 0, -3.6, wide * 0.55)
	elseif n == 4 then
		solid:Add(Shape.tube({ { -2, 8, 0.6 }, { -3.4, 9.6, 1 }, { -2, 11, 1.4 }, { -3.6, 12.2, 1 } }, 0.32, {
			sides = 5,
			smooth = 2,
			cap = "round",
			colour = Goo.PINK,
		}))
	elseif n == 5 then
		for _, side in { -1, 1 } do
			solid:Add(
				Shape.ball(Vector3.new(2.8, 2.1, 1.2), 2):Paint(Goo.PINK):Turn(0, 0, side * 22),
				side * 1.5,
				9.1,
				0.6
			)
		end
		solid:Add(Shape.ball(1.2, 2):Paint(Goo.GOLD), 0, 9, 1)
	end
	return Goo.glaze(make, body, solid, { unit = 12, glow = 0xFFE0C0, gloss = 1 })
end

local kit: { [string]: (any) -> any } = {
	["jelly/old_cup"] = function(make)
		return cup(make, false)
	end,
	["jelly/old_cup_lies"] = function(make)
		return cup(make, true)
	end,
	-- A crumb of sugar, 3.8 across: a boulder for a kitten. Its origin is its middle, it rolls.
	["jelly/sugar"] = function(make)
		local Shape = make.Shape
		local crumb =
			Shape.box(Vector3.new(3.3, 3.1, 3.2), { round = 0.55, steps = 1, cells = 2, colour = 0xFFF4FA })
		local solid = Shape.new()
		for i, at in { { 1.1, 1.2, 0.9 }, { -1.1, -0.9, 1.1 }, { 0.9, -1.1, -1.1 }, { -1, 1.1, -1 } } do
			local bit = Shape.box(Vector3.new(1.5, 1.4, 1.5), {
				round = 0.25,
				steps = 1,
				colour = if i % 2 == 0 then 0xFFD3EA else 0xFFFFFF,
			})
			solid:Add(bit:Turn(i * 23, i * 41, 12), at[1], at[2], at[3])
		end
		return Goo.glaze(make, crumb, solid, { unit = 4, glow = Goo.PINK, gloss = 1 })
	end,
	-- An ant of jelly, 1.7 long, the head to +z: three drops one behind the other, and it is very busy.
	["jelly/ant"] = function(make)
		local Shape = make.Shape
		local body = Shape.ball(Vector3.new(0.85, 0.8, 0.95), 2):Paint(Goo.PINK):Move(0, 0.62, -0.62)
		body:Add(Shape.ball(Vector3.new(0.55, 0.5, 0.55), 2):Paint(Goo.PINK), 0, 0.56, 0)
		local head = Shape.ball(Vector3.new(0.78, 0.74, 0.7), 2):Paint(Goo.PINK):Move(0, 0.72, 0.55)
		body:Add(head)
		local solid = Shape.new()
		Goo.look(
			body,
			solid,
			Shape,
			{ y = 0.78, apart = 0.2, size = 0.17, wide = 0.16, low = 0.14, mood = "smile" }
		)
		for _, side in { -1, 1 } do
			for _, z in { -0.28, 0, 0.26 } do
				solid:Add(
					Shape.tube(
						{ { side * 0.18, 0.5, z }, { side * 0.5, 0.42, z * 1.3 }, { side * 0.6, 0, z * 1.6 } },
						0.05,
						{
							sides = 4,
							smooth = 0,
							colour = 0x8E3A86,
						}
					)
				)
			end
			solid:Add(Shape.tube({ { side * 0.14, 1, 0.6 }, { side * 0.26, 1.35, 0.8 } }, 0.045, {
				sides = 4,
				smooth = 0,
				colour = 0x8E3A86,
			}))
			solid:Add(Shape.ball(0.16, 1):Paint(Goo.GOLD), side * 0.26, 1.38, 0.82)
		end
		return Goo.glaze(make, body, solid, { unit = 2, glow = Goo.PINK, gloss = 1 })
	end,
	-- Their hill, 3.4 high: a pudding with a door to -x, and room for a castle on top.
	["jelly/anthill"] = function(make)
		local Shape = make.Shape
		local hill = Shape.lathe(
			{ { 0, 0 }, { 4.6, 0 }, { 4.4, 0.8 }, { 3.6, 2.2 }, { 3.1, 3.2 }, { 2.4, 3.4 }, { 0, 3.3 } },
			{
				sides = 18,
				smooth = 1,
				colour = Goo.TEAL,
				wave = function(a)
					return 1 + 0.04 * math.sin(a * 6)
				end,
			}
		)
		local solid = Shape.new()
		solid:Add(Shape.ball(Vector3.new(0.9, 2, 1.7), 2):Paint(0x7A2F78), -4.05, 0.7, 0)
		for i = 1, 7 do
			local a = i / 7 * 2 * math.pi
			solid:Add(
				Shape.ball(Vector3.new(0.9, 0.7, 0.9), 1):Paint(if i % 2 == 0 then Goo.CREAM else Goo.PINK),
				math.cos(a) * 2.75,
				3.35,
				math.sin(a) * 2.75
			)
		end
		return Goo.glaze(make, hill, solid, { unit = 6, glow = Goo.TEAL, gloss = 1 })
	end,
	-- One stone of the first road, 9 across: sugar, and somebody pressed a heart into each.
	["jelly/old_stone"] = function(make)
		local Shape = make.Shape
		local stone =
			Shape.box(Vector3.new(9, 1.6, 9), { round = 0.7, steps = 2, cells = 2, colour = Goo.CREAM })
				:Move(0, 0.8, 0)
		local heart = Shape.slab(Shape.Outline.heart(5), 0.5, { colour = Goo.PINK, round = 0.2, steps = 1 })
			:Turn(-90, 0, 0)
		return Goo.glaze(
			make,
			stone,
			Shape.new():Add(heart, 0, 1.6, 0),
			{ unit = 9, glow = Goo.GOLD, gloss = 1 }
		)
	end,
	-- The way into the jar of the frog, 5.6 high: a hole with a rim of gum and a note over it. Its front is +z.
	["jelly/mouse_door"] = function(make)
		local Shape = make.Shape
		local rim = Shape.tube({
			{ -2.9, 0, 0 },
			{ -3, 2.6, 0 },
			{ -2, 4.8, 0 },
			{ 0, 5.6, 0 },
			{ 2, 4.8, 0 },
			{ 3, 2.6, 0 },
			{ 2.9, 0, 0 },
		}, 0.75, { sides = 7, smooth = 2, cap = "round", colour = Goo.PINK })
		local solid = Shape.new()
		solid:Add(
			Shape.slab(Shape.Outline.rect(5.4, 5.2, 2.4), 0.3, { colour = 0x3A1452 }):Minor(),
			0,
			2.7,
			-0.5
		)
		local note = Shape.ball(Vector3.new(1.5, 1.2, 0.7), 2):Paint(Goo.GOLD)
		note:Add(Shape.box(Vector3.new(0.3, 2.6, 0.4), { colour = Goo.GOLD }), 0.6, 1.3, 0)
		note:Add(Shape.box(Vector3.new(1.3, 0.5, 0.4), { colour = Goo.GOLD }), 1.1, 2.5, 0)
		solid:Add(note, -0.4, 7, 0.3)
		return Goo.glaze(make, rim, solid, { unit = 6, glow = Goo.GOLD, gloss = 1 })
	end,
}

for n = 1, #NAILS do
	kit["jelly/toe_" .. n] = function(make)
		return toe(make, n)
	end
end

-- Her face, which stands up out of the bell, and the lights of the night.
for _, more in { require(script.Parent.FaceKit) :: any, require(script.Parent.NightKit) :: any } do
	for name, make in more do
		kit[name] = make
	end
end

return kit
