-- What makes a dog of the hill of Toon Meadows, seen from the ground: his fur in locks, the thighs, the legs he lies on, the flanks that
-- breathe and the nose that smells. All of it follows his skin (shared/Dog.luau); client/Hound moves it. The origin is his middle, (0, 20)
-- of the world, at height 0; the nose has its own.
local Dog = require(script.Parent.Parent.Dog)

local INK = 0x1B1B2F

-- A place on his skin, `off` studs over it, from his middle.
local function skin(t: number, turn: number, off: number): (number, number, number)
	local x, y, z = Dog.skin(t, turn)
	local ax, ay, az = Dog.skin(t + 0.004, turn)
	local bx, by, bz = Dog.skin(t, turn + 0.01)
	ax, ay, az, bx, by, bz = ax - x, ay - y, az - z, bx - x, by - y, bz - z
	local nx, ny, nz = by * az - bz * ay, bz * ax - bx * az, bx * ay - by * ax
	local long = math.sqrt(nx * nx + ny * ny + nz * nz)
	-- away from the line in the middle of him
	local lx, lz = Dog.line(t)
	if nx * (x - lx) + ny * (y - 12) + nz * (z - lz) < 0 then
		long = -long
	end
	return x - Dog.X + nx / long * off, y + ny / long * off, z - Dog.Z + nz / long * off
end

type Lock = { t: number, y: number, outer: boolean, long: number, wide: number, lean: number, fat: number? }

-- A fat round lock for the hem of his coat: a U with nine points at its end, thick as a cushion, its rim a hand high in dark brown, one
-- line on it that rolls up. Its one side lies over the next lock, as roof tiles do.
local COLS, ROWS = 8, 4
local STRAIGHT = 0.5 -- of its length; what is below is round
local THICK, FAT, TILT = 1.5, 3.4, 1.7 -- studs: its rim, its middle over the rim, the side that lies on top over the other
local CURL = { { 0.16, -0.35 }, { 0.34, -0.345 } } -- down its one side, around, and in: { how far down, how far across }
for k = 0, 7 do
	local a, r = math.rad(180 - k * 30), 0.34 - 0.026 * k
	table.insert(CURL, { 0.5 + 0.98 * r * math.sin(a), 0.004 * k + r * math.cos(a) })
end

local function smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

local function curl(out: any, at: Lock, lift: number, root: number, tip: number, rim: number, line: number)
	local arc = Dog.RADIUS * Dog.WAY
	local mix = out.Colour.mix
	local fat = at.fat or 1
	local function put(share: number, side: number, off: number): number
		local t = at.t + (at.lean * share * share * at.long + side * at.wide) / arc
		local x, y, z = skin(t, Dog.turn(t, at.y - at.long * share, at.outer), off)
		return out:Vertex(x, y, z)
	end
	-- a, b above, c, d below; paler towards the end
	local function quad(a: number, b: number, c: number, d: number, one: number, two: number)
		local n = #out.c
		if at.outer then
			out:Quad(a, b, c, d, one, -1, 0)
		else
			out:Quad(a, d, c, b, one, -1, 0)
		end
		for q = n + 1, #out.c do
			local whose = out.f[q]
			if whose == c or whose == d then
				out.c[q] = two
			end
		end
	end
	-- how far down this column goes, and how high it is there
	local function down(u: number): number
		return STRAIGHT + (1 - STRAIGHT) * math.sqrt(math.max(0, 1 - u * u))
	end
	local function high(u: number, v: number): number
		v = math.min(v, 1)
		local full = if v < 0.68
			then 0.15 + 0.85 * smooth(v / 0.68)
			else math.sqrt(1 - ((v - 0.68) / 0.32) ^ 2 * 0.96)
		return lift * v * v + fat * (TILT * u * v + THICK + FAT * math.sqrt(math.max(0, 1 - u * u)) * full)
	end
	local rows, low = {}, {}
	for c = 0, COLS do
		local u = math.sin((c / COLS - 0.5) * math.pi)
		rows[c] = {}
		for r = 0, ROWS do
			local v = r / ROWS
			rows[c][r] = put(down(u) * v, u / 2, if r == 0 then -0.6 else high(u, v))
		end
		low[c] = put(down(u) * 0.985, u / 2 * 0.985, -0.8)
	end
	for c = 1, COLS do
		for r = 1, ROWS do
			local one, two = mix(root, tip, ((r - 1) / ROWS) ^ 1.3), mix(root, tip, (r / ROWS) ^ 1.3)
			quad(rows[c - 1][r - 1], rows[c][r - 1], rows[c][r], rows[c - 1][r], one, two)
		end
		quad(rows[c - 1][ROWS], rows[c][ROWS], low[c], low[c - 1], rim, rim)
	end
	-- the side that lies on top has its rim too; the other is under its neighbour
	for r = 1, ROWS do
		local v0, v1 = (r - 1) / ROWS, r / ROWS
		local a, b =
			put(STRAIGHT * v0, 0.49, -0.8), if r == ROWS then low[COLS] else put(STRAIGHT * v1, 0.49, -0.8)
		quad(rows[COLS][r - 1], a, b, rows[COLS][r], line, rim)
	end
	local last
	for n, one in CURL do
		local v, u = one[1], one[2] * (if at.lean < 0.3 then 1 else 0.86)
		local next_ = CURL[math.min(n + 1, #CURL)]
		local before = CURL[math.max(n - 1, 1)]
		local dv, du = (next_[1] - before[1]) * at.long, (next_[2] - before[2]) * at.wide
		local long = math.max(math.sqrt(dv * dv + du * du), 1e-3)
		local wide = 0.62 * fat * math.sin(math.pi * (0.12 + 0.76 * (n - 1) / (#CURL - 1)))
		local pair = {}
		for k, way in { -1, 1 } do
			local vv, uu = v - way * du / long * wide / at.long, u + way * dv / long * wide / at.wide
			pair[k] = put(vv, uu, high(uu * 2, vv / down(uu * 2)) + 0.22)
		end
		if last then
			quad(last[1], last[2], pair[2], pair[1], line, line)
		end
		last = pair
	end
end

-- What one sees between the round ends: the next layer of his coat, plain.
local function under(out: any, at: Lock, colour: number)
	local arc = Dog.RADIUS * Dog.WAY
	local function put(share: number, side: number): number
		local x, y, z =
			skin(at.t + side * at.wide / arc, Dog.turn(at.t, at.y - at.long * share, at.outer), 0.7)
		return out:Vertex(x, y, z)
	end
	local points = { put(0.5, -0.5), put(0.95, -0.42), put(1.25, 0), put(0.95, 0.42), put(0.5, 0.5) }
	for n = 3, #points do
		if at.outer then
			out:Triangle(points[1], points[n], points[n - 1], colour, -1, 0)
		else
			out:Triangle(points[1], points[n - 1], points[n], colour, -1, 0)
		end
	end
end

local function noise(a: number, b: number): number
	return math.clamp(math.noise(a * 7.31, b * 3.17, 9.4) * 1.6, -1, 1)
end

-- Is the skin brown there?
local function brown(t: number, y: number, outer: boolean): boolean
	local x, h, z = Dog.skin(t, Dog.turn(t, y, outer))
	return Dog.brown(x - Dog.X, h, z - Dog.Z) > 0
end

-- The hem of his coat: two rows of fat locks, cream down into the grass and honey over it.
local STEP = 26 -- studs from lock to lock
local function hem(out: any, outer: boolean, row: number, i: number, t: number, step: number, stretch: number)
	local n = noise(i, row + (if outer then 0 else 5))
	local at = {
		t = t,
		y = if row == 1 then 27 + 1.5 * n else 44 + 2 * n,
		outer = outer,
		long = 0,
		wide = (if row == 1 then 34 else 32) * (1 + 0.12 * n) * stretch,
		lean = 0.2 + 0.14 * noise(i + 0.5, row),
	}
	at.long = at.y - (if row == 1 then (if outer then 7 else 3) + n else 18 + 2.4 * n)
	if row == 1 then
		local back = table.clone(at)
		back.t += step / 2
		under(out, back, 0xDE9A50)
		curl(out, at, 0, 0xFFC36E, 0xFFE9BE, 0xA8662F, 0xD3904A)
	elseif brown(t, 30, outer) then
		curl(out, at, 2.4, Dog.CARAMEL, 0xE6A562, 0x86491F, 0x97562A)
	else
		curl(out, at, 2.4, 0xFFCB78, 0xFFE2A6, 0xA8662F, 0xD3904A)
	end
end

-- The upper row over his flanks swells with them, so it belongs to them.
local SWELLS, SINKS = 0.33, 0.61
local function coat(out: any, outer: boolean, from: number, till: number, flank: boolean)
	local arc = (Dog.RADIUS + (if outer then 46 else -46)) * Dog.WAY
	local stretch = Dog.RADIUS * Dog.WAY / arc -- one stud on him is so much of the middle line
	local step = STEP / arc
	for row = if flank then 2 else 1, 2 do
		for i = math.ceil(from / step), math.floor(till / step) do
			local t = (i + 0.5 * (row - 1)) * step
			if t > 0.05 and t < 0.985 and (row == 1 or (t > SWELLS and t < SINKS) == flank) then
				hem(out, outer, row, i, t, step, stretch)
			end
		end
	end
end

local function fur(from: number, till: number): any
	return {
		landmark = true,
		make = function(make)
			local out = make.Shape.new()
			coat(out, true, from, till, false)
			coat(out, false, from, till, false)
			return { make.Craft.piece(out:Soft(62):Calm(0.75), "SmoothPlastic") }
		end,
	}
end

-- Three small ones on a thigh: where somebody would draw them.
local function tufts(out: any, t: number, y: number, outer: boolean)
	for k = -1, 1 do
		local dark = brown(t, y - 4, outer)
		curl(out, {
			t = t + k * 0.0105,
			y = y + (if k == 0 then 1.5 else 0),
			outer = outer,
			long = if k == 0 then 15 else 12,
			wide = if k == 0 then 13 else 11,
			lean = 0.25 + k * 0.1,
			fat = 0.4,
		}, 0, if dark then Dog.CARAMEL else 0xFFD283, if dark then 0xE6A562 else 0xFFE9BE, 0xA8662F, 0xD3904A)
	end
end

-- One side of him that swells: his skin once more, sunk in at its edges, so that nobody sees where it begins.
local FROM, TILL, LOW, HIGH = 0.315, 0.625, 17, 53
local function flank(outer: boolean): any
	return {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local out = Shape.new()
			local owner = out:Part("ball")
			local rows = {}
			for i = 0, 34 do
				local u = i / 34
				local t = FROM + (TILL - FROM) * u
				rows[i] = {}
				for k = 0, 8 do
					local v = k / 8
					local full = (math.sin(math.pi * u) * math.sin(math.pi * v)) ^ 0.6
					local x, y, z = skin(t, Dog.turn(t, LOW + (HIGH - LOW) * v, outer), -5 + 6.5 * full)
					rows[i][k] = out:Vertex(x, y, z)
				end
			end
			for i = 1, 34 do
				for k = 1, 8 do
					local a, b, c, d = rows[i - 1][k - 1], rows[i][k - 1], rows[i][k], rows[i - 1][k]
					if outer then
						out:Quad(a, d, c, b, 0xFFFFFF, -1, owner)
					else
						out:Quad(a, b, c, d, 0xFFFFFF, -1, owner)
					end
				end
			end
			out:Paint(function(_, y)
				return Shape.Colour.mix(Dog.HONEY, Dog.WHEAT, math.clamp((y - 10) / 40, 0, 1))
			end)
			out:Split(Dog.brown, Dog.CARAMEL)
			local locks = Shape.new()
			coat(locks, outer, SWELLS, SINKS, true)
			local pieces =
				make.Craft.toon(out, { unit = 70, line = 0.01, strokes = 0, shine = false, shade = 0.24 })
			local shape = pieces[1].shape
			-- without the ink around it: there is no edge
			local f, c, g, k, o = {}, {}, {}, {}, {}
			for n, whose in shape.o do
				if whose ~= -1 then
					table.insert(k, shape.k[n])
					table.insert(g, shape.g[n])
					table.insert(o, whose)
					for q = n * 3 - 2, n * 3 do
						table.insert(f, shape.f[q])
						table.insert(c, shape.c[q])
					end
				end
			end
			shape.f, shape.c, shape.g, shape.k, shape.o = f, c, g, k, o
			shape:Touch()
			shape:Add(locks:Soft(62):Calm(0.75))
			return pieces
		end,
	}
end

local function ball(Shape, x: number, y: number, z: number, detail: number, colour: any): any
	return Shape.ball(Vector3.new(x, y, z), detail):Paint(colour):Soft(180)
end

-- A paw as the big ones are (world_toon toon/dog_paw), its toes towards +z, sole at 0.
local function paw(Shape, size: number): any
	local out = ball(Shape, 79 * size, 53 * size, 112 * size, 2, Dog.WHEAT):Move(0, 24 * size, 0)
	for i = -1, 1 do
		out:Add(
			ball(Shape, 36 * size, 38 * size, 42 * size, 1, Dog.CREAM),
			i * 24 * size,
			17 * size,
			(46 - math.abs(i) * 7) * size
		)
	end
	return out
end

return {
	["toon/hound_fur_1"] = fur(0.05, 0.36),
	["toon/hound_fur_2"] = fur(0.36, 0.67),
	["toon/hound_fur_3"] = fur(0.67, 0.99),
	["toon/hound_flank_out"] = flank(true),
	["toon/hound_flank_in"] = flank(false),
	-- Shoulders and thighs: round shapes on his skin with a line around them. They stay when he stands.
	["toon/hound_thighs"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local out = Shape.new()
			for _, at in
				{
					{ 0.905, 27, true, 78, 60 },
					{ 0.9, 25, false, 66, 58 },
					{ 0.095, 27, true, 56, 56 },
					{ 0.1, 26, false, 44, 52 },
				}
			do
				local t, y, outer = at[1], at[2], at[3]
				local x, h, z = skin(t, Dog.turn(t, y, outer), -5.5)
				local _, _, a = Dog.line(t)
				local part = ball(Shape, 24, at[5], at[4], 3, Dog.HONEY)
				part:Turn(0, -math.deg(a), if outer then 9 else -9)
				out:Add(part, x, h, z)
			end
			out:Paint(function(_, y)
				return Shape.Colour.mix(Dog.HONEY, Dog.WHEAT, math.clamp((y - 10) / 40, 0, 1))
			end)
			out:Split(Dog.brown, Dog.CARAMEL)
			tufts(out, 0.115, 24, true)
			tufts(out, 0.93, 22, true)
			tufts(out, 0.12, 24, false)
			tufts(out, 0.925, 22, false)
			return make.Craft.toon(out, { unit = 50, line = 1, strokes = 0, shine = false, shade = 0.24 })
		end,
	},
	-- The legs beside him while he lies.
	["toon/hound_limbs"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local out = Shape.new()
			for i, chain in Dog.LIMBS do
				local points = {}
				for n, at in chain do
					points[n] = { at[1] - Dog.X, at[2], at[3] - Dog.Z }
				end
				local many = #chain
				out:Add(Shape.tube(points, function(t)
					local k = t * (many - 1)
					local n = math.min(math.floor(k) + 1, many - 1)
					return chain[n][4] + (chain[n + 1][4] - chain[n][4]) * (k - n + 1)
				end, { sides = 10, smooth = 3, colour = Dog.WHEAT, soft = 180 }))
				if i > 1 then -- the foreleg ends at the paw that lies under his chin
					local last, before = chain[many], chain[many - 1]
					local dx, dz = last[1] - before[1], last[3] - before[3]
					out:Add(
						paw(Shape, 0.44):Turn(0, math.deg(math.atan2(dx, dz)), 0),
						last[1] - Dog.X + dx * 0.3,
						last[2] - 11,
						last[3] - Dog.Z + dz * 0.3
					)
				end
			end
			return make.Craft.toon(out, { unit = 40, line = 1, strokes = 0, shine = false, shade = 0.24 })
		end,
	},
	-- His nose, over the one of the head (world_toon toon/dog_head), a little larger: it smells. In the measure of the head.
	["toon/hound_nose"] = function(make)
		local Shape = make.Shape
		local out = ball(Shape, 60, 43, 41, 2, 0x3A2433)
		for _, side in { -1, 1 } do
			out:Add(ball(Shape, 13, 15, 9, 1, INK), side * 13, -5, 18)
		end
		out:Add(ball(Shape, 18, 8.5, 6.5, 1, 0xFFFFFF):Minor(), -11, 12.5, 13.5)
		return make.Craft.toon(out, { unit = 40, line = 1.2, strokes = 0, shine = false, shade = 0.24 })
	end,
}
