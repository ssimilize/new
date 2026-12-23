--!native
--[[
	Hood: cloth around the whole head with an opening for the face: pyjama hoods, fur hoods, a helmet of a space suit. Columns
	go around the face, rows from the opening over the head to the middle of the back.

		Hood.make(w, {
			form = fn(a, b, c)       the outside, as a distance, from the middle of the head; seen whole from `from`
			from = { 0, 0, 0.1 }     where the rays start
			open = fn(way) -> degrees      how far from straight ahead the opening reaches; way: 0 = up, 90 = her right, 180 = down
			columns = 28, rows = 7, lining = 0.3 (studs the inside goes back), thick = 0.1, colour, inner
		}) -> Shape (p: 0 at the opening .. 1 behind, q: 0 .. 1 around), rim
		Hood.press(w, { form, from, open, room = 1.18 })      hair under it: within the opening it may stand `room` studs from the
		                    middle of the head, everywhere else it stays under the cloth
		rim(way, out) -> place, direction to the front      a place on the edge of the opening, for teeth, fur, buttons
]]

local Press = require(script.Parent.Press)

local Hood = {}

local rad, sin, cos = math.rad, math.sin, math.cos

function Hood.make(w: any, o: any): (any, any)
	local HEAD = w.M.head
	local from = o.from or { 0, 0, 0.1 }
	local fx, fy, fz = from[1], from[2], from[3]
	local form = o.form
	local columns = if w.far then 12 else o.columns or 28
	local rows = if w.far then 3 else o.rows or 7
	local thick, lining = o.thick or 0.1, o.lining or 0.3
	local function reach(x: number, y: number, z: number): number
		local r = 2.4
		for _ = 1, 40 do
			local d = form(fx + x * r, fy + y * r, fz + z * r)
			if math.abs(d) < 0.002 then
				break
			end
			r = math.max(r - d * 0.8, 0.2)
		end
		return r
	end
	local function ray(way: number, off: number): (number, number, number)
		local a, e = rad(way), rad(off)
		return sin(a) * sin(e), cos(a) * sin(e), -cos(e)
	end
	local shape = w.Shape.new()
	local owner = shape:Part("ball")
	local pp, qq, hh = {}, {}, {}
	local starts, many = {}, 0
	for i = 0, columns do
		local way = 360 * i / columns
		local open = o.open(way)
		local index = 0
		local function put(off: number, less: number, p: number, h: number)
			local x, y, z = ray(way, off)
			local r = reach(x, y, z) - less
			local id = shape:Vertex(HEAD.X + fx + x * r, HEAD.Y + fy + y * r, HEAD.Z + fz + z * r)
			pp[id], qq[id], hh[id] = p, i / columns, h
			index += 1
			if index == 1 then
				starts[i] = id
			end
		end
		-- The inside, the round edge, the outside.
		if not w.far then
			put(open + lining * 40, thick * 1.7, 0, -1)
		end
		put(open + 1, thick * 1.3, 0, -1)
		put(open - 2.5, thick * 0.55, 0, 0)
		for r = 0, rows do
			local t = (r / rows) ^ 1.05
			put(open + 1.5 + (180 - open - 1.5) * t, 0, t, 1)
		end
		many = index
	end
	shape.p, shape.q, shape.h, shape.long = pp, qq, hh, 3
	local colour, inner = o.colour, o.inner or w.Cut.shade(o.colour, 0.72)
	for i = 0, columns - 1 do
		local a, b = starts[i], starts[i + 1]
		for r = 0, many - 2 do
			local tone = if hh[a + r] < -0.5 and r < many - rows - 2 then inner else colour
			if r == many - 2 then
				shape:Triangle(a + r, a + r + 1, b + r, tone, -1, owner) -- the middle of the back
			else
				shape:Quad(a + r, a + r + 1, b + r + 1, b + r, tone, -1, owner)
			end
		end
	end
	shape:Touch()
	local function rim(way: number, out: number?): (Vector3, Vector3)
		local open = o.open(way)
		local x, y, z = ray(way, open - 1)
		local r = reach(x, y, z) - thick * 0.6 + (out or 0)
		return HEAD + Vector3.new(fx + x * r, fy + y * r, fz + z * r), Vector3.new(x, y, z)
	end
	return shape:Outward() or shape, rim
end

function Hood.press(w: any, o: any)
	local from, form, open, room = o.from or { 0, 0, 0.1 }, o.form, o.open, o.room or 1.18
	Press(w, function(a: number, b: number, c: number): number
		local cloth = form(a, b, c) + 0.2
		local x, y, z = a - from[1], b - from[2], c - from[3]
		local far = math.sqrt(x * x + y * y + z * z)
		if far < 0.01 or z > 0.1 then
			return cloth
		end
		local off, way = math.deg(math.acos(math.clamp(-z / far, -1, 1))), math.deg(math.atan2(x, y))
		-- 1 well inside the opening, 0 under the cloth.
		local free = math.clamp((open(way) - 5 - off) / 9, 0, 1)
		if free <= 0 then
			return cloth
		end
		-- The brow has least room; beside the cheeks the locks hang as they like.
		local face = math.sqrt(a * a + b * b + c * c) - room - 0.4 * math.clamp((0.62 - b) / 0.5, 0, 1)
		return cloth + (face - cloth) * free
	end)
end

return Hood
