--[[
	Five sheep who go out as one gentleman: they stand on each other in one coat, with one top hat, one monocle and a false moustache. The sheep is a
	copy of the giant of the Block Meadow (systems/world_meadow, which is not in the open world). Pieces for client/Figures/Flock:
		cream, rose, sky               a body with its wool, feet and tail, 62 across, its middle at 0 (it rolls round it), front +z
		cream_head, rose_head, sky_head     head, fringe, ears; the same 0
		look, joy, shut                faces, laid on the head
		coat                           open in front, 100 wide, 104 high, on y = 0; empty sleeves
		hat                            0 = where it sits            monocle     with the moustache; the same 0 as the head
	and what they have with them: hay (a heap one can hide under, 24 wide, middle at 0), lamb (14 long, on y = 0), plank and log (the seesaw)
]]
local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Skin = require(script.Parent.Parent.Skin)
local Wood = require(script.Parent.Parent.Wood)

local TAU = 2 * math.pi
local INK = 0x3A2A4C
local CREAM, ROSE, SKY = 0xFFF6E8, 0xFFC9D6, 0xCDE2FF
local BLUE, LINE, GOLD = 0x3F6BDC, 0x86A8F6, 0xFFC234
local FACE, FACEDARK = 0xFFD2B0, 0xE59A84
local R = 26

-- Wool: small round lumps all over a ball, one skin.
local function wool(x: number, y: number, z: number): number
	local a = math.sin(x * 0.42 + 1.3) * math.sin(y * 0.42 + 0.4) * math.sin(z * 0.42 + 2.1)
	local b = math.cos(x * 0.31 + y * 0.3) * math.cos(y * 0.33 - z * 0.29)
	return 2.1 * math.abs(a) ^ 0.7 + 1.3 * b
end

local HEAD = Skin.field({
	{ 0, 1, 20, 12.4 },
	{ 0, -4.6, 24.4, 8.4 },
	{ -6.4, -4.4, 23, 5.6 },
	{ 6.4, -4.4, 23, 5.6 },
	{ 0, 5, 21, 10.4 },
}, 1.2)

local function sheep(wool_: number, warm: number)
	return function(make)
		local Shape = make.Shape
		local body = Shape.ball(2 * R, 10, 2)
		body:Paint(wool_):Soft(180)
		body:Warp(function(x, y, z)
			local far = math.sqrt(x * x + y * y + z * z)
			local more = 1 + wool(x, y, z) / far
			return x * more, y * more, z * more
		end)
		body:Paint(function(x, y, z)
			-- Between the lumps the wool is warmer.
			return Shape.Colour.mix(warm, wool_, math.clamp((wool(x, y, z) + 1) / 2.6, 0, 1))
		end)
		Wood.dusk(body)
		local more = Shape.new()
		for side = -1, 1, 2 do
			for z = -1, 1, 2 do
				local foot = Shape.ball(Vector3.new(11.6, 10, 12.6), 4):Paint(0x7A4E4A):Soft(180)
				more:Add(foot, side * 11.4, -R - 1.6, z * 10.4 + 1)
			end
		end
		more:Add(Shape.ball(11, 4):Paint(wool_):Soft(180), 0, 3, -R - 3.4)
		body:Add(Wood.dusk(more))
		return Wood.with(make, body)
	end
end

local function sheephead(wool_: number)
	return function(make)
		local Shape = make.Shape
		local head = Skin.make(Shape, HEAD, { detail = 7, centre = { 0, 0, 21 }, reach = 24, colour = FACE })
		Wood.dusk(head)
		local more = Shape.new()
		-- A fringe of five curls.
		for i = -2, 2 do
			more:Add(
				Shape.ball(8.6 - math.abs(i) * 0.9, 3):Paint(wool_):Soft(180),
				i * 4.6,
				13.4 - math.abs(i) * 1.5,
				26.6 - math.abs(i) * 1.7
			)
		end
		for side = -1, 1, 2 do
			-- Ears hang to the sides.
			local ear = Shape.ball(Vector3.new(15, 7.6, 5), 3):Paint(FACE):Soft(180)
			ear:Add(
				Shape.ball(Vector3.new(10.4, 4.6, 2.2), 2):Paint(FACEDARK):Soft(180),
				side * 0.6,
				-0.2,
				1.9
			)
			more:Add(ear:Turn(0, side * 24, side * -24), side * 18.6, 5.4, 17.6)
		end
		head:Add(Wood.dusk(more))
		return Wood.with(make, head)
	end
end

-- A flat round patch on the face at x, y.
local function patch(
	Shape: any,
	head: any,
	into: any,
	x: number,
	y: number,
	w: number,
	h: number,
	colour: any,
	lift: number,
	turn: number?
)
	local z, nx, ny, nz = head:Front(x, y)
	if not z then
		return
	end
	-- A flat dome, round like a button.
	local one = Shape.lathe({ { 0.5, -0.1 }, { 0.4, 0.32 }, { 0, 0.52 } }, {
		sides = if w > 4 then 26 else 16,
		smooth = 1,
		colour = colour,
		open = true,
	})
		:Outward()
		:Soft(180)
		:Turn(90, 0, 0)
		:Scale(w, h, 1)
	if turn then
		one:Turn(0, 0, turn)
	end
	one:Turn(-math.deg(math.asin(ny)), 0, 0):Turn(0, math.deg(math.atan2(nx, nz)), 0)
	into:Add(one, x + nx * lift, y + ny * lift, z + nz * lift)
end

-- look = "look" "joy" "shut"
local function face(look: string)
	return function(make)
		local joy = look == "joy"
		local Shape = make.Shape
		local head = Skin.make(Shape, HEAD, { detail = 9, centre = { 0, 0, 21 }, reach = 24 })
		local out = Shape.new()
		local function line(points: { { number } }, thick: number, colour: any)
			local list = {}
			for i, p in points do
				list[i] = { p[1], p[2], (head:Front(p[1], p[2]) or 30) + 0.14 }
			end
			out:Add(Shape.tube(list, thick, { sides = 6, smooth = 3, colour = colour, cap = "round" }))
		end
		for side = -1, 1, 2 do
			if look == "shut" then
				line({ { side * 5.2 - 2.6, 4.6 }, { side * 5.2, 3.3 }, { side * 5.2 + 2.6, 4.6 } }, 0.62, INK)
			elseif joy then
				line({
					{ side * 5.2 - 2.3, 3.4 },
					{ side * 5.2 - 1.4, 5.3 },
					{ side * 5.2, 6 },
					{ side * 5.2 + 1.4, 5.3 },
					{ side * 5.2 + 2.3, 3.4 },
				}, 0.62, INK)
			else
				-- Big and wet.
				patch(Shape, head, out, side * 5.3, 4.2, 6.4, 7.6, 0xFFFFFF, 0.1)
				patch(Shape, head, out, side * 5.3 - side * 0.3, 3.9, 4.9, 6.2, 0x5A3C8E, 0.45)
				patch(Shape, head, out, side * 5.3 - side * 0.3, 3.7, 3.4, 4.7, INK, 0.72)
				patch(Shape, head, out, side * 5.3 + 0.5, 5.4, 1.5, 1.7, 0xFFFFFF, 1.05)
				patch(Shape, head, out, side * 5.3 + 2.1, 2.4, 0.8, 0.9, 0xFFFFFF, 1.05)
				-- Brows that rise in the middle.
				line({ { side * 2.9, 9.8 }, { side * 5, 9.7 }, { side * 7, 8.7 } }, 0.5, 0xA8604E)
			end
			patch(Shape, head, out, side * 8.4, -2.2, 5.8, 3.8, if joy then 0xFF9A92 else 0xFF9AA0, 0.05)
		end
		patch(Shape, head, out, 0, -1, 4, 2.6, 0xE8707A, 0.35)
		patch(Shape, head, out, -0.7, -0.5, 1.2, 0.7, 0xFFC4C0, 0.8)
		if joy then
			patch(Shape, head, out, 0, -6.8, 9, 6.6, 0x7A2042, 0.1)
			patch(Shape, head, out, 0, -8.4, 5.6, 2.9, 0xFF7E8E, 0.45)
			patch(Shape, head, out, 0, -4.4, 6.2, 1.5, 0xFFFFFF, 0.45)
		else
			line({ { -3, -4.6 }, { -1.6, -5.8 }, { 0, -4.9 }, { 1.6, -5.8 }, { 3, -4.6 } }, 0.5, INK)
		end
		return Wood.with(make, out)
	end
end

-- Blue, with lines like a tablecloth, a red lining, and open in front so that everybody sees who is in it.
local function coat(make)
	local Shape = make.Shape
	local Colour = Shape.Colour
	local out = Shape.new()
	-- { height, half width, half depth, how far open }
	local rows = {
		{ 9, 52, 36, 62 },
		{ 22, 51, 36, 58 },
		{ 36, 47, 34, 54 },
		{ 50, 40, 31, 52 },
		{ 64, 34, 28, 52 },
		{ 78, 29.5, 25, 54 },
		{ 90, 25, 22, 58 },
		{ 99, 20, 18, 62 },
		{ 105, 21, 20, 66 },
	}
	local N = 36
	local grid: any = { {}, {} }
	local owner = out:Part("ball")
	for layer = 1, 2 do
		for m, row in rows do
			grid[layer][m] = {}
			for n = 0, N do
				local a = math.rad(row[4] + (360 - 2 * row[4]) * n / N)
				-- Folds, deeper towards the hem.
				local fold = 1 + 0.035 * math.sin(n * 1.55) * math.clamp((70 - row[1]) / 60, 0, 1)
				local thin = if layer == 1 then 0 else 1.5
				grid[layer][m][n] = out:Vertex(
					math.sin(a) * (row[2] * fold - thin),
					row[1] + (if m == 1 then 1.6 * math.sin(n * 1.55) else 0),
					math.cos(a) * (row[3] * fold - thin)
				)
			end
		end
	end
	for m = 2, #rows do
		for n = 1, N do
			local a, b = grid[1][m - 1], grid[1][m]
			local colour = if m == 2
				then LINE
				elseif n % 6 == 0 or m % 3 == 0 and n % 2 == 0 then LINE
				elseif m >= #rows then 0x2E4FB4
				else BLUE
			out:Quad(a[n - 1], a[n], b[n], b[n - 1], Colour.of(colour), 0.7, owner)
			local c, d = grid[2][m - 1], grid[2][m]
			out:Quad(c[n], c[n - 1], d[n - 1], d[n], Colour.of(0xE8546A), 0.7, owner)
		end
		for _, n in { 0, N } do -- the edges in front
			local a, b, c, d = grid[1][m - 1][n], grid[1][m][n], grid[2][m - 1][n], grid[2][m][n]
			if n == 0 then
				out:Quad(c, a, b, d, Colour.of(GOLD), 0.7, owner)
			else
				out:Quad(a, c, d, b, Colour.of(GOLD), 0.7, owner)
			end
		end
	end
	for n = 1, N do
		local a, b, m = grid[1][1], grid[2][1], #rows
		out:Quad(b[n - 1], b[n], a[n], a[n - 1], Colour.of(LINE), 0.7, owner)
		out:Quad(
			grid[1][m][n - 1],
			grid[1][m][n],
			grid[2][m][n],
			grid[2][m][n - 1],
			Colour.of(LINE),
			0.7,
			owner
		)
	end
	Wood.dusk(out)
	local more = Shape.new()
	for side = -1, 1, 2 do
		-- Sleeves nobody has an arm in.
		local sleeve = Shape.tube(
			{ { side * 24, 90, 0 }, { side * 40, 82, 4 }, { side * 52, 62, 8 }, { side * 56, 42, 10 } },
			function(t)
				return 9.5 - 1.5 * t + (if t > 0.9 then 1 else 0)
			end,
			{ sides = 12, smooth = 4, colour = BLUE }
		)
		more:Add(sleeve)
		local cuff = Shape.ball(Vector3.new(21, 9, 21), 5):Paint(0xFFF8EC):Soft(180)
		more:Add(cuff, side * 56.5, 41, 10)
		more:Add(Shape.ball(3.6, 3):Paint(GOLD):Soft(180), side * 57, 41.5, 20.4)
		-- Buttons down the edge.
		for m, row in rows do
			if m >= 3 and m <= 7 then
				local a = math.rad(row[4] + 9)
				more:Add(
					Shape.ball(5, 3):Paint(GOLD):Soft(180),
					side * math.sin(a) * (row[2] + 0.8),
					row[1],
					math.cos(a) * (row[3] + 0.8)
				)
			end
		end
		-- A pocket with a flower in it, on one side.
	end
	-- The collar, thick and round.
	local neck = {}
	for i = 0, 14 do
		local a = math.rad(58 + (360 - 116) * i / 14)
		neck[i + 1] = { math.sin(a) * 21, 104, math.cos(a) * 19.5 }
	end
	more:Add(Shape.tube(neck, 3.8, { sides = 9, smooth = 2, colour = 0x2E4FB4 }))
	out:Add(Wood.dusk(more))
	return Wood.with(make, out)
end

local function hat(make)
	local Shape = make.Shape
	local out = Shape.lathe({
		{ 0, -1 },
		{ 11, -1 },
		{ 19, 1.4 },
		{ 19.6, 3 },
		{ 11.6, 1.6, true },
		{ 11, 3 },
		{ 10.6, 8.6 },
		{ 10.4, 9.4 },
		{ 10.6, 18 },
		{ 12.4, 27, true },
		{ 11.4, 28.4 },
		{ 0, 28.8 },
	}, { sides = 26, smooth = 1, colour = 0x3B2F66 })
	out:Paint(function(_, y, _, _, ny)
		return if y > 2.9 and y < 8.8 and ny < 0.6 then 0xE8546A else 0x3B2F66
	end)
	Wood.dusk(out)
	-- A daisy in the band, still growing.
	local flower = Shape.new()
	for i = 0, 7 do
		local a = i / 8 * TAU
		flower:Add(
			Shape.ball(Vector3.new(4.6, 4.6, 1.8), 3):Paint(0xFFFFFF):Soft(180),
			math.cos(a) * 3.8,
			math.sin(a) * 3.8,
			0
		)
	end
	flower:Add(Shape.ball(Vector3.new(4.6, 4.6, 3), 3):Paint(GOLD):Soft(180), 0, 0, 0.8)
	out:Add(Wood.dusk(flower):Turn(0, 24, 0), 4.6, 7.4, 10.8)
	return Wood.with(make, out)
end

local function monocle(make)
	local Shape = make.Shape
	local head = Skin.make(Shape, HEAD, { detail = 9, centre = { 0, 0, 21 }, reach = 24 })
	local out = Shape.new()
	local ring = {}
	for i = 0, 17 do
		local a = i / 18 * TAU
		local x, y = 5.2 + math.cos(a) * 5, 4 + math.sin(a) * 5.4
		ring[i + 1] = { x, y, (head:Front(x, y) or 28) + 1.4 }
	end
	out:Add(Shape.tube(ring, 0.75, { sides = 6, closed = true, colour = GOLD }))
	out:Add(
		Shape.tube(
			{ { 10, 2.6, 28 }, { 13, -4, 26 }, { 14.6, -13, 22 } },
			0.35,
			{ sides = 5, smooth = 3, colour = GOLD }
		)
	)
	-- The moustache: it is stuck on, and one end hangs.
	for side = -1, 1, 2 do
		local low = if side == 1 then -1 else 0
		out:Add(Shape.tube({
			{ side * 0.4, -3.4, 33.2 },
			{ side * 4, -4.6 + low, 33 },
			{ side * 8, -4 + low * 1.6, 30.4 },
			{ side * 11, -0.6 + low * 3, 27.6 },
		}, function(t)
			return 1.9 * math.sin(math.pi * (0.16 + 0.78 * t)) + 0.35
		end, { sides = 8, smooth = 4, colour = 0x7A4630 }))
	end
	return Wood.with(make, Wood.dusk(out))
end

local function hay(make)
	local Shape = make.Shape
	local out = Shape.ball(Vector3.new(25, 21, 25), 9):Paint(0xF6CE62):Soft(180)
	out:Warp(function(x, y, z)
		local a = math.atan2(z, x)
		local more = 1 + 0.05 * math.sin(a * 9 + y * 0.3) + 0.04 * math.sin(a * 17 - y * 0.8)
		return x * more, math.max(y, -8.4), z * more
	end)
	out:Paint(function(x, y, z)
		local a = math.atan2(z, x)
		return Shape.Colour.mix(0xE5A83A, 0xFFE48C, math.clamp(0.5 + 0.5 * math.sin(a * 13 + y * 0.5), 0, 1))
	end)
	-- Straws stick out.
	for i = 0, 21 do
		local a, up = i * 2.4, math.asin((i / 21) * 1.5 - 0.55)
		local x, y, z = math.cos(a) * math.cos(up), math.sin(up), math.sin(a) * math.cos(up)
		out:Add(Shape.tube({
			{ x * 11.4, y * 9.8, z * 11.4 },
			{ x * 15.6, y * 13 + 1.4, z * 15.6 },
		}, 0.42, { sides = 4, colour = if i % 3 == 0 then 0xFFF0B0 else 0xF0B94A }))
	end
	Wood.lit(out, { deep = 0.4 })
	-- A ribbon round it, and a bow.
	local ring = {}
	for i = 0, 23 do
		local a = i / 24 * TAU
		ring[i + 1] = { math.cos(a) * 13.2, 0, math.sin(a) * 13.2 }
	end
	out:Add(Wood.dusk(Shape.tube(ring, 0.95, { sides = 6, closed = true, smooth = 1, colour = 0xE8546A })))
	for side = -1, 1, 2 do
		out:Add(
			Wood.dusk(Shape.ball(Vector3.new(6.4, 4.4, 2.6), 4):Paint(0xE8546A):Soft(180))
				:Turn(0, 0, side * 18),
			side * 3.4,
			0.4,
			14
		)
	end
	return Wood.with(make, out)
end

-- A lamb: 14 long, on y = 0, front +z.
local function lamb(make)
	local Shape = make.Shape
	local body = Shape.ball(Vector3.new(9.6, 8.8, 11), 6):Paint(CREAM):Soft(180)
	body:Warp(function(x, y, z)
		local more = 1 + 0.5 * wool(x * 4, y * 4, z * 4) / 5
		return x * more, y * more, z * more
	end)
	Wood.dusk(body)
	local out = Shape.new()
	out:Add(body, 0, 7.6, -1)
	for side = -1, 1, 2 do
		for z = -1, 1, 2 do
			out:Add(
				Wood.dusk(Shape.ball(Vector3.new(2.8, 4.4, 3), 2):Paint(0x7A4E4A):Soft(180)),
				side * 2.6,
				2,
				z * 2.8 - 1
			)
		end
	end
	local head = Shape.ball(Vector3.new(7.4, 7, 6.6), 5):Paint(FACE):Soft(180)
	Wood.dusk(head, 0.3)
	local drawn = Shape.new()
	Wood.face(Shape, head, drawn, {
		size = 2.2,
		apart = 1.7,
		y = 0.4,
		wide = 1.6,
		low = 1.7,
		iris = 0x5A3C8E,
		points = 14,
		lift = 0.08,
		mouth = "cat",
	})
	head:Add(drawn)
	for i = -1, 1 do
		head:Add(Wood.dusk(Shape.ball(3, 2):Paint(CREAM):Soft(180)), i * 1.9, 3 - math.abs(i) * 0.5, 1.4)
	end
	for side = -1, 1, 2 do
		head:Add(
			Wood.dusk(Shape.ball(Vector3.new(4.4, 2.2, 1.6), 2):Paint(FACE):Soft(180)):Turn(0, 0, side * -26),
			side * 4.8,
			1.2,
			-0.4
		)
	end
	out:Add(head, 0, 10.4, 5)
	return Wood.with(make, out)
end

-- The seesaw: a plank 156 long along z with a pad at +z, its pivot at 0; the log it lies on, 30 wide, on y = 0.
local function plank(make)
	local Shape = make.Shape
	local out = Shape.box(Vector3.new(34, 3, 156), { cells = 6 }):Paint(0xE9A95A)
	out:Paint(function(x, _, z)
		local stripe = math.floor(x / 8.5 + 100) % 2 == 0
		if math.abs(z) > 70 then
			return 0xE8546A
		end
		return if stripe then 0xF2BC72 else 0xDE9A4C
	end)
	Wood.lit(out, { deep = 0.4 })
	for _, z in { -52, 0, 52 } do
		out:Add(Wood.lit(Shape.box(Vector3.new(37, 5, 5)):Paint(0xB8733A), { deep = 0.4 }), 0, 0, z)
	end
	-- The pad: here somebody lands.
	local pad = Shape.lathe(
		{ { 0, 2.6 }, { 13, 2.4 }, { 15.4, 1 }, { 15.4, -1 }, { 0, -1 } },
		{ sides = 24, smooth = 1, colour = 0xFFD66E }
	)
	pad:Paint(function(x, _, z)
		local far = math.sqrt(x * x + z * z)
		return if far > 11.4 then 0xFF9A4C elseif far > 7 and far < 9 then 0xFFF6D8 else 0xFFD66E
	end)
	out:Add(Wood.lit(pad, { deep = 0.35 }), 0, 2.4, 60)
	return Wood.with(make, out)
end

local function log(make)
	local Shape = make.Shape
	local out = Shape.lathe(
		{ { 0, -21 }, { 8, -21, true }, { 9.4, -19 }, { 9.4, 19 }, { 8, 21, true }, { 0, 21 } },
		{ sides = 18, colour = 0x9A5F38 }
	)
	out:Paint(function(x, y, z, _, ny)
		if math.abs(ny) > 0.8 then
			return if math.floor(math.sqrt(x * x + z * z) / 2) % 2 == 0 then 0xF7D49C else 0xE4B274
		end
		return if math.floor((math.atan2(z, x) / TAU + 0.5) * 11 + 0.6 * math.sin(y * 0.3)) % 2 == 0
			then 0x9A5F38
			else 0x85502E
	end)
	return Wood.with(make, Wood.lit(out:Turn(0, 0, 90):Move(0, 9.4, 0), { deep = 0.45 }))
end

return Far.Recipes({
	["sheep/cream"] = { landmark = true, make = sheep(CREAM, 0xF3CDBE) },
	["sheep/rose"] = { landmark = true, make = sheep(ROSE, 0xF08FAE) },
	["sheep/sky"] = { landmark = true, make = sheep(SKY, 0x8FB2F0) },
	["sheep/cream_head"] = sheephead(CREAM),
	["sheep/rose_head"] = sheephead(ROSE),
	["sheep/sky_head"] = sheephead(SKY),
	["sheep/look"] = face("look"),
	["sheep/joy"] = face("joy"),
	["sheep/shut"] = face("shut"),
	["sheep/coat"] = { landmark = true, make = coat },
	["sheep/hat"] = hat,
	["sheep/monocle"] = monocle,
	["sheep/hay"] = { landmark = true, make = hay },
	["sheep/lamb"] = lamb,
	["sheep/plank"] = plank,
	["sheep/log"] = log,
}, { { "sheep/lamb", 0.025 } }, { ["sheep/cream"] = 0.003, ["sheep/rose"] = 0.003, ["sheep/sky"] = 0.003 })
