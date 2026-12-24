--!native
--[[
	Blaze: a tongue of fire as one draws it: a fat S that ends in a point, with smaller points that split off at its sides. It is
	drawn on paper first (x across, y up, studs) and then laid onto a bow in space. Every stroke is a thin lens; they lie in each
	other, so the ink runs round all of them together and none shows between them. The colours ask the paper, not the lens: the
	lighter fire inside is one drawing over all strokes.

		Blaze.make(w, { strokes = { { { { x, y }, ... }, { half widths } }, ... }, place = Blaze.place(..), rings = { 12, 7 },
		                thick = 0.11, colour, calm? }) -> Shape      shape.p, shape.q = the place on the paper;
		                calm = { of the tongue, of its side points }: below so many studs their ink fades (where several burn on one spot)
		Blaze.paint(w, shape, strokes, { { colour, to, wide, from? }, ... })       lighter layers, from outside to inside: each stroke
		                begins at `from` (0.03) and burns out after the share `to` of its way, with the share `wide` of its width
		Blaze.place(at, out, high) -> fn(x, y, h) -> Vector3       at(t) = the bow, t = 0 at the foot, 1 at y = high; out(t) = where its
		                face looks
		Blaze.frame(at, out, t) -> CFrame      stands on the bow at t: X across, Y along, Z out
		Blaze.bow(a, b, c) -> at               from a to c, drawn towards b
		Blaze.bind(at, shares, bones) -> bind  bone i stands at shares[i] of the bow; between two of them they take turns softly
]]
local Packages = game:GetService("ReplicatedStorage").Packages
local Shape = require(Packages.Shape)
local Lock = require(Packages.Wear).Lock

type Any = any
type Bow = (number) -> Vector3

local V = Vector3.new
local Blaze = {}

function Blaze.bow(a: Vector3, b: Vector3, c: Vector3): Bow
	return function(t)
		local s = 1 - t
		if t < 0 then
			return a + (b - a) * 2 * t
		elseif t > 1 then
			return c + (c - b) * 2 * (t - 1)
		end
		return a * (s * s) + b * (2 * s * t) + c * (t * t)
	end
end

function Blaze.frame(at: Bow, out: Bow, t: number): CFrame
	local p = at(t)
	local way = (at(t + 0.03) - at(t - 0.03)).Unit
	local face = out(t)
	face = (face - way * face:Dot(way)).Unit
	return CFrame.fromMatrix(p, way:Cross(face), way, face)
end

function Blaze.place(at: Bow, out: Bow, high: number): any
	return function(x: number, y: number, h: number): Vector3
		return Blaze.frame(at, out, y / high) * V(x, 0, h)
	end
end

local function soft(stroke: Any, steps: number): ({ Vector3 }, any)
	local points = {}
	for i, p in stroke[1] do
		points[i] = V(p[1], p[2], 0)
	end
	return Lock.soft(points, steps), stroke[2]
end

local NEAR = { -1, -0.62, 0, 0.62, 1 }
local HULL = { -1, -0.5, 0.5, 1 }
local FAR = { -1, 0, 1 }

local function build(o: Any, grow: number, far: boolean): Any
	local shape = Shape.new()
	local owner = shape:Part("tube")
	local pp, qq, hh = {}, {}, {}
	local ink = grow
	shape.p, shape.q, shape.h = pp, qq, hh
	local colour, place, most = if grow > 0 then 0 else o.colour, o.place, o.thick or 0.11
	local across = if far then FAR elseif grow > 0 then HULL else NEAR
	local function corner(x: number, y: number, h: number): number
		local v = place(x, y, h)
		local n = shape:Vertex(v.X, v.Y, v.Z)
		pp[n], qq[n], hh[n] = x, y, 0
		return n
	end
	for number, stroke in o.strokes do
		local path, wide = soft(stroke, 8)
		local calm = if o.calm then o.calm[math.min(number, 2)] else 0
		local rings = o.rings[math.min(number, 2)]
		-- Closer together at the tip, where the bow is narrow.
		local shares = {}
		for i = 0, rings do
			shares[i + 1] = i / rings
		end
		local spine = Lock.along(path, shares)
		local rows: { { number } } = {}
		for r = 1, rings + 1 do
			local p = spine[r]
			local way = (spine[math.min(r + 1, rings + 1)] - spine[math.max(r - 1, 1)]).Unit
			if r == rings + 1 then
				p += way * grow * 2
				rows[r] = { corner(p.X, p.Y, 0) }
				break
			end
			-- At the foot, where all fires are one, its line fades.
			grow = if calm > 0 then ink * math.clamp(0.12 + (p.Y - calm * 0.4) / calm, 0.12, 1) else ink
			local half = Lock.pick(wide, shares[r])
			if r == 1 then
				p -= way * grow
			end
			local deep = math.min(most, half * 0.55) * (o.flat or 1) + grow
			half += grow
			local row = {}
			for _, s in across do
				table.insert(
					row,
					corner(p.X + way.Y * half * s, p.Y - way.X * half * s, deep * math.sqrt(1 - s * s))
				)
			end
			for i = #across - 1, 2, -1 do
				local s = across[i]
				table.insert(
					row,
					corner(p.X + way.Y * half * s, p.Y - way.X * half * s, -deep * math.sqrt(1 - s * s))
				)
			end
			rows[r] = row
		end
		local many = #rows[1]
		for r = 1, rings do
			local a, b = rows[r], rows[r + 1]
			for i = 1, many do
				local j = i % many + 1
				if #b == 1 then
					shape:Triangle(a[i], a[j], b[1], colour, -1, owner)
				else
					shape:Quad(a[i], a[j], b[j], b[i], colour, -1, owner)
				end
			end
		end
		for i = 2, many - 1 do
			shape:Triangle(rows[1][1], rows[1][i + 1], rows[1][i], colour, -1, owner)
		end
	end
	return shape:Touch()
end

function Blaze.make(w: Any, o: Any): Any
	Shape.Rest()
	local shape = build(o, 0, w.far)
	-- Which way round the lens is depends on the paper: from outside one must see its skin.
	local turned = shape:Volume() < 0
	if turned then
		shape:Flip()
	end
	shape._hull = function(line: number): Any
		local hull = build(o, line, w.far)
		if turned then
			hull:Flip()
		end
		return hull
	end
	return shape
end

function Blaze.paint(w: Any, shape: Any, strokes: { Any }, layers: { Any })
	for _, layer in layers do
		local colour, to, wide, from = layer[1], layer[2], layer[3], layer[4] or 0.03
		local list = {}
		for number, stroke in strokes do
			local share = if type(to) == "table" then to[math.min(number, #to)] else to
			if share <= 0 then
				continue
			end
			local path, widths = soft(stroke, 8)
			local shares, sizes = {}, {}
			for i = 0, 14 do
				local s = i / 14
				shares[i + 1] = from + (share - from) * s
				-- Full for the most part, then to a point.
				sizes[i + 1] = Lock.pick(widths, shares[i + 1]) * wide * math.sqrt(math.max(0, 1 - s ^ 2.2))
			end
			table.insert(list, { Lock.along(path, shares), sizes, true })
		end
		local field = w.Cut.strokes(list)
		w.Cut.split(shape, function(_, _, _, _, _, _, p, q)
			return field(p, q, 0)
		end, colour)
	end
end

function Blaze.bind(at: Bow, shares: { number }, bones: { number }): any
	local MANY = 28
	local spots = {}
	for i = 0, MANY do
		spots[i] = at(i / MANY)
	end
	return function(x: number, y: number, z: number, out: { number }): number
		local p, best, t = V(x, y, z), math.huge, 0
		for i = 0, MANY - 1 do
			local a, way = spots[i], spots[i + 1] - spots[i]
			local s = math.clamp((p - a):Dot(way) / way:Dot(way), 0, 1)
			local far = (p - a - way * s).Magnitude
			if far < best then
				best, t = far, (i + s) / MANY
			end
		end
		for i = 2, #shares do
			if t <= shares[i] or i == #shares then
				local s = math.clamp((t - shares[i - 1]) / (shares[i] - shares[i - 1]), 0, 1)
				s = s * s * (3 - 2 * s)
				out[1], out[2], out[3], out[4] = bones[i - 1], 1 - s, bones[i], s
				return 2
			end
		end
		return 0
	end
end

return Blaze
