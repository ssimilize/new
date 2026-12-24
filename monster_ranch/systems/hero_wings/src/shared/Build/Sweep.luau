--!native
--!optimize 2
--[[
	Sweep: rings along a path: tails, bodies, arms, horns, ropes. Round, closed, few triangles.

		Sweep.make({
			path   { Vector3 }, made soft            wide   half the width, a number or a list spread evenly over the way
			deep   half the depth (default wide)     out    Vector3: where the depth points at the beginning (0, 0, 1)
			sides  12                                rings  14, closer together at round ends
			ends   { 1, 1 }: 1 = round like a thumb, 0 = as the list says (a last width of 0 is a sharp tip), 0.5 = flatter
			fine   0.7: what lies behind this share of the way gets half of all rings (a curl at the tip)
			twist  0 degrees from root to tip        square 2 = round, 3 = a soft square
			colour a number or fn(t, degrees) -> number: t along the way 0..1; degrees around: 0 = to the side, 90 = `out`
			wave   fn(t, degrees) -> factor for the radius (ribs, folds)
			grow   studs larger on every side
			place  true: every corner knows its place, for rules of Cut that ask for p, q, h: t, cos and sin of the degrees
		}) -> shape, points       points: the soft path. shape._hull makes the ink of it by itself
		Sweep.rim(w, o, { { studs, colour, sides?, share of the rings? }, ... }, options of w:Put, share of the rings)
			the form with rims of light around it: shells one sees only from inside, equally broad from every side. They lie in
			the mesh of the ink. The first is the outermost; others see only that one
		Sweep.shell(shape, colour) -> shape, turned inside out
]]
local Packages = game:GetService("ReplicatedStorage").Packages
local Shape = require(Packages.Shape)
local Wear = require(Packages.Wear)
local Lock, curve = Wear.Lock, Wear.Field.curve

type Any = any

local Sweep = {}

local rad, sin, cos, abs, sqrt = math.rad, math.sin, math.cos, math.abs, math.sqrt

local function along(list: any): (number) -> number
	if type(list) == "number" then
		return function()
			return list
		end
	end
	local at = {}
	for i = 1, #list do
		at[i] = (i - 1) / (#list - 1)
	end
	return curve(at, list)
end

function Sweep.make(o: Any): (Any, { Vector3 })
	Shape.Rest()
	local path = if #o.path > 2 then Lock.soft(o.path, 8) else Lock.soft(o.path, 2)
	local sides, rings, grow = o.sides or 12, o.rings or 14, o.grow or 0
	local ends = o.ends or { 1, 1 }
	local wide, deep = along(o.wide), along(o.deep or o.wide)
	local sum = { 0 }
	for i = 2, #path do
		sum[i] = sum[i - 1] + (path[i] - path[i - 1]).Magnitude
	end
	local long = sum[#path]
	-- Shares of the way: at a round end the rings follow the circle.
	local first, last = ends[1] * (wide(0) + deep(0)) / 2, ends[2] * (wide(1) + deep(1)) / 2
	first, last = math.min(first, long * 0.45), math.min(last, long * 0.45)
	local shares = {}
	local least = if grow > 0.05 then 3 else 2
	local a = if first > 0.01 then math.max(least, math.floor(rings * 0.2 + 0.5)) else 0
	local b = if last > 0.01 then math.max(least, math.floor(rings * 0.2 + 0.5)) else 0
	for i = 0, a - 1 do
		table.insert(shares, first * (1 - cos(rad(90 * i / a))) / long)
	end
	local middle = math.max(1, rings - a - b)
	local fine = o.fine
	for i = 0, middle do
		local s = i / middle
		if fine then
			s = if s < 0.5 then s * 2 * fine else fine + (s * 2 - 1) * (1 - fine)
		end
		table.insert(shares, (first + (long - first - last) * s) / long)
	end
	for i = b - 1, 0, -1 do
		table.insert(shares, 1 - last * (1 - cos(rad(90 * i / b))) / long)
	end

	local shape = Shape.new()
	local owner = shape:Part("ball")
	local out = o.out or Vector3.zAxis
	local at, rows, ts = 1, {}, {}
	local side: Vector3, up: Vector3 = Vector3.xAxis, out
	local before: Vector3? = nil
	local power = 2 / (o.square or 2)
	for r, t in shares do
		local goal = t * long
		while at < #path - 1 and sum[at + 1] < goal do
			at += 1
		end
		local piece = math.max(sum[at + 1] - sum[at], 1e-6)
		local share = math.clamp((goal - sum[at]) / piece, 0, 1)
		local p = path[at]:Lerp(path[at + 1], share)
		-- The direction as a mean of the ways around it, or a bend shows as a kink.
		local far = math.max(long / rings * 0.6, 0.02)
		local function place(s: number): Vector3
			s = math.clamp(s, 0, long)
			local n = 1
			while n < #path - 1 and sum[n + 1] < s do
				n += 1
			end
			return path[n]:Lerp(
				path[n + 1],
				math.clamp((s - sum[n]) / math.max(sum[n + 1] - sum[n], 1e-6), 0, 1)
			)
		end
		local way = (place(goal + far) - place(goal - far)).Unit
		if before then
			-- The frame goes along without turning by itself.
			local axis = before:Cross(way)
			if axis.Magnitude > 1e-6 then
				local turn = CFrame.fromAxisAngle(axis.Unit, math.asin(math.min(axis.Magnitude, 1)))
				up = turn:VectorToWorldSpace(up)
			end
		end
		before = way
		up = (up - way * up:Dot(way)).Unit
		side = up:Cross(way)
		local w0, d0 = wide(t), deep(t)
		local shrink = 1
		if first > 0.01 and goal < first then
			shrink = sqrt(math.max(0, 1 - (1 - goal / first) ^ 2))
		elseif last > 0.01 and long - goal < last then
			shrink = sqrt(math.max(0, 1 - (1 - (long - goal) / last) ^ 2))
		end
		local x, y = w0 * shrink, d0 * shrink
		-- Grown: outwards, and at the ends beyond them.
		if grow ~= 0 then
			local sharp = if r == #shares and last <= 0.01 then 2 else 1
			if r == 1 then
				p -= way * grow * (if first > 0.01 then 1 else 2)
			elseif r == #shares then
				p += way * grow * sharp
			else
				local lean = if shrink < 1
					then sqrt(1 - shrink * shrink) * (if goal < first then -1 else 1)
					else 0
				p += way * grow * lean
				x += grow * (if shrink < 1 then shrink else 1)
				y += grow * (if shrink < 1 then shrink else 1)
			end
		end
		local s0, u0 = side, up
		if o.twist then
			local turn = CFrame.fromAxisAngle(way, rad(o.twist * t))
			s0, u0 = turn:VectorToWorldSpace(side), turn:VectorToWorldSpace(up)
		end
		local row = {}
		if x < 0.004 and y < 0.004 then
			local index = shape:Vertex(p.X, p.Y, p.Z)
			ts[index] = { t, 90 }
			for j = 1, sides do
				row[j] = index
			end
		else
			for j = 1, sides do
				local degrees = (j - 1) * 360 / sides
				local c, s = cos(rad(degrees)), sin(rad(degrees))
				if power ~= 1 then
					c, s = math.sign(c) * abs(c) ^ power, math.sign(s) * abs(s) ^ power
				end
				local f = if o.wave then o.wave(t, degrees) else 1
				local q = p + s0 * (c * x * f) + u0 * (s * y * f)
				local index = shape:Vertex(q.X, q.Y, q.Z)
				ts[index] = { t, degrees }
				row[j] = index
			end
		end
		rows[r] = row
	end
	local colour = o.colour or 0xFFFFFF
	local flat = if type(colour) == "function" then 0xFFFFFF else colour
	local crease = cos(rad(o.crisp or 80))
	for r = 1, #rows - 1 do
		local p, q = rows[r], rows[r + 1]
		for j = 1, sides do
			local k = j % sides + 1
			if p[j] == p[k] then
				shape:Triangle(p[j], q[k], q[j], flat, crease, owner)
			elseif q[j] == q[k] then
				shape:Triangle(p[j], p[k], q[k], flat, crease, owner)
			else
				shape:Quad(p[j], p[k], q[k], q[j], flat, crease, owner)
			end
		end
	end
	-- An end that is neither round nor a point is closed flat.
	for r = 1, #rows, #rows - 1 do
		local row = rows[r]
		if row[1] ~= row[2] then
			local p = Vector3.zero
			for _, n in row do
				p += Vector3.new(shape.x[n], shape.y[n], shape.z[n]) / sides
			end
			local index = shape:Vertex(p.X, p.Y, p.Z)
			ts[index] = { if r == 1 then 0 else 1, 90 }
			for j = 1, sides do
				local k = j % sides + 1
				if r == 1 then
					shape:Triangle(index, row[k], row[j], flat, crease, owner)
				else
					shape:Triangle(index, row[j], row[k], flat, crease, owner)
				end
			end
		end
	end
	if type(colour) == "function" then
		for m, n in shape.f do
			shape.c[m] = colour(ts[n][1], ts[n][2])
		end
	end
	if o.place then
		local p, q, h = {}, {}, {}
		for n = 1, #shape.x do
			local one = ts[n]
			p[n], q[n], h[n] = one[1], cos(rad(one[2])), sin(rad(one[2]))
		end
		shape.p, shape.q, shape.h = p, q, h
	end
	shape:Touch()
	shape._hull = function(line: number): Any
		local other = table.clone(o)
		other.grow, other.colour, other.place = grow + line, 0, nil
		return (Sweep.make(other))
	end
	return shape, path
end

function Sweep.shell(shape: Any, colour: number): Any
	shape:Paint(colour)
	shape:Flip()
	return shape
end

function Sweep.rim(w: Any, o: Any, rims: { Any }, options: Any, share: number?)
	local put = table.clone(options)
	put.line = false
	w:Put((Sweep.make(o)), put)
	for i, one in rims do
		if w.far and i > 1 then
			break
		end
		local other = table.clone(o)
		other.grow = (o.grow or 0) + one[1] * (if w.far then 1.2 else 1)
		other.rings = math.max(5, math.floor((o.rings or 14) * (one[4] or share or 0.8) + 0.5))
		other.sides = one[3] or o.sides
		w:Put(Sweep.shell((Sweep.make(other)), one[2]), {
			name = "rim",
			finish = "ink",
			bind = options.bind,
			home = options.home,
			pair = options.pair,
			far = true,
		})
	end
end

return Sweep
