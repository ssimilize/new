-- The star egg: a piece of the night in glass, with the sky still in it. Its form and halves are those of all eggs
-- (systems/eggs, Shell): 4 studs tall, its face to +z.
local Shell = require(game:GetService("ReplicatedStorage").Systems.Eggs.Shell)

return Shell.halves("birth", { inside = 0xFFF1C2, edge = 0xFFD25A }, function(make: any)
	local Shape = make.Shape
	local egg = Shell.body(Shape, { sides = 18, smooth = 2, colour = 0x2B2A78 })
	-- Night above, dawn below.
	egg:Paint(function(_, y)
		return Shape.Colour.mix(0xFF9EC4, 0x2B2A78, math.clamp((y + 1.9) / 1.9, 0, 1))
	end)
	local stars = Shape.new()
	stars:Add(Shape.ball(0.2, 1):Paint(0xFFF1C2):Move(0, 1.2, 0.86))
	for i = 1, 24 do
		-- Small ones all around, spread like the seeds of a sunflower.
		local y = 1.6 - i * 0.135
		local turn = i * 2.4
		if math.abs(y + 0.1) > 0.75 or math.sin(turn) < 0.5 then
			local r = Shell.at(y)
			local size = 0.12 + 0.1 * math.abs(math.sin(i * 5.1))
			stars:Add(Shape.ball(size, 1):Paint(0xFFF1C2), math.cos(turn) * r, y, math.sin(turn) * r)
		end
	end
	local list = Shape.Outline.star(5, 0.62, 0.3)
	stars:Add(Shape.slab(list, 0.16, { puff = 0.4, rings = 2, colour = 0xFFD25A }), 0, -0.1, 1.52)
	return {
		make.Craft.piece(egg:Shade({}), "SmoothPlastic", { reflectance = 0.08 }),
		make.Craft.piece(stars, "Neon", { light = true }),
	}
end)
