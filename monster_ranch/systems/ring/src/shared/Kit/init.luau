--[[
	Ring, the things: the star that turns round a dizzy head. Not golden: gold is Big and nothing else.
]]

return {
	["toon/ring_star"] = function(make)
		local Shape = make.Shape
		local points = {}
		for index = 0, 9 do
			local a, far = index / 10 * 2 * math.pi, if index % 2 == 0 then 1 else 0.52
			points[index + 1] = { -math.sin(a) * far, math.cos(a) * far }
		end
		local star =
			Shape.slab(Shape.Outline.smooth(points, 2), 0.42, { puff = 0.3, rings = 2, colour = 0xFF5C93 })
		star:Add(Shape.ball(Vector3.new(0.5, 0.5, 0.2), 1):Paint(0xFFFFFF), -0.2, 0.22, 0.24)
		return make.Craft.toon(star, { unit = 1.2, seed = 3 })
	end,
}
