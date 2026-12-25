--!strict
--[[
	Tint: colours whole faces of a shape and cuts none: a stripe, a petal, a patch of a cushion costs no triangle. Only where the edge of the
	colour runs along the edges of the faces, so choose sides and rings to fit it. Everything else: Shape:Split.

		Tint(shape, colour, function(x, y, z) -> true where it is wanted, asked at the middle of each face) -> shape
]]
return function(shape: any, colour: number, where: (number, number, number) -> boolean): any
	local f, c, x, y, z = shape.f, shape.c, shape.x, shape.y, shape.z
	local of = shape.Colour and shape.Colour.of(colour) or colour
	for i = 1, #f, 3 do
		local n, m, k = f[i], f[i + 1], f[i + 2]
		if where((x[n] + x[m] + x[k]) / 3, (y[n] + y[m] + y[k]) / 3, (z[n] + z[m] + z[k]) / 3) then
			c[i], c[i + 1], c[i + 2] = of, of, of
		end
	end
	return shape
end
