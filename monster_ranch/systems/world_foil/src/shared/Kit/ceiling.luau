-- What lies under Foil Fair: here end all balloons that a child ever let go. Between them the roofs of merry-go-rounds.
local Tin = require(script.Parent.Parent.Tin)

-- From below they are the sky of the world underneath: blue on blue, now and then a gold one. Only those who are awake are pink.
local TONES = { Tin.BLUE, Tin.SKY, Tin.GOLD, 0x4F6CE6, Tin.CREAM, Tin.SKY, 0x5B78F2, Tin.SILVER }

-- A crowd of balloons under a lid at height 0, their strings hanging down. free = radius of a hole in the middle.
local function crowd(make, seed: number, free: number)
	local Shape = make.Shape
	local body, face = Shape.new(), Shape.new()
	local random = Shape.stream(seed)
	local count = 0
	for i = 1, 11 do
		local r = 54 * math.sqrt((i - 0.35) / 11)
		local a = i * 2.39996 + seed
		local size = (if i % 3 == 1 then 46 else 27) + 10 * random() -- large and small ones, or it is a heap of beads
		if r < free then
			continue
		end
		count += 1
		if i == 2 or i == 6 or i == 9 then
			-- What everybody carries home from a fair: a star, a heart. They float flat, to be known from above and below.
			local star = i ~= 6
			local shape = Shape.slab(
				if star then Shape.Outline.star(5, 31, 15, 0.7) else Shape.Outline.heart(56, 20),
				1,
				{ puff = 8, rings = 3, colour = if star then Tin.GOLD else Tin.PINK }
			)
			body:Add(
				shape:Turn(-90 + 9 * (i % 3), i * 50, 0),
				math.cos(a) * r,
				if star then 3 else 1,
				math.sin(a) * r
			)
			continue
		end
		local x, z = math.cos(a) * r, math.sin(a) * r
		local y = -size * 0.5 - 5 * random()
		local awake = i % 4 == 1
		local tone = if awake then Tin.PINK else TONES[(i * 3 + seed) % #TONES + 1]
		local one = Shape.lathe({
			{ 0, 0.53 },
			{ 0.36, 0.42 },
			{ 0.5, 0.06 },
			{ 0.38, -0.3 },
			{ 0.07, -0.58 },
			{ 0.14, -0.7 },
			{ 0, -0.62 },
		}, { sides = if awake then 13 else 9, smooth = 1, colour = tone }):Scale(size) -- there are ten lids of them
		if awake then
			-- This one looks down: who comes there?
			local nap = i % 8 == 1
			local print = Tin.face(Shape, one, {
				y = size * 0.06,
				apart = size * 0.15,
				size = size * 0.19,
				mood = if nap then "shut" else "wide",
				mouth = if nap then "smile" elseif i % 3 == 0 then "laugh" else "o",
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
			local body, face = crowd(make, 3, 38)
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
					math.cos(a) * 37,
					-8 - 3 * (i % 4),
					math.sin(a) * 37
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
			}, {
				sides = 32,
				colour = Tin.CREAM,
				soft = 60,
				wave = function(a: number, t: number): number -- eight fat ribs, blown up
					return if t < 0.45 then 0.94 + 0.09 * math.abs(math.sin(a * 4)) else 1
				end,
			})
			roof:Split(function(x, _, z)
				return math.sin(math.atan2(z, x) * 4)
			end, Tin.GOLD)
			-- Its underside is what one flies towards: calm, two blues.
			roof:Paint(function(x, y, z, _, ny, _, colour)
				if ny > -0.2 or y > 2 then
					return colour
				end
				return if math.sin(math.atan2(z, x) * 4) > 0 then Tin.BLUE else 0x5672EA
			end)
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
						{ colour = if i % 2 == 0 then Tin.CREAM else Tin.GOLD }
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
				if i % 2 == 0 then
					table.insert(lamps, { math.cos(a) * 48, -4.5, math.sin(a) * 48 })
				end
			end
			return Tin.with(
				make,
				Tin.sheen(make, roof, { soft = 35, grain = 7 }),
				nil,
				Tin.lamps(Shape, lamps, 3.2, { Tin.WARM })
			)
		end,
	},

	-- The hook of a prize machine, on a cable from 0 down to -70. It has never caught anything.
	["foil/claw"] = function(make)
		local Shape = make.Shape
		local claw = Shape.tube({ { 0, 0, 0 }, { 0, -40, 0 } }, 1.2, { sides = 6, colour = Tin.BLUE })
		-- Its face is in its palm: that is what one sees from below.
		local palm = Shape.ball(Vector3.new(25, 23, 25), 4):Paint(Tin.PINK)
		claw:Add(palm, 0, -46, 0)
		for i = 0, 2 do
			local a = i / 3 * 360 + 90 -- none in front of its face
			claw:Add(Shape.tube({ { 9, -50, 0 }, { 19, -57, 0 }, { 19, -67, 0 }, { 8, -76, 0 } }, function(t)
				return 2.6 - 1.2 * t
			end, { sides = 6, smooth = 2, colour = Tin.SILVER, cap = "point" }):Turn(0, a, 0))
		end
		-- Its palm to the front, the face on it, and back again.
		claw:Move(0, 46, 0):Turn(-58, 0, 0)
		local pieces = Tin.sheen(make, claw)
		make.Craft.Faces.put(pieces[1].shape, {
			y = 2,
			size = 8,
			apart = 0.64,
			sides = 14,
			mouth = "o",
			wide = 0.7,
			drop = 0.95,
			iris = 0x3F6BE8,
			cheeks = 0xFFA6D0,
			look = { 0, -0.2 },
		})
		pieces[1].shape:Turn(58, 0, 0):Move(0, -46, 0)
		return pieces
	end,
}
