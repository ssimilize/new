-- Small things that fly about or stand in the way of who is counted.
local Wool = require(script.Parent.Parent.Wool)

return {
	-- The fence that sheep are counted at, 12 long.
	["fluff/fence"] = function(make)
		local Shape = make.Shape
		local fence = Shape.new()
		-- Pickets with round points, two boards behind them.
		for i = -4, 4 do
			fence:Add(
				Shape.slab({
					{ -0.62, 0 },
					{ 0.62, 0 },
					{ 0.62, 4.4 },
					{ 0.4, 5 },
					{ 0, 5.5 },
					{ -0.4, 5 },
					{ -0.62, 4.4 },
				}, 0.5, { puff = 0.18, rings = 1, colour = 0xFFFFFF, soft = 60 }):Turn(
					0,
					0,
					2.4 * math.sin(i * 2.6)
				),
				i * 1.62,
				0,
				0.4
			)
		end
		for i = 0, 1 do
			fence:Add(
				Shape.box(Vector3.new(15.4, 0.8, 0.5), { round = 0.16, steps = 1, colour = 0xD9CFF5 }),
				0,
				1.4 + i * 2.1,
				-0.1
			)
		end
		return { make.Craft.piece(fence, "SmoothPlastic") }
	end,
	-- A pillow as everybody knows it: pink, a white cord around it, corners like ears.
	["fluff/cushion"] = function(make)
		local Shape = make.Shape
		local body = Wool.pillow(Shape, 24, 8.4, 18, 0xFF9DB8, 0xFFFFFF, 5):Soft(180)
		return { make.Craft.piece(body, "Fabric", { tile = "plush", unit = 14 }) }
	end,
	["fluff/feather"] = function(make)
		local Shape = make.Shape
		local feather = Shape.slab(Shape.Outline.leaf(8, 2.6, 10), 0.35, { rings = 1, colour = Wool.SNOW })
		feather:Paint(function(x, y)
			return if x < -1.8 then Wool.LILAC elseif y > 0 then Wool.SNOW else Wool.CREAM
		end)
		feather:Bend(38)
		return { make.Craft.piece(feather, "SmoothPlastic") }
	end,
}
