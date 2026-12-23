-- What lies under Foil Fair: here end all balloons that a child ever let go. Between them the roofs of merry-go-rounds.
local Tin = require(script.Parent.Parent.Tin)

local TONES = { Tin.PINK, Tin.CYAN, Tin.GOLD, Tin.VIOLET, Tin.LIME, Tin.RED, Tin.SILVER, Tin.ORANGE }

-- A crowd of balloons under a lid at height 0, their strings hanging down. free = radius of a hole in the middle.
local function crowd(make, seed: number, free: number)
	local Shape = make.Shape
	local body, face = Shape.new(), Shape.new()
	local random = Shape.stream(seed)
	local count = 0
	for i = 1, 15 do
		local r = 56 * math.sqrt((i - 0.35) / 15)
		local a = i * 2.39996 + seed
		local size = 29 + 14 * random()
		if r < free then
			continue
		end
		count += 1
		local x, z = math.cos(a) * r, math.sin(a) * r
		local y = -size * 0.5 - 5 * random()
		local tone = TONES[(i * 3 + seed) % #TONES + 1]
		local one = Shape.lathe({
			{ 0, 0.53 },
			{ 0.36, 0.42 },
			{ 0.5, 0.06 },
			{ 0.38, -0.3 },
			{ 0.07, -0.58 },
			{ 0.14, -0.7 },
			{ 0, -0.62 },
		}, { sides = 10, smooth = 1, colour = tone }):Scale(size)
		local awake = i % 2 == 0
		if awake then
			-- This one looks down: who comes there?
			local nap = i % 6 == 2
			local print = Tin.face(Shape, one, {
				y = size * 0.06,
				apart = size * 0.15,
				size = size * 0.19,
				mood = if nap then "shut" else "wide",
				mouth = if nap then "smile" elseif i % 4 == 0 then "laugh" else "o",
				look = { 0, -0.6 },
				low = size * 0.21,
				lash = false,
			})
			local tilt, yaw = 48 + 14 * random(), math.deg(math.pi / 2 - a) + 40 * random() - 20
			one:Turn(tilt, yaw, 0)
			face:Add(print:Turn(tilt, yaw, 0), x, y, z)
		elseif free == 0 then
			local print = Tin.glint(Shape, one, -size * 0.2, size * 0.14, size * 0.2, Shape.new())
			local yaw = random() * 360
			one:Turn(0, yaw, 0)
			face:Add(print:Turn(0, yaw, 0), x, y, z)
		end
		body:Add(one, x, y, z)
		if not awake and free == 0 then
			local long = 16 + 20 * random()
			body:Add(Shape.tube({
				{ x, y - size * 0.6, z },
				{ x + 3 * random(), y - size * 0.6 - long * 0.5, z - 2 },
				{ x - 2, y - size * 0.6 - long, z + 2 * random() },
			}, 0.24, { sides = 3, colour = Tin.SILVER }):Minor())
		end
	end
	return body, face
end

return {
	-- 124 across, the lid at 0, balloons and strings down to -60.
	["foil/lost"] = {
		landmark = true,
		make = function(make)
			local body, face = crowd(make, 3, 0)
			return Tin.with(make, Tin.sheen(make, body), face)
		end,
	},
	-- The same place after somebody flew through: scraps, and the rest of them look into the hole.
	["foil/lost_hole"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local body, face = crowd(make, 3, 27)
			for i = 0, 7 do
				local a = i / 8 * 2 * math.pi
				local size = 7 + 4 * (i % 3)
				body:Add(
					Shape.sheet(size, size * 1.5, {
						cells = { 2, 3 },
						thick = 0.5,
						colour = TONES[i % #TONES + 1],
						height = function(u, v)
							return math.sin(v * 5 + i) * size * 0.2 - (u - 0.5) ^ 2 * size
						end,
					}):Turn(50 - 20 * (i % 3), 90 - math.deg(a), 20 * (i % 2)),
					math.cos(a) * 25,
					-8 - 3 * (i % 4),
					math.sin(a) * 25
				)
			end
			return Tin.with(make, Tin.sheen(make, body), face)
		end,
	},

	-- The roof of a merry-go-round, 120 across, seen from below and from above; its middle at the origin. It turns.
	["foil/canopy"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local roof = Shape.lathe({
				{ 0, 24 },
				{ 8, 20 },
				{ 34, 9 },
				{ 59, 2 },
				{ 61, -2 },
				{ 57, -5 },
				{ 30, 1 },
				{ 9, -2 },
				{ 7, -20 },
				{ 0, -22 },
			}, { sides = 32, colour = Tin.SILVER, soft = 30 })
			roof:Split(function(x, _, z)
				return math.sin(math.atan2(z, x) * 8)
			end, Tin.PINK)
			roof:Paint(Tin.GOLD, function(x, y, z)
				return x * x + z * z < 110 and y < 0
			end)
			-- Scallops around the rim, and a star over the middle.
			for i = 0, 15 do
				local a = i / 16 * 2 * math.pi
				roof:Add(
					Shape.slab(
						Shape.Outline.circle(12, 9),
						2,
						{ colour = if i % 2 == 0 then Tin.CYAN else Tin.GOLD }
					)
						:Turn(0, 90 - math.deg(a), 0),
					math.cos(a) * 60.5,
					-9,
					math.sin(a) * 60.5
				)
			end
			roof:Add(
				Shape.slab(Shape.Outline.star(5, 9, 5, 0.6), 1, { puff = 2.6, rings = 2, colour = Tin.GOLD }),
				0,
				32,
				0
			)
			local lamps = {}
			for i = 0, 15 do
				local a = i / 16 * 2 * math.pi
				for k = 1, 2 do
					table.insert(
						lamps,
						{ math.cos(a) * 24 * k, if k == 1 then -1.5 else -4.5, math.sin(a) * 24 * k }
					)
				end
			end
			return Tin.with(
				make,
				Tin.sheen(make, roof, { soft = 35 }),
				nil,
				Tin.lamps(Shape, lamps, 3.2, { Tin.WARM, 0x9DF1FF, 0xFF8AD0 })
			)
		end,
	},

	-- The ride under it: a gold pole through a foil horse with a horn, 24 long, hangs from 0.
	["foil/unicorn"] = function(make)
		local Shape = make.Shape
		local one = Tin.sausage(
			Shape,
			{ 0, -30, -8 },
			{ 0, -29, 7 },
			5,
			Tin.SILVER,
			{ sides = 8, smooth = 1 }
		)
		one:Add(Tin.sausage(Shape, { 0, -29, 5 }, { 0, -17, 11 }, 3.3, Tin.SILVER, { sides = 6, smooth = 1 }))
		one:Add(Shape.ball(Vector3.new(6.4, 6.4, 9.5), 2):Paint(Tin.SILVER):Turn(24, 0, 0), 0, -15, 13)
		for i, at in { { 2.6, 6, 26 }, { -2.6, 5, -34 }, { 2.6, -7, 30 }, { -2.6, -7, -20 } } do
			local r = math.rad(at[3])
			one:Add(
				Tin.sausage(
					Shape,
					{ at[1], -31, at[2] },
					{ at[1], -31 - 11 * math.cos(r), at[2] + 11 * math.sin(r) },
					1.8,
					if i % 2 == 0 then Tin.SILVER else 0xD7C6FF,
					{ sides = 5, smooth = 1 }
				)
			)
		end
		-- Mane and tail of round balloons, in all colours.
		for i = 0, 3 do
			one:Add(
				Shape.ball(4.6 - 0.3 * i, 1):Soft(180):Paint(TONES[i + 1]),
				0,
				-12 - i * 3.6,
				8.4 - i * 1.4
			)
			one:Add(
				Shape.ball(4 - 0.4 * i, 2):Paint(TONES[i + 1]),
				0,
				-28 - i * 2.8,
				-10.5 - 1.6 * math.sin(i)
			)
		end
		one:Add(
			Shape.lathe({ { 0, 8 }, { 1.4, 0 }, { 0, 0 } }, { sides = 6, colour = Tin.GOLD }):Turn(24, 0, 0),
			0,
			-12.4,
			14.6
		)
		one:Add(Shape.tube({ { 0, 0, 0 }, { 0, -46, 0 } }, 0.9, { sides = 6, colour = Tin.GOLD }))
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Tin.eye(Shape, 2, side, {}):Turn(0, side * 74, 0), side * 3.15, -14, 13.6)
		end
		return Tin.with(make, Tin.sheen(make, one), face)
	end,

	-- The hook of a prize machine, on a cable from 0 down to -70. It has never caught anything.
	["foil/claw"] = function(make)
		local Shape = make.Shape
		local claw = Shape.tube({ { 0, 0, 0 }, { 0, -40, 0 } }, 1.2, { sides = 6, colour = Tin.VIOLET })
		-- Its face is in its palm: that is what one sees from below.
		local palm = Shape.ball(Vector3.new(25, 22, 24), 3):Paint(Tin.PINK)
		local face = Tin.face(Shape, palm, {
			y = 2,
			apart = 4.4,
			size = 5.4,
			mouth = "o",
			mood = "wide",
			low = 6,
			look = { 0, -0.4 },
			lash = false,
		}):Turn(58, 0, 0)
		face:Move(0, -46, 0)
		claw:Add(palm, 0, -46, 0)
		for i = 0, 2 do
			local a = i / 3 * 360 + 30
			claw:Add(Shape.tube({ { 9, -50, 0 }, { 19, -57, 0 }, { 19, -67, 0 }, { 8, -76, 0 } }, function(t)
				return 2.6 - 1.2 * t
			end, { sides = 6, smooth = 2, colour = Tin.SILVER, cap = "point" }):Turn(0, a, 0))
		end
		return Tin.with(make, Tin.sheen(make, claw), face)
	end,
}
