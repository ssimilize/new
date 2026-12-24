--!strict
--[[
	Dress: line, shade, face and hand as all the folk have them (systems/folk, shared/Dress; not required: a game may be without folk).
	For the tailors in Kit.

		Dress.dress(make, shape, unit, line) -> pieces      Dress.face(make, head, unit, line, options) -> pieces
		Dress.glove(Shape, k, colour) -> shape              Dress.ring(radius, points) -> points of a circle that looks along z
]]
type Any = any

local Dress = {}

function Dress.dress(make: Any, shape: Any, unit: number, line: number): Any
	return make.Craft.toon(shape, { unit = unit, line = line, strokes = 0, shine = false, shade = 0.22 })
end
function Dress.face(make: Any, head: Any, unit: number, line: number, options: Any): Any
	local bare = head:Clone()
	local pieces = Dress.dress(make, head, unit, line)
	local shape = pieces[1].shape
	shape.Front = function(_: Any, x: number, y: number): any
		return bare:Front(x, y)
	end
	make.Craft.Faces.put(shape, options)
	shape.Front = nil
	return pieces
end
function Dress.glove(Shape: Any, k: number, colour: number): Any
	return Shape.puff({
		{ 0, 0, 0, 0.42 * k },
		{ 0.28 * k, -0.26 * k, 0.1, 0.21 * k },
		{ 0, -0.38 * k, 0.13, 0.22 * k },
		{ -0.27 * k, -0.27 * k, 0.1, 0.21 * k },
		{ 0.34 * k, 0.1 * k, 0.24, 0.19 * k },
	}, { detail = 1 }):Paint(colour)
end

function Dress.ring(radius: number, points: number): { { number } }
	local out = {}
	for i = 1, points do
		local a = i / points * math.pi * 2
		out[i] = { math.cos(a) * radius, math.sin(a) * radius, 0 }
	end
	return out
end

return Dress
