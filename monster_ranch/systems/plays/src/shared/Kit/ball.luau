--[[
	  plays/ball       the ball of light that has a cold: 2 across, stands on the origin and looks to +z. Its ears are not on it
	  plays/ball_ah    the same a moment before it sneezes
	  plays/ear        one ear, its root at the origin, 1.5 long, upright; its inside looks to +z
	  plays/flame      the light on its head: root at the origin
]]
local GOLD, DEEP, NOSE, SCARF = 0xFFC62E, 0xFF9A1F, 0xFF4A4A, 0x3E7BFF

local function body(make, ah: boolean)
	local Shape, Craft = make.Shape, make.Craft
	local ball = Shape.ball(Vector3.new(2, 1.86, 1.92), 8):Paint(GOLD):Move(0, 0.95, 0)
	-- warmer towards its foot, like a lamp of paper
	ball:Split(function(x, y, z)
		return 0.42 + 0.05 * math.sin(math.atan2(x, z) * 9) - y
	end, DEEP)
	for side = -1, 1, 2 do -- two small feet
		ball:Add(Shape.ball(Vector3.new(0.5, 0.26, 0.62), 3):Paint(0xF0721A), side * 0.42, 0.1, 0.28)
	end
	-- a scarf, for it has a cold
	local ring = {}
	for i = 0, 27 do
		local a = i / 28 * 2 * math.pi
		table.insert(ring, { math.sin(a) * 0.92, 0.42 + 0.03 * math.sin(a * 3), math.cos(a) * 0.9 })
	end
	local scarf = Shape.tube(ring, 0.16, { sides = 10, closed = true, colour = SCARF })
	scarf:Split(function(x, _, z) -- knitted in two colours
		return math.sin(math.atan2(x, z) * 9) - 0.72
	end, 0xFFF3DC)
	ball:Add(scarf)
	ball:Add(Shape.ball(Vector3.new(0.36, 0.34, 0.3), 4):Paint(SCARF), 0.5, 0.42, 0.92) -- its knot
	for n, one in { { -16, 0.44, -0.62 }, { 14, 0.62, -0.5 } } do
		local tail = Shape.slab(
			Shape.Outline.smooth({ { -0.1, 0 }, { -0.19, one[3] }, { 0.19, one[3] }, { 0.1, 0 } }, 2),
			0.12,
			{ round = 0.05, steps = 2, colour = SCARF }
		)
		tail:Split(function(_, y)
			return if y < one[3] + 0.2 and y > one[3] + 0.08 then 1 else -1
		end, 0xFFF3DC)
		ball:Add(tail:Turn(-20, 26, one[1]), one[2], 0.4, 0.98 - n * 0.04)
	end
	local pieces = Craft.toon(ball, { unit = 1.9, line = 0.05, strokes = 0, shade = 0.12 })
	local face = pieces[1].shape
	Craft.Faces.put(face, {
		y = 1.2,
		size = 0.52,
		apart = 0.66,
		happy = false,
		lid = if ah then 1 else 0.3,
		angle = -0.7,
		iris = 0x4A2F8F,
		brow = if ah then -26 else -16,
		hair = 0xC96A12,
		mouth = if ah then "o" else "wave",
		wide = if ah then 1.25 else 0.7,
		tall = if ah then 1.35 else nil,
		drop = if ah then 1.15 else 1.05,
		cheeks = 0xFF8A5C,
		sides = 16,
	})
	face:Add(
		Shape.ball(if ah then Vector3.new(0.42, 0.36, 0.34) else Vector3.new(0.34, 0.29, 0.28), 3)
			:Paint(NOSE)
			:Bare(),
		0,
		if ah then 1.12 else 1,
		0.98
	)
	face:Add(
		Shape.ball(Vector3.new(0.12, 0.08, 0.06), 2):Paint(0xFFFFFF):Bare(),
		-0.06,
		if ah then 1.22 else 1.07,
		1.11
	)
	if not ah then -- and a drop hangs from it
		face:Add(Shape.ball(Vector3.new(0.13, 0.2, 0.13), 2):Paint(0x9FE3FF):Bare(), 0.05, 0.8, 1.08)
	end
	return pieces
end

return {
	["plays/ball"] = function(make)
		return body(make, false)
	end,
	["plays/ball_ah"] = function(make)
		return body(make, true)
	end,
	["plays/ear"] = function(make)
		local Shape = make.Shape
		local ear = Shape.slab(
			Shape.Outline.smooth({
				{ -0.2, 0 },
				{ -0.37, 0.62 },
				{ -0.23, 1.22 },
				{ 0, 1.55 },
				{ 0.23, 1.22 },
				{ 0.37, 0.62 },
				{ 0.2, 0 },
			}, 4),
			0.24,
			{ round = 0.1, steps = 3, puff = 0.09, rings = 3, colour = GOLD }
		)
		ear:Split(function(x, y)
			return y - 1.12 - 0.05 * math.sin(x * 22)
		end, 0xF0721A)
		ear:Add(
			Shape.slab(
				Shape.Outline.smooth(
					{ { -0.1, 0.14 }, { -0.2, 0.58 }, { 0, 1.04 }, { 0.2, 0.58 }, { 0.1, 0.14 } },
					4
				),
				0.06,
				{ round = 0.02, steps = 1, colour = 0xFF9DB4 }
			),
			0,
			0,
			0.19
		)
		return make.Craft.toon(ear, { unit = 1.2, line = 0.05, strokes = 0, shade = 0.14 })
	end,
	["plays/flame"] = function(make)
		local flame = make.Shape.lathe(
			{ { 0, 0 }, { 0.26, 0.12 }, { 0.34, 0.34 }, { 0.2, 0.68 }, { 0, 1.05 } },
			{
				sides = 12,
				smooth = 2,
				colour = 0xFFE45C,
				shift = function(share)
					return 0.16 * share * share, 0
				end,
			}
		)
		return { make.Craft.lamp(flame, { depth = 0.35 }) }
	end,
	["plays/crown"] = function(make) -- over the head of whoever leads: 1.2 across
		local Shape = make.Shape
		local crown = Shape.lathe(
			{ { 0.42, 0 }, { 0.5, 0.42 }, { 0.6, 0.45 }, { 0.5, 0 } },
			{ sides = 30, colour = 0xFFD23F, open = true }
		)
		for i = 0, 4 do
			local a = i / 5 * 2 * math.pi
			local x, z = math.sin(a) * 0.56, math.cos(a) * 0.56
			crown:Add(
				Shape.lathe(
					{ { 0.2, 0 }, { 0.1, 0.24 }, { 0, 0.4 } },
					{ sides = 10, smooth = 1, colour = 0xFFD23F }
				),
				x,
				0.38,
				z
			)
			crown:Add(
				Shape.ball(Vector3.new(0.17, 0.17, 0.17), 3):Paint(if i % 2 == 0 then 0xFF6F91 else 0x4FC3F7),
				x,
				0.8,
				z
			)
		end
		return make.Craft.toon(crown, { unit = 1, line = 0.04, strokes = 0, shade = 0.2 })
	end,
}
