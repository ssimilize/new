--!native
--!optimize 2
--[[
	Hair: what every hairstyle is made of. Places on the head are given as { turn, height, lift }: degrees around the head
	(0 = the middle of the face, 90 = above her right ear), degrees up from the level of the eyes, studs above the skin.

		local hair = Hair.new(w, { line = {...}, ring = true })
		hair:Cap({ front, back, lift })                a closed cap down to the hair line; the skin under it is left out
		hair:Lock({ path = { { turn, height, lift } | Vector3 }, wide, thick, chain = chain | bones = 3, ... })
		hair:Chain({ path, bones, stiff, damp, heavy, wind }) -> chain       bones several locks share
		Hair.at(turn, height, lift) -> Vector3                               in the space of the bind pose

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
		ringAt = options.ringAt or 47, -- degrees up
		ringWide = options.ringWide or 9,
		count = 0,
	}, Hair)
end

-- The bright ring: a band around the head whose edges are zigzag, painted over everything that is lit.
function Hair:_ring(shape: Any)
	if not self.ring then
		return
	end
	local at, wide = self.ringAt, self.ringWide
	Cut.split(shape, function(x, y, z, nx, ny, nz)
		local a, b, c = x - M.head.X, y - M.head.Y, z - M.head.Z
		local flat = math.sqrt(a * a + c * c)
		local up = math.deg(math.atan2(b, flat))
		local turn = math.atan2(a, -c)
		local saw = math.abs((turn * 7 / math.pi) % 2 - 1) * 9 -- teeth
		local far = math.sqrt(flat * flat + b * b)
		local outside = (nx * a + ny * b + nz * c) / math.max(far, 1e-6)
		local inside = wide * 0.5 - math.abs(up - at - saw + 4) * (1 + saw * 0.05)
		-- Only outsides near the head, and most of it in front.
		return math.min(inside, (outside - 0.55) * 30, (1.5 - far) * 60, (math.cos(turn - 0.25) + 0.55) * 14)
	end, function(_, _, _, _, _, _, colour)
		return Cut.lit(colour, 0.12)
	end)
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
	made.line = paint(self.line, Cut.shade(tip, 0.8))
	local shape, curve = Lock.make(made)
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
		finish = options.finish or "hair",
		bind = bind,
		home = "neck",
		tones = options.tones,
		line = options.ink,
		after = function(done: Any)
			self:_ring(done)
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
			colour = base,
			keep = function(x, y, z)
				return Head.field(x, y, z) > -0.09
			end,
		}
	)
	w:Put(cap, {
		name = "cap",
		finish = "hair",
		bind = "neck",
		line = options.ink,
		after = function(done: Any)
			self:_ring(done)
		end,
	})
	w:Cover(function(x: number, y: number, z: number): number
		return math.max(above(x - M.head.X, y - M.head.Y, z - M.head.Z) + 0.12, -0.05)
	end)
	-- A row of soft teeth under the hair line.
	w.hairShadow = options.shadow
		or function(x: number, y: number, z: number): number
			local saw = math.abs((x * 2.3 + 0.3) % 1 - 0.5) * 0.3
			return above(x, y + (options.shade or 0.14) + saw, z) * 3
		end
	return cap
end

-- Bones for a thing that hangs in the hair (a clip, a bow): stiff on the bone of the chain that is nearest to the place.
function Hair.pin(chain: Any, index: number): Any
	return Bind.bone(chain.bones[index])
end

return Hair
