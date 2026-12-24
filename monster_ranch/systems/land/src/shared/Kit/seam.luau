-- What holds the Patchwork together: a stitch over the two rolls of a seam, and the button where four lands meet. Both stand on the
-- height of the border itself (the crease between the rolls), a stitch lies along x, across the seam.
local replicated = game:GetService("ReplicatedStorage")
local Ink = require(replicated.Systems.WorldToon.Ink)

local RED, DEEP = 0xFF5C62, 0xC92F48

local function lost(make, shape: any, unit: number, line: number): any
	return make.Craft.toon(shape, { unit = unit, line = line, strokes = 0, shade = 0.22, shine = false })
end

-- Dark, lying in a plate that looks up.
local function hole(Shape, r: number): any
	return Ink.disc(Shape, r * 2, r * 2, 0x5A2438, 10):Turn(-90, 0, 0)
end

local function yarn(Shape, points: { { number } }, thick: number, turns: number): any
	local thread = Shape.tube(points, thick, { sides = 8, smooth = 2, colour = RED, soft = 180 })
	-- two strands twisted around each other
	return thread:Paint(function(x, y, z)
		local wave = math.sin(x * turns + math.atan2(z, y - 2) * 2)
		return Shape.Colour.mix(RED, DEEP, math.clamp(wave * 1.6 - 0.5, 0, 1) * 0.75)
	end)
end

-- The needle in the hem of a land that is not open yet (shared/Fold), 96 long. It leans over the border, its front (+z) looks at whoever
-- comes; the origin is the crest of the roll it sticks in. EYE: the middle of its eye.
local LEAN = math.rad(17)
local function lean(y: number, x: number?): { number }
	return { x or 0, y * math.cos(LEAN), y * math.sin(LEAN) }
end
local EYE = 74

return {
	["toon/fold_needle"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local steel = Shape.lathe(
				{ { 0, -14 }, { 1.9, 0 }, { 2.6, 24 }, { 2.7, 58 }, { 3.2, 66 }, { 0, 66.5 } },
				{ sides = 12, smooth = 1, colour = 0xC9D5EE, soft = 60 }
			)
			local ring = {}
			for i = 0, 15 do
				local a = i / 16 * 2 * math.pi
				ring[i + 1] = { math.cos(a) * 3.5, EYE + math.sin(a) * 10.5, 0 }
			end
			steel:Add(
				Shape.tube(ring, 1.75, { closed = true, sides = 8, smooth = 1, colour = 0xC9D5EE, soft = 60 })
			)
			-- one long light down its side
			steel:Paint(function(x, _, z)
				local a = math.atan2(z, x)
				return Shape.Colour.mix(0xC9D5EE, 0xFFFFFF, math.clamp(1.6 - math.abs(a - 1.1) * 2.6, 0, 1))
			end)
			return make.Craft.toon(
				steel:Turn(17, 0, 0),
				{ unit = 26, line = 0.55, strokes = 0, shine = true, shade = 0.3 }
			)
		end,
	},
	-- Its thread, white, so that every land gives it a colour of its own: out of the eye, down over the hem, once around itself, and a loop to
	-- pull at lies before the gate.
	["toon/fold_thread"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local eye = lean(EYE - 5)
			local x, y, z = eye[1], eye[2], eye[3]
			local thread = Shape.tube({
				{ x - 7, y - 26, z - 13 },
				{ x - 3, y - 6, z - 6 },
				{ x, y, z },
				{ x + 3, y - 7, z + 6 },
				{ x + 7, y - 30, z + 10 },
				{ x + 9, 14, 32 },
				{ x + 8, -12, 40 },
				{ x + 2, -30, 43 },
				{ x - 14, -33.4, 50 },
				{ x - 30, -33, 44 },
				{ x - 34, -31.4, 34 },
				{ x - 22, -31.6, 34 },
				{ x - 24, -31, 48 },
				{ x - 44, -32.6, 56 },
				{ x - 58, -33, 50 },
			}, 1.25, { sides = 8, smooth = 3, colour = 0xFFFFFF, soft = 180 })
			-- the end that goes back into the cloth
			thread:Add(Shape.tube({
				{ x - 7, y - 26, z - 13 },
				{ x - 9, 26, -12 },
				{ x - 16, 6, -10 },
				{ x - 22, -5, -4 },
			}, 1.25, { sides = 8, smooth = 3, colour = 0xFFFFFF, soft = 180 }))
			local loop = {}
			for i = 0, 11 do
				local a = i / 12 * 2 * math.pi
				loop[i + 1] = { x - 66 + math.cos(a) * 8, -32.4, 50 + math.sin(a) * 6 }
			end
			thread:Add(
				Shape.tube(loop, 1.5, { closed = true, sides = 8, smooth = 1, colour = 0xFFFFFF, soft = 180 })
			)
			thread:Paint(function(px, py, pz)
				local wave = math.sin((px + py + pz) * 0.9)
				return Shape.Colour.mix(0xFFFFFF, 0xC4BEDA, math.clamp(wave * 1.4 - 0.4, 0, 1))
			end)
			return { make.Craft.piece(thread, "SmoothPlastic") }
		end,
	},
	-- A stitch of the same thread on the crest of the roll, along x.
	["toon/fold_stitch"] = function(make)
		local Shape = make.Shape
		local thread = Shape.tube({
			{ -12, -3, 0 },
			{ -10.5, 0.6, 0 },
			{ -6, 1.7, 0 },
			{ 6, 1.7, 0 },
			{ 10.5, 0.6, 0 },
			{ 12, -3, 0 },
		}, 1.25, { sides = 7, smooth = 2, colour = 0xFFFFFF, soft = 180 })
		return { make.Craft.piece(thread, "SmoothPlastic") }
	end,
	-- As thick as an arm, and where it goes into the cloth, the cloth pulls together: a dark hole with a lip around it.
	["toon/stitch"] = function(make)
		local Shape = make.Shape
		local thread = yarn(Shape, {
			{ -16, -1.5, 0 },
			{ -15.6, 3.4, 0 },
			{ -10.5, 5.9, 0 },
			{ 0, 6.3, 0 },
			{ 10.5, 5.9, 0 },
			{ 15.6, 3.4, 0 },
			{ 16, -1.5, 0 },
		}, 2.1, 0.62)
		for _, side in { -1, 1 } do
			thread:Add(
				Shape.lathe(
					{ { 0, 0.25 }, { 2.6, 0.35 }, { 3.7, 1 }, { 5, 0.7 }, { 6.4, -0.8 } },
					{ sides = 11, smooth = 1, soft = 180, colour = 0xFFE5B8, open = true }
				)
					:Paint(function(x, _, z)
						return if x * x + z * z < 7.4 then 0x7A3B3A else 0xFFE5B8
					end)
					:Turn(0, 0, -21 * side), -- as the roll falls there
				side * 15.6,
				2.1,
				0
			)
		end
		return { make.Craft.piece(thread, "SmoothPlastic") }
	end,
	-- The whip stitch around a patch, 10 long, across its rim.
	["toon/patch_stitch"] = function(make)
		local Shape = make.Shape
		local thread = Shape.tube(
			{ { -5, -1.6, 0 }, { -4.2, 0.9, 0 }, { 0, 1.7, 0 }, { 4.2, 0.9, 0 }, { 5, -1.6, 0 } },
			1.05,
			{ sides = 6, smooth = 1, colour = 0xFFFFFF, soft = 180 }
		)
		thread:Paint(function(x, y, z)
			local wave = math.sin(x * 1.3 + math.atan2(z, y) * 2)
			return Shape.Colour.mix(0xFFFAF0, 0xE9C9B4, math.clamp(wave * 1.6 - 0.4, 0, 1) * 0.8)
		end)
		return { make.Craft.piece(thread, "SmoothPlastic") }
	end,
	-- ── What was lost while sewing ──
	-- A coat button, 26 across. Its thread has given up.
	["toon/lost_button"] = function(make)
		local Shape = make.Shape
		local plate = Shape.lathe({
			{ 0, 1.6 },
			{ 7.6, 1.6 },
			{ 9.2, 2.6 },
			{ 11.2, 3.4 },
			{ 12.8, 2.4 },
			{ 13, 0.6 },
			{ 11.6, -0.8 },
			{ 0, -1.2 },
		}, { sides = 22, smooth = 1, soft = 180, colour = 0xFFC83A })
		plate:Paint(function(x, y, z)
			return Shape.Colour.mix(0xF59A23, 0xFFE27A, math.clamp((y + 0.4) / 4 + (x - z) / 90, 0, 1))
		end)
		local pieces = lost(make, plate, 20, 0.4)
		local out = pieces[1].shape
		for _, side in { -1, 1 } do
			for _, front in { -1, 1 } do
				out:Add(hole(Shape, 1.7), side * 3, 1.72, front * 3)
			end
		end
		out:Add(
			yarn(Shape, { { -3, 1, 3 }, { -2.6, 2.7, 1 }, { -2.8, 2.7, -1.4 }, { -3, 1, -3 } }, 0.75, 1.4)
		)
		out:Add(yarn(Shape, {
			{ 3, 1, 3 },
			{ 3.4, 3, 4 },
			{ 7, 3.6, 7 },
			{ 11, 4.3, 9 },
			{ 14, 1.6, 10.6 },
			{ 18, -3.6, 13 },
			{ 22, -5, 10 },
			{ 25, -5.4, 13 },
		}, 0.75, 1.4))
		return pieces
	end,
	-- Off a child's cardigan: a heart, with two holes for eyes; it has found that out itself and smiles.
	["toon/lost_heart"] = function(make)
		local Shape = make.Shape
		local plate =
			Shape.slab(Shape.Outline.heart(25, 24), 3.4, { round = 1.2, steps = 2, colour = 0xFF6FA6 })
		plate:Paint(function(x, y)
			return Shape.Colour.mix(0xE8407F, 0xFF9CC4, math.clamp((y + 9) / 18 + x / 60, 0, 1))
		end)
		local pieces = lost(make, plate:Turn(-90, 0, 0), 20, 0.4)
		local out = pieces[1].shape
		for _, side in { -1, 1 } do
			out:Add(hole(Shape, 1.6), side * 3.6, 1.78, -1.6)
			out:Add(Ink.disc(Shape, 3, 2.1, 0xFFB7D3, 9):Turn(-90, 0, 0), side * 7.2, 1.78, 1.4)
		end
		out:Add(
			Ink.line(Shape, { { -2.4, 0.9 }, { 0, -0.7 }, { 2.4, 0.9 } }, 0.62, 0x8E1F4A):Turn(-90, 0, 0),
			0,
			1.9,
			2.4
		)
		return pieces
	end,
	-- A safety pin, 46 long, and it is open: nobody is to sit down here.
	["toon/lost_pin"] = function(make)
		local Shape = make.Shape
		local STEEL, LIGHT = 0xB9C7E6, 0xF4F8FF
		local function wire(points: { { number } }, thick: number): any
			return Shape.tube(points, thick, { sides = 7, smooth = 2, colour = STEEL, soft = 180 })
				:Paint(function(_, _, z)
					return Shape.Colour.mix(STEEL, LIGHT, math.clamp(0.5 + 0.9 * math.sin(z * 1.4), 0, 1))
				end)
		end
		local pin = wire({ { 21, 1.2, 4 }, { 0, 1.2, 4.3 }, { -19, 1.2, 4 } }, 0.95)
		local coil = {}
		for i = 0, 14 do
			local a = -math.pi / 2 + i / 14 * 2.45 * math.pi
			coil[i + 1] = { -19 - math.cos(a) * 3.4, 1.2 + i * 0.13, 0.6 - math.sin(a) * 3.4 }
		end
		pin:Add(wire(coil, 0.95))
		pin:Add(wire({ { -19, 3, -2.8 }, { -4, 6, -7 }, { 12, 10, -12 }, { 20, 12.4, -15 } }, 0.8))
		pin:Add(
			Shape.lathe({ { 0, 2.6 }, { 0.75, 0 } }, { sides = 7, colour = LIGHT, open = true })
				:Turn(0, 0, -72)
				:Turn(0, 20, 0),
			20,
			12.4,
			-15
		)
		local pieces = lost(make, pin, 24, 0.32)
		local cap = Shape.box(Vector3.new(7, 4.4, 12), { round = 1.8, steps = 2, colour = 0x38B6E8 })
		cap:Paint(function(_, y, z)
			return Shape.Colour.mix(0x1F8FD0, 0x7FDDFB, math.clamp(0.5 + y / 5 - z / 26, 0, 1))
		end)
		local capped = lost(make, cap, 12, 0.36)
		pieces[1].shape:Add(capped[1].shape, 22, 1.8, 1)
		return pieces
	end,
	-- A thimble upside up, 17 high, and somebody has moved in: a door, a window, a match for a chimney.
	["toon/lost_thimble"] = function(make)
		local Shape = make.Shape
		local hut = Shape.lathe({
			{ 0, 17.4 },
			{ 3.4, 17 },
			{ 5.7, 15.2 },
			{ 6.6, 12 },
			{ 7.8, 2.6 },
			{ 9.1, 2.2 },
			{ 9.3, 0.9 },
			{ 8.6, -0.6 },
			{ 0, -0.6 },
		}, { sides = 20, smooth = 1, soft = 180, colour = 0xFFD35A })
		hut:Paint(function(x, y, z)
			local a = math.atan2(z, x)
			local row = math.floor(y / 1.9)
			local dent = y > 5
				and math.cos(a * 11 + (row % 2) * math.pi) * math.cos(y / 1.9 * 2 * math.pi) > 0.35
			return Shape.Colour.mix(
				if dent then 0xD9932F else 0xF5B93C,
				0xFFF0A8,
				math.clamp(math.cos(a - 0.9) * 1.5 - 0.5, 0, 1)
			)
		end)
		hut:Add(Shape.tube({ { 2.6, 14, -2 }, { 3, 21.5, -2.6 } }, 0.62, { sides = 5, colour = 0xE9CF9F }))
		hut:Add(Shape.ball(Vector3.new(2.2, 2.8, 2.2), 2):Paint(0xE8484F), 3.1, 22.4, -2.7)
		local pieces = lost(make, hut, 18, 0.36)
		local out = pieces[1].shape
		out:Add(Ink.disc(Shape, 5, 8, 0x6B3A22, 14):Turn(-7, 0, 0), 0, 3.6, 8.2)
		out:Add(Ink.disc(Shape, 4.1, 7.1, 0x3FB7A6, 14):Turn(-7, 0, 0), 0, 3.6, 8.32)
		out:Add(Ink.disc(Shape, 0.8, 0.8, 0xFFE27A, 8):Turn(-7, 0, 0), 1.2, 3.4, 8.46)
		out:Add(Ink.disc(Shape, 3.6, 3.6, 0x6B3A22, 12):Turn(-6, 0, 0), 0, 11.4, 7.3)
		local light = make.Craft.piece(
			Ink.disc(Shape, 2.8, 2.8, 0xFFE98A, 12):Turn(-6, 0, 0):Move(0, 11.4, 7.42),
			"Neon",
			{
				tile = false,
				light = true,
			}
		)
		table.insert(pieces, light)
		return pieces
	end,
	-- The spool the red thread of all the seams comes from, 27 high; its end has run away over the ground.
	["toon/lost_spool"] = function(make)
		local Shape = make.Shape
		local wood = Shape.lathe({
			{ 2.4, 26.6 },
			{ 10.6, 26.4 },
			{ 11.4, 24.6 },
			{ 10.4, 22.8 },
			{ 6, 21.2 },
			{ 6, 5.6 },
			{ 10.4, 4 },
			{ 11.4, 2.2 },
			{ 10.8, 0.2 },
			{ 0, 0 },
		}, { sides = 20, smooth = 1, soft = 180, colour = 0xE8B878 })
		wood:Paint(function(x, y, z)
			local ring = math.sin(math.sqrt(x * x + z * z) * 2.2 + y * 0.3)
			return Shape.Colour.mix(0xD79A58, 0xF7D7A0, 0.5 + 0.35 * ring)
		end)
		local wound = Shape.lathe({
			{ 6, 22 },
			{ 9.2, 20.8 },
			{ 9.9, 17 },
			{ 9.6, 13 },
			{ 9.9, 9 },
			{ 9.2, 6 },
			{ 6, 4.8 },
		}, { sides = 20, smooth = 2, soft = 180, colour = RED, open = true })
		wound:Paint(function(x, y, z)
			local a = math.atan2(z, x)
			return if math.sin(y * 4.4 + a) > 0.25 then RED else DEEP
		end)
		wood:Add(wound)
		wood:Add(Shape.lathe({ { 0, 26 }, { 2.4, 26.65 } }, { sides = 12, colour = 0x5A3520, open = true }))
		local pieces = lost(make, wood, 26, 0.42)
		pieces[1].shape:Add(yarn(Shape, {
			{ 9.4, 8, 3 },
			{ 10.8, 5, 7 },
			{ 12, 1.2, 12 },
			{ 10, 0.9, 19 },
			{ 15, 0.9, 24 },
			{ 22, 0.9, 20 },
			{ 27, 0.9, 25 },
			{ 24, 1, 32 },
			{ 30, 0.9, 38 },
		}, 0.9, 1.2))
		return pieces
	end,
	-- The tape with which the world was measured: it lies along the seam, 100 studs of it, and the four sizes are drawn on it where they
	-- end: a paw at 2, 8, 26 and 96.
	["toon/lost_tape"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local YELLOW, PALE = 0xFFD43B, 0xFFF0A0
			local function lie(x: number): number -- it does not lie quite flat
				return 0.7 + 0.75 * math.sin(x * 0.16) ^ 2 * math.clamp((96 - x) / 20, 0, 1)
			end
			local tape = Shape.new()
			for x = 0, 95, 5 do
				local y0, y1 = lie(x), lie(x + 5)
				tape:Add(
					Shape.box(
						Vector3.new(5.05 / math.cos(math.atan2(y1 - y0, 5)), 0.5, 10),
						{ colour = if x // 5 % 2 == 0 then YELLOW else 0xFFDE5E }
					):Turn(0, 0, math.deg(math.atan2(y1 - y0, 5))),
					x + 2.5,
					(y0 + y1) / 2,
					0
				)
			end
			tape:Add(
				Shape.box(Vector3.new(1.6, 1, 11), { round = 0.3, steps = 1, colour = 0xC9D5EE }),
				100.6,
				0.7,
				0
			)
			local roll = {}
			for i = 0, 40 do -- what is still rolled up
				local a, r = -math.pi / 2 - i * 0.42, 8.6 - i * 0.16
				roll[i + 1] = { math.cos(a) * r, 8.9 + math.sin(a) * r, 0 }
			end
			for i = 1, #roll - 1 do
				local p, q = roll[i], roll[i + 1]
				local dx, dy = q[1] - p[1], q[2] - p[2]
				tape:Add(
					Shape.box(
						Vector3.new(math.sqrt(dx * dx + dy * dy) + 0.35, 0.5, 10),
						{ colour = if i % 2 == 0 then YELLOW else PALE }
					):Turn(0, 0, math.deg(math.atan2(dy, dx))),
					(p[1] + q[1]) / 2,
					(p[2] + q[2]) / 2,
					0
				)
			end
			local pieces = lost(make, tape, 40, 0.34)
			local out = pieces[1].shape
			for x = 2, 98, 4 do
				local long = if x % 20 == 2 then 5.4 else 3
				out:Add(
					Shape.box(
						Vector3.new(if x % 20 == 2 then 0.7 else 0.42, 0.12, long),
						{ colour = 0x3A2A4A }
					)
						:Calm(0.9),
					x,
					lie(x) + 0.31,
					4.7 - long / 2
				)
			end
			for _, one in { { 2, 1.5 }, { 8, 2.4 }, { 26, 3.7 }, { 94, 5 } } do
				local paw = Shape.new()
				local k = one[2]
				paw:Add(Ink.disc(Shape, k, k * 0.84, 0xE8407F, 10))
				for t = -1.5, 1.5 do
					paw:Add(
						Ink.disc(Shape, k * 0.34, k * 0.42, 0xE8407F, 7),
						t * k * 0.33,
						k * (0.74 - 0.07 * t * t),
						0.01
					)
				end
				out:Add(
					paw:Turn(-90, 0, 0),
					one[1] + (if k < 2 then 0.4 else 0),
					lie(one[1]) + 0.42,
					-2 + k * 0.1
				)
			end
			return pieces
		end,
	},
	-- 46 across, sewn on with a cross.
	["toon/button"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local plate = Shape.lathe({
				{ 0, 5.4 },
				{ 15, 5.4 },
				{ 17.5, 6.2 },
				{ 19, 8 },
				{ 21.5, 8.4 },
				{ 23, 6.6 },
				{ 22.4, 3.4 },
				{ 20, 1 },
				{ 0, -4 },
			}, { sides = 36, smooth = 1, soft = 180, colour = 0x4FC3F7 })
			plate:Paint(function(x, y, z)
				return Shape.Colour.mix(0x2C8FE0, 0x7FE0FF, math.clamp((y - 1) / 7 + (x - z) / 160, 0, 1))
			end)
			local pieces =
				make.Craft.toon(plate, { unit = 26, line = 0.7, strokes = 0, shade = 0.24, shine = false })
			local out = pieces[1].shape
			for _, side in { -1, 1 } do
				for _, front in { -1, 1 } do
					out:Add(
						Shape.lathe(
							{ { 0, 0.3 }, { 2.6, 0.3 }, { 2.9, -0.4 } },
							{ sides = 12, colour = 0x1D3F78, open = true }
						),
						side * 5.4,
						5.5,
						front * 5.4
					)
				end
			end
			for _, turn in { 45, -45 } do
				local thread = yarn(Shape, {
					{ -7.6, 4, 0 },
					{ -6.6, 6.6, 0 },
					{ 0, 7.8 + turn / 90, 0 },
					{ 6.6, 6.6, 0 },
					{ 7.6, 4, 0 },
				}, 1.3, 1.1)
				out:Add(thread:Turn(0, turn, 0))
			end
			return pieces
		end,
	},
}
