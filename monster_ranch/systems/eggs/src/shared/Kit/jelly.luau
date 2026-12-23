-- The egg of Jelly Lagoon: a clear pudding out of a fluted mould. Somebody swims in it (jelly/egg_fish moves by itself).
local Shell = require(script.Parent.Parent.Shell)

local kit = Shell.halves("jelly", { inside = 0xFFB8DC, edge = 0xFFE3F3 }, function(make)
	local Shape, c = make.Shape, make.colours
	local egg = Shell.body(Shape, {
		sides = 18,
		smooth = 2,
		colour = c.second,
		wave = function(angle, share)
			return 1 + 0.085 * math.cos(angle * 6) * math.sin(share * math.pi) ^ 0.6
		end,
	})
	-- Two flavours, one poured onto the other.
	egg:Split(function(x, y, z)
		return y + 0.55 + 0.16 * math.sin(math.atan2(z, x) * 3)
	end, nil, c.accent)
	local pieces = make.Craft.jelly(
		egg,
		{ unit = 3.4, clear = 0.26, core = false, gloss = 3, bubbles = 6, glow = 0xFFE27A, seed = 3 }
	)
	-- A cherry of the same stuff on top.
	local cherry = Shape.ball(0.8, 2):Paint(0xFF3B5C):Move(0, 2.2, 0)
	cherry:Add(Shape.ball(0.2, 1):Paint(0xFFFFFF), -0.14, 2.36, 0.24)
	return make.Craft.pieces(pieces, { make.Craft.piece(cherry:Minor(), "SmoothPlastic") })
end)

kit["jelly/egg_fish"] = function(make)
	local Shape, c = make.Shape, make.colours
	-- A round thing with a tail and one big eye on each side: nobody knows yet who it will be. Its nose is +z.
	local fish = Shape.ball(Vector3.new(0.72, 0.8, 0.95), 3):Paint(c.base)
	fish:Split(function(_, y, z)
		return -0.12 - y + z * 0.2
	end, 0xD8FFF6)
	fish:Add(
		Shape.slab(Shape.Outline.heart(0.8, 12), 0.12, { puff = 0.08, rings = 1, colour = c.third })
			:Turn(0, 90, 90),
		0,
		0.02,
		-0.72
	)
	for _, side in { -1, 1 } do
		fish:Add(Shape.ball(0.3, 2):Paint(0xFFFFFF), side * 0.28, 0.14, 0.2)
		fish:Add(Shape.ball(0.17, 1):Paint(0x2A1036), side * 0.38, 0.15, 0.27)
	end
	return { make.Craft.piece(fish, "SmoothPlastic") }
end

return kit
