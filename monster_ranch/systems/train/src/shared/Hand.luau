--[[
	Hand: what all recipes of the train have in common: the Baron's colours, one ink line, a face that sits on the skin.
		Hand.dress(make, shape, unit, line) -> pieces, line 0 = no ink      Hand.face(make, head, unit, line, options) -> pieces
		Hand.box(Shape, x, y, z, colour, round?) -> shape
]]
local Hand = {
	PLUM = 0x7A3FD0,
	DEEP = 0x55299C,
	MUSTARD = 0xFFC52E,
	CREAM = 0xFFF6E0,
	BRASS = 0xFFB02E,
	RED = 0xFF4F5E,
	WINE = 0xC22B4B,
	NIGHT = 0x33204A,
	STEEL = 0xCFE4F5,
	TEAL = 0x18B7B0,
	WOOD = 0xC9793A,
	LIGHT = 0xFFE58A,
}

function Hand.dress(make: any, shape: any, unit: number, line: number, shade: number?): any
	return make.Craft.toon(shape, {
		unit = unit,
		line = line,
		strokes = 0,
		shine = false,
		shade = shade or 0.24,
		treads = if line == 0 then -2 else nil, -- a line of nothing would still be a shell of as many triangles
	})
end

-- The face looks for the skin of the bare head: the shell of the ink line around it is turned inside out.
function Hand.face(make: any, head: any, unit: number, line: number, options: any, more: any?): any
	local bare = head:Clone()
	if more then
		head:Add(more)
	end
	local pieces = Hand.dress(make, head, unit, line)
	local shape = pieces[1].shape
	shape.Front = function(_, x: number, y: number)
		return bare:Front(x, y)
	end
	make.Craft.Faces.put(shape, options)
	shape.Front = nil
	return pieces
end

function Hand.box(Shape: any, x: number, y: number, z: number, colour: number, round: number?): any
	return Shape.box(
		Vector3.new(x, y, z),
		if round then { round = round, steps = 1, cells = 1, colour = colour } else { colour = colour }
	)
end

return Hand
