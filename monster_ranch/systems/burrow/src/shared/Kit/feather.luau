-- The feather under the nose of a Hill (tasks, kind sneeze): 13 high, stuck in the ground, bent over by its own weight. Its tip looks to -z.
local WHITE, SKY, PINK, QUILL = 0xFFFFFF, 0x8FD8FF, 0xFF8FB4, 0xFFD23F

local function feather(make)
	local Shape = make.Shape
	local rim = {}
	for _, p in
		{
			{ 0, 2.4 },
			{ 1.5, 3.4 },
			{ 2.4, 5.4 },
			{ 2.1, 6.2 },
			{ 2.7, 7.4 },
			{ 2.3, 10 },
			{ 1.2, 12.2 },
			{ 0, 13.4 },
			{ -1.3, 12 },
			{ -2.2, 9.8 },
			{ -2, 8.8 },
			{ -2.6, 7.4 },
			{ -2, 5 },
			{ -1.2, 3.4 },
		}
	do
		table.insert(rim, p)
	end
	local one = Shape.slab(Shape.Outline.smooth(rim, 2), 0.5, { round = 0.18, rings = 6, colour = WHITE })
	one:Split(function(x, y)
		return y - 9.6 - math.abs(x) * 0.9
	end, PINK)
	one:Split(function(x, y)
		return 1 - math.abs(y - 7.2 - math.abs(x) * 0.9)
	end, SKY)
	one:Add(Shape.tube({ { 0, -1.4, 0 }, { 0, 3, 0.05 }, { 0, 12, 0.05 } }, function(t)
		return 0.42 - 0.3 * t
	end, { sides = 6, smooth = 2, colour = QUILL }))
	one:Bend(-34, 90)
	return make.Craft.toon(one, { unit = 5, line = 0.16, strokes = 0, shade = 0.14 })
end

return { ["toon/task_feather"] = feather }
