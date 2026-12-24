-- What only somebody as small as a kitten sees, between the tufts of Toon (client/Grass). At most 300 triangles; all stand at 0.

local function leaf(Shape, turn: number): any
	local shape = Shape.lathe(
		{ { 0, 0.05 }, { 0.8, 0.22 }, { 1.35, 0.1 }, { 0, -0.12 } },
		{ sides = 10, soft = 180, colour = 0x3FBF57 }
	)
	shape:Warp(function(x, y, z) -- a heart: two halves with a notch outwards
		local notch = if x > 0.2 then 1 - 0.34 * math.max(0, 1 - math.abs(z) * 2.6) else 1
		return x * notch, y + math.abs(z) * 0.18, z * 1.05
	end)
	shape:Paint(function(x, _, z)
		local away = math.sqrt(x * x + z * z)
		return if away > 0.62 and away < 0.92 then 0xA8F0A0 else 0x36B14E
	end)
	return shape:Move(1.15, 0, 0):Turn(0, turn, 0)
end

local function clover(leaves: number): any
	return function(make)
		local Shape = make.Shape
		local out = Shape.tube(
			{ { 0, -0.2, 0 }, { 0.25, 1.9, 0.1 }, { 0, 3.7, 0 } },
			0.17,
			{ sides = 5, smooth = 1, colour = 0x2D9C44, soft = 180 }
		)
		for i = 1, leaves do
			out:Add(leaf(Shape, i * 360 / leaves), 0, 3.7, 0)
		end
		return { make.Craft.piece(out, "SmoothPlastic") }
	end
end

return {
	["toon/tiny_clover"] = clover(3),
	["toon/tiny_luck"] = clover(4), -- one in a hundred
	["toon/tiny_shroom"] = function(make)
		local Shape = make.Shape
		local out = Shape.lathe(
			{ { 0.5, -0.2 }, { 0.42, 0.8 }, { 0.36, 1.7 } },
			{ sides = 8, soft = 180, colour = 0xFFF1D8, open = true }
		)
		local cap = Shape.lathe(
			{ { 0, 1.35 }, { 0.75, 0.95 }, { 1.2, 0.25 }, { 0.95, 0 }, { 0, 0.18 } },
			{ sides = 12, smooth = 1, soft = 180, colour = 0xFF5D63 }
		)
		cap:Paint(function(x, y, z)
			local dots = math.cos(math.atan2(z, x) * 4) * math.cos(y * 4.2 - 1.6)
			return if y < 0.14 then 0xFFE3C4 elseif dots > 0.62 then 0xFFFFFF else 0xFF5D63
		end)
		out:Add(cap:Turn(8, 0, -6), 0, 1.45, 0)
		return { make.Craft.piece(out, "SmoothPlastic") }
	end,
	["toon/tiny_lady"] = function(make)
		local Shape = make.Shape
		local out = Shape.ball(Vector3.new(1.3, 1, 1.5), 3):Soft(180)
		out:Warp(function(x, y, z)
			return x, math.max(y, -0.16), z
		end)
		out:Paint(function(x, y, z)
			if z > 0.42 then
				return 0x2B2440
			elseif
				math.abs(x) < 0.05
				or (math.abs(math.abs(x) - 0.34) < 0.16 and math.abs(math.abs(z + 0.12) - 0.28) < 0.15)
			then
				return 0x3A2A48
			end
			return Shape.Colour.mix(0xE8323F, 0xFF7A62, math.clamp(y * 2, 0, 1))
		end)
		for _, side in { -1, 1 } do
			out:Add(Shape.ball(Vector3.new(0.3, 0.32, 0.18), 1):Paint(0xFFFFFF), side * 0.22, 0.14, 0.66)
			out:Add(Shape.ball(Vector3.new(0.13, 0.16, 0.1), 1):Paint(0x1C1630), side * 0.2, 0.13, 0.75)
		end
		return { make.Craft.piece(out:Move(0, 0.16, 0), "SmoothPlastic") }
	end,
	-- A crumb of somebody's biscuit: a cart for whoever is small.
	["toon/tiny_crumb"] = function(make)
		local Shape = make.Shape
		local out = Shape.ball(Vector3.new(2.6, 1.9, 2.2), 3, 3.2):Lumps(0.3, 0.9, 4.4):Move(0, 0.7, 0)
		out:Paint(function(x, y, z)
			local chip = math.noise(x * 1.6 + 3, y * 1.6, z * 1.6)
			return if chip > 0.24
				then 0x7A4426
				else Shape.Colour.mix(0xC9863E, 0xF6C97A, math.clamp(y / 1.5, 0, 1))
		end)
		return { make.Craft.piece(out, "SmoothPlastic") }
	end,
	["toon/tiny_dew"] = function(make)
		local out =
			make.Shape.ball(Vector3.new(0.95, 0.85, 0.95), 3):Soft(180):Paint(0xC8F4FF):Move(0, 0.34, 0)
		return { make.Craft.piece(out, "Glass") }
	end,
}
