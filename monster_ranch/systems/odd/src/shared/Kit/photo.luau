--[[
	Odd, the picture. The front is +z.

	  odd/photo, odd/photo_moon    a print on a stick in the grass, 3.4 high: hill and sky, by day or by night; before it small ones may stand
	  odd/photo_blank              the same with nothing on it yet
	  odd/ring                     chalk on the ground, radius 1: here somebody stood
]]

local PAPER, STICK, GRASS, FAR = 0xFFF9EC, 0xC98A4B, 0x6FD35A, 0x4DB6A0

local function print(make, sky, light, moon)
	local Shape, Craft = make.Shape, make.Craft
	local function box(x, y, puff)
		return Shape.Outline.smooth({
			{ -x, -y + 0.12 },
			{ -x + 0.12, -y },
			{ x - 0.12, -y },
			{ x, -y + 0.12 },
			{ x, y - 0.12 },
			{ x - 0.12, y },
			{ -x + 0.12, y },
			{ -x, y - 0.12 },
		}, puff)
	end
	local paper = Shape.slab(box(1.08, 1.22, 2), 0.16, { puff = 0.4, rings = 2, colour = PAPER })
		:Move(0, 2.15, 0)
	local stick = Shape.tube({ { 0, -0.5, -0.1 }, { 0.04, 0.6, -0.12 }, { 0, 1.9, -0.12 } }, 0.09, {
		sides = 7,
		smooth = 2,
		cap = "round",
		colour = STICK,
	})
	stick:Add(Shape.box(Vector3.new(0.3, 0.42, 0.14)):Paint(0xFF7FA8), 0, 3.32, 0.04) -- the peg that holds it
	paper:Add(stick)
	local picture = Shape.slab(box(0.9, 0.86, 2), 0.05, { colour = sky }):Move(0, 2.3, 0.08)
	if light then
		picture:Add(Shape.ball(Vector3.new(0.21, 0.21, 0.05), 3):Paint(light), 0.5, 2.78, 0.12)
		if moon then
			picture:Add(Shape.ball(Vector3.new(0.17, 0.17, 0.05), 3):Paint(sky), 0.6, 2.84, 0.14)
			for _, star in { { -0.6, 2.9 }, { -0.2, 2.72 }, { 0.12, 2.96 } } do
				picture:Add(
					Shape.ball(Vector3.new(0.04, 0.04, 0.03), 1):Paint(0xFFF7D6),
					star[1],
					star[2],
					0.12
				)
			end
		end
		local function hill(x, high, wide, colour, z)
			local line = {}
			for step = 0, 12 do
				local u = step / 12
				local px = math.clamp(x - wide + 2 * wide * u, -0.88, 0.88)
				table.insert(line, { px, 1.46 + high * math.sin(u * math.pi) })
			end
			table.insert(line, { 0.88, 1.45 })
			table.insert(line, { -0.88, 1.45 })
			picture:Add(Shape.slab(line, 0.03, { colour = colour }), 0, 0, z)
		end
		hill(0.35, 0.62, 0.9, FAR, 0.115)
		hill(-0.3, 0.4, 1.1, GRASS, 0.135)
	end
	return Craft.pieces(
		Craft.toon(paper, { unit = 2, line = 0.03, strokes = 0, shade = 0.12 }),
		{ Craft.piece(picture, "SmoothPlastic", { tile = false }) }
	)
end

return {
	["odd/photo"] = function(make)
		return print(make, 0x9FE4FF, 0xFFD54A, false)
	end,
	["odd/photo_moon"] = function(make)
		return print(make, 0x3B3A8C, 0xFFF3C4, true)
	end,
	["odd/photo_blank"] = function(make)
		return print(make, 0xD9D2E8, nil, false)
	end,
	["odd/ring"] = function(make)
		local Shape, Craft = make.Shape, make.Craft
		local ring = nil
		for n = 0, 11 do
			local a, b = n / 12 * 2 * math.pi, (n + 0.62) / 12 * 2 * math.pi
			local m = (a + b) / 2
			local dash = Shape.tube({
				{ math.sin(a), 0, math.cos(a) },
				{ math.sin(m), 0, math.cos(m) },
				{ math.sin(b), 0, math.cos(b) },
			}, 0.045, { sides = 5, smooth = 2, cap = "round", colour = 0xFFFFFF })
			ring = if ring then ring:Add(dash) else dash
		end
		return { Craft.piece(ring, "SmoothPlastic", { transparency = 0.1, tile = false }) }
	end,
}
