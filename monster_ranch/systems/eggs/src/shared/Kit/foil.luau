-- The egg of the Foil Fair: a tin toy. Two welded halves with rivets, stars, lamps - and a key that turns (foil/egg_key).
local Shell = require(script.Parent.Parent.Shell)

local kit = Shell.halves("foil", { inside = 0xFFF1C2, edge = 0xFFFFFF }, function(make)
	local Shape, c = make.Shape, make.colours
	local egg = Shell.body(Shape, { sides = 14, smooth = 1, colour = c.second })
	-- Broad stripes like a circus tent, the belt in gold.
	egg:Split(function(x, _, z)
		return math.sin(math.atan2(z, x) * 4 + 0.4)
	end, c.third)
	egg:Split(function(_, y)
		return 0.3 - math.abs(y + 0.35)
	end, c.base)
	local pieces = make.Craft.foil(egg, {
		unit = 3.2,
		seam = function(_, y)
			return y + 0.35
		end,
		wrinkles = 5,
		bulbs = 0.075,
		gloss = 2,
		fine = 0.5,
		deep = 0x6A1B78,
	})
	-- A little crown of tin on its head.
	local cap = Shape.lathe(
		{ { 0.62, 1.66 }, { 0.66, 1.86 }, { 0.3, 2 }, { 0.16, 2.3 }, { 0, 2.34 } },
		{ sides = 10, smooth = 1, colour = c.base }
	)
	cap:Add(Shape.ball(0.42, 2):Paint(c.accent), 0, 2.46, 0)
	cap:Shade({ hollow = 0.3 })
	pieces[1].shape:Add(cap:Minor())
	-- One row of lamps is enough: all three colours in one piece, so the egg stays at two pieces.
	if #pieces > 2 then
		for index = #pieces, 3, -1 do
			pieces[2].shape:Add(pieces[index].shape)
			table.remove(pieces, index)
		end
		pieces[2].blink = nil
	end
	return pieces
end)

kit["foil/egg_key"] = function(make)
	local Shape, c = make.Shape, make.colours
	-- Its shaft lies on +x: it stands in the side of the egg and turns around x.
	local key = Shape.tube({ { 0, 0, 0 }, { 1.05, 0, 0 } }, 0.13, { sides = 6, colour = c.third })
	key:Add(
		Shape.lathe({ { 0, 0 }, { 0.34, 0 }, { 0.34, 0.16 }, { 0, 0.16 } }, { sides = 10, colour = c.base })
			:Turn(0, 0, -90)
	)
	for _, side in { -1, 1 } do
		local loop = {}
		for index = 1, 10 do
			local a = index / 10 * 2 * math.pi
			loop[index] = { 1.42 + math.cos(a) * 0.4, side * 0.5 + math.sin(a) * 0.42, 0 }
		end
		key:Add(Shape.tube(loop, 0.15, { closed = true, sides = 5, smooth = 1, colour = c.base }))
	end
	key:Shade({ hollow = 0.3 })
	return { make.Craft.piece(key, "Foil", { reflectance = 0.12 }) }
end

return kit
