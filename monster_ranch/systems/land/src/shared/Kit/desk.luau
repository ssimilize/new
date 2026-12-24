-- The drawing boards behind the ink bath of Toon Meadows. Ink runs on for two seconds over an edge before it looks down: from the ramp a
-- horse of ink just reaches the table with the golden nib, everybody else lands in the brook between them. Both are 26 high. The ramp
-- begins at -z and ends at its high edge at +z; the table is the same way round, so one arrives at its -z side.
local INK, WOOD, PALE, PAPER, GOLD = 0x2A1658, 0xE39A5B, 0xF7C48A, 0xFFF8E6, 0xFFC93C
local COLOURS = { 0xFF5D68, 0x3FA7FF, 0xFFC93C, 0x46C46A }
local HIGH = 26
local FROM, TO = -24, 22 -- of the ramp, along z
local LONG = math.sqrt((TO - FROM) ^ 2 + HIGH ^ 2)
local LEAN = math.deg(math.atan2(HIGH, TO - FROM))

local function board(Shape, wide: number, long: number, draw: (number, number) -> number, colour: number): any
	local out = Shape.box(Vector3.new(wide, 1.5, long), { round = 0.45, colour = WOOD })
	out:Split(function(x) -- three planks
		return 0.16 - math.min(math.abs(x - wide / 6), math.abs(x + wide / 6))
	end, 0xB96F3A)
	local paper = Shape.box(Vector3.new(wide - 3, 0.3, long - 3), { colour = PAPER }):Fine(2.6)
	paper:Split(function(x, _, z)
		return draw(x, z)
	end, colour)
	out:Add(paper, 0, 0.85, 0)
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do -- held by four pins
			out:Add(
				Shape.lathe(
					{ { 0, 0.75 }, { 0.7, 0.55 }, { 0.75, 0.2 }, { 0.3, 0 } },
					{ sides = 9, smooth = 1, colour = 0xFF5D68 }
				),
				x * (wide / 2 - 2.4),
				0.95,
				z * (long / 2 - 2.4)
			)
		end
	end
	return out
end

-- A pencil that stands on its point: from 0 up to `high`.
local function pencil(Shape, high: number, colour: number): any
	local body = Shape.lathe({
		{ 0, 0 },
		{ 0.55, 1.5 },
		{ 1.75, 5.2 },
		{ 1.8, 5.5 },
		{ 1.8, high - 3.4 },
		{ 1.9, high - 3.2 },
		{ 1.9, high - 2 },
		{ 1.75, high - 1.8 },
		{ 1.7, high - 0.4 },
		{ 0, high },
	}, { sides = 8, colour = colour })
	return body:Paint(function(x, y, z, _, _, _, old)
		if y < 1.6 then
			return INK
		elseif y < 5.3 then
			return PALE
		elseif y > high - 1.9 then
			return 0xFF9FB2
		elseif y > high - 3.3 then
			return 0xDDE3F2
		end
		return if math.sin(math.atan2(z, x) * 3) > 0.55 then Shape.Colour.mix(old, 0xFFFFFF, 0.4) else old
	end)
end

return {
	["toon/ink_ramp"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local ramp = board(Shape, 24, LONG, function(x, z)
				-- Arrows that somebody has drawn in a hurry, and a line where to jump.
				local best = -1
				for i = 0, 2 do
					local tip = -13 + i * 12.5
					if math.abs(x) < 6.5 then
						best = math.max(
							best,
							1.05 + 0.25 * math.sin(x + i) - math.abs(z - tip + math.abs(x) * 0.8)
						)
					end
				end
				local line = if math.sin(x * 1.1) > -0.35 then 0.6 - math.abs(z - LONG / 2 + 4.6) else -1
				return math.max(best, line)
			end, INK)
			ramp:Turn(-LEAN, 0, 0):Move(0, HIGH / 2 - 0.8, (FROM + TO) / 2)
			for i, at in { { -9.6, 17.5, 23 }, { 9.6, 17.5, 23 }, { -9.6, -1, 12.5 }, { 9.6, -1, 12.5 } } do
				ramp:Add(pencil(Shape, at[3], COLOURS[i]), at[1], -0.6, at[2])
			end
			-- Books that somebody has pushed under it.
			for i, row in { { 17, 3.4, 15, 0x7D6BC2 }, { 15, 2.8, 13, 0x46C4B0 }, { 16, 3, 12, 0xFF8FB0 } } do
				local y = ({ 1.7, 4.8, 7.7 })[i]
				local book = Shape.box(Vector3.new(row[1], row[2], row[3]), { round = 0.4, colour = row[4] })
				book:Add(
					Shape.box(Vector3.new(row[1] - 0.9, row[2] - 1, row[3] + 0.2), { colour = PAPER }),
					0.7,
					0,
					0
				)
				ramp:Add(book:Turn(0, i * 11 - 20, 0), 0, y, 6)
			end
			return make.Craft.toon(ramp, { unit = 16, line = 0.34, strokes = 0, shine = false, shade = 0.24 })
		end,
	},
	["toon/ink_table"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local desk = board(Shape, 28, 32, function(x, z)
				local far = math.sqrt(x * x + (z + 5) ^ 2)
				return 0.75 - math.min(math.abs(far - 9), math.abs(far - 5))
			end, 0xFF5D68)
			desk:Move(0, HIGH - 0.8, 0)
			for i, at in { { -11, -13 }, { 11, -13 }, { -11, 13 }, { 11, 13 } } do
				desk:Add(pencil(Shape, HIGH + 13, COLOURS[i]), at[1], -14, at[2])
			end
			-- The nib that whoever arrives may touch: cast in gold, on a pot of ink.
			local nib = Shape.slab(
				Shape.Outline.smooth({
					{ 0, 9 },
					{ 2.1, 4.6 },
					{ 2.5, 2.2 },
					{ 1.7, 0 },
					{ -1.7, 0 },
					{ -2.5, 2.2 },
					{ -2.1, 4.6 },
				}, 3),
				0.9,
				{ round = 0.3, steps = 1, colour = GOLD }
			)
			nib:Split(function(x, y)
				local hole = 0.62 - math.sqrt(x * x + (y - 3.6) ^ 2)
				return math.max(hole, if y > 3.6 then 0.13 - math.abs(x) else -1)
			end, INK)
			desk:Add(nib:Turn(0, 0, -8), 0, HIGH + 2.6, 11)
			desk:Add(
				Shape.lathe({
					{ 0, 3.2 },
					{ 1.7, 3.2 },
					{ 1.9, 2.6 },
					{ 1.5, 2.2 },
					{ 2.9, 1.7 },
					{ 3.2, 0.7 },
					{ 3, 0 },
				}, { sides = 18, smooth = 1, colour = INK }),
				0,
				HIGH - 0.1,
				11
			)
			return make.Craft.toon(desk, { unit = 16, line = 0.34, strokes = 0, shine = true, shade = 0.24 })
		end,
	},
}
