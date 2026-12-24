--[[
	Dress: what all figures of the folk have in common, so that they look like one people. For the recipes in Kit.

		Dress.dress(make, shape, unit, line) -> pieces      ink line and shade
		Dress.face(make, head, unit, line, options) -> pieces      the same with a face (Craft.Faces.put)
		Dress.glove(Shape, k, colour) -> shape              a hand, seen from its wrist
]]
local Dress = {}

function Dress.dress(make: any, shape: any, unit: number, line: number): any
	return make.Craft.toon(shape, { unit = unit, line = line, strokes = 0, shine = false, shade = 0.22 })
end

-- The face looks for the skin of the bare head: around the drawn one lies the shell of the ink line, turned inside out, and an
-- eye that is set on that looks to the side.
function Dress.face(make: any, head: any, unit: number, line: number, options: any): any
	local bare = head:Clone()
	local pieces = Dress.dress(make, head, unit, line)
	local shape = pieces[1].shape
	shape.Front = function(_, x: number, y: number)
		return bare:Front(x, y)
	end
	make.Craft.Faces.put(shape, options)
	shape.Front = nil
	return pieces
end

function Dress.glove(Shape: any, k: number, colour: number): any
	return Shape.puff({
		{ 0, 0, 0, 0.42 * k },
		{ 0.28 * k, -0.26 * k, 0.1, 0.21 * k },
		{ 0, -0.38 * k, 0.13, 0.22 * k },
		{ -0.27 * k, -0.27 * k, 0.1, 0.21 * k },
		{ 0.34 * k, 0.1 * k, 0.24, 0.19 * k },
	}, { detail = 1 }):Paint(colour)
end

return Dress
