-- Clouds one sees from a hill: a ring of them below the hanging edge of the map, and a few high over the lands. Few triangles, no ink:
-- they are larger than a village and never near. 10 wide at scale 1, flat below, the origin in the middle of the flat side.

local function cloud(balls: { { number } }): any
	return function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for _, b in balls do -- { x, z, radius, high }
			out:Add(
				Shape.lathe({
					{ 0, b[4] },
					{ b[3] * 0.62, b[4] * 0.8 },
					{ b[3], b[4] * 0.3 },
					{ b[3] * 0.82, 0 },
					{ 0, -0.15 },
				}, { sides = 9, soft = 180, colour = 0xFFFFFF }),
				b[1],
				0,
				b[2]
			)
		end
		out:Paint(function(_, y)
			return Shape.Colour.mix(0xB9D6F6, 0xFFFFFF, math.clamp(y / 1.7, 0, 1))
		end)
		return { make.Craft.piece(out, "SmoothPlastic") }
	end
end

return {
	["toon/cloud_far_1"] = cloud({
		{ 0, 0, 2.6, 3.5 },
		{ -2.7, 0.4, 1.9, 2.3 },
		{ 2.6, -0.3, 2.1, 2.6 },
		{ 4.1, 0.5, 1.2, 1.3 },
	}),
	["toon/cloud_far_2"] = cloud({
		{ -0.9, 0, 2.2, 2.9 },
		{ 1.5, 0.5, 2.4, 3.3 },
		{ -3.2, -0.3, 1.7, 1.7 },
		{ 3.8, -0.4, 1.4, 1.6 },
	}),
}
