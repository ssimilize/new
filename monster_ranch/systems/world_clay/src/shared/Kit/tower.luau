-- The tower: a totem of pots as big as town halls, each with a face, each 100 high. Origin in the middle of the foot.
local Clay = require(script.Parent.Parent.Clay)

-- profile: { radius, height } over 100 studs. arms: "hips" "up" "none".
local function pot(make, seed: number, colours: any, profile: any, face: any, more: ((any, any) -> ())?)
	local Shape = make.Shape
	local body = Shape.lathe(profile, {
		sides = 18,
		smooth = 1,
		colour = colours[1],
		wave = function(a, t)
			return 1 + 0.025 * math.sin(a * 2 + seed + t * 3)
		end,
	})
	-- Painted bands, laid on by hand.
	body:Split(function(x, y, z)
		local a = math.atan2(z, x)
		return 4.6 - math.abs(y - 17 - 2.6 * math.sin(a * 6 + seed))
	end, colours[2])
	body:Split(function(x, y, z)
		local a = math.atan2(z, x)
		return 3 - math.abs(y - 87 - 1.4 * math.sin(a * 9))
	end, colours[3])
	local front = Clay.face(Shape, body, 0, face.y or 58, face.size or 22, face)
	-- A nose one could sit on.
	if face.nose then
		Clay.on(
			body,
			Shape.ball(Vector3.new(face.nose, face.nose * 0.9, face.nose), 3):Paint(colours[2]):Minor(),
			0,
			(face.y or 58) - (face.size or 22) * 0.42,
			front,
			face.nose * 0.2
		)
	end
	if more then
		more(body, front)
	end
	return Clay.done(
		make,
		body,
		front,
		{ unit = 70, dents = 3, print = 0.12, fine = 0.4, lumps = 0.014, seed = seed }
	)
end

-- An arm that is also a handle, on the side `side`.
local function handle(Shape, side: number, points: any, r: number, colour)
	local list = {}
	for i, p in points do
		list[i] = { p[1] * side, p[2], p[3] or 0 }
	end
	return Clay.roll(Shape, list, r, colour, 7)
end

return {
	-- He was first here, and he does not like what was put on his head.
	["clay/pot_grump"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			return pot(make, 1, { Clay.RED, Clay.OCHRE, Clay.CREAM }, {
				{ 0, 0 },
				{ 30, 0 },
				{ 38, 12 },
				{ 43, 38 },
				{ 40, 66 },
				{ 30, 84 },
				{ 33, 96 },
				{ 30, 100 },
				{ 0, 100 },
			}, {
				y = 60,
				size = 21,
				brow = 20,
				mouth = "grump",
				wide = 1.7,
				drop = 1.15,
				cheeks = false,
				nose = 15,
				look = { 0, 0.2 },
				hair = Clay.BROWN,
			}, function(body)
				for _, side in { -1, 1 } do
					body:Add(
						handle(
							Shape,
							side,
							{ { 38, 66 }, { 54, 60 }, { 55, 40 }, { 40, 30, 10 } },
							5.4,
							Clay.BROWN
						)
					)
				end
			end)
		end,
	},
	-- She finds everything funny, above all him.
	["clay/pot_grin"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			return pot(make, 2, { Clay.TEAL, Clay.CREAM, Clay.RED }, {
				{ 0, 0 },
				{ 28, 0 },
				{ 31, 8 },
				{ 40, 30 },
				{ 40, 62 },
				{ 33, 82 },
				{ 31, 92 },
				{ 34, 100 },
				{ 0, 100 },
			}, {
				y = 64,
				size = 20,
				mouth = "laugh",
				wide = 2,
				drop = 0.75,
				teeth = 2,
				cheeks = Clay.PINK,
				look = { 0, -0.3 },
			}, function(body)
				for _, side in { -1, 1 } do
					body:Add(
						handle(
							Shape,
							side,
							{ { 38, 50 }, { 53, 62 }, { 50, 82 }, { 38, 78, 6 } },
							4.8,
							Clay.OCHRE
						)
					)
					-- Earrings.
					body:Add(Shape.ball(Vector3.new(10, 12, 8), 2):Paint(Clay.RED), side * 50, 47, 4)
				end
			end)
		end,
	},
	-- He has been asleep since the kiln.
	["clay/pot_nap"] = {
		landmark = true,
		make = function(make)
			return pot(make, 3, { Clay.OCHRE, Clay.BROWN, Clay.TEAL }, {
				{ 0, 0 },
				{ 31, 0 },
				{ 42, 14 },
				{ 45, 34 },
				{ 39, 60 },
				{ 31, 78 },
				{ 31, 90 },
				{ 35, 98 },
				{ 31, 100 },
				{ 0, 100 },
			}, {
				y = 50,
				size = 22,
				sleep = true,
				mouth = "o",
				wide = 1,
				drop = 0.9,
				cheeks = Clay.PINK,
				nose = 13,
			})
		end,
	},
	-- The same one awake: somebody flew by.
	["clay/pot_wow"] = {
		landmark = true,
		make = function(make)
			return pot(make, 3, { Clay.OCHRE, Clay.BROWN, Clay.TEAL }, {
				{ 0, 0 },
				{ 31, 0 },
				{ 42, 14 },
				{ 45, 34 },
				{ 39, 60 },
				{ 31, 78 },
				{ 31, 90 },
				{ 35, 98 },
				{ 31, 100 },
				{ 0, 100 },
			}, {
				y = 54,
				size = 25,
				pupil = 0.36,
				mouth = "o",
				wide = 1.5,
				drop = 1.2,
				cheeks = Clay.PINK,
				nose = 13,
			})
		end,
	},
	-- The top of the totem: a crown of rolls that turns with the wheel above it. 40 high, 90 across.
	["clay/crown"] = function(make)
		local Shape = make.Shape
		local crown = Shape.new()
		for i, row in { { 30, 0, 9, Clay.CREAM }, { 36, 13, 9, Clay.RED }, { 44, 26, 9, Clay.OCHRE } } do
			crown:Add(
				Shape.tube(
					Clay.ring(14, function(a)
						return row[1] * (1 + 0.03 * math.sin(a * 3 + i))
					end),
					row[3],
					{ closed = true, sides = 6, smooth = 1, colour = row[4], soft = 180 }
				):Turn(90, 0, 0),
				0,
				row[2] + 6,
				0
			)
		end
		return Clay.craft(make, crown, { unit = 40, dents = 5, print = 0.14, fine = 0.6 })
	end,
}
