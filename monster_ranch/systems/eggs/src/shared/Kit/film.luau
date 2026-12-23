-- The egg of Film City: 1930, black and white, with a bowler hat and a face. It flickers (World/Egg).
local Shell = require(script.Parent.Parent.Shell)

return Shell.halves("film", { inside = 0xF4EFE2, edge = 0xFFFFFF }, function(make)
	local Shape, c = make.Shape, make.colours
	local egg = Shell.body(Shape, { sides = 12, colour = 0x1C1C1F })
	-- A strip of film around the belly.
	egg:Split(function(_, y)
		return 0.34 - math.abs(y + 0.95)
	end, 0xEFEBE0)
	local hat = Shape.lathe({
		{ 0, 2.75 },
		{ 0.62, 2.62 },
		{ 0.82, 2.1 },
		{ 0.84, 1.72, true },
		{ 1.34, 1.78 },
		{ 1.36, 1.6 },
		{ 0.7, 1.48 },
		{ 0, 1.5 },
	}, { sides = 10, smooth = 1, colour = 0x8C8982 })
	hat:Paint(c.accent, function(x, y, z)
		return y > 1.7 and y < 2.04 and x * x + z * z < 0.9
	end)
	local pieces = make.Craft.film(egg, { unit = 3.4, rim = 0.09, face = { 0, 0.5, 1.5, 0.92 } })
	return make.Craft.pieces(
		pieces,
		make.Craft.film(
			hat:Turn(0, 0, -9):Minor(),
			{ unit = 2.4, rim = 0.08, shine = false, gold = c.accent }
		)
	)
end)
