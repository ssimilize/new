-- The egg of Clay Canyon: coils laid on top of each other, thumbs all over it, a rim like a little pot.
local Shell = require(script.Parent.Parent.Shell)

return Shell.halves("clay", { inside = 0xF4E1C6, edge = 0xFFF1DC, material = "Plaster" }, function(make)
	local Shape, c = make.Shape, make.colours
	local egg = Shell.body(Shape, { sides = 12, smooth = 1, colour = 0xEE7B57 })
	egg:Paint(c.third, function(_, y)
		return y > 0.75
	end)
	-- Three coils, each its own colour, pressed on by hand.
	for index, row in { { -1.12, 1.36, 0xFFC04D }, { -0.72, 1.5, 0x3FB5AE }, { 0.8, 1.3, 0xFFC04D } } do
		egg:Add(Shape.tube(Shell.ring(10, row[2], row[1]), function(share)
			return 0.24 + 0.05 * math.sin(share * 18 + index * 2)
		end, { closed = true, sides = 5, smooth = 1, colour = row[3] }))
	end
	-- And one that winds up to the tip and ends in a curl.
	local curl = {}
	for index = 0, 9 do
		local a = index * 0.85
		local r = 0.78 * (1 - index / 10) + 0.05
		curl[index + 1] = { math.cos(a) * r, 1.68 + index * 0.085, math.sin(a) * r }
	end
	egg:Add(Shape.tube(curl, function(share)
		return 0.23 - 0.09 * share
	end, { sides = 5, smooth = 1, colour = 0x3FB5AE }))
	return make.Craft.clay(
		egg,
		{ unit = 3.6, dents = 4, print = 0.12, streaks = 0, lumps = 0.014, fine = 0.42, seed = 4 }
	)
end)
