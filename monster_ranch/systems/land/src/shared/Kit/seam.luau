-- What holds the Patchwork together: a stitch over the two rolls of a seam, and the button where four lands meet. Both stand on the
-- height of the border itself (the crease between the rolls), a stitch lies along x, across the seam.
local RED, DEEP = 0xFF5C62, 0xC92F48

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
	["toon/stitch"] = function(make)
		local Shape = make.Shape
		local thread = yarn(Shape, {
			{ -17, -2.5, 0 },
			{ -15.5, 1.8, 0 },
			{ -10.5, 4.3, 0 },
			{ 0, 4.7, 0 },
			{ 10.5, 4.3, 0 },
			{ 15.5, 1.8, 0 },
			{ 17, -2.5, 0 },
		}, 1.25, 0.9)
		return { make.Craft.piece(thread, "SmoothPlastic") }
	end,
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
