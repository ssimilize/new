-- What makes a dog of the hill of Toon Meadows, seen from the ground: his fur in locks, the thighs, the legs he lies on, the flanks that
-- breathe and the nose that smells. All of it follows his skin (shared/Dog.luau); client/Hound moves it. The origin is his middle, (0, 20)
-- of the world, at height 0; the nose has its own.
local Dog = require(script.Parent.Parent.Dog)

local INK, LINE = 0x1B1B2F, 0xA8652F
local EDGE = 0xB9783F -- the drawn edge under a lock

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

type Lock = { t: number, y: number, outer: boolean, long: number, wide: number, lean: number }

-- One lock: a leaf that lies on him with its tip a little off, and a darker one under it, so that it looks drawn.
local function lock(out: any, at: Lock, root: number, tip: number, edge: number?)
	local arc = Dog.RADIUS * Dog.WAY
	local function put(share: number, side: number, off: number): number
		local t = at.t + (at.lean * share * share * at.long + side * at.wide) / arc
		local x, y, z = skin(t, Dog.turn(t, at.y - at.long * share, at.outer), off)
		return out:Vertex(x, y, z)
	end
	local function face(a: number, b: number, c: number, ca: number, cb: number, cc: number)
		if not at.outer then
			b, c, cb, cc = c, b, cc, cb
		end
		local n = #out.c
		out:Triangle(a, b, c, ca, -1, 0)
		out.c[n + 2], out.c[n + 3] = cb, cc
	end
	local a, b = put(0, -0.2, -0.9), put(0, 0.2, -0.9)
	local l, m, r = put(0.5, -0.5, 0.7), put(0.55, 0, 2.6), put(0.5, 0.5, 0.7)
	local p = put(1, 0, 1.6)
	face(a, b, m, root, root, root)
	face(a, m, l, root, root, root)
	face(b, r, m, root, root, root)
	face(l, m, p, root, root, tip)
	face(m, r, p, root, root, tip)
	-- a hair or two drawn on it
	local ha, hb, hc = put(0.62, 0.12, 2.75), put(0.62, 0.16, 2.7), put(0.88, 0.05, 2.1)
	face(ha, hb, hc, LINE, LINE, LINE)
	if edge then
		local wide, long = at.wide, at.long
		at.wide, at.long = wide * 1.24, long * 1.13
		local el, er, ep = put(0.47, -0.5, 0.35), put(0.47, 0.5, 0.35), put(1, 0, 0.9)
		face(el, er, ep, edge, edge, edge)
		at.wide, at.long = wide, long
	end
end

-- A broad curl with a round end, for the hem of his coat; the one beside it lies a little under it, a warm line between them.
local RIM = {
	{ 0, -0.3 },
	{ 0.32, -0.5 },
	{ 0.66, -0.5 },
	{ 0.9, -0.3 },
	{ 1, 0 },
	{ 0.9, 0.3 },
	{ 0.66, 0.5 },
	{ 0.32, 0.5 },
	{ 0, 0.3 },
}
local function curl(out: any, at: Lock, root: number, tip: number, line: number)
	local arc = Dog.RADIUS * Dog.WAY
	for layer = 1, 2 do
		local more = if layer == 1 then 1.1 else 1
		local function put(share: number, side: number, off: number): number
			local t = at.t + (at.lean * share * share * at.long + side * at.wide * more) / arc
			local x, y, z =
				skin(t, Dog.turn(t, at.y - at.long * share * (1 + (more - 1) * 0.6), at.outer), off)
			return out:Vertex(x, y, z)
		end
		local middle = put(0.55, 0, if layer == 1 then 0.8 else 3)
		local last
		for n, rim in RIM do
			local point =
				put(rim[1], rim[2], if n == 1 or n == #RIM then -0.9 elseif layer == 1 then 0.25 else 0.8)
			if last then
				local b, c = last, point
				local cb, cc = RIM[n - 1][1], rim[1]
				if at.outer then
					b, c, cb, cc = c, b, cc, cb
				end
				local k = #out.c
				out:Triangle(middle, b, c, line, -1, 0)
				if layer == 2 then
					local mix = out.Colour.mix
					out.c[k + 1], out.c[k + 2], out.c[k + 3] =
						mix(root, tip, 0.6), mix(root, tip, cb), mix(root, tip, cc)
				end
			end
			last = point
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

-- The hem of his coat: cream down into the grass, honey over it, and tufts of three here and there on his flank.
local function fur(from: number, till: number): any
	return {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local out = Shape.new()
			for _, outer in { true, false } do
				local arc = (Dog.RADIUS + (if outer then 46 else -46)) * Dog.WAY
				local stretch = Dog.RADIUS * Dog.WAY / arc -- one stud on him is so much of the middle line
				local floor = if outer then 4 else -1
				for row = 1, 2 do
					local step = (if row == 1 then 20 else 11) / arc
					for i = math.ceil(from / step), math.floor(till / step) do
						local t = (i + 0.5 * (row - 1)) * step
						if t > 0.05 and t < 0.985 then
							local n = noise(i, row + (if outer then 0 else 5))
							local dark = row == 2 and brown(t, 26, outer)
							local at = {
								t = t,
								y = if row == 1 then 25 + 2 * n else 34 + 4 * n,
								outer = outer,
								long = 0,
								wide = (if row == 1 then 24 else 14.5) * (1 + 0.16 * n) * stretch,
								lean = if row == 1 then 0.3 + 0.15 * n else 0.34 + 0.3 * n,
							}
							at.long = at.y - (if row == 1 then floor + 2 * n else 13.5 + 4 * n)
							if row == 1 then
								curl(out, at, 0xFFC876, 0xFFE3A8, 0xDD9C50)
							else
								lock(
									out,
									at,
									if dark then Dog.CARAMEL else 0xFFCF7D,
									if dark then 0xDE9C5A else 0xFFE1A0,
									EDGE
								)
							end
						end
					end
				end
			end
			return { make.Craft.piece(out:Calm(0.75), "SmoothPlastic") }
		end,
	}
end

-- Tufts of three on a flank: where somebody would draw them.
local function tufts(out: any, list: { { number } }, outer: boolean)
	for _, at in list do
		for k = -1, 1 do
			local t = at[1] + k * 0.0085
			local y = at[2] + (if k == 0 then 1.5 else 0)
			local dark = brown(t, y - 4, outer)
			lock(out, {
				t = t,
				y = y,
				outer = outer,
				long = if k == 0 then 13 else 9.5,
				wide = 7.5,
				lean = 0.35 + k * 0.12,
			}, if dark then Dog.CARAMEL else 0xFFD283, if dark then 0xE0A05E else 0xFFE6AC, LINE)
		end
	end
end

local OUTER = { { 0.345, 45 }, { 0.41, 39 }, { 0.44, 48 }, { 0.505, 42 }, { 0.6, 47 } }
local INNER = { { 0.35, 40 }, { 0.425, 46 }, { 0.5, 38 }, { 0.545, 47 }, { 0.61, 40 } }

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
			tufts(locks, if outer then OUTER else INNER, outer)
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
			shape:Add(locks:Calm(0.55))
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
			tufts(out, { { 0.115, 24 }, { 0.93, 22 } }, true)
			tufts(out, { { 0.12, 24 }, { 0.925, 22 } }, false)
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
