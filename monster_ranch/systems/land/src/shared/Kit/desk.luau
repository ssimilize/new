-- The drawing boards behind the ink bath of Toon Meadows. Ink runs on for two seconds over an edge before it looks down: from the ramp a
-- horse of ink just reaches the table with the golden nib, everybody else lands in the brook between them. The ramp begins in the grass, its edge and the table are 33 over the water, 62 studs apart. The ramp
-- begins at -z and ends at its high edge at +z; the table is the same way round, so one arrives at its -z side.
local INK, WOOD, PALE, PAPER, GOLD = 0x2A1658, 0xE39A5B, 0xF7C48A, 0xFFF8E6, 0xFFC93C
local COLOURS = { 0xFF5D68, 0x3FA7FF, 0xFFC93C, 0x46C46A }
local HIGH = 26
local FROM, TO = -24, 22 -- of the ramp, along z
local LONG = math.sqrt((TO - FROM) ^ 2 + HIGH ^ 2)
local LEAN = math.deg(math.atan2(HIGH, TO - FROM))

-- marks: what is drawn on the paper, flat around 0, y up.
local function board(Shape, wide: number, long: number, marks: any): any
	local out = Shape.box(Vector3.new(wide, 1.5, long), { round = 0.45, colour = WOOD })
	for _, x in { -wide / 2 + 0.75, wide / 2 - 0.75 } do -- a rail left and right
		out:Add(Shape.box(Vector3.new(1.1, 0.7, long - 1), { round = 0.2, colour = 0xB96F3A }), x, 0.9, 0)
	end
	out:Add(Shape.box(Vector3.new(wide - 4, 0.3, long - 3), { colour = PAPER }), 0, 0.85, 0)
	out:Add(marks, 0, 1.02, 0)
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do -- held by four pins
			out:Add(
				Shape.lathe(
					{ { 0, 0.75 }, { 0.7, 0.55 }, { 0.75, 0.2 }, { 0.3, 0 } },
					{ sides = 9, smooth = 1, colour = 0xFF5D68 }
				),
				x * (wide / 2 - 3),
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
			-- Arrows that somebody has drawn in a hurry, and a line where to jump.
			local marks = Shape.new()
			for n = 0, 2 do
				local arrow = Shape.slab(
					{ { 0, 4.4 }, { 5.6, -0.6 }, { 5, -3.2 }, { 0.3, 1.1 }, { -4.8, -3.4 }, { -5.7, -0.9 } },
					0.14,
					{ colour = INK }
				)
				marks:Add(arrow:Turn(90, 0, 0):Turn(0, 5 * n - 6, 0), 0.5 - 0.5 * n, 0, -14 + n * 11)
			end
			for n = -2, 2 do
				marks:Add(
					Shape.box(Vector3.new(2.7, 0.14, 1), { colour = 0xFF5D68 }):Turn(0, n * 3 % 4 - 2, 0),
					n * 3.7,
					0,
					LONG / 2 - 3.6
				)
			end
			local ramp = board(Shape, 24, LONG, marks)
			ramp:Turn(-LEAN, 0, 0):Move(0, HIGH / 2 - 0.8, (FROM + TO) / 2)
			for i, at in
				{
					{ -9.6, 17.5, 31, -8.6 },
					{ 9.6, 17.5, 31, -8.6 },
					{ -9.6, -1, 12.5, -0.6 },
					{ 9.6, -1, 12.5, -0.6 },
				}
			do
				ramp:Add(pencil(Shape, at[3], COLOURS[i]), at[1], at[4], at[2]) -- the first two stand on the bank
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
	-- Two paw prints of ink, one after the other along z, with a pale rim: they lie in the air between ramp and table, where somebody
	-- has run who did not look down. (steps: nobody bumps into them, mount/Config SOFT)
	["toon/ink_steps"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for _, side in { -1, 1 } do
			local paw = Shape.new()
			for _, look in { { PAPER, 0.42, 0 }, { INK, 0, 0.2 } } do
				local more, up = look[2], look[3]
				local pad = Shape.Outline.smooth({
					{ 0, 1.5 + more },
					{ 1.9 + more, -0.1 },
					{ 1.6 + more, -1.7 - more },
					{ 0, -1.35 - more },
					{ -1.6 - more, -1.7 - more },
					{ -1.9 - more, -0.1 },
				}, 2)
				paw:Add(Shape.slab(pad, 0.2, { colour = look[1] }), 0, 0, up)
				for n, at in { { -2.35, 1.5 }, { -0.9, 2.75 }, { 0.9, 2.75 }, { 2.35, 1.5 } } do
					local toe = Shape.slab(Shape.Outline.circle(0.72 + more, 9), 0.2, { colour = look[1] })
					paw:Add(toe:Scale(1, 1.25, 1):Turn(0, 0, 14 * (2.5 - n)), at[1], at[2], up)
				end
			end
			paw:Paint(function(_, _, _, _, _, nz, old) -- whoever stands in the brook sees them from below
				return if nz < -0.5 then INK else old
			end)
			out:Add(paw:Turn(-90, 0, 0):Turn(0, side * 5 + 180, 0), side * 2.6, 0, side * 3.9)
		end
		return { make.Craft.piece(out, "SmoothPlastic") }
	end,
	["toon/ink_table"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			-- A target, drawn by hand.
			local marks = Shape.new()
			for n, r in { 9.4, 6, 2.6 } do
				local ring = {}
				for k = 0, 21 do
					local a = k / 22 * 2 * math.pi
					local far = r + 0.25 * math.sin(a * 3 + n)
					ring[k + 1] = { math.cos(a) * far, 0, math.sin(a) * far }
				end
				marks:Add(
					Shape.tube(
						ring,
						0.62,
						{ closed = true, sides = 4, smooth = 1, colour = if n == 2 then INK else 0xFF5D68 }
					):Scale(1, 0.15, 1),
					0,
					0,
					-4
				)
			end
			local desk = board(Shape, 28, 32, marks)
			desk:Move(0, HIGH - 0.8, 0)
			for i, at in { { -11, -13 }, { 11, -13 }, { -11, 13 }, { 11, 13 } } do
				desk:Add(pencil(Shape, HIGH + 13, COLOURS[i]), at[1], -14, at[2]) -- it stands in the river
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
