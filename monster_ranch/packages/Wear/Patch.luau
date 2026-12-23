--!native
--!optimize 2
--[[
	Patch: flat things that lie on a piece: emblems, buttons, pockets, buckles (`on`) and piping, stripes, straps, laces,
	seams (`strip`). They follow the form (a Field) exactly and stand a little out of it, so they get their own ink.

		Patch.on(field, { at = Vector3, way = Vector3, up? = Vector3, outline = { u, v, ... }, lift = 0.035, dome = 0,
		                  colour, rings = 1 }) -> Shape
			at: a point in front of the surface, way: from there to it; the outline is a closed path in studs around it, drawn
			as one looks along `way` (u to the right, v up), counter-clockwise or not. flat = true: it does not bend
			around the form (a brooch on something thin); what misses the form does so anyway
		Patch.strip(field, { path = { Vector3 }, wide = 0.08 or { ... }, lift = 0.025, colour, steps = 10, closed? }) -> Shape
			the points are pulled onto the surface; wide may shrink to 0 at the ends
		Patch.star(r, inner, points, turn) -> outline      Patch.oval(ru, rv, count) -> outline     Patch.box(hu, hv, round) -> outline
		Patch.onto(field, point) -> Vector3, normal        the nearest place on the surface
]]

local Lock = require(script.Parent.Lock)
local Shape = require(script.Parent.Parent.Shape)

type Any = any
type Field = (number, number, number) -> number

local Patch = {}

local V3 = Vector3.new

local function lean(field: Field, p: Vector3): Vector3
	local e = 0.02
	local x, y, z = p.X, p.Y, p.Z
	local n = V3(
		field(x + e, y, z) - field(x - e, y, z),
		field(x, y + e, z) - field(x, y - e, z),
		field(x, y, z + e) - field(x, y, z - e)
	)
	return if n.Magnitude > 1e-9 then n.Unit else Vector3.yAxis
end
Patch.lean = lean

function Patch.onto(field: Field, p: Vector3): (Vector3, Vector3)
	for _ = 1, 8 do
		local far = field(p.X, p.Y, p.Z)
		if math.abs(far) < 1e-3 then
			break
		end
		p -= lean(field, p) * far * 0.9
	end
	return p, lean(field, p)
end

-- Straight along a direction until the surface comes.
local function shoot(field: Field, p: Vector3, way: Vector3): Vector3?
	local start = p
	for _ = 1, 32 do
		local far = field(p.X, p.Y, p.Z)
		if math.abs(far) < 1e-3 then
			return p
		end
		p += way * far * 0.8
		if (p - start).Magnitude > 3 then
			return nil
		end
	end
	return if math.abs(field(p.X, p.Y, p.Z)) < 0.02 then p else nil
end

function Patch.star(r: number, inner: number, points: number?, turn: number?): { number }
	local out, many = {}, (points or 5) * 2
	for i = 0, many - 1 do
		local a = i / many * 2 * math.pi + math.pi / 2 + math.rad(turn or 0)
		local far = if i % 2 == 0 then r else r * inner
		table.insert(out, math.cos(a) * far)
		table.insert(out, math.sin(a) * far)
	end
	return out
end

function Patch.oval(ru: number, rv: number, count: number?): { number }
	local out, many = {}, count or 12
	for i = 0, many - 1 do
		local a = i / many * 2 * math.pi
		table.insert(out, math.cos(a) * ru)
		table.insert(out, math.sin(a) * rv)
	end
	return out
end

function Patch.box(hu: number, hv: number, round: number?): { number }
	local out, r = {}, round or 0
	for k, corner in { { 1, 1 }, { -1, 1 }, { -1, -1 }, { 1, -1 } } do
		local many = if r > 0 then 2 else 0
		for i = 0, many do
			local a = math.rad((k - 1) * 90 + (if many > 0 then 90 * i / many else 45))
			table.insert(out, corner[1] * (hu - r) + math.cos(a) * r)
			table.insert(out, corner[2] * (hv - r) + math.sin(a) * r)
		end
	end
	return out
end

function Patch.on(field: Field, options: Any): Any
	local at, way = options.at, options.way.Unit
	local up = options.up or Vector3.yAxis
	local right = way:Cross(up).Unit
	up = right:Cross(way)
	local outline = options.outline
	local lift, dome = options.lift or 0.035, options.dome or 0
	local colour, side = options.colour or 0xFFFFFF, options.side or options.colour or 0xFFFFFF
	local n = #outline // 2
	-- Is it drawn to the left or to the right?
	local area = 0
	for i = 1, n do
		local j = i % n + 1
		area += outline[i * 2 - 1] * outline[j * 2] - outline[j * 2 - 1] * outline[i * 2]
	end
	local middle = shoot(field, at, way) or (Patch.onto(field, at))
	local shape = Shape.new()
	local owner = shape:Part("star")
	local crisp = math.cos(math.rad(35))
	local rings = options.rings or 1
	local rows = {}
	local function put(share: number, out: number): number
		local base = 0
		for k = 1, n do
			local i = if area > 0 then k else n - k + 1
			local u, v = outline[i * 2 - 1] * share, outline[i * 2] * share
			local free = at + right * u + up * v
			local p = if options.flat then nil else shoot(field, free, way)
			local normal = -way
			if p and (p - middle):Dot(way) < 0.3 then
				normal = lean(field, p)
			else
				p = free + way * (middle - at):Dot(way)
			end
			local place = p + normal * out
			local index = shape:Vertex(place.X, place.Y, place.Z)
			if k == 1 then
				base = index
			end
		end
		return base
	end
	-- The foot dives a little under the surface, the edge is bevelled.
	rows[1] = put(1, -0.02)
	rows[2] = put(1, lift * 0.55)
	rows[3] = put(options.bevel or 0.9, lift)
	for i = 1, rings - 1 do
		local share = (options.bevel or 0.9) * (1 - i / rings)
		rows[3 + i] = put(share, lift + dome * (1 - (1 - i / rings) ^ 2))
	end
	middle += (if options.flat then -way else lean(field, middle)) * (lift + dome)
	local centre = shape:Vertex(middle.X, middle.Y, middle.Z)
	for r = 1, #rows - 1 do
		for i = 0, n - 1 do
			local j = (i + 1) % n
			local tone = if r <= 2 then side else colour
			-- Seen from outside: the outline runs counter-clockwise as one looks along `way`.
			shape:Quad(rows[r] + i, rows[r] + j, rows[r + 1] + j, rows[r + 1] + i, tone, crisp, owner)
		end
	end
	for i = 0, n - 1 do
		shape:Triangle(rows[#rows] + i, rows[#rows] + (i + 1) % n, centre, colour, crisp, owner)
	end
	shape:Touch()
	return shape
end

local function pick(list: any, t: number): number
	if type(list) == "number" then
		return list
	end
	local at = t * (#list - 1) + 1
	local i = math.min(math.floor(at), #list - 1)
	return list[i] + (list[i + 1] - list[i]) * (at - i)
end

function Patch.strip(field: Field, options: Any): Any
	local steps = options.steps or 10
	local path = Lock.along(Lock.soft(options.path, 6), steps + 1)
	local lift, colour = options.lift or 0.025, options.colour or 0xFFFFFF
	local shape = Shape.new()
	local owner = shape:Part("tube")
	local crisp = math.cos(math.rad(50))
	local closed = options.closed
	local places, normals = {}, {}
	for i, p in path do
		places[i], normals[i] = Patch.onto(field, p)
	end
	local first = {}
	for i = 1, steps + 1 do
		local before = if i > 1 then places[i - 1] elseif closed then places[steps] else places[1]
		local after = if i <= steps then places[i + 1] elseif closed then places[2] else places[steps + 1]
		local along = after - before
		local side = along:Cross(normals[i])
		side = if side.Magnitude > 1e-6 then side.Unit else V3(1, 0, 0)
		local half = pick(options.wide or 0.08, (i - 1) / steps) / 2
		for k, s in { { -1, -0.02 }, { -0.75, 1 }, { 0.75, 1 }, { 1, -0.02 } } do
			local p = places[i] + side * half * s[1]
			local on, normal = Patch.onto(field, p)
			on += normal * (if s[2] < 0 then -0.015 else lift * math.min(1, half * 40))
			local index = shape:Vertex(on.X, on.Y, on.Z)
			if k == 1 then
				first[i] = index
			end
		end
	end
	for i = 1, steps do
		local a, b = first[i], first[i + 1]
		for k = 0, 2 do
			local tone = if type(colour) == "function" then colour((i - 0.5) / steps, k) else colour
			shape:Quad(a + k, a + k + 1, b + k + 1, b + k, tone, crisp, owner)
		end
	end
	shape:Touch()
	return shape
end

return Patch
