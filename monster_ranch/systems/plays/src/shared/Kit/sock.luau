--[[
	  plays/shoe_a, shoe_b    a boot that lies on its heel and has its mouth open towards +z: 24 wide, 40 high. The middle of its mouth stands
	                          at the origin, its toe looks up and has eyes
	  plays/sock              a rolled sock, 2 across, its middle at the origin
	  plays/ring_a, ring_b    the colour of a team, flat on the ground, 2 across
	  plays/bulb              a light of a team's hand, 1.6 across
]]
local Tint = require(game:GetService("ReplicatedStorage").Systems.Plays.Tint)
local CREAM, DARK, TONGUE = 0xFFF3DC, 0x3A2140, 0xFF7F9E
local TEAMS = { a = { 0x2F7DF6, 0x9CCBFF, 0x1C4FB0 }, b = { 0xFF7A2F, 0xFFD08A, 0xC24A12 } }

local function shoe(make, colours)
	local Shape, Craft = make.Shape, make.Craft
	local main, light, deep = colours[1], colours[2], colours[3]
	-- the shaft: a pipe along z
	local pipe = Shape.lathe({
		{ 9.6, 0, true },
		{ 11.4, 0.2 },
		{ 11.8, -6 },
		{ 12.2, -18 },
		{ 11, -25 },
		{ 0, -27 },
	}, { sides = 24, smooth = 1, colour = main, open = true }):Turn(90, 0, 0)
	local throat = Shape.lathe(
		{ { 0, -21 }, { 8.6, -20 }, { 9.6, 0 } },
		{ sides = 24, colour = DARK, open = true }
	)
		:Turn(90, 0, 0)
	local body = pipe:Outward()
	body:Move(0, 11, 0)
	-- the foot, straight up
	body:Add(Shape.ball(Vector3.new(24, 34, 22), 4, 2.4):Paint(main), 0, 20, -17)
	body:Add(Shape.ball(Vector3.new(23.4, 17, 22), 4, 2.2):Paint(light), 0, 33, -16.4)
	-- the sole behind it
	body:Add(
		Shape.slab({
			{ -11, -1 },
			{ -12.4, 12 },
			{ -12.8, 30 },
			{ -8, 42.4 },
			{ 8, 42.4 },
			{ 12.8, 30 },
			{ 12.4, 12 },
			{ 11, -1 },
		}, 4, { round = 1, steps = 1, colour = CREAM }),
		0,
		0,
		-28.4
	)
	-- laces, tied badly
	for i = 0, 1 do
		local y = 22.6 + i * 3.4
		for side = -1, 1, 2 do
			body:Add(
				Shape.tube(
					{ { -5.4 * side, y, -6.6 }, { 0, y + 1.4, -5 }, { 5.4 * side, y + 2.8, -6.4 } },
					0.62,
					{
						sides = 5,
						smooth = 2,
						cap = "flat",
						colour = CREAM,
					}
				)
			)
		end
	end
	local pieces = Craft.toon(body, { unit = 24, line = 0.34, strokes = 0, shade = 0.18 })
	local face = pieces[1].shape
	-- the toe looks over the lawn
	Craft.Faces.put(face, {
		y = 34,
		size = 6.6,
		apart = 0.62,
		lid = 0.16,
		iris = deep,
		brow = -8,
		hair = deep,
		mouth = false,
		cheeks = 0xFF9DB4,
		sides = 14,
	})
	-- a thick woollen cuff, and the tongue hangs out of it
	local soft = Shape.new()
	local ring = {}
	for i = 0, 19 do
		local a = i / 20 * 2 * math.pi
		table.insert(ring, { math.sin(a) * 11, 11 + math.cos(a) * 11, 0.4 })
	end
	soft:Add(Shape.tube(ring, 1.9, { sides = 7, smooth = 1, closed = true, colour = light }))
	soft:Add(
		Shape.slab(
			{ { -5.4, 0 }, { -5.8, -5 }, { -3.4, -8.6 }, { 0, -9.4 }, { 3.4, -8.6 }, { 5.8, -5 }, { 5.4, 0 } },
			1.2,
			{ round = 0.4, steps = 1, puff = 0.3, colour = TONGUE }
		):Turn(-84, 0, 0),
		0,
		0.7,
		1
	)
	return Craft.pieces(
		pieces,
		Craft.toon(soft, { unit = 16, line = 0.3, strokes = 0, shade = 0.16 }),
		{ Craft.piece(throat:Move(0, 11, 0), "SmoothPlastic", { tile = false }) }
	)
end

local function ring(make, colours)
	local Shape = make.Shape
	local at = {}
	for i = 0, 23 do
		local a = i / 24 * 2 * math.pi
		table.insert(at, { math.sin(a), 0.05, math.cos(a) })
	end
	return {
		make.Craft.piece(
			Shape.tube(at, 0.13, { sides = 5, smooth = 1, closed = true, colour = colours[1] }):Bare(),
			"SmoothPlastic",
			{ tile = false }
		),
	}
end

return {
	["plays/shoe_a"] = {
		landmark = true,
		make = function(make)
			return shoe(make, TEAMS.a)
		end,
	},
	["plays/shoe_b"] = {
		landmark = true,
		make = function(make)
			return shoe(make, TEAMS.b)
		end,
	},
	["plays/ring_a"] = function(make)
		return ring(make, TEAMS.a)
	end,
	["plays/ring_b"] = function(make)
		return ring(make, TEAMS.b)
	end,
	["plays/bulb"] = function(make)
		return {
			make.Craft.lamp(make.Shape.ball(Vector3.new(1.6, 1.6, 1.6), 3):Paint(0xFFD23F), { depth = 0.3 }),
		}
	end,
	["plays/sock"] = function(make)
		local Shape = make.Shape
		-- a ball turned in rings, for a stripe is a ring
		local profile = {}
		for i = 0, 11 do
			local a = i / 11 * math.pi
			table.insert(profile, { math.sin(a) * 0.95, math.cos(a) * 0.95 })
		end
		local sock = Shape.lathe(profile, { sides = 20, colour = CREAM })
		Tint(sock, 0x35C2B0, function(_, y)
			return y > 0.4 and y < 0.63 or y < -0.4 and y > -0.63
		end)
		Tint(sock, 0xFF6F91, function(_, y)
			return math.abs(y) < 0.13
		end)
		-- the end that is turned over everything
		local roll = {}
		for i = 0, 11 do
			local a = i / 11 * math.pi * 1.5 + 0.4
			table.insert(roll, { math.sin(a) * 0.86, math.cos(a) * 0.86, 0.24 + i * 0.012 })
		end
		sock:Add(Shape.tube(roll, 0.17, { sides = 6, smooth = 1, cap = "round", colour = 0x35C2B0 }))
		-- its heel sticks out like a nose
		sock:Add(Shape.ball(Vector3.new(0.5, 0.42, 0.4), 2):Paint(0xFF6F91), 0, -0.12, 0.92)
		local pieces = make.Craft.toon(sock, { unit = 1.9, line = 0.05, strokes = 0, shade = 0.16 })
		for side = -1, 1, 2 do -- two buttons see where it goes
			pieces[1].shape:Add(
				Shape.ball(Vector3.new(0.3, 0.34, 0.12), 2):Paint(0x241726):Turn(-14, side * 20, 0):Bare(),
				side * 0.33,
				0.24,
				0.88
			)
			pieces[1].shape:Add(
				Shape.ball(Vector3.new(0.1, 0.11, 0.05), 1):Paint(0xFFFFFF):Bare(),
				side * 0.33 - 0.05,
				0.31,
				0.95
			)
		end
		return pieces
	end,
}
