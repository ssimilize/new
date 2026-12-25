--[[
	  plays/ball       the ball of light that has a cold: 2 across, stands on the origin and looks to +z. Its ears are not on it
	  plays/ball_ah    the same a moment before it sneezes
	  plays/ear        one ear, its root at the origin, 1.5 long, upright; its inside looks to +z
	  plays/flame      the light on its head: root at the origin
]]
local Tint = require(game:GetService("ReplicatedStorage").Systems.Plays.Tint)
local GOLD, DEEP, NOSE, SCARF = 0xFFC62E, 0xFF9A1F, 0xFF4A4A, 0x3E7BFF

local function body(make, ah: boolean)
	local Shape, Craft = make.Shape, make.Craft
	-- turned in rings: rounder at its rim than a ball of as many triangles
	local round = {}
	for i = 0, 9 do
		local a = i / 9 * math.pi
		table.insert(round, { math.sin(a), 0.95 + 0.93 * math.cos(a) })
	end
	local ball = Shape.lathe(round, { sides = 20, colour = GOLD, soft = 180 }):Scale(1, 1, 0.96)
	-- warmer towards its foot, like a lamp of paper
	ball:Paint(DEEP, function(_, y)
		return 1 - y / 0.7
	end)
	-- a scarf, for it has a cold: knitted in two colours
	local ring = {}
	for i = 0, 19 do
		local a = i / 20 * 2 * math.pi
		table.insert(ring, { math.sin(a) * 0.92, 0.42 + 0.03 * math.sin(a * 3), math.cos(a) * 0.9 })
	end
	local scarf = Shape.tube(ring, 0.16, { sides = 5, smooth = 1, closed = true, colour = SCARF })
	ball:Add(Tint(scarf, 0xFFF3DC, function(x, _, z)
		return math.floor(math.atan2(x, z) / (2 * math.pi) * 20 + 20.01) % 4 == 3
	end))
	for n, one in { { -16, 0.44, -0.62, SCARF }, { 14, 0.62, -0.5, 0xFFF3DC } } do
		ball:Add(
			Shape.slab(
				{ { -0.1, 0 }, { -0.19, one[3] }, { 0, one[3] - 0.05 }, { 0.19, one[3] }, { 0.1, 0 } },
				0.1,
				{ round = 0, steps = 1, colour = one[4] }
			):Turn(-20, 26, one[1]),
			one[2],
			0.4,
			0.98 - n * 0.04
		)
	end
	local pieces = Craft.toon(ball, { unit = 1.9, line = 0.05, strokes = 0, shade = 0.12 })
	local face = pieces[1].shape
	for side = -1, 1, 2 do -- two small feet
		face:Add(Shape.ball(Vector3.new(0.5, 0.26, 0.62), 2):Paint(0xF0721A):Bare(), side * 0.42, 0.1, 0.28)
	end
	face:Add(Shape.ball(Vector3.new(0.38, 0.35, 0.32), 2):Paint(SCARF):Bare(), 0.5, 0.42, 0.95) -- the knot of the scarf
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
		sides = 10,
	})
	face:Add(
		Shape.ball(if ah then Vector3.new(0.42, 0.36, 0.34) else Vector3.new(0.34, 0.29, 0.28), 2)
			:Paint(NOSE)
			:Bare(),
		0,
		if ah then 1.12 else 1,
		0.98
	)
	face:Add(
		Shape.ball(Vector3.new(0.12, 0.08, 0.06), 1):Paint(0xFFFFFF):Bare(),
		-0.06,
		if ah then 1.22 else 1.07,
		1.11
	)
	if not ah then -- and a drop hangs from it
		face:Add(Shape.ball(Vector3.new(0.13, 0.2, 0.13), 1):Paint(0x9FE3FF):Bare(), 0.05, 0.8, 1.08)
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
			}, 2),
			0.24,
			{ round = 0.09, steps = 2, puff = 0.09, rings = 2, colour = GOLD }
		)
		ear:Paint(0xF0721A, function(_, y)
			return (y - 0.95) / 0.3
		end)
		local pieces = make.Craft.toon(ear, { unit = 1.2, line = 0.05, strokes = 0, shade = 0.14 })
		pieces[1].shape:Add(
			Shape.slab(
				Shape.Outline.smooth(
					{ { -0.1, 0.14 }, { -0.2, 0.58 }, { 0, 1.04 }, { 0.2, 0.58 }, { 0.1, 0.14 } },
					2
				),
				0.06,
				{ round = 0.02, steps = 1, colour = 0xFF9DB4 }
			):Bare(),
			0,
			0,
			0.19
		)
		return pieces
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
			{ sides = 20, colour = 0xFFD23F, open = true }
		)
		for i = 0, 4 do
			local a = i / 5 * 2 * math.pi
			crown:Add(
				Shape.lathe({ { 0.2, 0 }, { 0.1, 0.24 }, { 0, 0.4 } }, { sides = 8, colour = 0xFFD23F }),
				math.sin(a) * 0.56,
				0.38,
				math.cos(a) * 0.56
			)
		end
		local pieces = make.Craft.toon(crown, { unit = 1, line = 0.04, strokes = 0, shade = 0.2 })
		for i = 0, 4 do -- a pearl on every point
			local a = i / 5 * 2 * math.pi
			pieces[1].shape:Add(
				Shape.ball(Vector3.new(0.2, 0.2, 0.2), 2)
					:Paint(if i % 2 == 0 then 0xFF6F91 else 0x4FC3F7)
					:Bare(),
				math.sin(a) * 0.56,
				0.8,
				math.cos(a) * 0.56
			)
		end
		return pieces
	end,
}
