--[[
	Skin: what the recipes of all Hills share.

		Skin.soft(x, z, wave, seed) -> -1..1         slow noise: where grass ends, where it is darker
		Skin.toon(make, shape, unit, line, face?, tint?)    the ink of Toon Meadows, for something as large as a hill
		Skin.contour(Form, form, high, from, till, steps) -> points     round it at one height
		Skin.scallop(x, z, many) -> 0..1             the hem of a blanket, round its middle
]]

type Any = any

local Skin = {}

function Skin.soft(x: number, z: number, wave: number, seed: number): number
	return math.noise(x / wave, z / wave, seed) * 2
end

function Skin.scallop(x: number, z: number, many: number): number
	return math.abs(math.sin(math.atan2(z, x) * many))
end

-- No second tone: on something as large as a hill its edge is a patch of polygons. The sun does it, softly, and it saves a third.
-- The ink of the workshop makes what looks down much warmer (Paint.Shade, under = 0.9): gold becomes lemon there. Most of that is taken
-- out beforehand. tint(x, y, z, colour) -> colour or nil: a last word on every corner, the carved lids and lips too.
function Skin.toon(
	make: Any,
	shape: Any,
	unit: number,
	line: number,
	face: Any?,
	tint: ((number, number, number, number) -> number?)?
): Any
	local Craft = make.Craft
	shape:Soft(75)
	local plain, carved = shape:Clone(), nil
	if face then
		carved = Craft.Faces.carve(shape, face)
	end
	shape:Paint(function(x, y, z, _, ny, _, colour)
		colour = tint and tint(x, y, z, colour) or colour
		local under = math.max(0, -ny)
		local r, g, b = colour // 65536, colour // 256 % 256, colour % 256
		r = r * (1 + 0.24 * under) / (1 + 0.855 * under)
		g = g * (1 + 0.15 * under) / (1 + 0.558 * under)
		b = b * (1 + 0.08 * under) / (1 + 0.27 * under)
		return (r + 0.5) // 1 * 65536 + (g + 0.5) // 1 * 256 + (b + 0.5) // 1
	end)
	local pieces = Craft.toon(shape, {
		unit = unit,
		line = line,
		strokes = 0,
		shine = false,
		level = -9,
		body = plain,
		where = carved and carved.free,
	})
	if carved then
		carved.finish(pieces[1].shape)
	end
	return pieces
end

-- A line round a form at one height, from one angle to another; for hedges, rows and hems.
function Skin.contour(
	Form: Any,
	form: Any,
	high: number,
	from: number,
	till: number,
	steps: number
): { { number } }
	local x, z = form.middle[1], form.middle[2]
	local points = {}
	for i = 0, steps do
		local a = from + (till - from) * i / steps
		local c, s = math.cos(a), math.sin(a)
		local far = Form.edge(form, a, x, z)
		while far > 2 and Form.top(form, x + c * far, z + s * far) < high do
			far -= 1
		end
		if far > 6 then
			table.insert(points, { x + c * far, high, z + s * far })
		end
	end
	return points
end

return Skin
