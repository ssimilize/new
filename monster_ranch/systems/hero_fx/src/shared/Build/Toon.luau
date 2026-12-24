--!native
--[[
	Toon: drawn things for effects. Everything is one mesh with its own colours, painted light and a dark rim, the same by
	day and by night (finish "night"): it can never be pale or grey because the world is.

		local thing = Toon.thing(kit, "surge.candle", function(w, c) return shape end, { line = 0.03, tones = {} | false })
		                              a part of the kit, made once for these colours. fn may give back a second shape: it lies
		                              on the first without a rim and without shade (a face). It knows where its origin is:
		thing:Put(cframe, scale?)     scale = number or Vector3, around the origin of the shape. thing:Hide()
		thing.part                    for trails and lights
		thing:On(cframe, scale?)      the place just before this drawing, for what is drawn on it (a face)
		Toon.flip(kit, things)        several drawings of the same thing: :Show(i, cframe, scale) shows one of them

		Toon.shade(kit) -> thing      a dark spot on the ground, one stud to its edge
		Toon.along(kit, from, to) -> cframe       for what goes from one place to another: its origin at `from`, its -Y at `to`

	Flat drawings, one lies on the other, seen from the front (-Z, as kit:Facing turns them). u to the right, v up, in studs
		local card = Toon.card(w, mirrored?)      mirrored: right and left change places
		card:Fill(path, colour, inside?)      path of Brush (oval, star, smooth ...); colour = 0xRRGGBB or function(u, v)
		card:Ring(path, width, colour)        the even outline of a path
		card:Line(points, widths, colour)     a line that swells
		card:Rim(path, width, colour)         the dark rim around a drawing: Fill of the path made larger. First of all
		card:Up(studs)                        what follows lies so much nearer to the viewer; card.step = how much each drawing
		                                      does so by itself (0.012; less for a picture of hundreds)
		card.shape                            give it back with { line = 0, tones = false }

	Toon.flame(lean, tall?, wide?) -> path    a candle flame, its foot at 0, its tip at 1
	Toon.oval(u, v, ru, rv, turn?) -> path     as Brush.oval, with fewer corners when it is small; turn in radians
	Toon.grow(path, studs) -> path            the same outline, larger all around (or smaller)
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Brush = require(ReplicatedStorage.Packages.Wear.Brush)

type Any = any
local V3 = Vector3.new

local Toon = { Brush = Brush }

--[[
	What is painted here shines by itself (Neon, the part at 0.56) and is seen darker than it was painted, most of all in the
	dark half: 160 arrives as 109, 96 as next to nothing. Measured on the screen with painted squares, in the light of the
	game at four hours (labs/pitch/board.luau, 24 December 2026); by night all of it is a sixth darker, and may be. This is
	the way back, so that one sees what was painted. Whoever changes Stage/Measure measures again.
]]
local SEEN = { 0, 4, 22, 47, 76, 109, 142, 173, 199, 220, 237, 248, 256 }
local PAINT = { 72, 96, 112, 128, 144, 160, 176, 192, 208, 224, 240, 255, 255 }
local function paint(value: number): number
	local i = 1
	while SEEN[i + 1] <= value do
		i += 1
	end
	return (PAINT[i] + (PAINT[i + 1] - PAINT[i]) * (value - SEEN[i]) / (SEEN[i + 1] - SEEN[i])) // 1
end

Toon.Fit = true -- tools/film draws without that light
local fitted: { [number]: number } = {}
function Toon.fit(value: number): number
	local own = fitted[value]
	if own then
		return own
	end
	local base = value % 16777216
	own = value - base + paint(base // 65536) * 65536 + paint(base // 256 % 256) * 256 + paint(base % 256)
	fitted[value] = own
	return own
end

-- ─── Things ──────────────────────────────────────────────────────────────────────────

local Thing = {}
Thing.__index = Thing

local AWAY = CFrame.new(0, -500, 0)
local middles: { [string]: Vector3 } = {}
local fronts: { [string]: number } = {}

function Toon.thing(kit: Any, key: string, make: (Any, Any) -> Any, options: Any?): Any
	local o: Any = options or {}
	local c = kit.colours
	-- The kit tells its meshes apart by three channels, ours may use all of them.
	local name = string.format(
		"%s %x %x %x %x %x",
		key,
		c.main or 0,
		c.second or 0,
		c.hair or 0,
		c.tip or 0,
		c.skin or 0
	)
	local full = string.format("%s %x %x %x", name, c.glow or 0, c.accent or 0, c.metal or 0)
	local part = kit:Mesh(name, function(w)
		local shape, late = make(w, c)
		local line = o.line or 0.03
		local ink = if line > 0 then shape:Clone() else nil
		if o.tones ~= false then
			w.Cut.tones(shape, o.tones or { level = 0.06, depth = 0.9 })
		end
		if ink then
			local solid = #ink.x
			local faces = #ink.f
			ink:Hull(line, o.ink or Toon.ink(c), { uneven = 0, below = 0 })
			-- Only the hull of the copy is wanted.
			local hull = w.Shape.new()
			hull.u, hull.v, hull.w = {}, {}, {}
			for n = solid + 1, #ink.x do
				local index = hull:Vertex(ink.x[n], ink.y[n], ink.z[n])
				hull.u[index], hull.v[index], hull.w[index] = ink.u[n], ink.v[n], ink.w[n]
			end
			for i = faces + 1, #ink.f, 3 do
				hull:Triangle(ink.f[i] - solid, ink.f[i + 1] - solid, ink.f[i + 2] - solid, ink.c[i], -1, -1)
			end
			shape = w.Shape.new():Add(shape):Add(hull:Touch())
		end
		if late then
			shape:Add(late)
		end
		if Toon.Fit and (o.finish or "night") == "night" then
			local colours = shape.c
			for i, value in colours do
				colours[i] = Toon.fit(value)
			end
		end
		local ax, ay, az, bx, by, bz = shape:Bounds()
		middles[full] = V3((ax + bx) / 2, (ay + by) / 2, (az + bz) / 2)
		fronts[full] = -az
		w:Put(shape, {
			finish = o.finish or "night",
			bind = "root",
			home = "root",
			tones = false,
			line = false,
			thin = false,
		})
	end)
	local thing = setmetatable({
		part = part,
		size = part.Size,
		middle = middles[full] or Vector3.zero,
		front = fronts[full] or 0,
		_kit = kit,
		_away = true,
	}, Thing)
	return thing
end

function Thing:Put(place: CFrame, scale: any?)
	self._away = false
	if scale == nil then
		self._kit:Put(self.part, place * CFrame.new(self.middle))
		return
	end
	local much: Vector3 = if type(scale) == "number" then V3(scale, scale, scale) else scale
	if much.X < 0.004 or much.Y < 0.004 or much.Z < 0.004 then
		self:Hide()
		return
	end
	self._kit:Put(self.part, place * CFrame.new(self.middle * much), self.size * much)
end

function Thing:On(place: CFrame, scale: any?): CFrame
	local deep = if scale == nil then 1 elseif type(scale) == "number" then scale else scale.Z
	return place * CFrame.new(0, 0, -self.front * deep - 0.015)
end

function Thing:Hide()
	if not self._away or not self._hidden then
		self._away, self._hidden = true, true
		self._kit:Put(self.part, AWAY)
	end
end

local Flip = {}
Flip.__index = Flip

function Toon.flip(_kit: Any, things: { Any }): Any
	return setmetatable({ things = things }, Flip)
end

function Flip:Show(which: any, place: CFrame?, scale: any?)
	for i, thing in self.things do
		if i == which and place then
			thing:Put(place, scale)
			thing._hidden = false
		else
			thing:Hide()
		end
	end
end

function Flip:Hide()
	self:Show(0)
end

function Toon.upright(kit: Any, place: Vector3, up: Vector3?): CFrame
	local out = kit:Facing(place).LookVector
	local top = up or V3(0, 1, 0)
	local flat = top - out * top:Dot(out)
	if flat.Magnitude < 0.05 then
		flat = V3(0, 0, 1) - out * out.Z
	end
	local y = flat.Unit
	return CFrame.fromMatrix(place, y:Cross(-out), y, -out)
end

-- From one place to another (a cone of light, a rope): its origin at `from`, its -Y at `to`, turned round its own length to
-- whoever looks.
function Toon.along(kit: Any, from: Vector3, to: Vector3): CFrame
	local y = (from - to).Unit
	local back = -kit:Facing((from + to) / 2).LookVector
	local flat = back - y * back:Dot(y)
	local z = if flat.Magnitude > 0.01 then flat.Unit else y:Cross(V3(1, 0, 0)).Unit
	return CFrame.fromMatrix(from, y:Cross(z), y, z)
end

-- A soft dark spot under what stands on the ground: one stud to its edge.
function Toon.shade(kit: Any): Any
	local thing = Toon.thing(kit, "toon.shade", function(w, c)
		local card, path = Toon.card(w), {}
		for i = 0, 23 do
			local a = i / 24 * 2 * math.pi
			table.insert(path, math.cos(a))
			table.insert(path, math.sin(a))
		end
		card:Fill(path, Toon.ink(c))
		return card.shape:Turn(90, 0, 0)
	end, { line = 0, tones = false })
	thing.part.Transparency = 0.7
	return thing
end

local began = 0
function Toon.rest()
	if os.clock() - began > 0.004 then
		task.wait()
		began = os.clock()
	end
end

-- A dark line of the look's own: never black, never grey.
function Toon.ink(c: Any): number
	return c.ink or 0x2A1430
end

-- ─── Cards ───────────────────────────────────────────────────────────────────────────

local Card = {}
Card.__index = Card

local STEP = 0.012

function Toon.card(w: Any, mirrored: boolean?): Any
	local shape = w.Shape.new()
	return setmetatable(
		{ shape = shape, owner = shape:Part("ball"), z = 0, way = if mirrored then 1 else -1 },
		Card
	)
end

local function area(path: { number }): number
	local sum, n = 0, #path
	for i = 1, n, 2 do
		local j = (i + 1) % n + 1
		sum += path[i] * path[j + 1] - path[j] * path[i + 1]
	end
	return sum / 2
end

-- Cuts ears off a closed outline until nothing is left; the roundest first, so that no splinters stay.
local function ears(path: { number }): { number }
	local count = #path // 2
	local left, out = table.create(count, 0), {}
	for i = 1, count do
		left[i] = i
	end
	if area(path) < 0 then
		for i = 1, count do
			left[i] = count - i + 1
		end
	end
	local function x(i: number): number
		return path[i * 2 - 1]
	end
	local function y(i: number): number
		return path[i * 2]
	end
	local function cross(a: number, b: number, d: number): number
		return (x(b) - x(a)) * (y(d) - y(a)) - (y(b) - y(a)) * (x(d) - x(a))
	end
	while #left > 3 do
		-- Only a corner that points inwards can lie in an ear. cut: the best free ear; any: the best corner, if there is none.
		local n, cut, best, flat, any, most = #left, nil, -1, nil, nil, -1
		local inwards = {}
		for i = 1, n do
			local a, b, d = left[(i - 2) % n + 1], left[i], left[i % n + 1]
			local much = cross(a, b, d)
			if math.abs(much) <= 1e-9 then
				flat = i
			elseif much < 0 then
				table.insert(inwards, b)
			end
		end
		if flat then
			table.remove(left, flat)
			continue
		end
		for i = 1, n do
			local a, b, d = left[(i - 2) % n + 1], left[i], left[i % n + 1]
			local much = cross(a, b, d)
			if much <= 0 then
				continue
			end
			local quality = much / ((x(d) - x(a)) ^ 2 + (y(d) - y(a)) ^ 2 + 1e-9)
			if quality > most then
				any, most = i, quality
			end
			if quality <= best then
				continue
			end
			local free = true
			for _, p in inwards do
				if
					p ~= a
					and p ~= b
					and p ~= d
					and cross(a, b, p) >= 0
					and cross(b, d, p) >= 0
					and cross(d, a, p) >= 0
				then
					free = false
					break
				end
			end
			if free then
				cut, best = i, quality
			end
		end
		cut = cut or any
		if not cut then
			break
		end
		local i: number = cut
		table.insert(out, left[(i - 2) % n + 1])
		table.insert(out, left[i])
		table.insert(out, left[i % n + 1])
		table.remove(left, i)
	end
	if #left == 3 then
		table.insert(out, left[1])
		table.insert(out, left[2])
		table.insert(out, left[3])
	end
	return out
end
Toon.ears = ears

local function tone(colour: any, u: number, v: number): number
	return if type(colour) == "function" then colour(u, v) else colour
end

function Card:_triangle(points: { number }, colour: any)
	-- Right on the drawing is -X here, because it looks to -Z.
	local shape, n = self.shape, #self.shape.c
	local ids = {}
	for k = 1, 3 do
		ids[k] = shape:Vertex(self.way * points[k * 2 - 1], points[k * 2], self.z)
	end
	shape:Triangle(
		ids[1],
		ids[if self.way < 0 then 2 else 3],
		ids[if self.way < 0 then 3 else 2],
		tone(colour, points[1], points[2]),
		-1,
		self.owner
	)
	if type(colour) == "function" then
		for k = 1, 3 do
			shape.c[n + k] = colour(points[k * 2 - 1], points[k * 2])
		end
	end
end

function Card:Fill(path: any, colour: any): Any
	if type(path[1]) == "table" then
		for _, one in path do
			self:Fill(one, colour)
		end
		return self
	end
	local list = ears(path)
	for i = 1, #list, 3 do
		local a, b, d = list[i], list[i + 1], list[i + 2]
		self:_triangle(
			{ path[a * 2 - 1], path[a * 2], path[b * 2 - 1], path[b * 2], path[d * 2 - 1], path[d * 2] },
			colour
		)
	end
	return self:Up(self.step or STEP)
end

function Card:Ring(path: { number }, width: number, colour: any): Any
	local outer, inner = Toon.grow(path, width / 2), Toon.grow(path, -width / 2, true)
	local n = #path
	for i = 1, n, 2 do
		local j = (i + 1) % n + 1
		self:_triangle({ outer[i], outer[i + 1], outer[j], outer[j + 1], inner[j], inner[j + 1] }, colour)
		self:_triangle({ outer[i], outer[i + 1], inner[j], inner[j + 1], inner[i], inner[i + 1] }, colour)
	end
	return self:Up(self.step or STEP)
end

function Card:Line(points: { Any }, widths: any, colour: any, steps: number?): Any
	return self:Fill(
		Brush.ribbon(points, if type(widths) == "number" then { widths, widths } else widths, steps or 5),
		colour
	)
end

function Card:Rim(path: { number }, width: number, colour: any): Any
	return self:Fill(Toon.grow(path, width), colour)
end

function Card:Up(studs: number): Any
	self.z -= studs
	return self
end

-- A path made smaller crosses itself where it was thin (the tip of an ear): the small loop is cut off at the crossing.
local function unloop(path: { number }): { number }
	local n = #path // 2
	local reach = n // 3
	local i = 1
	while i <= n and n > 4 do
		local ax, ay = path[i * 2 - 1], path[i * 2]
		local k = i % n + 1
		local bx, by = path[k * 2 - 1], path[k * 2]
		local cut, u, v = 0, 0, 0
		for far = 2, math.min(reach, n - 2) do
			local p = (i + far - 1) % n + 1
			local q = p % n + 1
			local cx, cy, dx, dy = path[p * 2 - 1], path[p * 2], path[q * 2 - 1], path[q * 2]
			local below = (bx - ax) * (dy - cy) - (by - ay) * (dx - cx)
			if math.abs(below) > 1e-12 then
				local s = ((cx - ax) * (dy - cy) - (cy - ay) * (dx - cx)) / below
				local r = ((cx - ax) * (by - ay) - (cy - ay) * (bx - ax)) / below
				if s > 0 and s < 1 and r > 0 and r < 1 then
					cut, u, v = far, ax + (bx - ax) * s, ay + (by - ay) * s
				end
			end
		end
		if cut > 0 then
			-- The points after this one, `cut` of them, become the one crossing.
			local kept, gone = { u, v }, {}
			for far = 1, cut do
				gone[(i + far - 1) % n + 1] = true
			end
			local out = {}
			for j = 1, n do
				if not gone[j] then
					table.insert(out, path[j * 2 - 1])
					table.insert(out, path[j * 2])
				end
				if j == i then
					table.insert(out, kept[1])
					table.insert(out, kept[2])
				end
			end
			path = out
			n = #path // 2
		end
		i += 1
	end
	return path
end

-- Every point outwards along the middle of its two edges; sharp tips do not run away.
function Toon.grow(path: { number }, studs: number, whole: boolean?): { number }
	local n, out = #path, table.create(#path, 0)
	local way = if area(path) < 0 then -1 else 1
	for i = 1, n, 2 do
		local p, q = (i - 3) % n + 1, (i + 1) % n + 1
		local ax, ay = path[i] - path[p], path[i + 1] - path[p + 1]
		local bx, by = path[q] - path[i], path[q + 1] - path[i + 1]
		local al, bl =
			math.max(math.sqrt(ax * ax + ay * ay), 1e-9), math.max(math.sqrt(bx * bx + by * by), 1e-9)
		local nx, ny = ay / al + by / bl, -ax / al - bx / bl
		local size = nx * nx + ny * ny
		local much = 2 / math.max(size, 0.55)
		out[i], out[i + 1] = path[i] + nx * much * studs * way, path[i + 1] + ny * much * studs * way
	end
	return if studs < 0 and not whole then unloop(out) else out
end

-- A candle flame: a round foot, one shoulder higher than the other, a tip that leans.
function Toon.flame(lean: number, tall: number?, wide: number?, steps: number?): { number }
	local h, w = tall or 1, wide or 0.62
	local points = {
		{ 0, 0 },
		{ 0.3 * w, 0.05 },
		{ 0.5 * w, 0.24 },
		{ 0.47 * w + 0.06 * lean, 0.43 },
		{ 0.27 * w + 0.16 * lean, 0.66 },
		{ 0.16 * w + 0.34 * lean, 0.82 },
		{ 0.5 * lean, 1 },
		{ -0.04 * w + 0.24 * lean, 0.84 },
		{ -0.24 * w + 0.08 * lean, 0.66 },
		{ -0.47 * w + 0.02 * lean, 0.44 },
		{ -0.5 * w, 0.24 },
		{ -0.3 * w, 0.05 },
	}
	for _, p in points do
		p[1], p[2] = p[1] * h, p[2] * h
	end
	return Brush.smooth(points, true, steps or 4)
end

Toon.Card = Card
-- An oval for drawings with many of them (a pair of wings has two hundred): small ones have fewer corners.
function Toon.oval(u: number, v: number, ru: number, rv: number, turn: number?): { number }
	local out = {}
	local n = math.clamp(math.ceil(8 + 18 * math.min(ru, rv) + 4 * math.max(ru, rv)), 9, 40)
	local c, s = math.cos(turn or 0), math.sin(turn or 0)
	for i = 0, n - 1 do
		local a = i / n * 2 * math.pi
		local p, q = math.cos(a) * ru, math.sin(a) * rv
		table.insert(out, u + p * c - q * s)
		table.insert(out, v + p * s + q * c)
	end
	return out
end

return Toon
