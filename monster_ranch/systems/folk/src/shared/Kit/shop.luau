--[[
	The shop of the folk: one hero piece a week out of six (NUMBERS.md 19.3). Front +z, the same rig as everybody (Kit/muchling).

	  folk/chest  _head _arm _foot      Chester, a chest of drawers on legs, with a lampshade for a hat. What he sells comes out of him
	  folk/many_1 .. _3                 a hand of foam on a stick, origin = his hand: so many pieces she may still take
	  folk/shop                         a suitcase as large as a room, open: one walks on its lining, the lid is the wall. HOOKS = where
	                                    the six pieces of the window hang
]]
local Dress = require(script.Parent.Parent.Dress)

local CREAM, NIGHT, WOOD, DARK, ROSE, MINT, SKIN =
	0xFFF6E0, 0x33204A, 0xC98246, 0x8E5530, 0xFF6F9C, 0x5FD6B4, 0xF2C08C

local dress, face, glove = Dress.dress, Dress.face, Dress.glove
local kit = {}

kit["folk/chest"] = function(make)
	local Shape = make.Shape
	local body = Shape.box(
		Vector3.new(3.5, 3.5, 2.5),
		{ round = 0.42, steps = 2, cells = 1, bulge = 0.1, colour = WOOD }
	):Move(0, 1.0, 0)
	-- Three drawers. The middle one never closes: there is too much in it.
	for row, out in { 0.05, 0.62, 0.05 } do
		local y = 2.02 - (row - 1) * 1.02
		body:Add(Shape.box(Vector3.new(2.75, 0.84, 0.5 + out), { colour = 0xE9A868 }), 0, y, 1.12 + out / 2)
		for _, side in { -1, 1 } do
			body:Add(Shape.ball(Vector3.new(0.36, 0.36, 0.34), 1):Paint(MINT), side * 0.72, y, 1.46 + out)
		end
	end
	-- A striped sock, a glove and a ribbon look out of it.
	for index = 0, 3 do
		body:Add(
			Shape.ball(Vector3.new(0.52, 0.34, 0.46), 1):Paint(if index % 2 == 0 then ROSE else CREAM),
			-0.72,
			1.52 - index * 0.24,
			1.98 + math.min(index, 1) * 0.1
		)
	end
	body:Add(glove(Shape, 0.85, 0x6FB6FF):Turn(150, 0, 14), 0.62, 1.62, 1.72)
	-- A bow tie, because he is at work.
	for _, side in { -1, 1 } do
		body:Add(
			Shape.ball(Vector3.new(0.95, 0.62, 0.34), 1):Paint(ROSE):Turn(0, 0, side * 14),
			side * 0.46,
			2.66,
			1.14
		)
	end
	body:Add(Shape.ball(Vector3.new(0.36, 0.36, 0.4), 1):Paint(NIGHT), 0, 2.66, 1.2)
	return dress(make, body, 3.4, 0.09)
end

kit["folk/chest_head"] = function(make)
	local Shape = make.Shape
	local head = Shape.ball(Vector3.new(2.35, 2.1, 2.1), 3):Paint(SKIN):Move(0, 0.95, 0.1)
	head:Add(Shape.ball(Vector3.new(0.6, 0.5, 0.62), 2):Paint(0xE79A62), 0, 0.82, 1.16)
	for _, side in { -1, 1 } do
		head:Add(Shape.ball(Vector3.new(0.4, 0.62, 0.5), 1):Paint(SKIN), side * 1.2, 0.95, 0)
	end
	-- The lampshade has a fringe, and a cord with a knob: he pulls it when he has an idea.
	local shade = Shape.lathe({
		{ 0, 1.75 },
		{ 0.72, 1.7 },
		{ 0.82, 1.55 },
		{ 1.66, 0.12 },
		{ 1.6, -0.02 },
		{ 1.42, 0.06 },
		{ 0, 0.3 },
	}, { sides = 14, smooth = 0, colour = 0xFFB3C9 })
	shade:Split(function(_, y)
		return 0.16 - math.abs(y - 0.62)
	end, CREAM)
	for index = 1, 9 do
		local a = index / 9 * math.pi * 2
		shade:Add(
			Shape.ball(Vector3.new(0.3, 0.42, 0.3), 1):Paint(MINT),
			math.cos(a) * 1.6,
			-0.12,
			math.sin(a) * 1.6
		)
	end
	shade:Add(Shape.ball(Vector3.new(0.5, 0.5, 0.5), 1):Paint(ROSE), 0, 1.9, 0)
	head:Add(shade:Turn(-6, 0, 7), 0, 1.72, 0)
	head:Add(Shape.tube({ { 1.12, 1.95, 0.75 }, { 1.24, 1.2, 0.85 }, { 1.2, 0.7, 0.8 } }, 0.05, {
		sides = 5,
		smooth = 1,
		colour = CREAM,
	}))
	head:Add(Shape.ball(Vector3.new(0.3, 0.34, 0.3), 1):Paint(ROSE), 1.2, 0.58, 0.8)
	return face(make, head, 2.4, 0.08, {
		y = 1.24,
		size = 0.66,
		apart = 0.74,
		sides = 10,
		iris = 0x3E8E7E,
		angle = 0,
		lid = 0.08,
		brow = 10,
		hair = DARK,
		thick = 0.2,
		cheeks = 0xFF9C86,
		skin = SKIN,
	})
end

kit["folk/chest_arm"] = function(make)
	local Shape = make.Shape
	local arm = Shape.tube({ { 0, 0.05, 0 }, { 0.12, -0.72, 0.05 }, { 0, -1.35, 0.25 } }, 0.3, {
		sides = 8,
		smooth = 2,
		colour = DARK,
	})
	arm:Split(function(_, y)
		return -1.0 - y
	end, CREAM)
	arm:Add(glove(Shape, 0.95, SKIN), 0, -1.62, 0.3)
	return dress(make, arm, 1.6, 0.065)
end

kit["folk/chest_foot"] = function(make)
	local Shape = make.Shape
	-- The turned leg of a chest, in a slipper with a pompom.
	local foot = Shape.lathe(
		{ { 0, 0.9 }, { 0.34, 0.86 }, { 0.2, 0.6 }, { 0.36, 0.32 }, { 0.2, 0 }, { 0, 0 } },
		{
			sides = 8,
			smooth = 1,
			colour = DARK,
		}
	)
	foot:Add(Shape.ball(Vector3.new(1.0, 0.62, 1.5), 2, 2.2):Paint(MINT), 0, -0.04, 0.25)
	foot:Add(Shape.ball(Vector3.new(0.42, 0.4, 0.42), 1):Paint(CREAM), 0, 0.26, 0.62)
	return dress(make, foot, 1.5, 0.065)
end

for many = 1, 3 do
	kit["folk/many_" .. many] = function(make)
		local Shape = make.Shape
		local sign = Shape.tube({ { 0, -0.5, 0 }, { 0, 1.5, 0 } }, 0.13, { sides = 6, colour = DARK })
		-- The back of the hand looks to her; fingers that are down are small knuckles.
		sign:Add(Shape.ball(Vector3.new(1.95, 1.75, 0.8), 2, 2.4):Paint(ROSE), 0, 2.15, 0)
		sign:Add(Shape.box(Vector3.new(1.45, 0.4, 0.92), { round = 0.15, colour = CREAM }), 0, 1.36, 0)
		sign:Add(Shape.ball(Vector3.new(0.6, 1.1, 0.6), 1):Paint(ROSE):Turn(0, 0, 42), -1.05, 2.25, 0.05)
		for index = 1, 3 do
			local x = (index - 2) * 0.6
			if index <= many then
				sign:Add(Shape.tube({ { x, 2.7, 0 }, { x * 1.35, 4.15, 0 } }, 0.3, {
					sides = 8,
					cap = "round",
					colour = ROSE,
				}))
			else
				sign:Add(Shape.ball(Vector3.new(0.58, 0.5, 0.7), 1):Paint(0xE85A88), x, 2.92, 0.1)
			end
		end
		return dress(make, sign, 2.2, 0.08)
	end
end

kit["folk/shop"] = {
	landmark = true,
	make = function(make)
		local Shape = make.Shape
		local WIDE, DEEP, TALL = 19, 13, 12.5
		-- The lower half lies in the grass: a rim of leather around a floor of satin.
		local all = Shape.box(Vector3.new(WIDE, 1.5, DEEP), { round = 0.7, steps = 2, colour = 0xD9694A })
			:Move(0, -0.35, 0)
		all:Add(Shape.box(Vector3.new(WIDE - 1.6, 0.3, DEEP - 1.6), { colour = 0xBFEFE2 }), 0, 0.36, 0)
		-- The lid stands behind it, leaning back a little.
		local lid = Shape.box(Vector3.new(WIDE, TALL, 1.9), { round = 0.8, steps = 2, colour = 0xD9694A })
		lid:Add(Shape.box(Vector3.new(WIDE - 1.6, TALL - 1.6, 0.3), { colour = 0x8FDCC8 }), 0, 0, 0.92)
		-- Its handle on top, two straps, corners of brass that has gone green.
		lid:Add(Shape.tube({
			{ -2.2, TALL / 2 - 0.1, 0 },
			{ -1.8, TALL / 2 + 1.5, 0 },
			{ 1.8, TALL / 2 + 1.5, 0 },
			{ 2.2, TALL / 2 - 0.1, 0 },
		}, 0.42, { sides = 8, smooth = 2, colour = NIGHT }))
		for _, side in { -1, 1 } do
			lid:Add(
				Shape.box(Vector3.new(1.1, TALL + 0.3, 2.2), { round = 0.2, colour = 0x7A3B56 }),
				side * 5.9,
				0,
				-0.12
			)
			for _, up in { -1, 1 } do
				lid:Add(
					Shape.ball(Vector3.new(2.3, 2.3, 2.3), 2, 3):Paint(MINT),
					side * (WIDE / 2 - 0.75),
					up * (TALL / 2 - 0.75),
					0
				)
			end
		end
		-- A pole for the hangers, with six hooks: the window.
		for _, y in { 4.3, -0.1 } do
			lid:Add(
				Shape.tube(
					{ { -7.9, y, 1.9 }, { 7.9, y, 1.9 } },
					0.17,
					{ sides = 6, smooth = 0, colour = CREAM }
				)
			)
			for index = -1, 1 do
				lid:Add(Shape.tube({
					{ index * 5.1, y, 1.9 },
					{ index * 5.1, y - 0.55, 2.2 },
					{ index * 5.1 + 0.3, y - 0.8, 2.2 },
				}, 0.1, { sides = 5, smooth = 1, colour = NIGHT }))
			end
		end
		all:Add(lid:Turn(-7, 0, 0), 0, TALL / 2 + 0.3, -DEEP / 2 + 0.6)
		-- Where he has been: a round sticker from each land, on the rim one walks over.
		for index, colour in { 0x74DB4C, 0xFF9CC2, 0x5CC8E8, 0xB79CFF, 0xFFE07A } do
			all:Add(
				Shape.lathe({ { 0, 0.1 }, { 0.62, 0.1 }, { 0.68, 0 }, { 0, 0 } }, {
					sides = 12,
					smooth = 0,
					colour = colour,
				}):Turn(90, 0, 0),
				(index - 3) * 2.6,
				-0.1,
				DEEP / 2
			)
		end
		return make.Craft.toon(all, { seed = 41, unit = 9, strokes = 0 })
	end,
}

return kit
