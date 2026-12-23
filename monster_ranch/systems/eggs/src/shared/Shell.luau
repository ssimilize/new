--[[
	Shell: what all eggs have in common, for the recipes in Kit/. No recipe itself.

	Every egg is 4 studs tall, its middle is the pivot, its face looks to +z. So cracks, coats, the eye behind a hole and
	the bands of the odds fit all nine of them, whatever they are made of.

		Shell.body(Shape, { sides, colour, wide, tall, wave, shift })     the plain egg
		Shell.ring(count, radius, y?) -> points                           a level circle, for tubes
		Shell.at(angle, y) -> radius, nx, ny                              the skin there; angle 90 degrees is the face
		Shell.ribbon(into, path, width, { colour, lift })                 a flat band on the skin; path = { { angle, y } }
		Shell.edge(angle) -> y                                            where the shell breaks
		Shell.halves(world, build) -> { recipe }                          <world>/egg, <world>/egg_top, <world>/egg_cup,
		                                                                  and the print of a paw, <world>/egg_paw
			build(make) -> pieces                                         the whole egg, dressed
]]

type Any = any

local Paws = require(script.Parent.Paws)

local Shell = {}

Shell.TALL = 4
Shell.WIDE = 1.5

local PROFILE = {
	{ 0, -2 },
	{ 0.86, -1.8 },
	{ 1.36, -1.12 },
	{ 1.5, -0.3 },
	{ 1.36, 0.6 },
	{ 1, 1.36 },
	{ 0.52, 1.83 },
	{ 0, 2 },
}

function Shell.body(Shape: Any, options: Any?): Any
	local o: Any = options or {}
	local wide, tall = o.wide or 1, o.tall or 1
	local line = {}
	for index, point in PROFILE do
		line[index] = { point[1] * wide, point[2] * tall }
	end
	return Shape.lathe(line, {
		sides = o.sides or 16,
		smooth = o.smooth or 2,
		colour = o.colour,
		wave = o.wave,
		shift = o.shift,
	})
end

function Shell.ring(count: number, radius: number, y: number?): { { number } }
	local points = {}
	for index = 1, count do
		local a = index / count * 2 * math.pi
		points[index] = { math.cos(a) * radius, y or 0, math.sin(a) * radius }
	end
	return points
end

-- The outline in fine steps, softened like the lathe does it.
local outline: { { number } } = {}
for index = 1, #PROFILE - 1 do
	local a, b = PROFILE[math.max(index - 1, 1)], PROFILE[index]
	local c, d = PROFILE[index + 1], PROFILE[math.min(index + 2, #PROFILE)]
	for step = 0, 5 do
		local t = step / 6
		local point = {}
		for axis = 1, 2 do
			point[axis] = b[axis]
				+ (c[axis] - a[axis]) / 2 * t
				+ (a[axis] - 2.5 * b[axis] + 2 * c[axis] - d[axis] / 2) * t * t
				+ ((d[axis] - a[axis]) / 2 + 1.5 * (b[axis] - c[axis])) * t * t * t
		end
		table.insert(outline, point)
	end
end
table.insert(outline, { 0, 2 })

function Shell.at(y: number): (number, number, number)
	y = math.clamp(y, -1.99, 1.99)
	for index = 2, #outline do
		local a, b = outline[index - 1], outline[index]
		if y <= b[2] then
			local t = (y - a[2]) / math.max(b[2] - a[2], 1e-6)
			local dr, dy = b[1] - a[1], b[2] - a[2]
			local long = math.sqrt(dr * dr + dy * dy)
			return math.max(a[1] + dr * t, 0.02), dy / long, -dr / long
		end
	end
	return 0.02, 0, 1
end

-- width: a number, or a function of the share of the way.
function Shell.ribbon(into: Any, path: { { number } }, width: any, options: Any)
	local lift, colour = options.lift or 0.05, options.colour
	local left, right = {}, {}
	local count = #path
	for index, point in path do
		local before, after = path[math.max(index - 1, 1)], path[math.min(index + 1, count)]
		local r, out, up = Shell.at(point[2])
		local da, dy = (after[1] - before[1]) * r, after[2] - before[2]
		local long = math.max(math.sqrt(da * da + dy * dy), 1e-6)
		local half = (
			if type(width) == "function" then width((index - 1) / math.max(count - 1, 1)) else width
		) / 2
		for side = -1, 1, 2 do
			local a = point[1] - side * dy / long * half / math.max(r, 0.25)
			local y = point[2] + side * da / long * half
			local radius = Shell.at(y) + out * lift
			local id = into:Vertex(math.cos(a) * radius, y + up * lift, math.sin(a) * radius)
			if side < 0 then
				left[index] = id
			else
				right[index] = id
			end
		end
	end
	for index = 1, count - 1 do
		local own = if type(colour) == "function" then colour((index - 0.5) / (count - 1)) else colour
		into:Quad(left[index], right[index], right[index + 1], left[index + 1], own, -1, 0)
	end
end

-- Where the shell breaks: a zigzag around the egg, no two teeth alike. Above 0 is the lid.
local TEETH = { 0.3, -0.18, 0.2, -0.3, 0.34, -0.12, 0.16, -0.26, 0.26, -0.2 }
function Shell.edge(angle: number): number
	local place = (angle / (2 * math.pi) + 1) % 1 * #TEETH
	local low = math.floor(place)
	local a, b = TEETH[low % #TEETH + 1], TEETH[(low + 1) % #TEETH + 1]
	return 0.22 + a + (b - a) * (place - low)
end
local function edge(x: number, y: number, z: number): number
	return y - Shell.edge(math.atan2(z, x))
end

-- Keeps only what lies on one side of the break.
local function cut(Shape: Any, shape: Any, lid: boolean): Any
	shape:Split(edge)
	local out = Shape.new()
	local x, y, z = shape.x, shape.y, shape.z
	local known: { [number]: number } = {}
	if shape.u then
		out.u, out.v, out.w = {}, {}, {}
	end
	local function vertex(n: number): number
		local index = known[n]
		if not index then
			index = out:Vertex(x[n], y[n], z[n])
			known[n] = index
			if shape.u then
				out.u[index], out.v[index], out.w[index] = shape.u[n], shape.v[n], shape.w[n]
			end
		end
		return index
	end
	local f = shape.f
	for t = 1, #f // 3 do
		local a, b, c = f[t * 3 - 2], f[t * 3 - 1], f[t * 3]
		local middle = edge((x[a] + x[b] + x[c]) / 3, (y[a] + y[b] + y[c]) / 3, (z[a] + z[b] + z[c]) / 3)
		if (middle > 0) == lid then
			out:Triangle(vertex(a), vertex(b), vertex(c), 0, shape.k[t], math.min(shape.o[t], 0))
			local n = #out.f
			out.c[n - 2], out.c[n - 1], out.c[n] = shape.c[t * 3 - 2], shape.c[t * 3 - 1], shape.c[t * 3]
			out.g[n // 3] = shape.g[t]
		end
	end
	return out:Touch()
end

local function half(build: Any, lid: boolean, look: Any)
	return function(make: Any): Any
		local Shape = make.Shape
		local pieces = build(make)
		for index = #pieces, 1, -1 do
			pieces[index].shape = cut(Shape, pieces[index].shape, lid)
			if #pieces[index].shape.f == 0 then
				table.remove(pieces, index)
			end
		end
		-- Its inside, and the thick edge of the break.
		local plain = Shell.body(Shape, { sides = 14, smooth = 1, colour = look.inside })
		local lining = plain:Clone():Inflate(-0.07)
		lining = cut(Shape, lining, lid):Flip()
		lining:Shade({ top = 0, bottom = 0, hollow = 0.3, contact = 0, fall = 0 })
		local points = {}
		for _, loop in plain:Trace(edge) do
			for index, at in Shape.along(loop, 0.34) do
				points[index] = { at[1] * 0.985, at[2], at[3] * 0.985 }
			end
		end
		lining:Add(Shape.tube(points, 0.085, { closed = true, sides = 4, smooth = 1, colour = look.edge }))
		-- The plain version is a bowl: one part, a ball.
		return make.Craft.pieces(
			pieces,
			{ make.Craft.piece(lining:Plain("ball"), look.material or "SmoothPlastic") }
		)
	end
end

function Shell.halves(world: string, look: Any, build: Any): { [string]: Any }
	local kit: { [string]: Any } = {
		[world .. "/egg"] = build,
		[world .. "/egg_top"] = half(build, true, look),
		[world .. "/egg_cup"] = half(build, false, look),
	}
	if Paws.has(world) then
		kit[world .. "/egg_paw"] = Paws.recipe(world)
	end
	return kit
end

return Shell
