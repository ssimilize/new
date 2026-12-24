-- The night light: a small shadow, awake and asleep, and the warm nest it wants to get into.
local function shade(sleeps: boolean): any
	return function(make)
		local Shape = make.Shape
		local body = Shape.lathe(
			if sleeps
				then { { 0, 0 }, { 2.6, 0 }, { 2.9, 0.7 }, { 2.2, 2 }, { 1, 2.7 }, { 0, 2.8 } }
				else { { 0, 0.3 }, { 1.7, 0 }, { 2.1, 1 }, { 1.9, 3 }, { 1.1, 4.5 }, { 0, 4.9 } },
			{
				sides = 16,
				smooth = 1,
				colour = 0x4B3F72,
				wave = function(a, t)
					return 1 + 0.12 * math.sin(a * 5) * math.max(0, 1 - t * 2.5) -- a hem that flutters
				end,
			}
		)
		for _, side in { -1, 1 } do
			body:Add(
				Shape.ball(Vector3.new(1, 1.7, 0.7), 1):Paint(0x4B3F72):Turn(0, 0, -18 * side),
				side * 1.1,
				if sleeps then 2.5 else 4.9,
				0
			)
		end
		local pieces = make.Craft.toon(body, { unit = 4, line = 0.14, strokes = 0, shade = 0.2 })
		local face = Shape.new()
		for _, side in { -1, 1 } do
			if sleeps then
				face:Add(
					Shape.box(Vector3.new(0.9, 0.16, 0.2), { colour = 0xFFE9B0 }):Turn(0, 0, 8 * side),
					side * 0.85,
					1.6,
					2.35
				)
			else
				face:Add(Shape.ball(Vector3.new(0.85, 1.15, 0.4), 1):Paint(0xFFF3C4), side * 0.75, 2.9, 1.85)
			end
		end
		if sleeps then
			-- its nightcap has slipped over one ear
			face:Add(
				Shape.lathe(
					{ { 1.3, 0 }, { 1.2, 0.4 }, { 0.7, 1.2 }, { 0, 1.8 } },
					{ sides = 8, colour = 0xFF8FB3 }
				)
					:Turn(0, 0, -28),
				0.7,
				2.4,
				0
			)
			face:Add(Shape.ball(0.6, 1):Paint(0xFFFFFF), 1.6, 3.9, 0)
		end
		table.insert(pieces, make.Craft.piece(face, "Neon"))
		return pieces
	end
end

-- 14 wide, open to +z: a basket with a lining, a pillow and a blanket turned back.
local function basket(wood: number, lining: number, blanket: number): any
	return function(make)
		local Shape = make.Shape
		local nest = Shape.lathe({
			{ 0, 0.4 },
			{ 5.4, 0.2 },
			{ 7, 1.6 },
			{ 7.4, 3.4 },
			{ 6.6, 4 },
			{ 5.8, 3.2 },
			{ 5.2, 1.6 },
			{ 0, 1.4 },
		}, {
			sides = 22,
			smooth = 1,
			colour = wood,
			wave = function(a, t)
				-- lower in front, so that one looks in
				return 1 + 0.03 * math.sin(a * 11) * math.sin(t * math.pi)
			end,
		})
		nest:Split(function(x, y, z)
			return if math.sqrt(x * x + z * z) < 6.3 then y - 1 else -1
		end, lining)
		nest:Add(Shape.ball(Vector3.new(7, 2.2, 3.4), 2, 2.8):Paint(0xFFF6E8):Turn(-14, 0, 0), 0, 3, -2.8)
		nest:Add(Shape.ball(Vector3.new(9.4, 1.6, 6), 2, 3):Paint(blanket), 0, 2.4, 1.8)
		nest:Add(Shape.ball(Vector3.new(9.6, 1, 1.8), 2, 3):Paint(0xFFF6E8), 0, 3.1, -0.9)
		return make.Craft.toon(nest, { unit = 7, line = 0.2, strokes = 0, shade = 0.22 })
	end
end

return {
	["plush/task_shade"] = shade(false),
	["plush/task_shadesleeps"] = shade(true),
	["plush/task_nest"] = basket(0xC98F5A, 0xFFC27A, 0x7FB2F0),
	["jelly/task_shade"] = shade(false),
	["jelly/task_shadesleeps"] = shade(true),
	["jelly/task_nest"] = basket(0x74D6CF, 0xFFD27A, 0xFF8CC6),
}
