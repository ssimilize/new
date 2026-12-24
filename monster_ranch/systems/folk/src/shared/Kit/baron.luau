--[[
	Baron Most on his own two feet, on the rig of all folk (the one who rides his vacuum is systems/story, Kit/most: the same coat, the same
	moustache, the same eyes). What he wears comes in pieces, because in each land another one of them is far too large:
	  toon/folk_baron, _head, _arm, _foot     coat, bald head, sleeve with a white glove, a slipper (Plush: far too large)
	  toon/baron_hat                          the funnel he wears; origin = its rim, on top of the head (Toon)
	  toon/baron_nose                         a nose that hangs a little; origin = its bridge, front +z (Jelly)
]]
local Dress = require(script.Parent.Parent.Dress)
local dress, face, glove = Dress.dress, Dress.face, Dress.glove

local PLUM, MUSTARD, CREAM, SKIN = 0x7A3FD0, 0xFFC52E, 0xFFF6E0, 0xFFC19A
local BRASS, RED, NIGHT, ROSE = 0xFFB02E, 0xFF4F5E, 0x33204A, 0xFF7E6B

local kit = {}

kit["toon/folk_baron"] = function(make)
	local Shape = make.Shape
	local man = Shape.lathe({
		{ 0, 3.1 },
		{ 0.62, 2.95 },
		{ 0.95, 2.35 },
		{ 1.55, 1.2 },
		{ 1.8, 0.3 },
		{ 1.62, -0.35 },
		{ 0, -0.45 },
	}, { sides = 13, smooth = 1, colour = PLUM }):Scale(1, 1, 0.92)
	man:Split(function(x, y, z)
		return if z > 0.2 then 0.62 - math.abs(x) - 0.12 * (3 - y) else -1
	end, CREAM)
	man:Split(function(_, y)
		return 0.12 - y
	end, MUSTARD)
	for index = 0, 2 do
		local y = 0.75 + index * 0.68
		man:Add(Shape.ball(Vector3.new(0.34, 0.34, 0.2), 1):Paint(MUSTARD), 0, y, man:Front(0, y))
	end
	-- The collar, far too large for him everywhere.
	man:Add(
		Shape.lathe({ { 0.6, 0 }, { 1.4, 0.7 }, { 1.56, 0.58 }, { 0.8, -0.35 }, { 0.6, 0 } }, {
			sides = 12,
			smooth = 1,
			colour = CREAM,
			wave = function(a)
				return 1 + 0.1 * math.sin(a * 7)
			end,
		}),
		0,
		2.55,
		-0.05
	)
	return dress(make, man, 3.4, 0.09)
end

kit["toon/folk_baron_head"] = function(make)
	local Shape = make.Shape
	local head = Shape.ball(Vector3.new(2.5, 2.35, 2.35), 3):Paint(SKIN):Move(0, 1.15, 0)
	for side = -1, 1, 2 do
		head:Add(Shape.ball(Vector3.new(0.5, 0.75, 0.4), 1):Paint(0xFFAE8A), side * 1.24, 1.1, -0.1)
		head:Add(
			Shape.puff(
				{ { 0, 0, 0, 0.42 }, { side * 0.3, 0.24, -0.1, 0.3 }, { side * 0.2, -0.26, -0.1, 0.28 } },
				{ detail = 1 }
			):Paint(NIGHT),
			side * 1.12,
			1.6,
			-0.25
		)
		-- The moustache, twice as wide as he is.
		head:Add(Shape.tube({
			{ side * 0.05, 0.62, 1.32 },
			{ side * 0.8, 0.42, 1.42 },
			{ side * 1.7, 0.5, 1.2 },
			{ side * 2.4, 1.05, 0.96 },
			{ side * 2.3, 1.55, 0.94 },
			{ side * 1.95, 1.42, 0.98 },
		}, function(share)
			return 0.1
				+ 0.34 * math.sin(math.min(1, share * 1.5 + 0.12) * math.pi * 0.62) * (1 - share * 0.72)
		end, { sides = 6, smooth = 1, cap = "round", colour = NIGHT }))
	end
	return face(make, head, 2.6, 0.085, {
		y = 1.5,
		size = 0.74,
		apart = 0.6,
		sides = 10,
		iris = 0x3BC27A,
		angle = 0.5,
		lid = 0.12,
		brow = 14,
		hair = NIGHT,
		thick = 0.24,
		mouth = false,
		cheeks = 0xFF8F86,
		skin = 0xFFB28C,
	})
end

kit["toon/folk_baron_arm"] = function(make)
	local Shape = make.Shape
	local arm = Shape.tube({ { 0, 0.1, 0 }, { 0.1, -0.8, 0.1 }, { 0, -1.45, 0.2 } }, function(share)
		return 0.44 - share * 0.1
	end, { sides = 8, smooth = 1, colour = PLUM })
	arm:Add(
		Shape.lathe(
			{ { 0.34, 0 }, { 0.58, -0.1 }, { 0.56, -0.36 }, { 0.3, -0.42 } },
			{ sides = 9, smooth = 1, colour = MUSTARD }
		),
		0,
		-1.2,
		0.18
	)
	arm:Add(glove(Shape, 1, CREAM), 0, -1.85, 0.25)
	return dress(make, arm, 2, 0.08)
end

-- A slipper of plush with a pompon and a heel that is trodden down. Its sole lies 0.42 below the ankle.
kit["toon/folk_baron_foot"] = function(make)
	local Shape = make.Shape
	local foot = Shape.tube({ { 0, 0.85, 0 }, { 0, 0, 0 } }, 0.36, { sides = 7, colour = MUSTARD })
	foot:Split(function(_, y)
		return math.sin(y * 9)
	end, PLUM)
	foot:Add(Shape.ball(Vector3.new(1.12, 0.84, 2.1), 2, 2.3):Paint(RED), 0, 0, 0.52)
	foot:Add(Shape.ball(Vector3.new(0.86, 0.3, 0.8), 1):Paint(CREAM), 0, 0.28, -0.12)
	foot:Add(
		Shape.puff({
			{ 0, 0, 0, 0.26 },
			{ 0.2, 0.06, 0.04, 0.18 },
			{ -0.2, 0.06, 0.04, 0.18 },
			{ 0, 0.18, 0, 0.18 },
			{ 0, 0.04, 0.2, 0.18 },
		}, { detail = 1 }):Paint(CREAM),
		0,
		0.46,
		0.98
	)
	return dress(make, foot, 1.9, 0.07)
end

kit["toon/baron_hat"] = function(make)
	local Shape = make.Shape
	local hat = Shape.lathe({
		{ 0.2, 3.85 },
		{ 0.34, 3.65 },
		{ 0.3, 2.2 },
		{ 0.55, 1.65 },
		{ 1.46, 0.28 },
		{ 1.7, 0.06 },
		{ 1.56, -0.1 },
		{ 0.9, 0.5 },
		{ 0, 0.6 },
	}, { sides = 16, smooth = 1, colour = BRASS })
	hat:Split(function(x, y, z)
		return if x * x + z * z > 0.72 * (1.62 - y) ^ 2 then 0.24 - math.abs(y - 0.74) else -1
	end, RED)
	return dress(make, hat:Bend(16, 70), 3.4, 0.1)
end

kit["toon/baron_nose"] = function(make)
	local Shape = make.Shape
	-- A drop that would like to be a pear: small between the eyes, fat below.
	local nose = Shape.puff({
		{ 0, 0.02, 0.1, 0.2 },
		{ 0, -0.16, 0.24, 0.32 },
		{ 0, -0.36, 0.38, 0.42 },
		{ -0.24, -0.4, 0.22, 0.2 },
		{ 0.24, -0.4, 0.22, 0.2 },
	}, { detail = 2 }):Paint(ROSE)
	nose:Paint(0xFF6A5C, function(_, y)
		return y < -0.46
	end)
	return dress(make, nose, 1, 0.05)
end

return kit
