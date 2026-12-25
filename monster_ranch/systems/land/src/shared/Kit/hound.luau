-- What makes a dog of the hill of Toon Meadows, seen from the ground: his fur in locks, the thighs, the legs he lies on, the flanks that
-- breathe and the nose that smells. All of it follows his skin (shared/Dog.luau); client/Hound moves it. The origin is his middle, (0, 20)
-- of the world, at height 0; the nose has its own.
local Dog = require(script.Parent.Parent.Dog)
local Lock = require(script.Parent.Parent.Lock)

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

-- A lock on his skin, hanging down it: the middle of its root at t, `y` high; `wide` in studs along the middle of him (Lock.curl).
local function hang(
	t: number,
	y: number,
	outer: boolean,
	long: number,
	wide: number,
	lean: number,
	more: any?
): any
	local arc = Dog.RADIUS * Dog.WAY
	local at = {
		long = long,
		wide = wide,
		put = function(share: number, side: number, off: number): (number, number, number)
			local here = t + (lean * share * share * long + side * wide) / arc
			return skin(here, Dog.turn(here, y - long * share, outer), off)
		end,
	}
	for key, value in more or {} do
		at[key] = value
	end
	return at
end

local CREAMY = { 0xFFC36E, 0xFFE9BE, 0xA8662F, 0xD3904A }
local HONEY = { 0xFFCB78, 0xFFE2A6, 0xA8662F, 0xD3904A }
local BROWN = { Dog.CARAMEL, 0xE6A562, 0x86491F, 0x97562A }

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
	local y = if row == 1 then 27 + 1.5 * n else 44 + 2 * n
	local long = y - (if row == 1 then (if outer then 7 else 3) + n else 18 + 2.4 * n)
	local wide = (if row == 1 then 34 else 32) * (1 + 0.12 * n) * stretch
	local lean = 0.2 + 0.14 * noise(i + 0.5, row)
	if row == 1 then
		Lock.under(out, hang(t + step / 2, y, outer, long, wide, 0), 0xDE9A50)
		Lock.curl(out, hang(t, y, outer, long, wide, lean), CREAMY)
	else
		Lock.curl(
			out,
			hang(t, y, outer, long, wide, lean, { lift = 2.4 }),
			if brown(t, 30, outer) then BROWN else HONEY
		)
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
			local pieces = make.Craft.toon(
				out,
				{ unit = 70, line = 0.01, strokes = 0, shine = false, shade = 0.24, treads = 0.6 }
			)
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

-- Locks that hang over the side of a leg which one sees, from its upper edge down; way = 1: away from his middle.
local function feathers(
	out: any,
	chain: { { number } },
	way: number,
	from: number,
	till: number,
	colours: { number }
)
	local steps, far = { 0 }, 0
	for n = 2, #chain do
		local a, b = chain[n - 1], chain[n]
		far += math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2 + (b[3] - a[3]) ^ 2)
		steps[n] = far
	end
	local function at(s: number): (number, number, number, number, number, number)
		local n = 2
		while n < #chain and s > steps[n] do
			n += 1
		end
		local a, b = chain[n - 1], chain[n]
		local k = (s - steps[n - 1]) / (steps[n] - steps[n - 1])
		local dx, dz = b[1] - a[1], b[3] - a[3]
		local long = math.sqrt(dx * dx + dz * dz)
		local x, z = a[1] + dx * k - Dog.X, a[3] + dz * k - Dog.Z
		local nx, nz = dz / long, -dx / long
		local side = if nx * x + nz * z > 0 then way else -way
		return x, a[2] + (b[2] - a[2]) * k, z, nx * side, nz * side, a[4] + (b[4] - a[4]) * k
	end
	local many = math.max(1, math.floor(far * (till - from) / 22 + 0.5))
	for i = 1, many do
		local v = noise(i, far)
		local s0 = far * (from + (till - from) * (i - 0.5) / many)
		local long, wide = 25 + 2.5 * v, 27 * (1 + 0.14 * v)
		Lock.curl(out, {
			long = long,
			wide = wide,
			fat = 0.6,
			put = function(share: number, side: number, off: number): (number, number, number)
				local x, y, z, nx, nz, r = at(s0 + side * wide + 0.25 * share * share * long)
				local a = math.rad(82) - share * long / r
				r += 1.4 * math.min(1, share * 5) -- the tube has flat sides
				return x + nx * math.cos(a) * (r + off),
					y + math.sin(a) * (r + off),
					z + nz * math.cos(a) * (r + off)
			end,
		}, colours)
	end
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
	-- What is under him, for whoever sees him stand: his belly and one more row of locks, cream, around its edges. While he sleeps all of
	-- it is in the ground.
	["toon/hound_belly"] = {
		landmark = true,
		-- One dog, twelve minutes a week, and seen from below: his locks are cut more coarsely than those of his back.
		make = function(make)
			local Shape = make.Shape
			local out, locks = Dog.belly(Shape, 60, 6), Shape.new()
			for _, outer in { true, false } do
				local arc = (Dog.RADIUS + (if outer then 46 else -46)) * Dog.WAY
				local step = 1.25 * STEP / arc
				for i = math.ceil(0.03 / step), math.floor(0.985 / step) do
					local n = noise(i + 0.3, if outer then 11 else 13)
					local t = (i + 0.5) * step -- between those of the row above
					Lock.curl(
						locks,
						hang(
							t,
							12 + n,
							outer,
							26 + 3 * n,
							43 * (1 + 0.1 * n) * Dog.RADIUS * Dog.WAY / arc,
							0.18 + 0.1 * n,
							{ cut = { 6, 3 }, plain = not outer }
						),
						CREAMY
					)
				end
			end
			out:Add(locks:Soft(62):Calm(0.75))
			return { make.Craft.piece(out, "SmoothPlastic") }
		end,
	},
	-- Shoulders and thighs: round shapes on his skin with a line around them. They stay when he stands.
	["toon/hound_thighs"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local out, locks = Shape.new(), Shape.new()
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
				local turn, lean = -math.deg(a), if outer then 9 else -9
				out:Add(ball(Shape, 24, at[5], at[4], 3, Dog.HONEY):Turn(0, turn, lean), x, h, z)
				-- a row of locks around its lower half
				local own, side = Shape.new(), if outer then 1 else -1
				for i = -1, 1 do
					local from = Vector3.new(side, 0.32 - 0.12 * math.abs(i), 0.62 * i)
					local far = Lock.ball(
						Vector3.zero,
						Vector3.new(12, at[5] / 2, at[4] / 2),
						from,
						at[5] * (if i == 0 then 0.52 else 0.44),
						at[4] * 0.44,
						{ fat = 0.8, lift = 1 }
					)
					Lock.curl(own, far, if Dog.brown(x, h - 6, z) > 0 then BROWN else CREAMY)
				end
				locks:Add(own:Turn(0, turn, lean), x, h, z)
			end
			out:Paint(function(_, y)
				return Shape.Colour.mix(Dog.HONEY, Dog.WHEAT, math.clamp((y - 10) / 40, 0, 1))
			end)
			out:Split(Dog.brown, Dog.CARAMEL)
			out:Add(locks:Soft(62):Calm(0.7))
			return make.Craft.toon(
				out,
				{ unit = 50, line = 1, strokes = 0, shine = false, shade = 0.24, treads = 0.6 }
			)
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
			local locks = Shape.new()
			feathers(locks, Dog.LIMBS[1], 1, 0.02, 0.98, CREAMY)
			feathers(locks, Dog.LIMBS[2], 1, 0, 0.9, CREAMY)
			feathers(locks, Dog.LIMBS[3], -1, 0, 0.9, CREAMY)
			out:Add(locks:Soft(62):Calm(0.7))
			return make.Craft.toon(
				out,
				{ unit = 40, line = 1, strokes = 0, shine = false, shade = 0.24, treads = 0.6 }
			)
		end,
	},
	-- A paw, 120 long towards +z, sole at 0: three locks fall over it, four pink pads are under it, and the heel shows a bit of the large one.
	["toon/hound_paw"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local out = ball(Shape, 79, 53, 112, 3, 0xF8CC7C):Move(0, 24, 0)
			for i = -1, 1 do
				out:Add(ball(Shape, 35, 38, 42, 2, Dog.CREAM), i * 24, 18, 47 - math.abs(i) * 7)
			end
			out:Flat(0)
			out:Add(ball(Shape, 46, 22, 26, 2, 0xFF8FA3), 0, 11, -48)
			local locks = Shape.new()
			for _, i in { -1, 1, 0 } do
				Lock.curl(
					locks,
					Lock.ball(
						Vector3.new(0, 24, 0),
						Vector3.new(39.5, 26.5, 56),
						Vector3.new(0.62 * i, 0.8, -0.62 + 0.12 * math.abs(i)),
						if i == 0 then 52 else 46,
						if i == 0 then 36 else 33,
						{ to = Vector3.new(0.25 * i, 0, 1), fat = 1.1, lift = if i == 0 then 2.5 else 0 }
					),
					CREAMY
				)
			end
			out:Add(locks:Soft(62):Calm(0.7))
			local pads = ball(Shape, 40, 5, 36, 1, 0xFF8FA3):Move(0, 0, -14)
			for i = -1, 1 do
				pads:Add(ball(Shape, 17, 5, 20, 1, 0xFF8FA3), i * 23, 0, 38 - math.abs(i) * 7)
			end
			out:Add(pads:Minor())
			return make.Craft.toon(
				out,
				{ unit = 60, line = 1.5, strokes = 0, shine = false, shade = 0.24, treads = 0.6 }
			)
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
		return make.Craft.toon(
			out,
			{ unit = 40, line = 1.2, strokes = 0, shine = false, shade = 0.24, treads = 0.6 }
		)
	end,
}
