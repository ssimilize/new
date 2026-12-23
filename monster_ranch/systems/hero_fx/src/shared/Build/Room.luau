--!native
--[[
	Room: the painted place an awakening happens in: a dome one sees only from inside, with a floor. It covers the world, so
	that the picture is the same in every world, by day and by night. One mesh; every camera stands inside.

		Toon.thing(kit, "surge.dark", function(w, c)
			local room = Room.new(w, { far = 13 })
			room:Wall({ { degrees up, colour }, ... })          from the horizon to the top; two rows at one height = a hard edge
			room:Floor({ { studs from the middle, colour }, ... })
			room:Ray(turn, wide, tall, colour, end colour, depth?)      a blade of light that stands on the horizon
			room:Beam(from, to, wide, wider, colour, end colour, depth?)      a ray in pieces, from { turn, up } to { turn,
			                                                    up }: use it when anything is drawn behind or before it
			room:Draw(path, turn, up, colour, depth?)           a flat drawing on the wall, one unit = one stud; turn 0 = before
			                                                    her, 90 = her right, 180 = behind her
			return room.shape
		end, Room.PLAIN)
]]

local Toon = require(script.Parent.Toon)

type Any = any
local V3 = Vector3.new
local sin, cos, rad = math.sin, math.cos, math.rad

local Room = {}
Room.__index = Room
Room.PLAIN = { line = 0, tones = false }

function Room.new(w: Any, options: Any?): Any
	local shape = w.Shape.new()
	return setmetatable({
		shape = shape,
		owner = shape:Part("ball"),
		far = options and options.far or 13,
		sides = options and options.sides or 32,
		up = 0.03,
		mix = w.Colour.mix,
	}, Room)
end

local function on(turn: number, up: number, far: number): Vector3
	local a, e = rad(turn), rad(up)
	return V3(sin(a) * cos(e), sin(e), -cos(a) * cos(e)) * far
end

-- Seen from the middle of the room, whichever way round the corners come.
function Room:_face(
	p: Vector3,
	q: Vector3,
	o: Vector3,
	one: number,
	two: number,
	three: number,
	eye: Vector3?
)
	local shape, n = self.shape, #self.shape.c
	local from = eye or V3(0, 2, 0)
	if (q - p):Cross(o - p):Dot(from - p) < 0 then
		q, o, two, three = o, q, three, two
	end
	local a, b, d = shape:Vertex(p.X, p.Y, p.Z), shape:Vertex(q.X, q.Y, q.Z), shape:Vertex(o.X, o.Y, o.Z)
	shape:Triangle(a, b, d, one, -1, self.owner)
	shape.c[n + 1], shape.c[n + 2], shape.c[n + 3] = one, two, three
end

function Room:Wall(rows: { Any }): Any
	for i = 0, self.sides - 1 do
		local a, b = i * 360 / self.sides, (i + 1) * 360 / self.sides
		for k = 1, #rows - 1 do
			local low, high = rows[k], rows[k + 1]
			if high[1] - low[1] < 0.01 then
				continue
			end
			local p, q = on(a, low[1], self.far), on(b, low[1], self.far)
			local o, u = on(b, high[1], self.far), on(a, high[1], self.far)
			self:_face(p, q, o, low[2], low[2], high[2])
			if high[1] < 89.9 then
				self:_face(p, o, u, low[2], high[2], high[2])
			end
		end
	end
	return self
end

function Room:Floor(rows: { Any }): Any
	local lift = V3(0, self.up, 0)
	for i = 0, self.sides - 1 do
		local a, b = i * 360 / self.sides, (i + 1) * 360 / self.sides
		for k = 1, #rows - 1 do
			local low, high = rows[k], rows[k + 1]
			if high[1] - low[1] < 0.001 then
				continue
			end
			local p, q = on(a, 0, low[1]) + lift, on(b, 0, low[1]) + lift
			local o, u = on(b, 0, high[1]) + lift, on(a, 0, high[1]) + lift
			self:_face(p, o, u, low[2], high[2], high[2], V3(0, 9, 0))
			if low[1] > 0.001 then
				self:_face(p, q, o, low[2], low[2], high[2], V3(0, 9, 0))
			end
		end
	end
	return self
end

function Room:Ray(turn: number, wide: number, tall: number, colour: number, over: number, depth: number?): Any
	local far = self.far - (depth or 0.25)
	self:_face(
		on(turn - wide, 0.5, far),
		on(turn + wide, 0.5, far),
		on(turn, tall, far),
		colour,
		colour,
		over
	)
	return self
end

-- A ray that follows the wall, in pieces: from = { turn, up }, to = { turn, up }, how wide it is at both ends (degrees).
function Room:Beam(
	from: { number },
	to: { number },
	wide: number,
	wider: number,
	colour: number,
	over: number,
	depth: number?
): Any
	local far = self.far - (depth or 0.25)
	local many = math.ceil(math.max(math.abs(to[1] - from[1]), math.abs(to[2] - from[2])) / 7)
	local dx, dy = to[1] - from[1], to[2] - from[2]
	local long = math.max(math.sqrt(dx * dx + dy * dy), 0.01)
	local nx, ny = -dy / long, dx / long
	local mix = self.mix
	local function edge(s: number): (Vector3, Vector3, number)
		local x, y, half = from[1] + dx * s, from[2] + dy * s, (wide + (wider - wide) * s) / 2
		return on(x + nx * half, y + ny * half, far),
			on(x - nx * half, y - ny * half, far),
			mix(colour, over, s)
	end
	local a, b, one = edge(0)
	for i = 1, many do
		local c, d, two = edge(i / many)
		self:_face(a, b, c, one, one, two)
		self:_face(b, d, c, one, two, two)
		a, b, one = c, d, two
	end
	return self
end

function Room:Draw(path: { number }, turn: number, up: number, colour: any, depth: number?): Any
	local middle = on(turn, up, self.far - (depth or 0.4))
	local out = middle.Unit
	local side = out:Cross(Vector3.yAxis).Unit
	local tall = side:Cross(out)
	local list = Toon.ears(path)
	local function at(i: number): (Vector3, number)
		local u, v = path[i * 2 - 1], path[i * 2]
		return middle + side * u + tall * v, if type(colour) == "function" then colour(u, v) else colour
	end
	for i = 1, #list, 3 do
		local p, one = at(list[i])
		local q, two = at(list[i + 1])
		local o, three = at(list[i + 2])
		self:_face(p, q, o, one, two, three)
	end
	return self
end

return Room
