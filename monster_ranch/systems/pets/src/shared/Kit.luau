-- The jar of stars: `toon/jar` (empty, of glass), `toon/jar_heap` (what lies on top of the stars in it, so the level is
-- never flat), `toon/jar_round` (nine stars against the glass, sinking with the level) and `toon/jar_star` (one star, on
-- its way into a mouth).
local GOLD, WOOD, ROPE = 0xFFD23F, 0xC98B5C, 0xFFF0CE

local function star(Shape: any, r: number, thick: number, colour: number, fine: number): any
	local outline = Shape.Outline.star(5, r, r * 0.54, if fine > 1 then 0.5 else 0)
	return Shape.slab(outline, thick, { puff = 0.4 * r, rings = fine, colour = colour })
end

return {
	["toon/jar"] = function(make)
		local Shape, c = make.Shape, make.colours
		-- The board it stands on, the collar, and a wooden star around its neck.
		local solid = Shape.lathe(
			{ { 0, 0 }, { 4.5, 0 }, { 4.8, 0.35 }, { 4.7, 0.95 }, { 4.1, 1.15 }, { 0, 1.1 } },
			{ sides = 14, smooth = 1, colour = WOOD }
		)
		local collar = {}
		for index = 1, 12 do
			local a = index / 12 * 2 * math.pi
			collar[index] = { 2.95 * math.cos(a), 8.2 + 0.07 * math.sin(a * 5), 2.95 * math.sin(a) }
		end
		solid:Add(Shape.tube(collar, 0.36, { closed = true, sides = 5, smooth = 1, colour = c.accent }))
		local lip = {}
		for index = 1, 12 do
			local a = index / 12 * 2 * math.pi
			lip[index] = { 3.15 * math.cos(a), 9.55, 3.15 * math.sin(a) }
		end
		solid:Add(Shape.tube(lip, 0.3, { closed = true, sides = 5, smooth = 1, colour = ROPE }))
		solid:Add(star(Shape, 1.25, 0.4, GOLD, 2):Turn(0, 0, 9), 0.15, 6.9, 3.35)
		local glass = Shape.lathe({
			{ 3.7, 1.1 },
			{ 4.2, 1.9 },
			{ 4.35, 4 },
			{ 4.05, 6.4 },
			{ 3.1, 7.8 },
			{ 2.85, 8.4 },
			{ 3.15, 9.5 },
		}, { sides = 16, smooth = 2, colour = 0xD9F6FF })
		-- Two strokes of light down the glass: without them an empty jar is a lid that floats in the air.
		local shine = Shape.new()
		for _, row in { { 128, 2.4, 6.2, 0.2 }, { 142, 3.6, 5.2, 0.12 }, { 308, 2.6, 6, 0.16 } } do
			local a = math.rad(row[1])
			local line = {}
			for step = 0, 4 do
				local y = row[2] + (row[3] - row[2]) * step / 4
				local r = 4.42 - 0.052 * (y - 4) ^ 2
				line[step + 1] = { r * math.cos(a), y, r * math.sin(a) }
			end
			shine:Add(Shape.tube(line, row[4], { sides = 5, smooth = 1, colour = 0xFFFFFF }))
		end
		return make.Craft.pieces(make.Craft.toon(solid, { unit = 9, seed = 4, strokes = 3 }), {
			make.Craft.piece(glass, "SmoothPlastic", { transparency = 0.82 }),
			make.Craft.piece(shine, "SmoothPlastic"),
		})
	end,
	["toon/jar_heap"] = function(make)
		local Shape = make.Shape
		local heap = Shape.ball(Vector3.new(3.7, 0.8, 3.7), 3, 3):Paint(0xFFC22E)
		for index = 1, 15 do
			local a = index * 2.39996
			local far = 3.05 * math.sqrt((index - 0.4) / 15)
			local size = 0.78 + 0.3 * ((index * 7) % 5) / 4
			heap:Add(
				star(Shape, size, 0.42, if index % 3 == 0 then 0xFFE48A else GOLD, 1):Turn(
					-60 + (index * 37) % 50,
					(index * 71) % 360,
					(index * 53) % 72
				),
				far * math.cos(a),
				0.95 - 0.55 * (far / 3.05) ^ 2,
				far * math.sin(a)
			)
		end
		return make.Craft.toon(heap, { unit = 6, seed = 9, strokes = 0, shine = true })
	end,
	-- One round of stars that press against the glass from inside. They are paint and not light: light has no edges.
	["toon/jar_round"] = function(make)
		local Shape = make.Shape
		local round = Shape.new()
		for index = 1, 9 do
			local a = index / 9 * 2 * math.pi
			local big = 1.05 + 0.2 * ((index * 5) % 3) / 2
			round:Add(
				star(Shape, big, 0.36, if index % 3 == 0 then 0xFFE48A else GOLD, 1)
					:Turn(0, 0, (index * 47) % 72)
					:Turn(0, 90 - math.deg(a), 0),
				3.72 * math.cos(a),
				0.4 * math.sin(index * 2.4),
				3.72 * math.sin(a)
			)
		end
		return make.Craft.toon(round, { unit = 6, seed = 4, strokes = 0, shine = true })
	end,
	["toon/jar_star"] = function(make)
		-- Of light: it must be seen against sky, grass and fur.
		return { make.Craft.piece(star(make.Shape, 1, 0.42, 0xFFB61C, 2), "Neon") }
	end,
}
