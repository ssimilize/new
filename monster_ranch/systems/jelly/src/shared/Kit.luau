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
	return Goo.glaze(make, body, solid, { unit = 12, glow = Goo.TEAL, gloss = 2 })
end

return {
	["jelly/old_cup"] = function(make)
		return cup(make, false)
	end,
	["jelly/old_cup_lies"] = function(make)
		return cup(make, true)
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
