-- The line with three flags at every place with a clock or a score (design/wild/NUMBERS.md 21.6). A flag hangs from the origin down, looks to +z
-- and -z, and is 3.4 wide; the line is 15 long, its rope sags from 7 to 6.3 in the middle.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Ink = require(ReplicatedStorage.Systems.WorldToon.Ink)

local function flag(colour: number, sign: (any) -> any)
	return function(make)
		local Shape = make.Shape
		local cloth = Shape.slab(
			{ { -1.7, 0 }, { 1.7, 0 }, { 1.55, -2.6 }, { 0, -4 }, { -1.55, -2.6 } },
			0.24,
			{ colour = colour }
		)
		cloth:Add(sign(Shape), 0, -1.75, 0)
		return make.Craft.toon(cloth, { unit = 3, line = 0.13, strokes = 0, shine = false, shade = 0.12 })
	end
end

return {
	["toon/task_flagline"] = function(make)
		local Shape = make.Shape
		local out = Shape.tube(
			{ { -7, 6.9, 0 }, { -3.5, 6.45, 0 }, { 0, 6.3, 0 }, { 3.5, 6.45, 0 }, { 7, 6.9, 0 } },
			0.13,
			{ sides = 3, colour = 0xF3C978 }
		)
		for _, side in { -1, 1 } do
			out:Add(
				Shape.tube(
					{ { 0, -0.6, 0 }, { side * 0.25, 7.4, 0 } },
					0.34,
					{ sides = 5, colour = Ink.BARK }
				),
				side * 7,
				0,
				0
			)
		end
		return make.Craft.toon(out, { unit = 5, line = 0.14, strokes = 0, shine = false, shade = 0.2 })
	end,
	-- done
	["toon/task_flag_done"] = flag(0xE8483F, function(Shape)
		local paw = Shape.ball(Vector3.new(1.5, 1.2, 0.5), 0):Paint(0xFFF6DF)
		for n = -1, 1 do
			paw:Add(
				Shape.ball(Vector3.new(0.55, 0.65, 0.5), 0):Paint(0xFFF6DF),
				n * 0.72,
				0.95 - math.abs(n) * 0.22,
				0
			)
		end
		return paw
	end),
	-- well done: quick
	["toon/task_flag_well"] = flag(0xFFC23B, function(Shape)
		return Shape.slab(Shape.Outline.star(5, 1.15, 0.52), 0.46, { colour = 0xFFFFFF })
	end),
	-- without one bump
	["toon/task_flag_clean"] = flag(0x3FA7E8, function(Shape)
		return Shape.slab(Shape.Outline.heart(1.9, 12), 0.46, { colour = 0xFFFFFF })
	end),
}
