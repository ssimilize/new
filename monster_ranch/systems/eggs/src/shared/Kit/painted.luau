-- The egg of the Painted Forest: strokes that are still wet, a peak like a dab of paint, and it drips.
local Shell = require(script.Parent.Parent.Shell)

return Shell.halves("painted", { inside = 0xF7F1E3, edge = 0xFFFFFF }, function(make)
	local Shape = make.Shape
	local egg = Shell.body(Shape, { sides = 14, smooth = 1, colour = 0xFF5A36 })
	-- Broad bands of thick paint, each with the wavy edge of a brush.
	for index, band in { { -1.15, 0x35B07C }, { -0.2, 0xFFC83D }, { 0.72, 0x2F63E0 } } do
		local function above(x: number, y: number, z: number): number
			return y - band[1] - 0.13 * math.sin(math.atan2(z, x) * 4 + index * 2)
		end
		if index == 1 then
			egg:Split(above, nil, band[2])
		else
			egg:Split(above, band[2])
		end
	end
	-- The brush was lifted off here.
	egg:Add(
		Shape.tube(
			{ { 0, 1.7, 0 }, { 0.02, 2.05, 0 }, { 0.16, 2.4, 0.02 }, { 0.5, 2.62, 0.04 } },
			{ 0.62, 0.42, 0.24, 0.04 },
			{ sides = 7, smooth = 2, cap = "point", colour = 0x2F63E0 }
		)
	)
	return make.Craft.painted(egg, {
		unit = 3.4,
		strokes = 22,
		size = 0.4,
		drips = 6,
		accents = { 0xFFFFFF, 0x7ED957, 0xFFC83D },
		flow = function(x, _, z)
			return -z, 0.35, x
		end,
		seed = 5,
	})
end)
