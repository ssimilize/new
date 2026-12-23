-- What one meets on the way through Clay Canyon: the two hands and their mountain, the face in the wall.
local Clay = require(script.Parent.Parent.Clay)

local RED, OCHRE, CREAM, TEAL, BROWN = Clay.RED, Clay.OCHRE, Clay.CREAM, Clay.TEAL, Clay.BROWN
local SKIN = 0xF6C6A2

--[[
	A hand of 220 studs in the plane z = 0, seen from its back; its fingers point to -x. The origin lies between its first and
	its second finger: 70 studs of room there. The sleeve goes off to +x. The other hand is this one turned over.
]]
local function hand(make)
	local Shape = make.Shape
	local out = Shape.ball(Vector3.new(112, 118, 50), 4, 2.7):Paint(SKIN):Move(112, 0, 0)
	local front = Shape.new()
	-- root, knuckle, tip of each finger; how thick
	for i, finger in
		{
			{ { 96, 40, 0 }, { 42, 58, 9 }, { -20, 50, 0 }, { -50, 42, -8 }, 16.5 },
			{ { 86, -30, 0 }, { 30, -58, 9 }, { -26, -56, 0 }, { -54, -46, -8 }, 17 },
			{ { 104, -44, 0 }, { 56, -88, 4 }, { 8, -96, -4 }, { -18, -92, -12 }, 15 },
			{ { 130, 40, 0 }, { 104, 88, 4 }, { 68, 106, -2 }, { 46, 104, -8 }, 16 },
		}
	do
		out:Add(Shape.tube({ finger[1], finger[2], finger[3], finger[4] }, function(t)
			return finger[5] * (1 - 0.1 * t + 0.09 * math.cos((t - 0.36) * 4 * math.pi))
		end, { sides = 9, smooth = 2, cap = "round", colour = SKIN, soft = 180 }))
		-- Nails that somebody painted.
		local tip = finger[4]
		front:Add(
			Clay.dome(Shape, 20, 17, 4, if i % 2 == 0 then TEAL else RED, 9),
			tip[1] - 2,
			tip[2],
			tip[3] + finger[5] * 0.8
		)
	end
	-- The sleeve: a striped cuff with a button.
	for i, row in { { 44, 34, TEAL }, { 50, 24, CREAM }, { 48, 40, TEAL } } do
		out:Add(
			Shape.lathe({
				{ 0, 0 },
				{ row[1] * 0.92, 0 },
				{ row[1], row[2] * 0.4 },
				{ row[1] * 0.92, row[2] },
				{ 0, row[2] },
			}, { sides = 14, colour = row[3] })
				:Scale(1.1, 1, 0.66)
				:Turn(0, 0, -90),
			({ 152, 180, 200 })[i],
			0,
			0
		)
	end
	front:Add(Clay.dome(Shape, 20, 20, 6, OCHRE, 10), 193, 0, 31)
	return Clay.done(
		make,
		out,
		front,
		{ unit = 90, dents = 3, print = 0.12, fine = 0.6, lumps = 0.012, seed = 3 }
	)
end

-- What the hands are making, about 120 wide and 150 high, its foot at 0.
local function mound(rows: any, more: (any, any, any) -> ())
	return {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local body = Shape.lathe(rows, {
				sides = 16,
				smooth = 1,
				colour = RED,
				wave = function(a, t)
					return 1 + 0.05 * math.sin(a * 3 + t * 4) + 0.03 * math.sin(a * 7)
				end,
			})
			for i, at in { 16, 30, 60, 72 } do
				body:Split(function(x, y, z)
					return y - at + 0.12 * x - 0.08 * z
				end, if i % 2 == 1 then OCHRE else RED)
			end
			local front = Shape.new()
			more(Shape, body, front)
			return Clay.done(
				make,
				body,
				front,
				{ unit = 70, dents = 3, print = 0.13, fine = 0.45, lumps = 0.025, seed = 8 }
			)
		end,
	}
end

-- The wall with the face, 96 across, facing +z; the origin is its middle.
local function wall(fill: (any, any, any) -> any, o: any)
	return {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local plate = Shape.ball(Vector3.new(96, 92, 34), 4, 3.2):Paint(o.colour)
			local front = fill(make, Shape, plate)
			return Clay.done(make, plate, front, {
				unit = 80,
				dents = o.dents or 2,
				print = o.print or 0.1,
				fine = 0.4,
				lumps = o.lumps or 0.012,
				seed = o.seed,
			})
		end,
	}
end

return {
	["clay/hand"] = { landmark = true, make = hand },
	-- First it is a heap ...
	["clay/mound_1"] = mound(
		{ { 0, 0 }, { 60, 0 }, { 62, 16 }, { 46, 50 }, { 30, 74 }, { 16, 86 }, { 0, 90 } },
		function() end
	),
	-- ... then a mountain, with snow, and pleased about it ...
	["clay/mound_2"] = mound(
		{ { 0, 0 }, { 58, 0 }, { 54, 18 }, { 40, 58 }, { 24, 104 }, { 9, 138 }, { 0, 146 } },
		function(Shape, body, front)
			body:Split(function(x, y)
				return y - 100 + 0.2 * x
			end, Clay.WHITE)
			front:Add(Clay.face(Shape, body, 0, 58, 17, { mouth = "smile", wide = 1.4, drop = 1 }))
		end
	),
	-- ... and then it has ears. Nobody had planned that.
	["clay/mound_3"] = mound({
		{ 0, 0 },
		{ 56, 0 },
		{ 58, 18 },
		{ 46, 46 },
		{ 34, 66 },
		{ 42, 86 },
		{ 40, 112 },
		{ 24, 130 },
		{ 0, 134 },
	}, function(Shape, body, front)
		for _, side in { -1, 1 } do
			body:Add(
				Clay.roll(
					Shape,
					{ { side * 20, 122, 0 }, { side * 28, 158, -4 }, { side * 42, 176, 4 } },
					function(t)
						return 11 - 4 * t
					end,
					RED,
					8
				)
			)
		end
		front:Add(
			Clay.face(
				Shape,
				body,
				0,
				100,
				19,
				{ apart = 0.62, mouth = "laugh", wide = 1.2, drop = 0.7, teeth = 2, look = { 0, 0.2 } }
			)
		)
	end),

	-- He is proud of his nose.
	["clay/face_1"] = wall(function(_, Shape, plate)
		plate:Add(Shape.ball(Vector3.new(24, 26, 34), 4, 2.2):Paint(RED), 0, -6, 20)
		return Clay.face(Shape, plate, 0, 16, 22, {
			apart = 0.92,
			mouth = "smile",
			wide = 1.8,
			drop = 2,
			brow = -14,
			hair = BROWN,
			look = { 0, 0.3 },
		})
	end, { colour = OCHRE, seed = 1 }),
	-- Then a thumb came.
	["clay/face_2"] = wall(function(_, Shape, plate)
		-- The print, as large as the face was, with all its lines.
		plate:Warp(function(x, y, z)
			local far = math.sqrt((x / 0.86) ^ 2 + y * y) / 34
			if z > 0 and far < 1.5 then
				return x, y, z - 20 * math.max(0, 1 - far * far) + 6 * math.exp(-((far - 1.12) * 4) ^ 2)
			end
			return x, y, z
		end)
		local front = Shape.new()
		for i = 1, 4 do
			local points = {}
			for k = 0, 15 do
				local a = k / 16 * 2 * math.pi
				local x, y = math.cos(a) * i * 6.2 * 0.8, math.sin(a) * i * 6.2 - 2
				points[k + 1] = { x, y, (plate:Front(x, y) or 0) + 0.3 }
			end
			front:Add(
				Shape.tube(points, 1.1, { closed = true, smooth = 1, sides = 4, colour = BROWN, soft = 180 })
			)
		end
		-- What came out at the sides: one eye here, one there. He takes it well.
		front:Add(Clay.eye(Shape, 18, { look = { 0.8, -0.4 } }):Turn(0, -24, 20), -36, 24, 14)
		front:Add(Clay.eye(Shape, 15, { look = { -0.8, 0.3 } }):Turn(0, 24, -12), 37, -18, 13)
		return front
	end, { colour = OCHRE, seed = 1, dents = 2, lumps = 0.03 }),
	-- And made him anew: a cat. He was always one inside.
	["clay/face_3"] = wall(function(_, Shape, plate)
		for _, side in { -1, 1 } do
			plate:Add(
				Shape.lathe({ { 0, 34 }, { 5, 28 }, { 19, 0 }, { 0, 0 } }, { sides = 9, colour = OCHRE })
					:Scale(1, 1, 0.5)
					:Turn(0, 0, -side * 20),
				side * 28,
				34,
				0
			)
		end
		plate:Paint(CREAM, function(x, y)
			return x * x / 900 + (y + 16) ^ 2 / 400 < 1
		end)
		local front =
			Clay.face(Shape, plate, 0, 12, 24, { apart = 0.85, mouth = false, look = { 0, 0 }, pupil = 0.62 })
		Clay.on(plate, Shape.ball(Vector3.new(12, 8, 9), 2):Paint(Clay.PINK), 0, -5, front, 2)
		for _, side in { -1, 1 } do
			Clay.on(
				plate,
				Clay.line(Shape, { { -side * 8, 5 }, { -side, -4 }, { side * 8, 1 } }, 1.4),
				side * 9,
				-15,
				front,
				1
			)
			for k = -1, 1 do
				front:Add(
					Clay.roll(
						Shape,
						{ { side * 24, -10 + k * 6, 17 }, { side * 58, -8 + k * 13, 21 } },
						1.2,
						BROWN,
						4
					)
				)
			end
		end
		return front
	end, { colour = OCHRE, seed = 4 }),
	-- The thumb itself, 150 long: its tip is the origin, it presses towards -z.
	["clay/thumb"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local thumb = Shape.tube(
				{ { 0, 0, 24 }, { 0, 4, 60 }, { 0, 16, 110 }, { 0, 40, 160 } },
				function(t)
					return 27 + 5 * math.sin(t * math.pi * 1.4)
				end,
				{ sides = 12, smooth = 2, cap = "round", colour = SKIN, soft = 180 }
			)
			local front = Clay.dome(Shape, 32, 40, 6, TEAL, 12):Turn(-90, 0, 0):Move(0, 25, 26)
			return Clay.done(make, thumb, front, { unit = 60, dents = 4, print = 0.12, fine = 0.3, seed = 2 })
		end,
	},
	-- The target on which the goat practises, 44 across, facing +z, with a hat stand that is somebody.
	["clay/target"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i, row in { { 22, CREAM }, { 16, RED }, { 10, CREAM }, { 4.6, TEAL } } do
			out:Add(Clay.slab(Shape, row[1], 4, row[2], i, 13):Turn(90, 0, 0), 0, 0, i * 1.6)
		end
		return Clay.craft(make, out, { unit = 26, dents = 1, print = 0.12, fine = 0.7 })
	end,
	-- The wheel of the film: a ring one flies through, 140 across, 24 deep, with a slit between two of its twelve places.
	["clay/zoetrope"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local ring = Shape.lathe(
				{ { 65, -13 }, { 72, -13 }, { 72, 13 }, { 65, 13 }, { 65, -13 } },
				{ sides = 24, colour = OCHRE, open = true }
			)
			ring:Paint(RED, function(x, _, z)
				return math.floor((math.atan2(z, x) / math.pi + 1) * 12) % 2 == 0
			end)
			ring:Turn(90, 0, 0)
			for i = 0, 11 do
				local a = (i + 0.5) / 12 * 2 * math.pi
				ring:Add(
					Shape.ball(9, 2):Paint(if i % 2 == 0 then TEAL else CREAM),
					math.cos(a) * 73,
					math.sin(a) * 73,
					9
				)
			end
			return Clay.craft(make, ring, { unit = 40, dents = 0, print = 0.12, fine = 0.9 })
		end,
	},
	-- A pin, 20 high, front +z. It knows what is coming.
	["clay/pin"] = function(make)
		local Shape = make.Shape
		local pin = Shape.lathe({
			{ 0, 0 },
			{ 2.4, 0 },
			{ 4.4, 5 },
			{ 3.6, 10 },
			{ 1.9, 14 },
			{ 3, 17.4 },
			{ 2, 20 },
			{ 0, 20.6 },
		}, { sides = 11, smooth = 1, colour = CREAM })
		pin:Split(function(_, y)
			return 0.8 - math.abs(y - 13.6)
		end, RED)
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Clay.eye(Shape, 2.8, { look = { 0, 0.2 }, pupil = 0.34 }), side * 1.6, 9, 3)
		end
		face:Add(Clay.mouth(Shape, 2.2, 2.2, {}), 0, 6.6, 4.1)
		return Clay.done(make, pin, face, { unit = 9, dents = 0, print = 0.13, fine = 0.6 })
	end,
}
