--!native
--[[
	Form: the shape of a Hill asleep, as one formula. The mesh is made from it (Kit), and feet stand on it (server and client), so nobody
	ever sinks into a Hill. The Hill's own frame: front +z, the ground at 0, studs.

	A form is { domes = { { x, z, across, along, high } }, ridges = { { wide, { x, y, z }, ... } } }: soft domes that melt into each other, and
	ridges with a flat top (a tail, a path) that go from place to place.

		Form.top(form, x, z) -> studs            0 beside it
		Form.feet(form, x, z) -> studs           the same with head, paws and arms: where one stands
		Form.edge(form, angle, x, z) -> studs    how far from x, z it reaches in this direction
		Form.mesh(Shape, form, { x, z, rings, sides, colour(x, y, z) }) -> shape
		Form.place(row) -> CFrame                where its frame lies in the world (y = 0)
]]

type Any = any

local Form = {}

local MELT = 5
local SKIRT = 12 -- so far its foot goes into the ground: no meadow is level
local HOLD = 0.62 -- how full a dome is: 0.5 a ball, 1 a cone

local function ridge(points: { { number } }, wide: number, x: number, z: number): number
	local best, high = math.huge, 0
	for i = 1, #points - 1 do
		local a, b = points[i], points[i + 1]
		local dx, dz = b[1] - a[1], b[3] - a[3]
		local t = math.clamp(((x - a[1]) * dx + (z - a[3]) * dz) / (dx * dx + dz * dz), 0, 1)
		local px, pz = x - a[1] - dx * t, z - a[3] - dz * t
		local d = math.sqrt(px * px + pz * pz)
		if d < best then
			best, high = d, a[2] + (b[2] - a[2]) * t
		end
	end
	-- Flat enough on top to walk on, then round.
	local out = math.clamp((best / wide - 0.35) / 0.65, 0, 1)
	return if best >= wide then 0 else high * (1 - out * out) ^ HOLD
end

local function domes(list: { any }, x: number, z: number): number
	local sum = 0
	for _, d in list do
		local u, v = (x - d[1]) / d[3], (z - d[2]) / d[4]
		local r = u * u + v * v
		if r < 1 then
			sum += (d[5] * (1 - r) ^ HOLD) ^ MELT
		end
	end
	return sum
end

function Form.top(form: Any, x: number, z: number): number
	local sum = domes(form.domes, x, z)
	for _, r in form.ridges or {} do
		local y = ridge(r.points, r.wide, x, z)
		if y > 0 then
			sum += y ^ MELT
		end
	end
	return sum ^ (1 / MELT)
end

function Form.feet(form: Any, x: number, z: number): number
	local y = math.max(Form.top(form, x, z), domes(form.feet or {}, x, z) ^ (1 / MELT))
	for _, arm in form.arms or {} do
		y = math.max(y, ridge(arm.ridge.points, arm.ridge.wide, x, z))
	end
	return y
end

function Form.edge(form: Any, angle: number, x: number, z: number): number
	local c, s = math.cos(angle), math.sin(angle)
	local far = form.reach or 140
	while far > 4 and Form.top(form, x + c * far, z + s * far) <= 0 do
		far -= 2
	end
	return far + 1
end

function Form.mesh(Shape: Any, form: Any, o: Any): Any
	local out = Shape.new()
	local owner = out:Part("ball")
	local TAU = 2 * math.pi
	local rows, tone = {}, {}
	local middle = out:Vertex(o.x, Form.top(form, o.x, o.z), o.z)
	tone[middle] = o.colour(o.x, Form.top(form, o.x, o.z), o.z)
	for ring = 1, o.rings do
		rows[ring] = {}
		-- Closer together towards the foot, where it is steep.
		local share = 1 - (1 - ring / o.rings) ^ 1.45
		for i = 0, o.sides - 1 do
			local a = i / o.sides * TAU
			local far = Form.edge(form, a, o.x, o.z) * share
			local x, z = o.x + math.cos(a) * far, o.z + math.sin(a) * far
			local y = if ring == o.rings then -SKIRT else Form.top(form, x, z)
			local v = out:Vertex(x, y, z)
			rows[ring][i] = v
			tone[v] = o.colour(x, y, z)
		end
	end
	local function paint(from: number)
		for n = from + 1, #out.f do
			out.c[n] = tone[out.f[n]]
		end
	end
	for i = 0, o.sides - 1 do
		local n = (i + 1) % o.sides
		local from = #out.f
		out:Triangle(middle, rows[1][n], rows[1][i], 0xFFFFFF, -1, owner)
		for ring = 2, o.rings do
			out:Quad(rows[ring - 1][i], rows[ring - 1][n], rows[ring][n], rows[ring][i], 0xFFFFFF, -1, owner)
		end
		paint(from)
	end
	out:Outward()
	return out
end

function Form.place(row: Any): CFrame
	return CFrame.new(row.x, 0, row.z) * CFrame.Angles(0, math.rad(row.turn), 0)
end

return Form
