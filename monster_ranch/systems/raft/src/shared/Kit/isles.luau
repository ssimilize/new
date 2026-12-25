-- Twelve islets, each one small scene with one thing to do. The top of the sand is y = 0 for every scene, front +z; what moves is a piece of its own.
local Systems = game:GetService("ReplicatedStorage").Systems
local Goo = require(Systems.WorldJelly.Goo)

type Any = any

local TAU = 2 * math.pi
local SAND, WET, CREAM, WOOD, DARK = 0xFFE3A8, 0xF7C084, 0xFFF6EC, 0xC98A54, 0x8A5532
local TEAL, PINK, GOLD, GRAPE, LIME = 0x3FD8C8, 0xFF5FA2, 0xFFC93A, 0x8E6BFF, 0x8FE36A

local function ball(Shape: Any, x: number, y: number, z: number, colour: number, detail: number?): Any
	return Shape.ball(Vector3.new(x, y, z), detail or 3):Paint(colour):Soft(180)
end

local function box(Shape: Any, x: number, y: number, z: number, colour: number): Any
	return Shape.ball(Vector3.new(x, y, z), 3, 7):Paint(colour):Soft(48)
end

local function rod(Shape: Any, points: { { number } }, r: number, colour: number, smooth: number?): Any
	return Shape.tube(points, r, { sides = 9, smooth = smooth or 2, colour = colour, soft = 180 })
end

local function shut(Shape: Any, size: number): Any
	return Goo.line(Shape, {
		{ -size, size * 0.3 },
		{ -size * 0.45, -size * 0.35 },
		{ size * 0.45, -size * 0.35 },
		{ size, size * 0.3 },
	}, size * 0.32, nil, true)
end

return {
	-- 11 in radius, its top at 0, its foot in the water; a shell, a star and two tufts of weed.
	["jelly/raft_isle"] = function(make: Any)
		local Shape = make.Shape
		local isle = Shape.lathe({
			{ 0, 0.05 },
			{ 5, 0.02 },
			{ 8.2, -0.25 },
			{ 9.8, -1 },
			{ 11, -2.2 },
			{ 11.8, -4.5 },
			{ 12.4, -10 },
			{ 14, -16.5 },
		}, { sides = 30, smooth = 1, colour = SAND, soft = 180, open = true })
		isle:Split(function(x, y, z)
			return -1.05 + 0.25 * math.sin(math.atan2(z, x) * 5) - y
		end, WET)
		local solid = Shape.new()
		solid:Add(ball(Shape, 1.5, 0.7, 1.3, 0xFFB3CF):Turn(0, 30, 0), 6.6, 0.05, 4.2)
		for i = 0, 4 do
			local a = i / 5 * TAU
			solid:Add(
				ball(Shape, 0.42, 0.34, 1.1, 0xFF8A5C, 2):Move(0, 0, 0.42):Turn(0, math.deg(a), 0),
				-6.4,
				0.02,
				4.6
			)
		end
		for _, at in { { -7, -3.6 }, { 7.2, -3 } } do
			for i = -1, 1 do
				solid:Add(
					rod(Shape, {
						{ i * 0.4, -0.3, 0 },
						{ i * 0.75, 1, 0.2 },
						{ i * 1.3 + 0.2, 1.9 - math.abs(i) * 0.4, 0 },
					}, 0.22, if i == 0 then LIME else 0x5CC96A, 3),
					at[1],
					0,
					at[2]
				)
			end
		end
		return Goo.glaze(make, isle, solid, { unit = 14, gloss = 2, glow = 0xFFF3C8 })
	end,

	-- 1 A piano for crabs: eight keys in a bow; the crab stands behind it.
	["jelly/raft_piano"] = function(make: Any)
		local Shape = make.Shape
		local out = Shape.new()
		for n = -1, 1 do
			out:Add(box(Shape, 5, 3.2, 2, 0xD4315F):Turn(0, n * -26, 0), n * 4.4, 1.3, -4.6 + math.abs(n) * 1)
			out:Add(
				box(Shape, 5.3, 0.6, 2.7, 0xFF7FA8):Turn(0, n * -26, 0),
				n * 4.45,
				3,
				-4.4 + math.abs(n) * 1
			)
		end
		out:Add(
			Shape.slab(
				{ { -1.6, 0 }, { 1.6, 0 }, { 1.7, 2 }, { 0, 2.3 }, { -1.7, 2 } },
				0.2,
				{ colour = CREAM }
			)
				:Turn(-12, 0, 0),
			0,
			3.3,
			-4.6
		)
		for i = -1, 1 do
			out:Add(ball(Shape, 0.42, 0.34, 0.14, Goo.INK, 2):Turn(-12, 0, 0), i * 0.85, 4 + i * 0.22, -4.58)
			out:Add(
				rod(
					Shape,
					{ { i * 0.85 + 0.18, 4 + i * 0.22, -4.56 }, { i * 0.85 + 0.18, 4.75 + i * 0.22, -4.72 } },
					0.05,
					Goo.INK,
					1
				)
			)
		end
		return Goo.glaze(make, out, nil, { unit = 8, gloss = 3, glow = 0xFFC9EE })
	end,
	["jelly/raft_key"] = function(make: Any)
		local Shape = make.Shape
		return Goo.glaze(
			make,
			box(Shape, 1.75, 0.8, 5, 0xFFFFFF):Move(0, 0.1, 0),
			nil,
			{ unit = 4, gloss = 1 }
		)
	end,
	["jelly/raft_crab"] = function(make: Any)
		local Shape = make.Shape
		local crab = ball(Shape, 2.6, 1.6, 1.9, 0xFF6A4D, 4):Move(0, 1.3, 0)
		local solid = Shape.new()
		for _, side in { -1, 1 } do
			solid:Add(rod(Shape, { { side * 0.45, 1.9, 0.3 }, { side * 0.52, 2.6, 0.4 } }, 0.12, 0xFF6A4D))
			solid:Add(Goo.ball(Shape, 0.72, 0x35B7A5), side * 0.52, 2.75, 0.5)
			solid:Add(
				rod(
					Shape,
					{ { side * 1.1, 1.3, 0.2 }, { side * 1.9, 1.7, 0.5 }, { side * 2, 2.4, 0.6 } },
					0.24,
					0xFF6A4D,
					3
				)
			)
			solid:Add(ball(Shape, 1.15, 0.95, 0.6, 0xFF8A6B):Turn(0, 0, side * 30), side * 2.05, 2.8, 0.6)
			for leg = -1, 1 do
				solid:Add(rod(Shape, {
					{ side * 1, 0.9, leg * 0.5 },
					{ side * 1.8, 0.8, leg * 0.8 },
					{ side * 2.1, 0, leg },
				}, 0.14, 0xE0502F, 3))
			end
			solid:Add(Goo.disc(Shape, 0.5, 0.3, Goo.CHEEK, 12), side * 0.85, 1.25, 0.93)
		end
		solid:Add(Goo.line(Shape, { { -0.3, 0.1 }, { 0, -0.14 }, { 0.3, 0.1 } }, 0.1), 0, 1.35, 1)
		solid:Add(
			Shape.slab({
				{ -0.62, 0.34 },
				{ 0, 0.06 },
				{ 0.62, 0.34 },
				{ 0.62, -0.34 },
				{ 0, -0.06 },
				{ -0.62, -0.34 },
			}, 0.2, { colour = 0x2A1250 }),
			0,
			0.72,
			0.92
		)
		return Goo.glaze(make, crab, solid, { unit = 3, gloss = 1 })
	end,

	-- 2 Most's bathtub.
	["jelly/raft_tub"] = function(make: Any)
		local Shape = make.Shape
		local tub = Shape.lathe({
			{ 0, 0.5 },
			{ 2.2, 0.6 },
			{ 3, 1.4 },
			{ 3.3, 3 },
			{ 3.75, 3.35 },
			{ 3.6, 3.65 },
			{ 3.1, 3.3 },
			{ 2.8, 1.7 },
			{ 0, 1.2 },
		}, { sides = 26, smooth = 1, colour = 0xFFFFFF, soft = 180 })
		tub:Scale(1.5, 1, 1)
		local solid = Shape.new()
		for _, x in { -1, 1 } do
			for _, z in { -1, 1 } do
				solid:Add(ball(Shape, 1.2, 1.3, 1.2, GOLD), x * 3.1, 0.4, z * 1.7)
			end
		end
		solid:Add(
			rod(
				Shape,
				{ { 5.3, 0.2, 0 }, { 5.6, 3.4, 0 }, { 5.4, 4.8, 0 }, { 4.4, 5, 0 }, { 4, 4.4, 0 } },
				0.3,
				GOLD,
				4
			)
		)
		for _, side in { -1, 1 } do
			solid:Add(
				ball(Shape, 0.9, 0.4, 0.9, if side < 0 then 0xFF5F7E else 0x4FA8FF),
				5.5,
				3.9,
				side * 0.75
			)
		end
		solid:Add(ball(Shape, 8.6, 1.1, 5.4, 0x8FEBFF, 4), 0, 2.5, 0)
		return Goo.glaze(make, tub, solid, { unit = 8, gloss = 3 })
	end,
	["jelly/raft_suds"] = function(make: Any)
		local Shape = make.Shape
		local out = Shape.new()
		for i = 0, 12 do
			local a, far = i * 2.4, 0.5 + (i % 4) * 0.95
			out:Add(
				ball(
					Shape,
					2.2 - i % 3 * 0.45,
					1.9 - i % 3 * 0.4,
					2.2 - i % 3 * 0.45,
					if i % 4 == 1 then 0xDDF6FF else 0xFFFFFF,
					3
				),
				math.cos(a) * far * 1.3,
				0.5 + (i % 5) * 0.12,
				math.sin(a) * far * 0.62
			)
		end
		return Goo.glaze(make, out, nil, { unit = 6, gloss = 1 })
	end,

	-- 3 A candle that is a lighthouse. Its flame is a thing of its own.
	["jelly/raft_candle"] = function(make: Any)
		local Shape = make.Shape
		local wax = Shape.lathe({
			{ 0, 0 },
			{ 2.4, 0 },
			{ 2.15, 1 },
			{ 1.9, 5 },
			{ 1.75, 9.6 },
			{ 1.95, 10.1 },
			{ 1.5, 10.2 },
			{ 0, 9.8 },
		}, { sides = 24, smooth = 1, colour = CREAM, soft = 180 })
		wax:Split(function(x, y, z)
			return if y > 9.5 then -1 else math.sin((y * 0.62 + math.atan2(z, x)) * 1) - 0.1
		end, 0xFF5F7E)
		local solid = Shape.lathe(
			{ { 0, 0.1 }, { 4, 0.1 }, { 4.4, 0.9 }, { 3.9, 0.8 }, { 0, 0.55 } },
			{ sides = 24, smooth = 1, colour = GOLD, soft = 60 }
		)
		solid:Add(
			Shape.tube(
				Goo.arc(12, function()
					return 1.1
				end),
				0.26,
				{ closed = true, sides = 7, smooth = 1, colour = GOLD, soft = 180 }
			),
			5.2,
			1.2,
			0
		)
		for i, at in { { 0.4, 3.2 }, { 2.5, 2.2 }, { 4.6, 3.9 } } do
			solid:Add(
				Goo.drip(Shape, 0.36, at[2], CREAM, 9),
				math.cos(at[1]) * 1.75,
				10.1,
				math.sin(at[1]) * 1.75 + i * 0
			)
		end
		-- a door and two windows: somebody keeps this light
		solid:Add(ball(Shape, 1.4, 2.4, 0.5, DARK), 0, 1.5, 2.05)
		solid:Add(ball(Shape, 0.22, 0.22, 0.2, GOLD, 2), 0.4, 1.5, 2.32)
		solid:Add(ball(Shape, 0.9, 1.1, 0.4, 0x8FEBFF), 0.1, 4.6, 1.86)
		solid:Add(ball(Shape, 0.8, 1, 0.4, 0x8FEBFF), -0.1, 7.4, 1.76)
		solid:Add(rod(Shape, { { 0, 9.6, 0 }, { 0.05, 11, 0 } }, 0.14, Goo.INK))
		return Goo.glaze(make, wax, solid, { unit = 6, gloss = 2 })
	end,
	["jelly/raft_flame"] = function(make: Any)
		local Shape = make.Shape
		local out = Shape.lathe(
			{ { 0, 0 }, { 0.7, 0.35 }, { 0.95, 1.1 }, { 0.6, 2.2 }, { 0, 3.5 } },
			{ sides = 16, smooth = 2, colour = 0xFF9E2E, soft = 180 }
		)
		return {
			make.Craft.piece(out, "Neon"),
			make.Craft.piece(
				Shape.ball(Vector3.new(0.9, 1.3, 0.9), 3):Paint(0xFFF3A6):Move(0, 0.9, 0.55),
				"Neon"
			),
		}
	end,
	-- its beam, 60 long along +z
	["jelly/raft_beam"] = function(make: Any)
		local Shape = make.Shape
		local out = Shape.lathe(
			{ { 0.7, 0 }, { 7, 60 } },
			{ sides = 16, colour = 0xFFF0B0, open = true, soft = 180 }
		)
			:Turn(90, 0, 0)
		return { make.Craft.piece(out, "Neon", { transparency = 0.86 }) }
	end,

	-- 4 A door that stands alone; its leaf is hinged at x = -1.9.
	["jelly/raft_frame"] = function(make: Any)
		local Shape = make.Shape
		local out = Shape.new()
		for _, side in { -1, 1 } do
			out:Add(box(Shape, 0.9, 7.6, 1.1, CREAM), side * 2.35, 3.7, 0)
			out:Add(ball(Shape, 1.3, 1.3, 1.3, GOLD), side * 2.35, 7.8, 0)
		end
		out:Add(box(Shape, 6, 1, 1.2, CREAM), 0, 7.5, 0)
		out:Add(box(Shape, 6.4, 0.5, 3, 0x9A6BFF), 0, 0.12, 0.4)
		-- a name on a plate, and a bell nobody answers
		out:Add(ball(Shape, 1.7, 0.7, 0.3, GOLD), 0, 7.6, 0.6)
		out:Add(ball(Shape, 0.5, 0.5, 0.4, PINK), 2.4, 4.2, 0.6)
		return Goo.glaze(make, out, nil, { unit = 7, gloss = 1 })
	end,
	["jelly/raft_leafdoor"] = function(make: Any)
		local Shape = make.Shape
		local out = box(Shape, 3.7, 6.9, 0.42, TEAL):Move(1.88, 3.7, 0)
		local solid = Shape.new()
		for _, y in { 2.1, 5.1 } do
			for _, side in { -1, 1 } do
				solid:Add(box(Shape, 2.5, 2.3, 0.2, 0x7FF0E2), 1.88, y, side * 0.2)
			end
		end
		for _, side in { -1, 1 } do
			solid:Add(ball(Shape, 0.55, 0.55, 0.5, GOLD), 3.3, 3.6, side * 0.4)
		end
		return Goo.glaze(make, out, solid, { unit = 6, gloss = 1 })
	end,
	-- what shines out of it
	["jelly/raft_beyond"] = function(make: Any)
		local Shape = make.Shape
		return {
			make.Craft.piece(
				Shape.slab(
					{ { -1.9, 0.3 }, { 1.9, 0.3 }, { 1.9, 7 }, { -1.9, 7 } },
					0.1,
					{ colour = 0xFFE07A }
				),
				"Neon",
				{ transparency = 0.25 }
			),
		}
	end,

	-- 5 A tree of hats. The hats are things of their own.
	["jelly/raft_tree"] = function(make: Any)
		local Shape = make.Shape
		local out = Shape.tube({ { 0, -0.4, 0 }, { 0.3, 3, 0 }, { -0.2, 6, 0 }, { 0, 9.4, 0 } }, function(k)
			return 1 - 0.55 * k
		end, { sides = 14, smooth = 3, colour = WOOD, soft = 180 })
		for i = 0, 5 do
			local a, y = i * 2.2, 3.4 + i * 0.95
			local x, z, far = math.cos(a), math.sin(a), 3.3 - i * 0.28
			out:Add(
				rod(
					Shape,
					{ { 0, y, 0 }, { x * far * 0.6, y + 0.4, z * far * 0.6 }, { x * far, y + 1.5, z * far } },
					0.3,
					WOOD,
					3
				)
			)
		end
		for i = 0, 5 do -- roots
			local a = i / 6 * TAU
			out:Add(rod(Shape, {
				{ 0, 0.8, 0 },
				{ math.cos(a) * 1.3, 0.2, math.sin(a) * 1.3 },
				{ math.cos(a) * 2.2, -0.2, math.sin(a) * 2.2 },
			}, 0.4, DARK, 2))
		end
		return Goo.glaze(make, out, nil, { unit = 6, gloss = 1 })
	end,
	["jelly/raft_hat1"] = function(make: Any) -- a top hat
		local Shape = make.Shape
		local out = Shape.lathe(
			{ { 0, 2.3 }, { 1.3, 2.3 }, { 1.15, 1.2 }, { 1.05, 0.25 }, { 2, 0.2 }, { 2.05, 0.02 }, { 0, 0 } },
			{ sides = 22, smooth = 1, colour = GRAPE, soft = 50 }
		)
		return Goo.glaze(
			make,
			out,
			Shape.lathe(
				{ { 1.05, 0.26 }, { 1.27, 0.32 }, { 1.31, 0.84 }, { 1.12, 0.92 } },
				{ sides = 22, colour = GOLD, open = true, soft = 180 }
			),
			{ unit = 3, gloss = 1 }
		)
	end,
	["jelly/raft_hat2"] = function(make: Any) -- a party hat
		local Shape = make.Shape
		local out = Shape.lathe(
			{ { 0, 3 }, { 0.25, 2.6 }, { 1.35, 0 }, { 0, 0 } },
			{ sides = 20, smooth = 1, colour = TEAL, soft = 70 }
		)
		local solid = ball(Shape, 0.9, 0.9, 0.9, PINK):Move(0, 3, 0)
		for i = 0, 10 do
			local a, y = i * 2.4, 0.35 + i * 0.19
			local far = 1.35 - y * 0.42
			solid:Add(
				ball(Shape, 0.36, 0.36, 0.16, if i % 2 == 0 then CREAM else GOLD, 2):Turn(
					-22,
					90 - math.deg(a),
					0
				),
				math.cos(a) * far,
				y,
				math.sin(a) * far
			)
		end
		return Goo.glaze(make, out, solid, { unit = 3, gloss = 0 })
	end,
	["jelly/raft_hat3"] = function(make: Any) -- a bobble hat
		local Shape = make.Shape
		local out = Shape.lathe(
			{ { 0, 1.9 }, { 0.9, 1.65 }, { 1.4, 0.8 }, { 1.45, 0.3 }, { 0, 0.2 } },
			{ sides = 22, smooth = 2, colour = 0xFF5F7E, soft = 180 }
		)
		local solid = Shape.lathe(
			{ { 0, 0 }, { 1.5, 0 }, { 1.7, 0.35 }, { 1.5, 0.75 }, { 0, 0.75 } },
			{ sides = 22, smooth = 2, colour = CREAM, soft = 180 }
		)
		solid:Add(ball(Shape, 1.1, 1.1, 1.1, CREAM), 0, 2.2, 0)
		return Goo.glaze(make, out, solid, { unit = 3, gloss = 0 })
	end,

	-- 6 A bed with a quilt; one can lie on it.
	["jelly/raft_bed"] = function(make: Any)
		local Shape = make.Shape
		local out = box(Shape, 6.4, 1.6, 9.4, WOOD):Move(0, 1.2, 0)
		out:Add(ball(Shape, 7, 6.4, 1.1, WOOD, 3), 0, 2.6, -4.9)
		out:Add(ball(Shape, 7, 3.6, 1, WOOD, 3), 0, 1.6, 4.9)
		local solid = box(Shape, 6, 1.3, 9, 0xFFFFFF):Move(0, 2.1, 0)
		solid:Add(box(Shape, 6.7, 1.3, 6.2, 0xFF7FA8), 0, 2.4, 1.5)
		for i = 0, 8 do -- patches on the quilt
			local x, z = (i % 3 - 1) * 1.7, (i // 3 - 1) * 1.6 + 1.6
			solid:Add(ball(Shape, 1.3, 0.24, 1.2, if i % 2 == 0 then 0xFFD0E2 else 0xFFE28A, 2), x, 3.03, z)
		end
		solid:Add(ball(Shape, 4.6, 1.5, 2.3, CREAM, 3), 0, 3.1, -3.2)
		solid:Add(box(Shape, 6.8, 0.5, 1.1, CREAM), 0, 2.95, -1.4)
		for _, side in { -1, 1 } do
			solid:Add(ball(Shape, 0.9, 0.9, 0.9, GOLD, 2), side * 3.2, 4.8, -4.9)
		end
		-- a moon carved into the head of it
		solid:Add(ball(Shape, 1.6, 1.6, 0.3, GOLD, 2), 0, 4.6, -4.35)
		solid:Add(ball(Shape, 1.3, 1.3, 0.34, WOOD, 2), 0.45, 4.8, -4.33)
		return Goo.glaze(make, out, solid, { unit = 8, gloss = 1 })
	end,

	-- 7 A swing: two canes and a bar; the seat hangs from y = 9 in the middle, its ropes with it.
	["jelly/raft_gate"] = function(make: Any)
		local Shape = make.Shape
		local out = Shape.new()
		for _, side in { -1, 1 } do
			local cane = Shape.tube({
				{ side * 4.2, -0.6, 0 },
				{ side * 4.2, 6, 0 },
				{ side * 4.2, 9, 0 },
				{ side * 5.4, 10.6, 0 },
				{ side * 6.8, 9.6, 0 },
			}, 0.55, { sides = 12, smooth = 4, colour = CREAM, soft = 180 })
			cane:Split(function(x, y)
				return math.sin((y + x * side) * 1.7) - 0.1
			end, 0xFF3F5F)
			out:Add(cane)
		end
		out:Add(rod(Shape, { { -4.4, 9, 0 }, { 0, 9.4, 0 }, { 4.4, 9, 0 } }, 0.42, 0xFF3F5F, 3))
		for _, side in { -1, 1 } do
			out:Add(ball(Shape, 1.8, 1.2, 0.7, LIME):Turn(0, 0, side * 24), side * 3.6, 8.3, 0.5)
		end
		return Goo.glaze(make, out, nil, { unit = 8, gloss = 2 })
	end,
	["jelly/raft_seat"] = function(make: Any)
		local Shape = make.Shape
		local out = box(Shape, 4.4, 0.55, 2.2, GOLD):Move(0, -7.6, 0)
		for _, side in { -1, 1 } do
			out:Add(rod(Shape, { { side * 1.8, 0.2, 0 }, { side * 1.9, -7.6, 0 } }, 0.16, 0xFFFFFF, 1))
			out:Add(ball(Shape, 0.6, 0.6, 0.6, PINK, 2), side * 1.9, -7.2, 0)
		end
		return Goo.glaze(make, out, nil, { unit = 6, gloss = 0 })
	end,

	-- 8 A telephone that rings. The receiver lies on it by itself.
	["jelly/raft_phone"] = function(make: Any)
		local Shape = make.Shape
		local out = Shape.lathe({
			{ 0, 0 },
			{ 1.6, 0 },
			{ 1.2, 0.5 },
			{ 0.6, 1 },
			{ 0.6, 2.6 },
			{ 1.5, 3 },
			{ 1.6, 3.3 },
			{ 0, 3.3 },
		}, { sides = 20, smooth = 1, colour = WOOD, soft = 60 })
		out:Add(
			Shape.puff(
				{ { 0, 4, 0, 1.5 }, { -1, 3.9, 0, 1.1 }, { 1, 3.9, 0, 1.1 } },
				{ detail = 5, blend = 0.5, colour = 0xFF4FA0 }
			)
		)
		local solid = Shape.new()
		solid:Add(ball(Shape, 1.9, 1.9, 0.5, CREAM, 4):Turn(-24, 0, 0), 0, 4.2, 1.2)
		for i = 0, 7 do
			local a = i / 8 * TAU
			solid:Add(
				ball(Shape, 0.32, 0.32, 0.2, 0xFF4FA0, 2):Turn(-24, 0, 0),
				math.cos(a) * 0.62,
				4.29 + math.sin(a) * 0.57,
				1.92 + math.sin(a) * -0.25
			)
		end
		for _, side in { -1, 1 } do
			solid:Add(rod(Shape, { { side * 0.8, 5, 0 }, { side * 0.9, 5.6, 0 } }, 0.22, GOLD))
		end
		return Goo.glaze(make, out, solid, { unit = 5, gloss = 2 })
	end,
	["jelly/raft_receiver"] = function(make: Any)
		local Shape = make.Shape
		local out = rod(
			Shape,
			{ { -1.9, 0, 0 }, { -1.2, 0.55, 0 }, { 1.2, 0.55, 0 }, { 1.9, 0, 0 } },
			0.42,
			0xFF4FA0,
			4
		)
		for _, side in { -1, 1 } do
			out:Add(ball(Shape, 1.35, 0.95, 1.35, 0xFF4FA0), side * 1.95, -0.15, 0)
		end
		return Goo.glaze(make, out, nil, { unit = 3, gloss = 1 })
	end,

	-- 9 Tea for whoever comes. The pot is the one one can fish as well.
	["jelly/raft_table"] = function(make: Any)
		local Shape = make.Shape
		local out = Shape.lathe(
			{ { 0, 0 }, { 1.6, 0 }, { 0.6, 0.6 }, { 0.5, 2 }, { 0, 2 } },
			{ sides = 18, smooth = 1, colour = WOOD, soft = 180 }
		)
		local cloth = Shape.lathe(
			{ { 0, 2.4 }, { 3.4, 2.36 }, { 3.7, 2.1 }, { 3.9, 1.1 }, { 3.6, 1.1 }, { 0, 1.9 } },
			{ sides = 28, smooth = 1, colour = 0xFFFFFF, soft = 180 }
		)
		cloth:Split(function(x, _, z)
			return math.sin(x * 2.1) * math.sin(z * 2.1) - 0.1
		end, 0xFF9EBB)
		out:Add(cloth)
		for i = 0, 2 do -- cushions of jelly to sit on
			local a = (i / 3 + 0.08) * TAU
			out:Add(
				ball(Shape, 3, 1.5, 3, ({ TEAL, GOLD, GRAPE })[i + 1], 4),
				math.cos(a) * 6,
				0.5,
				math.sin(a) * 6
			)
		end
		-- biscuits
		for i = 0, 3 do
			out:Add(
				ball(Shape, 0.9, 0.24, 0.9, 0xE39A56, 2),
				-1.4 + i % 2 * 0.5,
				2.5 + i * 0.2,
				1.6 + i % 3 * 0.2
			)
		end
		return Goo.glaze(make, out, nil, { unit = 8, gloss = 1 })
	end,
	["jelly/raft_cup"] = function(make: Any)
		local Shape = make.Shape
		local out = Shape.lathe({
			{ 0, 0.1 },
			{ 0.4, 0.1 },
			{ 0.75, 0.5 },
			{ 0.85, 1.05 },
			{ 0.75, 1.05 },
			{ 0.62, 0.7 },
			{ 0, 0.62 },
		}, { sides = 20, smooth = 1, colour = TEAL, soft = 180 })
		out:Add(
			Shape.lathe(
				{ { 0, 0 }, { 0.9, 0.05 }, { 1.2, 0.22 }, { 0, 0.12 } },
				{ sides = 20, smooth = 1, colour = CREAM, soft = 180 }
			)
		)
		out:Add(
			Shape.tube(
				Goo.arc(10, function()
					return 0.28
				end),
				0.09,
				{ closed = true, sides = 6, colour = TEAL, soft = 180 }
			),
			1,
			0.65,
			0
		)
		return Goo.glaze(make, out, nil, { unit = 2, gloss = 0 })
	end,
	["jelly/raft_tea"] = function(make: Any)
		local Shape = make.Shape
		return {
			make.Craft.piece(
				Shape.lathe({ { 0, 0.02 }, { 0.72, 0 }, { 0, -0.05 } }, { sides = 18, colour = 0xE0732E }),
				"SmoothPlastic",
				{ reflectance = 0.08 }
			),
		}
	end,

	-- 10 A globe of snow with the lagoon in it.
	["jelly/raft_globe"] = function(make: Any)
		local Shape = make.Shape
		local glass = Shape.ball(7.6, 4):Paint(0xD6F6FF):Soft(180):Move(0, 5.2, 0)
		local solid = Shape.lathe(
			{ { 0, 0 }, { 3.7, 0 }, { 3.9, 0.6 }, { 3.3, 1.2 }, { 3.1, 2.4 }, { 0, 2.4 } },
			{ sides = 24, smooth = 1, colour = 0xD4315F, soft = 60 }
		)
		solid:Add(ball(Shape, 1.9, 0.9, 0.4, GOLD), 0, 1.2, 3.4)
		solid:Add(ball(Shape, 5.6, 1.6, 5.6, 0xFFFFFF, 3), 0, 2.7, 0)
		-- Medusa, very small
		solid:Add(ball(Shape, 3.2, 2.5, 3.2, 0xFF8FC4, 3), 0, 5.4, 0)
		for i = 0, 6 do
			local a = i / 7 * TAU
			solid:Add(rod(Shape, {
				{ math.cos(a) * 1.1, 4.8, math.sin(a) * 1.1 },
				{ math.cos(a) * 1.3, 3.8, math.sin(a) * 1.3 },
				{ math.cos(a) * 1.7, 3.3, math.sin(a) * 1.7 },
			}, 0.22, 0xFFB8DC, 2))
		end
		for _, side in { -1, 1 } do
			solid:Add(shut(Shape, 0.26), side * 0.55, 5.35, 1.62)
			solid:Add(Goo.disc(Shape, 0.4, 0.24, Goo.CHEEK, 12):Turn(0, side * 30, 0), side * 0.98, 5.05, 1.4)
		end
		return Goo.clear(make, glass, solid, { unit = 7, clear = 0.68, gloss = 2, bubbles = 0 })
	end,

	-- 11 A clock with a cuckoo in it, who comes out on a spring: her door is at 0, 6, 1.9.
	["jelly/raft_clock"] = function(make: Any)
		local Shape = make.Shape
		local out = box(Shape, 4.6, 5.4, 3.2, WOOD):Move(0, 4.7, 0)
		out:Add(box(Shape, 1.6, 2.4, 1.6, DARK), 0, 1, 0)
		local solid = Shape.new()
		for _, side in { -1, 1 } do
			solid:Add(box(Shape, 4.6, 0.8, 4.4, 0x3FB259):Turn(0, 0, side * -38), side * 1.7, 8.2, 0)
		end
		solid:Add(ball(Shape, 1, 1, 1, PINK, 2), 0, 9.7, 0)
		solid:Add(ball(Shape, 2.8, 2.8, 0.5, CREAM, 3), 0, 3.9, 1.6)
		for i = 0, 11 do
			local a = i / 12 * TAU
			solid:Add(
				ball(Shape, 0.24, 0.24, 0.16, if i % 3 == 0 then PINK else DARK, 1),
				math.cos(a) * 1.08,
				3.9 + math.sin(a) * 1.08,
				1.84
			)
		end
		solid:Add(rod(Shape, { { 0, 3.9, 1.9 }, { 0.5, 4.5, 1.9 } }, 0.1, Goo.INK, 1))
		solid:Add(rod(Shape, { { 0, 3.9, 1.9 }, { -0.8, 4, 1.9 } }, 0.08, Goo.INK, 1))
		solid:Add(ball(Shape, 1.7, 1.9, 0.4, 0x4A2B18, 3), 0, 6.5, 1.62)
		for _, side in { -1, 1 } do -- pine cones
			solid:Add(
				rod(Shape, { { side * 1.4, 2.4, 1.2 }, { side * 1.4, 1.5 - side * 0.4, 1.2 } }, 0.07, GOLD, 1)
			)
			solid:Add(ball(Shape, 0.8, 1.3, 0.8, 0xE39A56, 2), side * 1.4, 0.9 - side * 0.4, 1.2)
		end
		return Goo.glaze(make, out, solid, { unit = 7, gloss = 1 })
	end,
	["jelly/raft_cuckoo"] = function(make: Any)
		local Shape = make.Shape
		local bird = ball(Shape, 1.5, 1.6, 1.7, 0x4FA8FF, 4)
		bird:Split(function(_, y, z)
			return z * 0.4 - y - 0.15
		end, CREAM)
		local solid = Shape.new()
		for _, side in { -1, 1 } do
			solid:Add(Goo.ball(Shape, 0.5, 0xFFB52E):Turn(0, side * 26, 0), side * 0.4, 0.26, 0.72)
			solid:Add(ball(Shape, 0.4, 0.8, 1.1, 0x2E7FE0):Turn(0, 0, side * 20), side * 0.76, -0.1, -0.1)
		end
		solid:Add(
			Shape.lathe({ { 0.3, 0 }, { 0, 0.62 } }, { sides = 10, colour = GOLD, soft = 60 }):Turn(90, 0, 0),
			0,
			0.02,
			0.8
		)
		for i = -1, 1 do
			solid:Add(ball(Shape, 0.22, 0.6, 0.22, 0xFF5F7E, 2):Turn(0, 0, i * -26), i * 0.18, 0.95, 0)
		end
		local coil = {}
		for i = 0, 24 do
			local a = i * 0.9
			table.insert(coil, { math.cos(a) * 0.34, math.sin(a) * 0.34 - 0.1, -0.7 - i * 0.12 })
		end
		solid:Add(Shape.tube(coil, 0.08, { sides = 5, smooth = 1, colour = 0xDDE6EE, soft = 180 }))
		return Goo.glaze(make, bird, solid, { unit = 2.2, gloss = 1 })
	end,

	-- 12 A drum one jumps on: every beat throws higher. Its skin lies at 2.4.
	["jelly/raft_drum"] = function(make: Any)
		local Shape = make.Shape
		local out = Shape.lathe(
			{ { 0, 0 }, { 4.4, 0 }, { 4.7, 1.2 }, { 4.4, 2.3 }, { 0, 2.3 } },
			{ sides = 28, smooth = 1, colour = 0xFF3F5F, soft = 60 }
		)
		local solid = Shape.new()
		for _, y in { 0.15, 2.15 } do
			solid:Add(
				Shape.tube(
					Goo.arc(28, function()
						return 4.55
					end),
					0.34,
					{ closed = true, sides = 7, smooth = 1, colour = GOLD, soft = 180 }
				):Turn(90, 0, 0),
				0,
				y,
				0
			)
		end
		for i = 0, 9 do
			local a, b = i / 10 * TAU, (i + 0.5) / 10 * TAU
			for _, to in { { a, b }, { b, a + TAU / 10 } } do
				local first = to[1] == a
				solid:Add(rod(Shape, {
					{ math.cos(to[1]) * 4.72, if first then 2 else 0.4, math.sin(to[1]) * 4.72 },
					{ math.cos(to[2]) * 4.72, if first then 0.4 else 2, math.sin(to[2]) * 4.72 },
				}, 0.1, 0xFFFFFF, 1))
			end
		end
		return Goo.glaze(make, out, solid, { unit = 8, gloss = 1 })
	end,
	["jelly/raft_skin"] = function(make: Any)
		local Shape = make.Shape
		local out = Shape.lathe(
			{ { 0, 0.3 }, { 2.4, 0.26 }, { 4.3, 0 }, { 0, -0.2 } },
			{ sides = 28, smooth = 1, colour = CREAM, soft = 180 }
		)
		out:Add(Shape.lathe({ { 0, 0.34 }, { 1.5, 0.32 }, { 0, 0.2 } }, { sides = 22, colour = 0xFFB3CF }))
		return Goo.glaze(make, out, nil, { unit = 6, gloss = 0 })
	end,
}
