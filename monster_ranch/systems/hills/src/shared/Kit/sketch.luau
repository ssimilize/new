--[[
	Blot's Hollow (shared/Sketch has its numbers): a sketchbook from inside. Paper and ink, no colour but what gets up and jumps into the pictures.
	What belongs to the room is made in the frame of the cave: +z is the way out, the floor at 0. Everything else stands on y = 0, front +z; what
	she draws is seen from the side, looks along +x and has two faces, as a card has.
]]
local Skin = require(script.Parent.Parent.Skin)
local Sketch = require(script.Parent.Parent.Sketch)

type Any = any

local big, line, disc, tidy, toon = Skin.big, Skin.line, Skin.disc, Skin.tidy, Skin.toon
local TAU = 2 * math.pi
local PAPER, CREAM, EDGE, INK, RULE = 0xFFF1D2, 0xF8E3B6, 0xE0BE86, 0x211833, 0xBFD0EC
local VIOLET, ARM = 0x4C149C, 0x8A55CF
local WALL = Sketch.WALL + 1.4

-- ─── The room ─────────────────────────────────────────

-- Large sheets side by side, each a little in front of the next, and dog-eared at the top.
local function walls(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local out = Shape.new()
	local SHEETS, ACROSS, STEPS = 11, 7, 13
	for k = 0, SHEETS - 1 do
		local rows = {}
		for i = 0, STEPS do
			local t = i / STEPS
			rows[i] = {}
			for n = 0, ACROSS do
				local u = n / ACROSS
				local a = (k + u * 1.08) / SHEETS * TAU
				local far = WALL + 0.8 - 1.8 * u - 16 * math.max(0, t - 0.55) ^ 2 / 0.2
				rows[i][n] = out:Vertex(math.cos(a) * far, -2 + 50 * t, math.sin(a) * far)
			end
		end
		for i = 0, STEPS - 1 do
			for n = 0, ACROSS - 1 do
				local tone = mix(PAPER, CREAM, 0.5 + 0.5 * math.sin(k * 2.4))
				tone = if n == ACROSS - 1
					then mix(tone, 0xFFFFFF, 0.6)
					elseif n == 0 then mix(tone, EDGE, 0.8)
					else tone
				out:Quad(rows[i][n + 1], rows[i + 1][n + 1], rows[i + 1][n], rows[i][n], tone, -1, 0)
			end
		end
	end
	out:Paint(function(_, y, _, _, _, _, colour)
		return mix(colour, 0xF0B8A0, 0.55 * math.clamp((y - 22) / 24, 0, 1))
	end)
	out:Add(Shape.ball(2, 1):Paint(CREAM), 0, -3, 40)
	return { make.Craft.piece(out:Calm(0.4), "SmoothPlastic") }
end

-- Over it all lies the next page, folded and warm from the light. The ink he is made of has come through in the middle, and runs in at the rim.
local function ink(make: Any): Any
	local Shape = make.Shape
	local out = Shape.new()
	local ROUND, RINGS, BLOT = 66, 7, 5
	local rows = {}
	local function hem(a: number): number
		return 5
				* math.max(0, math.sin(a * 11 + 1.2 * math.sin(a * 3))) ^ 3
				* (0.5 + 0.5 * math.sin(a * 5 + 2))
			+ 2 * math.sin(a * 7)
	end
	for i = 0, RINGS do
		local t = i / RINGS
		rows[i] = {}
		for n = 0, ROUND - 1 do
			local a = n / ROUND * TAU
			local far = 53 * (1 - t) ^ 0.8
			if i == BLOT then
				far *= 1 + 0.13 * math.sin(a * 5 + 1) + 0.08 * math.sin(a * 9)
			end
			local y = 38 + 8 * math.sin(t * math.pi / 2) - hem(a) * (1 - t) ^ 5
			rows[i][n] = out:Vertex(math.cos(a) * far, y, math.sin(a) * far)
		end
	end
	for i = 0, RINGS - 1 do
		for n = 0, ROUND - 1 do
			local m = (n + 1) % ROUND
			out:Quad(
				rows[i][n + 0],
				rows[i][m],
				rows[i + 1][m],
				rows[i + 1][n],
				if i == 0 or i == BLOT
					then VIOLET
					elseif i > BLOT then INK
					else Shape.Colour.mix(
						PAPER,
						if n // 6 % 2 == 0 then 0xFFFBEF else 0xF0C894,
						0.25 + 0.18 * i
					),
				-1,
				0
			)
		end
	end
	-- Swirls in it, as on his arms.
	for k = 0, 5 do
		local a, points = k / 6 * TAU + 0.4, {}
		for i = 0, 9 do
			local w, r = i * 0.85, 0.8 + i * 0.62
			points[i + 1] = { math.cos(a) * 27 + math.cos(w) * r, 42.6, math.sin(a) * 27 + math.sin(w) * r }
		end
		out:Add(
			Shape.tube(
				points,
				0.4,
				{ sides = 3, smooth = 1, colour = ({ 0xF0468C, 0xF2B021, 0x2FB9DC })[k % 3 + 1] }
			)
		)
	end
	for k = 0, 8 do -- drops that have not fallen yet
		local a, far = k * 2.4, 14 + k * 3.6
		out:Add(
			Shape.ball(Vector3.new(1.6, 2.6, 1.6), 2):Paint(VIOLET),
			math.cos(a) * far,
			40.5,
			math.sin(a) * far
		)
	end
	return { make.Craft.piece(tidy(out), "SmoothPlastic") }
end

-- The page one walks on: squares, a red margin, and somebody's first attempts.
local function page(make: Any): Any
	local Shape = make.Shape
	local mix = Shape.Colour.mix
	local out = Shape.new()
	local RINGS, ROUND = 15, 48
	local middle, rows = out:Vertex(0, 0, 0), {}
	for i = 1, RINGS do
		rows[i] = {}
		for n = 0, ROUND - 1 do
			local a, far = n / ROUND * TAU, (WALL + 0.8) * i / RINGS
			local x, z = math.cos(a) * far, math.sin(a) * far
			rows[i][n] = out:Vertex(x, Sketch.height(x, z), z)
		end
	end
	for n = 0, ROUND - 1 do
		local m = (n + 1) % ROUND
		out:Triangle(middle, rows[1][m], rows[1][n], PAPER, -1, 0)
		for i = 1, RINGS - 1 do
			out:Quad(rows[i][n], rows[i][m], rows[i + 1][m], rows[i + 1][n], PAPER, -1, 0)
		end
	end
	if select(2, out:Top(5, 30)) == nil then
		out:Flip()
	end
	out:Paint(function(x, _, z)
		local far = math.sqrt(x * x + z * z)
		return mix(PAPER, 0xD8C3DE, 0.8 * math.clamp((far - 36) / 22, 0, 1))
	end)
	local pen = Shape.new()
	for i = -6, 6 do
		local long = math.sqrt(48 * 48 - (i * 7.4) ^ 2) * 2
		pen:Add(Shape.box(Vector3.new(0.22, 0.05, long), { colour = RULE }), i * 7.4, 0.04, 0)
		pen:Add(Shape.box(Vector3.new(long, 0.05, 0.22), { colour = RULE }), 0, 0.045, i * 7.4)
	end
	pen:Add(Shape.box(Vector3.new(0.4, 0.05, 82), { colour = 0xF28AA0 }), -24.6, 0.06, 0)
	-- How it is done: a ring with an arrow round it, a chick beside it, a large one and a bunny.
	local function ring(x: number, z: number, r: number, from: number)
		local points = {}
		for i = 0, 14 do
			local a = from + i / 14 * TAU * 0.92
			points[i + 1] = { x + math.cos(a) * r, 0.08, z + math.sin(a) * r }
		end
		pen:Add(Shape.tube(points, 0.2, { sides = 3, smooth = 1, colour = INK }))
		local a = from + TAU * 0.92
		for _, side in { -1, 1 } do
			local tip = a - 0.9 / r * 1.6
			pen:Add(Shape.tube({
				{ x + math.cos(a) * r, 0.08, z + math.sin(a) * r },
				{ x + math.cos(tip) * (r + side * 1.1), 0.08, z + math.sin(tip) * (r + side * 1.1) },
			}, 0.2, { sides = 3, smooth = 1, colour = INK }))
		end
	end
	ring(-11, 13, 3, 2)
	ring(13, 13, 5.4, 0.4)
	out:Add(pen)
	out:Add(Shape.ball(2, 1):Paint(PAPER), 0, -3, 40)
	return { make.Craft.piece(tidy(out):Calm(0.2), "SmoothPlastic") }
end

local function puddle(make: Any): Any
	local Shape = make.Shape
	local edge = {}
	for i = 0, 25 do
		local a = i / 26 * TAU
		local far = Sketch.PUDDLE.r * (0.98 + 0.09 * math.sin(a * 5) + 0.06 * math.sin(a * 3 + 1))
		edge[i + 1] = { math.cos(a) * far, math.sin(a) * far }
	end
	local out = Shape.slab(edge, 0.24, { puff = 0.1, rings = 1, colour = VIOLET }):Turn(-90, 0, 0)
	for k = 0, 6 do
		local a = k * 2.4 + 0.5
		out:Add(
			Shape.ball(Vector3.new(1.4 + k % 3 * 0.5, 0.3, 1.2), 2):Paint(VIOLET),
			math.cos(a) * 9,
			0.02,
			math.sin(a) * 9
		)
	end
	-- Light on it.
	out:Add(Shape.ball(Vector3.new(4, 0.1, 1), 2):Paint(0xB58BF0):Turn(0, 24, 0), -2.2, 0.24, -2.4)
	out:Add(Shape.ball(Vector3.new(1.2, 0.1, 0.6), 1):Paint(0xB58BF0):Turn(0, 24, 0), 0.8, 0.24, -3.6)
	return { make.Craft.piece(out:Soft(120), "Glass", { reflectance = 0.06, tile = false }) }
end

-- ─── The pictures ─────────────────────────────────────

local W, H = Sketch.WIDE, Sketch.TALL

local function rect(x0: number, y0: number, x1: number, y1: number): { { number } }
	return { { x0, y0 }, { x1, y0 }, { x1, y1 }, { x0, y1 } }
end

local function moved(list: { { number } }, x: number, y: number): { { number } }
	local out = {}
	for i, p in list do
		out[i] = { p[1] + x, p[2] + y }
	end
	return out
end

-- What stands in each: fig(outline, colour, how far in front), pen(points, thick?).
local FIGURES: { (Any, (any, number, number) -> (), (any, number?) -> ()) -> () } = {
	function(Shape, fig, pen) -- a balloon, and the sun
		local O = Shape.Outline
		fig(moved(O.star(12, 5.2, 3.6, 0.3), -9, 22), 0xFFC22E, 0.6)
		fig(moved(O.circle(3, 18), -9, 22), 0xFFE680, 1)
		fig(
			O.smooth({
				{ 3.2, 9.5 },
				{ 7.4, 9.5 },
				{ 11.4, 16 },
				{ 10.6, 21.6 },
				{ 5.3, 24.6 },
				{ 0, 21.6 },
				{ -0.8, 16 },
			}, 3),
			0xFF5E7E,
			1.2
		)
		fig(O.smooth({ { 4.4, 9.8 }, { 6.2, 9.8 }, { 7.6, 16 }, { 5.3, 24.4 }, { 3, 16 } }, 3), 0xFFF3D8, 1.6)
		fig(rect(3.4, 4.6, 7.2, 7.2), 0xB87333, 1.4)
		pen({ { 3.6, 7.2, 1.5 }, { 3.6, 9.6, 1.5 } })
		pen({ { 7, 7.2, 1.5 }, { 7, 9.6, 1.5 } })
	end,
	function(Shape, fig, pen) -- the mill
		fig({ { -5, 4 }, { 5, 4 }, { 3.4, 17 }, { -3.4, 17 } }, 0xFFF3D8, 1)
		fig({ { -4.6, 16.6 }, { 4.6, 16.6 }, { 0, 22 } }, 0xE8483F, 1.4)
		for k = 0, 3 do
			local a = 0.5 + k / 4 * TAU
			local c, s = math.cos(a), math.sin(a)
			local blade = {}
			for i, p in { { 1, -0.4 }, { 11, -0.4 }, { 11, 2.6 }, { 1.8, 2 } } do
				blade[i] = { p[1] * c - p[2] * s, 16.6 + p[1] * s + p[2] * c }
			end
			fig(blade, 0x5AA9E6, 2)
		end
		fig(moved(Shape.Outline.circle(1.3, 12), 0, 16.6), 0xF2B021, 2.4)
		fig(rect(-1.6, 4, 1.6, 8.4), 0x9A5B2E, 1.5)
		pen({ { -4, 11, 1.3 }, { 0, 10.4, 1.3 }, { 4, 11, 1.3 } })
	end,
	function(Shape, fig, pen) -- the dog that is a hill, asleep
		local smooth = Shape.Outline.smooth
		fig(
			smooth({
				{ -14, 4 },
				{ 12, 4 },
				{ 14.6, 7.6 },
				{ 12, 12 },
				{ 6, 13 },
				{ 0, 18 },
				{ -8, 17.4 },
				{ -13.6, 11 },
			}, 3),
			0xF2B45A,
			1
		)
		fig(
			smooth({ { 5, 5 }, { 14, 5 }, { 15.4, 8 }, { 12.4, 12.6 }, { 7, 13.4 }, { 3.6, 9 } }, 3),
			0xFFD48A,
			1.5
		)
		fig(smooth({ { 4.6, 13.2 }, { 2.6, 8.4 }, { 3.6, 5.6 }, { 6, 7.4 }, { 7.6, 12.4 } }, 3), 0xB8652E, 2)
		fig(moved(Shape.Outline.circle(1.1, 10), 14.4, 9), INK, 2.1)
		pen({ { 8.8, 9.6, 1.9 }, { 10, 9, 1.9 }, { 11.2, 9.6, 1.9 } })
		for i = 0, 2 do -- it sleeps
			local x, y, s = 6 + i * 3.2, 18 + i * 2.8, 1 + i * 0.35
			pen({ { x - s, y + s, 1 }, { x + s, y + s, 1 }, { x - s, y - s, 1 }, { x + s, y - s, 1 } }, 0.26)
		end
	end,
	function(Shape, fig, pen) -- a tree, and somebody's house
		local O = Shape.Outline
		fig({ { -9.6, 4 }, { -5.4, 4 }, { -6.2, 15 }, { -8.8, 15 } }, 0x9A5B2E, 0.9)
		fig(
			O.smooth({
				{ -13.6, 14 },
				{ -7.5, 12 },
				{ -1.6, 14 },
				{ -0.8, 19 },
				{ -4, 24 },
				{ -9, 25.4 },
				{ -13.4, 22 },
				{ -14.6, 17.6 },
			}, 3),
			0x49B85A,
			1.3
		)
		for _, p in { { -10.6, 17 }, { -4.6, 16.4 }, { -7, 21.4 } } do
			fig(moved(O.circle(1.15, 10), p[1], p[2]), 0xE8483F, 1.9)
		end
		fig(rect(3, 4, 12.6, 11.6), 0xFFE3B8, 1.1)
		fig({ { 1.6, 11.2 }, { 14, 11.2 }, { 7.8, 17.4 } }, 0xD9487F, 1.6)
		fig(rect(4.4, 4, 7.2, 9), 0x2C7BDC, 1.6)
		fig(rect(8.8, 6.6, 11.2, 9), 0xFFE680, 1.6)
		pen({ { 10, 6.6, 2 }, { 10, 9, 2 } })
	end,
	function(Shape, fig, pen) -- the lake at night
		local O = Shape.Outline
		fig(moved(O.crescent(4, 0.6, 18), -8, 22), 0xFFE680, 0.7)
		for i, p in { { 2, 25 }, { 8, 20.4 }, { 12, 25.4 }, { -1, 19 } } do
			fig(moved(O.star(5, 0.9 + i % 2 * 0.4, 0.45), p[1], p[2]), 0xFFF3B0, 0.7)
		end
		fig(
			O.smooth({ { -13, 5 }, { 0, 2.6 }, { 13, 5 }, { 12.4, 8.6 }, { 0, 10.2 }, { -12, 8.6 } }, 3),
			0x3FA9E0,
			1.2
		)
		fig({ { -3.6, 6.4 }, { 5, 6.4 }, { 6.6, 9 }, { -5.2, 9 } }, 0xE8483F, 2)
		fig({ { 0.4, 9.6 }, { 0.4, 17.6 }, { -5.2, 9.6 } }, 0xFFF3D8, 2)
		fig({ { 1.6, 9.6 }, { 5.6, 9.6 }, { 1.6, 15.6 } }, 0xFFB3D1, 2)
		for i = -1, 1 do
			pen({ { i * 7 - 2, 4.6, 1.6 }, { i * 7, 5, 1.6 }, { i * 7 + 2, 4.6, 1.6 } })
		end
	end,
	function(Shape, fig, pen) -- the fair
		local O = Shape.Outline
		fig({ { -11, 4 }, { 7, 4 }, { 6, 13 }, { -10, 13 } }, 0xFFF3D8, 1)
		for i = 0, 2 do
			fig(
				{ { -11 + i * 6, 4 }, { -8 + i * 6, 4 }, { -7.4 + i * 5.4, 13 }, { -10 + i * 5.4, 13 } },
				0x8A55CF,
				1.4
			)
		end
		fig({ { -12, 12.6 }, { 8, 12.6 }, { -2, 21 } }, 0xF0468C, 1.9)
		pen({ { -2, 21, 1.6 }, { -2, 25, 1.6 } }, 0.24)
		fig({ { -2, 22.6 }, { 2.4, 23.8 }, { -2, 25 } }, 0xF2B021, 1.7)
		fig(moved(O.circle(3.2, 18), 11.4, 8.4), 0xF2B021, 1.2)
		fig(moved(O.circle(1.4, 12), 11.4, 8.4), 0xFFE680, 1.7)
		pen({ { 8, 4, 1 }, { 8, 12.8, 1 }, { 14.6, 12.8, 1 }, { 14.6, 4, 1 } }, 0.3)
	end,
}

local function picture(n: number, on: boolean): Any
	return big(function(make: Any)
		local Shape = make.Shape
		local mix = Shape.Colour.mix
		-- Not painted yet: only how light or dark it will be.
		local function tint(colour: number): number
			return if on then colour else mix(0xFFFCF2, 0xD9C9BC, 0.7 * (1 - Shape.Colour.bright(colour)))
		end
		local night = n == 5
		local out = Shape.box(Vector3.new(W, H, 0.6), { colour = tint(if night then 0x3B3FA0 else 0x8FDCFF) })
			:Move(0, H / 2, 0)
		local pencil = Shape.new()
		local function ground(
			low: number,
			high: number,
			wave: number,
			shift: number,
			colour: number,
			z: number
		)
			local list = { { -W / 2 + 0.2, 0.3 }, { W / 2 - 0.2, 0.3 } }
			for i = 12, 0, -1 do
				local x = (i / 12 - 0.5) * (W - 0.4)
				local far = (n - 3.5) * W + x -- so that one runs on into the next
				table.insert(
					list,
					{ x, low + high * math.sin(far * wave + shift) + high * 0.4 * math.sin(far * wave * 2.3) }
				)
			end
			out:Add(Shape.slab(list, 0.5, { colour = tint(colour) }), 0, 0, z)
		end
		ground(11, 2.2, 0.12, 1, if night then 0x4C62B8 else 0x9FE3B0, 0.35)
		ground(5.4, 1.3, 0.19, 2, if night then 0x2F8F7A else 0x63C945, 0.75)
		FIGURES[n](Shape, function(list, colour, z)
			out:Add(Shape.slab(list, 0.6, { colour = tint(colour) }), 0, 0, z)
		end, function(points, thick)
			pencil:Add(Shape.tube(points, thick or 0.18, { sides = 3, smooth = 0, colour = INK }))
		end)
		-- Held by two strips of tape.
		for _, side in { -1, 1 } do
			out:Add(
				Shape.box(Vector3.new(6, 1.8, 0.2), { colour = if on then 0xFF9CC2 else EDGE })
					:Turn(0, 0, side * -38),
				side * (W / 2 - 0.8),
				H - 0.8,
				0.5
			)
		end
		return toon(make, tidy(out), H, 0.26, pencil)
	end)
end

-- ─── What gets up ─────────────────────────────────────

local function card(
	list: (Any) -> { { number } },
	draw: (Any, (any, number?) -> (), (number, number, number) -> ()) -> (),
	high: number
): Any
	return function(make: Any)
		local Shape = make.Shape
		local body = Shape.slab(list(Shape), 0.3, { colour = 0xFFFDF4 })
		local pen = Shape.new()
		draw(Shape, function(points, thick)
			for _, face in { -1, 1 } do
				local on = {}
				for i, p in points do
					on[i] = { p[1], p[2], face * 0.17 }
				end
				pen:Add(Shape.tube(on, thick or 0.14, { sides = 3, smooth = 1, colour = INK }))
			end
		end, function(x, y, size)
			for _, face in { -1, 1 } do
				pen:Add(Shape.ball(Vector3.new(size, size * 1.25, 0.2), 2):Paint(INK), x, y, face * 0.16)
				pen:Add(
					Shape.ball(Vector3.new(size * 0.4, size * 0.4, 0.2), 1):Paint(0xFFFFFF),
					x + size * 0.14,
					y + size * 0.28,
					face * 0.24
				)
			end
		end)
		return toon(make, body, high, 0.2, pen)
	end
end

local chick = card(function(Shape)
	return Shape.Outline.smooth({
		{ 1.2, 1 },
		{ 2, 2 },
		{ 2, 3 },
		{ 3.1, 3.5 },
		{ 2, 4.1 },
		{ 1.4, 5.1 },
		{ 0.2, 5.4 },
		{ -0.9, 4.7 },
		{ -1.3, 3.6 },
		{ -2.9, 3.9 },
		{ -2.4, 2.1 },
		{ -1.2, 1 },
	}, 3)
end, function(_, pen, eye)
	eye(1, 4.1, 0.6)
	pen({ { 0.5, 1 }, { 0.5, 0 }, { 1.2, 0 } })
	pen({ { -0.5, 1 }, { -0.5, 0 }, { 0.2, 0 } })
	pen({ { -1.1, 2.9 }, { -0.2, 2.1 }, { 0.8, 2.8 } })
	pen({ { 0.1, 5.3 }, { 0, 6.1 }, { 0.7, 6 } })
end, 6)

local bunny = card(function(Shape)
	return Shape.Outline.smooth({
		{ 2.2, 0 },
		{ 3.2, 1.2 },
		{ 2.9, 2.6 },
		{ 4, 3.6 },
		{ 4, 5 },
		{ 2.9, 5.9 },
		{ 2.9, 8.2 },
		{ 2.1, 9 },
		{ 1.4, 8.1 },
		{ 1.25, 6.4 },
		{ 0.6, 8 },
		{ -0.3, 8.4 },
		{ -0.6, 7.4 },
		{ 0.1, 5.4 },
		{ -0.6, 4.4 },
		{ -2.6, 3.9 },
		{ -3.6, 2.8 },
		{ -4.6, 3 },
		{ -4.7, 1.8 },
		{ -3.7, 1.1 },
		{ -2.8, 0 },
	}, 2)
end, function(_, pen, eye)
	eye(2.5, 4.6, 0.75)
	pen({ { 3.9, 4.2 }, { 3.4, 3.8 }, { 3, 3.9 } })
	pen({ { -2.2, 0.3 }, { -2.6, 1.6 }, { -1.4, 2.4 }, { -0.4, 1.6 } })
	pen({ { 2.1, 7.9 }, { 2.1, 6.4 } })
	pen({ { 1.4, 0.2 }, { 1.7, 1.3 } })
end, 9)

local whale = card(function(Shape)
	return Shape.Outline.smooth({
		{ 5.5, 0.6 },
		{ 7.4, 2.4 },
		{ 7.4, 4.8 },
		{ 5.4, 6.9 },
		{ 2, 7.5 },
		{ -2, 6.4 },
		{ -4.6, 4 },
		{ -6, 3.7 },
		{ -7.2, 5.6 },
		{ -9, 6.2 },
		{ -8.4, 4.2 },
		{ -9.2, 2.4 },
		{ -7.2, 2.4 },
		{ -5, 1.6 },
		{ -2, 0.4 },
		{ 2, 0 },
	}, 2)
end, function(_, pen, eye)
	eye(5, 4, 0.9)
	pen({ { 7.2, 2.8 }, { 5.6, 2.3 }, { 4.4, 2.7 } })
	for i = 0, 2 do
		pen({ { 3.6 - i * 1.8, 0.4 }, { 2.8 - i * 1.8, 1.7 } })
	end
	pen({ { 1.4, 3.4 }, { 0, 1.9 }, { -1.4, 2.6 } })
	pen({ { 3, 7.4 }, { 3, 9.4 }, { 1.4, 10.4 }, { 0.6, 9.6 } }, 0.2)
	pen({ { 3, 9.4 }, { 4.6, 10.4 }, { 5.4, 9.6 } }, 0.2)
end, 10)

local function worm(make: Any): Any
	local Shape = make.Shape
	local points = {}
	for i = 0, 12 do
		local t = i / 12
		points[i + 1] = { -8 + 15 * t, 1 + 1.9 * math.abs(math.sin(t * math.pi * 2.5)) * (0.5 + 0.7 * t), 0 }
	end
	local out = Shape.tube(points, function(t)
		return 0.35 + 0.65 * math.min(1, t * 3)
	end, { sides = 8, smooth = 1, colour = 0xFFFDF4, soft = 180 })
	local tip = points[13]
	out:Add(
		Shape.ball(Vector3.new(3.2, 2.9, 2.6), 3):Paint(0xFFFDF4):Soft(180),
		tip[1] + 0.6,
		tip[2] + 0.5,
		0
	)
	out:Scale(1, 1, 0.34)
	local pen = Shape.new()
	for _, face in { -1, 1 } do
		pen:Add(Shape.ball(Vector3.new(0.7, 0.9, 0.2), 2):Paint(INK), tip[1] + 1, tip[2] + 0.8, face * 0.43)
		pen:Add(
			line(
				Shape,
				{ { tip[1] + 1.9, tip[2] - 0.1, face * 0.28 }, { tip[1] + 1.2, tip[2] - 0.3, face * 0.4 } },
				0.12,
				INK,
				3
			)
		)
		for i = 3, 11, 2 do
			local p = points[i]
			pen:Add(line(Shape, {
				{ p[1], p[2] - 0.8, face * 0.24 },
				{ p[1] + 0.25, p[2], face * 0.36 },
				{ p[1], p[2] + 0.8, face * 0.24 },
			}, 0.1, INK, 3))
		end
	end
	return toon(make, out, 7, 0.2, pen)
end

-- ─── Where he paints ──────────────────────────────────

local function easel(make: Any): Any
	local Shape = make.Shape
	local WOOD, DARK = 0xD99A55, 0xA9672F
	local out = Shape.new()
	for _, side in { -1, 1 } do
		out:Add(line(Shape, { { side * 7.5, 0, 1.5 }, { side * 2, 25, -1.6 } }, 0.65, WOOD, 6))
	end
	out:Add(line(Shape, { { 0, 0, -9 }, { 0, 25, -1.8 } }, 0.6, DARK, 6))
	out:Add(Shape.box(Vector3.new(15, 0.9, 3), { colour = DARK, round = 0.2 }), 0, 6.4, 1)
	for i, colour in { 0xF0468C, 0xF2B021, 0x2FB9DC, 0x63C945 } do
		out:Add(Shape.ball(Vector3.new(1.6, 0.7, 1.4), 2):Paint(colour):Soft(180), -5.8 + i * 1.7, 7, 1.7)
	end
	return toon(make, out, 14, 0.2)
end

-- His face as he draws it, y = where the eyes are.
local function blotFace(Shape: Any, pen: Any, x: number, y: number, s: number, z: number, blush: boolean)
	local hat = {
		{ 0, 6.4 },
		{ -0.9, 4 },
		{ -2.8, 1.4 },
		{ -3, -1 },
		{ -1.8, -2.6 },
		{ 1.8, -2.6 },
		{ 3, -1 },
		{ 2.8, 1.4 },
		{ 0.9, 4 },
	}
	local list = {}
	for i, p in hat do
		list[i] = { p[1] * s, p[2] * s }
	end
	pen:Add(Shape.slab(Shape.Outline.smooth(list, 3), 0.3, { colour = VIOLET }), x, y, z)
	for _, side in { -1, 1 } do
		pen:Add(disc(Shape, 1.5 * s, 1.9 * s, 0xFFFFFF, 14), x + side * 1.2 * s, y, z + 0.2)
		pen:Add(disc(Shape, 0.8 * s, 1.1 * s, INK, 12), x + side * 1.05 * s, y - 0.2 * s, z + 0.25)
		pen:Add(disc(Shape, 0.3 * s, 0.35 * s, 0xFFFFFF, 8), x + side * 0.95 * s, y + 0.1 * s, z + 0.3)
		if blush then
			pen:Add(disc(Shape, 1.1 * s, 0.6 * s, 0xFF7FA6, 10), x + side * 2 * s, y - 1.2 * s, z + 0.22)
		end
	end
	pen:Add(line(Shape, {
		{ x - 0.6 * s, y - 1.3 * s, z + 0.2 },
		{ x, y - 1.6 * s, z + 0.2 },
		{ x + 0.6 * s, y - 1.3 * s, z + 0.2 },
	}, 0.1 * s, 0xFFFFFF, 4))
end

local function frame(Shape: Any): Any
	return Shape.box(Vector3.new(15, 17, 0.7), { colour = 0xFFFDF4, round = 0.15 })
end

-- Turned about its middle. Front: a lion, that is what he tells everybody. Back: himself.
local function canvas(make: Any): Any
	local Shape = make.Shape
	local out, more = frame(Shape), Shape.new()
	more:Add(Shape.slab(Shape.Outline.star(13, 6.2, 4.6, 0.4), 0.2, { colour = 0xE07B1F }), 0, 0.2, 0.42)
	more:Add(Shape.slab(Shape.Outline.circle(4, 20), 0.2, { colour = 0xFFC65A }), 0, 0, 0.6)
	for _, side in { -1, 1 } do
		more:Add(Shape.slab(Shape.Outline.circle(1.1, 10), 0.2, { colour = 0xFFC65A }), side * 3.1, 3.4, 0.62)
		more:Add(disc(Shape, 0.9, 1.3, INK, 10), side * 1.5, 0.9, 0.74)
		more:Add(line(Shape, { { side * 2.3, 2.5, 0.75 }, { side * 0.9, 2, 0.75 } }, 0.2, INK, 4)) -- such a bold look
		more:Add(
			line(
				Shape,
				{ { 0, -1, 0.75 }, { side * 0.7, -1.8, 0.75 }, { side * 1.7, -1.4, 0.75 } },
				0.14,
				INK,
				4
			)
		)
	end
	more:Add(disc(Shape, 1.5, 1, 0x8A3B1C, 10), 0, -0.6, 0.76)
	-- With his hat on: nobody will notice.
	more:Add(
		Shape.slab(
			Shape.Outline.smooth({ { -2.4, 0 }, { 2.4, 0 }, { 0.9, 1.6 }, { 0, 4 }, { -0.9, 1.6 } }, 3),
			0.2,
			{ colour = VIOLET }
		),
		0,
		3.8,
		0.86
	)
	local shy = Shape.new()
	blotFace(Shape, shy, 0, -1.4, 1.35, 0.42, true)
	more:Add(shy:Turn(0, 180, 0))
	return toon(make, out, 14, 0.24, more)
end

-- The two of them, for whoever has been patient.
local function canvasUs(make: Any): Any
	local Shape = make.Shape
	local out, more = frame(Shape), Shape.new()
	blotFace(Shape, more, -3.4, -1, 1, 0.42, true)
	more:Add(
		Shape.slab(
			Shape.Outline.smooth({
				{ -2.6, -2.6 },
				{ 2.6, -2.6 },
				{ 3.2, 0.4 },
				{ 2.9, 3.8 },
				{ 1.4, 2.4 },
				{ -1.4, 2.4 },
				{ -2.9, 3.8 },
				{ -3.2, 0.4 },
			}, 2),
			0.3,
			{ colour = 0xFFB454 }
		),
		3.4,
		-1.4,
		0.42
	)
	for _, side in { -1, 1 } do
		more:Add(disc(Shape, 0.9, 1.3, INK, 10), 3.4 + side * 1.2, -1.2, 0.64)
		more:Add(disc(Shape, 1, 0.55, 0xFF7FA6, 10), 3.4 + side * 1.9, -2.3, 0.62)
	end
	more:Add(line(Shape, { { 2.8, -2.2, 0.62 }, { 3.4, -2.5, 0.62 }, { 4, -2.2, 0.62 } }, 0.12, INK, 4))
	more:Add(Shape.slab(Shape.Outline.heart(3.4, 20), 0.3, { colour = 0xFF5E7E }), 0.2, 5, 0.42)
	return toon(make, out, 14, 0.24, more)
end

-- One of his eight, the one that paints. Its shoulder is at 0 and lies in the wall behind the canvas; the brush is 11 before it, 7 up.
local function arm(make: Any): Any
	local Shape = make.Shape
	local out = Shape.tube(
		{ { 0, 0, -8 }, { 2, 6, -4 }, { 1, 10, 2 }, { -0.4, 9, 7 }, { 0, 7.4, 9 } },
		function(t)
			return 2.2 - 1.3 * t
		end,
		{ sides = 9, smooth = 3, colour = ARM, soft = 180 }
	)
	out:Add(line(Shape, { { 0, 9.4, 7.4 }, { 0, 7, 11 } }, 0.35, 0xD99A55, 6))
	out:Add(Shape.ball(Vector3.new(1, 1, 1.2), 2):Paint(0xC8CFDD):Soft(180), 0, 7, 11)
	out:Add(Shape.ball(Vector3.new(1.1, 1.1, 2), 2):Paint(0xF0468C):Soft(180), 0, 6.4, 11.9)
	for i = 0, 4 do
		out:Add(
			Shape.ball(Vector3.new(0.9, 0.35, 0.9), 2):Paint(0xE3CFFA):Soft(180),
			1.7 - i * 0.35,
			6.2 + i * 0.9,
			-2.6 + i * 1.6
		)
	end
	return toon(make, out, 12, 0.22)
end

-- ─── What lies about ──────────────────────────────────

local function pencil(colour: number): Any
	return function(make: Any)
		local Shape = make.Shape
		local out = Shape.lathe(
			{ { 0, 0 }, { 1.7, 0.1 }, { 1.9, 1.4 }, { 1.9, 3 } },
			{ sides = 6, smooth = 1, colour = 0xFF9CC2 }
		)
		out:Add(Shape.lathe({ { 2, 3 }, { 2, 4.6 } }, { sides = 12, smooth = 1, colour = 0xC8CFDD }))
		out:Add(Shape.lathe({ { 1.9, 4.6 }, { 1.9, 26 } }, { sides = 6, smooth = 1, colour = colour }))
		out:Add(Shape.lathe({ { 1.9, 26 }, { 0.55, 31 } }, { sides = 6, smooth = 1, colour = 0xF6D7A4 }))
		out:Add(Shape.lathe({ { 0.6, 31 }, { 0, 33 } }, { sides = 6, smooth = 1, colour = colour }))
		return toon(make, out:Turn(-9, 0, 4), 12, 0.22)
	end
end

-- Tipped over, its mouth to -x: from here the ink has run.
local function pot(make: Any): Any
	local Shape = make.Shape
	local out = Shape.lathe({
		{ 0, 0 },
		{ 3.6, 0 },
		{ 4.2, 1.6 },
		{ 4.2, 5 },
		{ 2.6, 6.6 },
		{ 2.2, 7 },
		{ 2.8, 7.4 },
		{ 2.8, 8.4 },
		{ 2, 8.4 },
		{ 1.8, 6.8 },
	}, { sides = 18, smooth = 1, colour = 0x7FB8E8, soft = 60 })
	out:Add(
		Shape.lathe({ { 0, 7.6 }, { 1.95, 7.6 } }, { sides = 14, smooth = 1, open = true, colour = VIOLET })
			:Turn(0, 0, 0)
	)
	out:Add(Shape.box(Vector3.new(4.4, 3, 0.4), { colour = PAPER, round = 0.1 }), 0, 3.4, 4)
	local more = Shape.new()
	blotFace(Shape, more, 0, 3.4, 0.42, 4.24, false)
	out:Add(more)
	return toon(make, out:Turn(0, 0, 84):Move(3.5, 4, 0), 8, 0.2)
end

-- He did not like it.
local function crumple(make: Any): Any
	local Shape = make.Shape
	local out = Shape.ball(Vector3.new(16, 10.4, 16), 4)
	out:Lumps(1.5, 4.5, 3)
	out:Paint(function(_, y, _, _, ny)
		return Shape.Colour.mix(0xE3D2E6, 0xFFFDF4, math.clamp(0.4 + 0.35 * ny + y * 0.05, 0, 1))
	end)
	out:Soft(20)
	return toon(make, out, 10, 0.22)
end

-- A page that has come loose: the first, second and third try at a bird.
local function scrap(make: Any): Any
	local Shape = make.Shape
	local out = Shape.box(Vector3.new(7, 0.12, 9), { colour = 0xFFFDF4 })
	out:Add(Shape.box(Vector3.new(7, 0.12, 9), { colour = CREAM }):Turn(0, 14, 0), 0.4, -0.1, 0.2)
	local pen = Shape.new()
	for i = -1, 1 do
		local z, s = i * 2.6, 1 + i * 0.25
		pen:Add(line(Shape, {
			{ -1.6 * s, 0.1, z - 0.3 },
			{ -0.8 * s, 0.1, z - 0.9 },
			{ 0, 0.1, z },
			{ 0.8 * s, 0.1, z - 0.9 },
			{ 1.6 * s, 0.1, z - 0.3 },
		}, 0.14, INK, 3))
	end
	return toon(make, out:Move(0, 0.12, 0), 6, 0.14, pen:Move(0, 0.12, 0))
end

local function clip(make: Any): Any
	local Shape = make.Shape
	local out = Shape.tube({
		{ 1.4, 0, 0 },
		{ 1.4, 5, 0 },
		{ 0, 6.2, 0 },
		{ -1.4, 5, 0 },
		{ -1.4, -1, 0 },
		{ -0.2, -2, 0 },
		{ 0.8, -1, 0 },
		{ 0.8, 3.8, 0 },
	}, 0.28, { sides = 6, smooth = 3, colour = 0xF0468C, soft = 180 })
	return toon(make, out:Turn(-84, 0, 0):Move(0, 0.6, 0), 4, 0.14)
end

-- A lamp cut out of paper, on a thread; what lights is the hole in it.
local function moon(make: Any): Any
	local Shape = make.Shape
	local out = Shape.slab(Shape.Outline.crescent(4.6, 0.62, 22), 0.9, { colour = 0xFFFDF4 })
	out:Add(line(Shape, { { 0, 4.4, 0 }, { 0.2, 14, 0 } }, 0.1, INK, 3))
	local glow = Shape.slab(Shape.Outline.star(5, 1.9, 0.95, 0.3), 0.7, { colour = 0xFFE9A0 })
	return Skin.lamp(make, out, glow:Move(1.7, 0, 0), 6)
end

local out: { [string]: Any } = {
	["sketch/walls"] = big(walls),
	["sketch/ink"] = big(ink),
	["sketch/page"] = big(page),
	["sketch/puddle"] = puddle,
	["sketch/chick"] = chick,
	["sketch/bunny"] = bunny,
	["sketch/whale"] = whale,
	["sketch/worm"] = worm,
	["sketch/easel"] = easel,
	["sketch/canvas"] = canvas,
	["sketch/canvas_us"] = canvasUs,
	["sketch/arm"] = arm,
	["sketch/pencil"] = pencil(0xE8483F),
	["sketch/pencil_blue"] = pencil(0x2C7BDC),
	["sketch/pencil_gold"] = pencil(0xF2B021),
	["sketch/pot"] = pot,
	["sketch/crumple"] = crumple,
	["sketch/scrap"] = scrap,
	["sketch/clip"] = clip,
	["sketch/moon"] = moon,
}
for n = 1, 6 do
	out["sketch/wall" .. n], out["sketch/wall" .. n .. "_on"] = picture(n, false), picture(n, true)
end

return out
