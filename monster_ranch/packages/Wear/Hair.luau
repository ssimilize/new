--!native
--!optimize 2
--[[
	Hair: what every hairstyle is made of. Places on the head are given as { turn, height, lift }: degrees around the head
	(0 = the middle of the face, 90 = above her right ear), degrees up from the level of the eyes, studs above the skin.

		local hair = Hair.new(w, { line = {...}, ring = true })
		hair:Cap({ front, back, lift })                a closed cap down to the hair line; the skin under it is left out
		hair:Lock({ path = { { turn, height, lift } | Vector3 }, wide, thick, chain = chain | bones = 3, ... })
		                                              ring = false: it lies under others and gets no light
		hair:Chain({ path, bones, stiff, damp, heavy, wind }) -> chain       bones several locks share
		Hair.at(turn, height, lift) -> Vector3                               in the space of the bind pose
		Hair.style(w, front, back)                     a whole head of hair from two files, or twice the same

	A hairstyle is one file in two halves with one parting line, so that a look can wear the front of one and the back of
	another ("hair/spark:front", "hair/starfall:back"):
		front = function(w, hair, look)    the fringe and the locks before the ears: roots between -62 and 62 degrees, 50 and
		                                   more up, under the crown
		back = function(w, hair, look)     crown, sides over the ears, nape, tails, and what holds them
		line = { front, side, shade }      the hair line over the face and its shade (Cap): the front's
		cap = { back, lift, cell, ink, bulk, ring = 47 }      the rest of the cap, and how high the ring of light runs.
		                                   ears = false: it covers them, so they are not made (they would show when it swings)
	The cap lies closed under both, so there is never a bald spot; the spec puts every front with every back.

	Colours: hair, tip (channel colours of the look). A lock runs from one into the other from `tipFrom` of its way on. All
	hair is lit alike: hard shade, and one bright ring around the crown that jumps from lock to lock.
]]

local Bind = require(script.Parent.Bind)
local Cut = require(script.Parent.Cut)
local Field = require(script.Parent.Field)
local Figure = require(script.Parent.Figure)
local Head = require(script.Parent.Head)
local Lock = require(script.Parent.Lock)
local Shape = require(script.Parent.Parent.Shape)

type Any = any

local Hair = {}
Hair.__index = Hair

local V3 = Vector3.new
local M = Figure.M
local mix = Shape.Colour.mix

function Hair.at(turn: number, height: number, lift: number): Vector3
	local a, e = math.rad(turn), math.rad(height)
	local way = V3(math.sin(a) * math.cos(e), math.sin(e), -math.cos(a) * math.cos(e))
	-- Outwards from the middle until the skin is reached.
	local r = 1
	for _ = 1, 12 do
		r -= Head.near(way.X * r, way.Y * r, way.Z * r) * 0.95
	end
	return M.head + way * (r + lift)
end

local function place(p: any): Vector3
	return if typeof(p) == "Vector3" then p else Hair.at(p[1], p[2], p[3] or 0)
end

function Hair.new(w: Any, options: Any?): Any
	options = options or {}
	local base, tip = w.colours.hair or 0x5B46B8, w.colours.tip or w.colours.hair or 0xFF7FB0
	return setmetatable({
		w = w,
		base = base,
		tip = tip,
		line = options.line or Cut.shade(base, 0.85),
		ring = options.ring ~= false,
		finish = if w.awake then "shine" else "hair",
		ringAt = options.ringAt or 47, -- degrees up
		ringWide = options.ringWide or 7.5,
		count = 0,
	}, Hair)
end

-- The bright ring: one band of light around the crown with zigzag edges, broad in front, gone behind the ears. Its edges
-- are drawn, not left to the corners of the hair.
local function wave(turn: number, teeth: number): number
	return math.asin(0.985 * math.sin(turn * teeth)) / 1.4 -- a zigzag with rounded corners, -1..1
end

function Hair:_ring(shape: Any)
	if not self.ring or self.w.far then
		return
	end
	local at, wide = self.ringAt, self.ringWide
	local HEAD = M.head
	local function band(x: number, y: number, z: number): number
		local a, b, c = x - HEAD.X, y - HEAD.Y, z - HEAD.Z
		local flat = math.sqrt(a * a + c * c)
		local far = math.sqrt(flat * flat + b * b)
		if far > 1.62 or far < 0.9 then
			return -1
		end
		local up = math.deg(math.atan2(b, flat))
		local turn = math.atan2(a, -c)
		local share = math.clamp((math.cos(turn - 0.2) + 0.35) / 0.75, 0, 1) -- how much of it is left here
		local half = wide * 0.5 * share
		local middle = at + 3.4 * wave(turn, 8)
		local edge = half * (1 + 0.55 * wave(turn + 0.2, 8)) - math.abs(up - middle)
		return if share <= 0 then -1 else math.rad(edge) * far
	end
	local cut = self.w.Cut
	cut.fine(shape, band, 0.1, 0.02)
	cut.split(shape, function(x, y, z, nx, ny, nz)
		-- Only what looks outwards.
		local a, b, c = x - HEAD.X, y - HEAD.Y, z - HEAD.Z
		local outside = (nx * a + ny * b + nz * c) / math.max(math.sqrt(a * a + b * b + c * c), 1e-6)
		return math.min(band(x, y, z), (outside - 0.35) * 0.4)
	end, function(_, _, _, _, _, _, colour)
		return Cut.lit(colour, 0.12)
	end)
end

-- The shade a lock throws on the face: the same lock once more, lower and a little to the side, as one draws it. It is
-- painted into the picture of the face (Face.paint), so its edge is as clean as a line.
function Hair:_shade(curve: { Vector3 }, wide: any)
	local points, widths, front, low = {}, {}, false, 1
	for i, p in Lock.along(curve, 9) do
		local at = p - M.head
		points[i] = { -at.X + 0.045, at.Y - 0.1 }
		widths[i] = Lock.pick(wide, (i - 1) / 8) * 1.04
		front = front or (at.Z < -0.55 and math.abs(at.X) < 0.95 and at.Y < 0.66)
		low = math.min(low, at.Y)
	end
	-- Locks that hang down beside the cheeks throw none: the face stays clear.
	if front and low > -0.42 then
		self.w.fringe = self.w.fringe or {}
		table.insert(self.w.fringe, { points = points, widths = widths })
	end
end

--[[
	How a lock is painted (Sheet): dark where it comes out from under the others, one hard crescent of shade along the side
	that looks away from the light, thin strands that swell and end in points, one light strand beside the lit edge.
]]
local LIGHT = V3(0.5, 0.75, 0).Unit
function Hair:_strands(shape: Any, curve: { Vector3 }, options: Any, paint: any, paintLine: any)
	local wide, long = options.wide or 0.3, shape.long
	local middle = curve[#curve // 2 + 1]
	local way = (curve[math.min(#curve // 2 + 2, #curve)] - curve[#curve // 2]).Unit
	local out = options.out or (middle - M.head)
	local across = way:Cross(out - way * out:Dot(way))
	-- Which side is the dark one; a lock that points at the light has its shade on the left.
	local lit = if across:Dot(LIGHT) >= 0 then 1 else -1
	local seed = self.count * 0.618 + (options.lines and options.lines[1] or 0) * 3.7
	self.count += 1
	local function half(p: number): number
		return Lock.pick(wide, math.clamp(p, 0, 1)) / 2
	end
	local function bump(p: number, a: number, b: number): number
		local t = (p - a) / (b - a)
		return if t <= 0 or t >= 1 then 0 else math.sin(math.pi * t ^ 0.8)
	end
	local deep, covered = options.deep or 1, options.dark or 0
	shape.rules = {
		{
			-- The crescent, broadest in the middle of the way, with one tooth.
			field = function(_, _, _, _, _, _, p, q, h)
				local w = half(p)
				local edge = 1.02 - 0.72 * bump(p, 0.04, 0.98) + 0.2 * bump(p, 0.4, 0.62)
				local root = (options.dark or 0.1) + 0.05 * math.sin(q * 7 + seed * 5) - p
				local value = math.max((-q * lit - edge) * w, root * long)
				return if h < 0 then 0.05 else value
			end,
			inside = function(_, _, _, _, _, _, colour, p)
				-- What lies in the shade already gets a dusky violet: shaded twice, pink hair would glare in magenta.
				return if p < covered then mix(colour, 0x35246E, 0.38) else Cut.shade(colour, 0.85 * deep)
			end,
		},
	}
	if options.strands == false then
		return
	end
	local width = Lock.pick(wide, 0.45)
	local many = if width > 0.62 then 4 elseif width > 0.4 then 3 elseif width > 0.22 then 2 else 1
	for i = 1, many do
		local at = if many == 1
			then 0.1
			else -0.62 + 1.24 * (i - 0.5) / many + 0.14 * math.sin(seed * 9 + i * 4)
		local from = 0.06 + 0.34 * ((seed * 1.7 + i * 0.41) % 1)
		local to = math.min(0.94, from + 0.42 + 0.3 * ((seed * 2.3 + i * 0.77) % 1))
		local thick = 0.008 + 0.007 * ((seed * 3.1 + i * 0.37) % 1)
		table.insert(shape.rules, {
			field = function(_, _, _, _, _, _, p, q, h)
				local own = bump(p, from, to)
				return if own <= 0 or h < 0 then -0.05 else thick * own - math.abs(q - at) * half(p)
			end,
			inside = function(_, _, _, _, _, _, _, p)
				return paintLine(p)
			end,
		})
	end
	if width > 0.3 then
		table.insert(shape.rules, {
			field = function(_, _, _, _, _, _, p, q, h)
				local own = bump(p, 0.24, 0.8)
				return if own <= 0 or h < 0 then -0.05 else 0.016 * own - math.abs(q - lit * 0.7) * half(p)
			end,
			inside = function(_, _, _, _, _, _, _, p)
				return Cut.lit(paint(p), 0.06)
			end,
		})
	end
end

function Hair:Chain(options: Any): Any
	local points = {}
	for i, p in options.path do
		points[i] = place(p)
	end
	self.count += 1
	return self.w:Chain({
		name = options.name or "hair" .. self.count,
		above = options.above or "neck",
		points = Lock.along(Lock.soft(points, 8), (options.bones or 3) + 1),
		up = options.up,
		stiff = options.stiff or 0.5,
		damp = options.damp or 0.5,
		heavy = options.heavy or 0.4,
		wind = options.wind or 1,
		dance = options.dance, -- { how much, how fast } (Sway)
		kind = "hair",
	})
end

function Hair:Lock(options: Any): Any
	local w = self.w
	local points = {}
	for i, p in options.path do
		points[i] = place(p)
	end
	local base, tip = options.base or self.base, options.tip or self.tip
	local from, much = options.tipFrom or 0.62, options.tipMuch or 1
	local dark = options.dark or 0 -- how far down it lies in the shade of what is above it
	local function paint(low: number, high: number): (number) -> number
		return function(t: number): number
			local share = math.clamp((t - from) / (1 - from), 0, 1)
			local colour = mix(low, high, share * share * (3 - 2 * share) * much)
			if t < dark then
				colour = Cut.shade(colour, 0.9)
			end
			return colour
		end
	end
	local made = table.clone(options)
	made.path = points
	made.colour = paint(base, tip)
	made.base = made.colour
	made.line = paint(self.line, Cut.shade(tip, 0.8))
	local painted = w.Cut ~= Cut
	if painted then
		-- All colour is in the picture: the triangles are there for a round outline.
		made.lines, made.rings = {}, math.max(options.rings or 6, 9)
		made.colour = function(t: number): number
			return Cut.shade(made.base(t), 1)
		end
	end
	local shape, curve = Lock.make(made)
	if painted then
		self:_strands(shape, curve, made, paint(base, tip), made.line)
	end
	self:_shade(curve, made.wide or 0.3)
	local bind: any = "neck"
	if options.chain then
		bind = options.chain
	elseif (options.bones or 0) > 0 then
		local chain = w:Chain({
			name = "lock",
			above = options.above or "neck",
			points = Lock.along(curve, options.bones + 1),
			stiff = options.stiff or 0.7,
			damp = options.damp or 0.5,
			heavy = options.heavy or 0.25,
			wind = options.wind or 1,
			kind = "hair",
		})
		bind = chain
	end
	w:Put(shape, {
		name = options.name or "lock",
		finish = options.finish or self.finish,
		bind = bind,
		home = "neck",
		tones = if painted then false else options.tones,
		line = options.ink,
		thin = options.thin,
		base = if painted then made.base else nil,
		open = true,
		after = function(done: Any)
			if options.ring ~= false then
				self:_ring(done)
			end
		end,
	})
	return bind
end

--[[
	The cap: the head a little larger, above a hair line that runs from the forehead over the ears to the neck. front, back:
	its height there in studs from the middle of the head; side = how far it bends down before the ears.
]]
function Hair:Cap(options: Any?): Any
	options = options or {}
	local w = self.w
	local lift = options.lift or 0.12
	local front, back = options.front or 0.52, options.back or -0.62
	local slope = (back - front) / 1.86
	local middle = (front + back) / 2
	local size = math.sqrt(1 + slope * slope)
	local function above(x: number, y: number, z: number): number
		-- Below 0 in the hair.
		local bend = (options.side or 0.1) * math.clamp(math.abs(x) - 0.45, 0, 0.6) / 0.6
		return (middle + slope * z - bend - y) / size
	end
	local bulk = options.bulk
	local grown = function(x: number, y: number, z: number): number
		local a, b, c = x - M.head.X, y - M.head.Y, z - M.head.Z
		local thick = lift + (if bulk then bulk(a, b, c) else 0)
		return Field.smax(Head.near(a, b, c) - thick, above(a, b, c), 0.1)
	end
	local base = self.base
	local cap = w.Skin.over(
		grown,
		{ -1.4, M.head.Y - 1.1, -1.4, 1.4, M.head.Y + 1.45, 1.4 },
		options.cell or 0.15,
		{
			net = if w.far then nil else 1,
			colour = base,
			keep = function(x, y, z)
				return Head.field(x, y, z) > -0.09
			end,
		}
	)
	w:Put(cap, {
		name = "cap",
		finish = self.finish,
		bind = "neck",
		far = false,
		line = options.ink,
		after = function(done: Any)
			self:_ring(done)
		end,
	})
	w:Cover(function(x: number, y: number, z: number): number
		return math.max(above(x - M.head.X, y - M.head.Y, z - M.head.Z) + 0.12, -0.05)
	end)
	-- A strip under the hair line; the locks of the front throw their own shade.
	w.hairShadow = options.shadow
		or function(x: number, y: number, z: number): number
			return above(x, y + (options.shade or 0.14), z) * 3
		end
	-- The same edge in front, for the picture: everything above it is in the shade.
	local area, last = {}, 0.4
	for i = 0, 28 do
		local x = 0.92 - i * 1.84 / 28
		local low, high, found = -0.6, 0.66, false
		for _ = 1, 9 do
			local middle = (low + high) / 2
			local z = Head.front(x, middle)
			if not z then
				break
			end
			found = true
			if w.hairShadow(x, middle, z) < 0 then
				high = middle
			else
				low = middle
			end
		end
		last = if found then (low + high) / 2 else last
		table.insert(area, -x)
		table.insert(area, last)
	end
	table.insert(area, 0.92)
	table.insert(area, 0.9)
	table.insert(area, -0.92)
	table.insert(area, 0.9)
	w.fringe = w.fringe or {}
	table.insert(w.fringe, 1, { area = area })
	return cap
end

function Hair.style(w: Any, front: Any, back: Any, look: Any?)
	local cap = table.clone(back.cap or {})
	local hair = Hair.new(w, { ringAt = cap.ring })
	for _, key in { "front", "side", "shade", "shadow" } do
		cap[key] = (front.line or {})[key]
	end
	hair:Cap(cap)
	back.back(w, hair, look)
	front.front(w, hair, look)
end

-- Bones for a thing that hangs in the hair (a clip, a bow): stiff on the bone of the chain that is nearest to the place.
function Hair.pin(chain: Any, index: number): Any
	return Bind.bone(chain.bones[index])
end

return Hair
