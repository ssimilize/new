-- The ribbon on the first flag of a line (tasks, client/Flags): one for each great weather in which she has won there. White, the colour
-- comes from the coat. It hangs from the origin down, 1.9 long, and looks to +z and -z.
local function ribbon(make)
	local Shape = make.Shape
	local one = Shape.slab(
		{ { -0.21, 0 }, { 0.21, 0 }, { 0.24, -1.9 }, { 0, -1.55 }, { -0.24, -1.9 } },
		0.1,
		{ colour = 0xFFFFFF }
	)
	return make.Craft.toon(one, { unit = 2, line = 0.07, strokes = 0, shine = false, shade = 0.1 })
end

return { ["toon/task_dyed"] = ribbon }
