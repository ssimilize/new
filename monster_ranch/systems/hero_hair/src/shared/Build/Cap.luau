--!native
--[[
	Cap: a cap or a beanie in one go: a soft shell on the head, a rolled rim along its edge, and the hair under it.
	All places count from the middle of the head: a to her right, b up, c behind her; turn = degrees around, 0 in front.

		Cap.press(w, form, line, reach = 0.34, more = 0)      hair under the shell goes down (`more` studs deeper, for a form with
		      hollows); what hangs out just below its edge is drawn in
		Cap.shell(w, { form, line, colour, shapes, step = 9, rows = 7, wall = 0.13, name, ink })      as Shell.make and Shell.put
		Cap.roll(w, { form, line, high = 0.17, lift = 0.1, up = 0, colour, shade, light, shapes, name, step = 12, sides = 7 })
		      a round roll along the edge: `high` half its height, `lift` half its thickness, `up` studs above the line
		Cap.out(form, way, from?) -> studs      how far the outside is in a direction
		Cap.side(form, turn, height) -> studs    how far it is from the axis at that height
]]

local Press = require(script.Parent.Press)
local Shell = require(script.Parent.Shell)

local Cap = {}

function Cap.out(form: any, way: Vector3, from: Vector3?): number
	local r, o = 2.8, from or Vector3.zero
	for _ = 1, 40 do
		local d = form(o.X + way.X * r, o.Y + way.Y * r, o.Z + way.Z * r)
		if math.abs(d) < 0.002 then
			break
		end
		r = math.max(r - d * 0.85, 0.2)
	end
	return r
end

function Cap.side(form: any, turn: number, height: number): number
	local s, k = math.sin(math.rad(turn)), math.cos(math.rad(turn))
	local r = 2.8
	for _ = 1, 40 do
		local d = form(s * r, height, -k * r)
		if math.abs(d) < 0.002 then
			break
		end
		r = math.max(r - d * 0.85, 0.2)
	end
	return r
end

function Cap.press(w: any, form: any, line: (number) -> number, reach: number?, more: number?)
	local most, deep = reach or 0.34, 0.1 + (more or 0)
	Press(w, function(a, b, c)
		local free = math.max(line(Shell.turn(a, c)) + 0.06 - b, 0)
		return if free > most then -1 else form(a, b, c) + deep - free * 0.45
	end)
end

function Cap.shell(w: any, o: any): any
	return Shell.put(
		w,
		Shell.make(w, {
			form = o.form,
			line = o.line,
			edge = 0.045,
			thin = 0.85,
			soft = 0.1,
			step = o.step or 9,
			back = o.step or 9,
			rows = o.rows or 7,
			wall = o.wall or 0.13,
		}),
		{
			name = o.name or "cap",
			finish = "matt",
			bind = o.bind,
			colour = o.colour,
			ink = o.ink or 0.034,
			tones = false,
			shapes = o.shapes,
		}
	)
end

function Cap.roll(w: any, o: any): any
	local head = w.M.head
	local high, lift, up = o.high or 0.17, o.lift or 0.1, o.up or 0
	local sides = if w.far then 4 else o.sides or 7
	local count = math.ceil(360 / (if w.far then 30 else o.step or 12))
	local shape = w.Shape.new()
	local owner = shape:Part("ball")
	for i = 0, count - 1 do
		local turn = 360 * i / count
		local a = math.rad(turn)
		local s, k = math.sin(a), math.cos(a)
		local middle = o.line(if turn > 180 then turn - 360 else turn) + up
		for j = 0, sides - 1 do
			local e = 2 * math.pi * j / sides
			local y = middle + high * math.sin(e)
			local r = Cap.side(o.form, turn, y) - 0.03 + lift * (0.6 + math.cos(e))
			shape:Vertex(head.X + s * r, head.Y + y, head.Z - k * r)
		end
	end
	for i = 0, count - 1 do
		local a, b = i * sides + 1, (i + 1) % count * sides + 1
		for j = 0, sides - 1 do
			local n = (j + 1) % sides
			shape:Quad(a + j, a + n, b + n, b + j, o.colour, -1, owner)
		end
	end
	shape:Touch()
	shape = shape:Outward() or shape
	local cut = w.Cut.split
	if o.shade then
		cut(shape, function(_, _, _, nx, ny)
			return (-0.86 * ny + 0.3 * nx - 0.34) * 0.12
		end, o.shade)
	end
	for _, one in o.shapes or {} do
		cut(shape, function(x, y, z, nx, ny, nz)
			return one.field(x - head.X, y - head.Y, z - head.Z, nx, ny, nz)
		end, one.colour)
	end
	return w:Put(shape, {
		name = o.name or "rim",
		bind = "neck",
		home = "neck",
		finish = "matt",
		tones = false,
		line = o.ink or 0.03,
		far = true,
	})
end

return Cap
