--!native
--[[
	Mane: many locks from a few numbers. A hairstyle says where its rows of locks begin and how they fall; Mane sets them.

		Mane.set(hair, defaults) -> lock(name, wide, path, options)       hair:Lock with the same options for all of them
		                       more: rise = false: it stays down when power lifts all hair; hold = 0.4: that share of its way lies
		                       on the head and never leaves it (long hair, so that nobody is bald in a dive); soft = 0.9: so many
		                       studs above that it begins to follow (without it, hair with one chain for many locks tears there);
		                       along = path: its bones go this way instead: straight down the middle of all the locks that share them
		Mane.begin(w, hair, { own, line, shade, deep | dusk, much, lines, calm, light, glint, glintAt }, defaults) -> lock      clean locks in one go;
		                       glint = 0x: the ring of light of its Fan goes over the locks on the head too (glintAt = 52 degrees up)
		Mane.fall(w, { turn, low, waves ... }) -> path      a long lock from the crown to the hips
		Mane.on(w, turn, height, lift) -> place        Mane.flick(lock, w, { turn, high, reach, up, size })      a petal at the side
		Mane.row(lock, name, { turns, wide, path = fn(turn, i) -> { places }, options = table | fn(turn, i) })
		Mane.WIDE.broad | slim | leaf | strand                                how a lock swells and ends, times `size`
		Mane.wide(kind, size) -> { ... }
		Mane.glints(hair, colour, { { degrees wide, { turn, height }, ... } })      instead of the ring of light: strokes of
		                       a brush across the crown, swollen in the middle, sharp at both ends. colour: 0xRRGGBB or fn(before)
		Mane.fold(hair, colour, share)      every lock like folded paper: one half in this colour, cut off by a straight line
		Mane.dip(hair, colour, from, teeth)      ends dipped into colour with a jagged edge
		Mane.clean(hair, { shade = 0x|fn(before), deep = 0x|fn, lines = 1, calm = 0.04, light = 0x: a leaf of light on every lock })      instead of the kit's strands:
		                       one clean wedge of shade in a colour of its own, few thin lines, no light strand; `deep` is what
		                       lies under others (a lock's `dark`) and the inside. A lock may say its own `fine` = lines
		Mane.calm(hair, less)      the shade along every lock is so many studs narrower: smooth hair
		Mane.strand(hair, colour | fn(colour) -> colour)      the light strand of each lock
]]

local Flow = require(script.Parent.Flow)
local Shell = require(script.Parent.Shell)

local Tone = require(script.Parent.Tone)

local Mane = {}

local abs = math.abs

-- A place on the head, round at the crown.
local function on(w: any, turn: number, height: number, lift: number?): Vector3
	local up = math.max(math.sin(math.rad(height)), 0)
	return w.Hair.at(turn, height, (lift or 0) + Shell.DOME * up * up)
end
Mane.on = on

Mane.WIDE = {
	broad = { 0.36, 0.58, 0.6, 0.42, 0 }, -- strong until late, then a quick sharp end
	leaf = { 0.3, 0.56, 0.6, 0.38, 0.16, 0 }, -- a long end
	slim = { 0.2, 0.3, 0.28, 0.16, 0 },
	strand = { 0.1, 0.16, 0.14, 0.08, 0 },
	rope = { 0.3, 0.34, 0.34, 0.32, 0.26, 0 },
}

function Mane.wide(kind: string, size: number?): { number }
	local out = {}
	for i, v in Mane.WIDE[kind] do
		out[i] = v * (size or 1)
	end
	return out
end

function Mane.set(hair: any, defaults: any?): (string, any, any, any?) -> any
	return function(name, wide, path, options)
		local one = if defaults then table.clone(defaults) else {}
		for k, v in options or {} do
			one[k] = v
		end
		local way = {}
		for i, p in path do
			way[i] = if typeof(p) == "Vector3" then p else on(hair.w, p[1], p[2], p[3])
		end
		one.name, one.path = name, way
		one.wide = if type(wide) == "string" then Mane.wide(wide) else wide
		one.thick = one.thick or 0.5
		one.lines = one.lines or { 0.25 }
		one.bones = one.bones or 2
		if hair.w.far and one.ink == nil and hair.w.Lock.pick(one.wide, 0.4) < 0.3 then
			one.ink = false -- from afar a wisp would be nothing but its line
		end
		local bones = one.bones or 0
		if bones > 0 and not one.chain then
			-- No two locks are alike in the wind: they part from each other instead of moving like one board.
			hair.locks = (hair.locks or 0) + 1
			local a, b = math.sin(hair.locks * 2.4), math.sin(hair.locks * 1.7 + 1)
			one.stiff = (one.stiff or 0.7) * (1 + 0.22 * a)
			one.wind = (one.wind or 1) * (1 + 0.38 * b)
			one.heavy = (one.heavy or 0.25) * (1 + 0.24 * a * b)
		end
		if one.hold and not one.chain and bones > 0 then
			-- The first share of it lies on the head and stays there, only what hangs down swings.
			local shares = {}
			for i = 0, bones do
				shares[i + 1] = one.hold + (1 - one.hold) * i / bones
			end
			local chain = hair.w:Chain({
				name = "lock",
				above = "neck",
				points = hair.w.Lock.along(hair.w.Lock.soft(one.along or way, 8), shares),
				stiff = one.stiff or 0.7,
				damp = one.damp or 0.5,
				heavy = one.heavy or 0.25,
				wind = one.wind or 1,
				kind = if one.rise == false then "tail" else "hair",
			})
			-- (Where wide locks share one chain, a soft root: some of them hang a stud beside it.)
			one.chain = if one.soft then hair.w.Bind.chain(chain, one.soft) else chain
		end
		local bind = hair:Lock(one)
		if one.rise == false and type(bind) == "table" then
			bind.kind = "tail" -- when power lifts all hair it only stirs: something must stay on the head
		end
		return bind
	end
end

-- The usual beginning of a hairstyle: a colour for the shade and one for lines, clean locks, no ring of light.
function Mane.begin(w: any, hair: any, o: any, defaults: any?): any
	local base = w.colours.hair
	hair.ring = false
	local own = o.own or base
	hair.line = o.line or Tone.line(w, own, base, o.ink or 0x2A1038, 0.58)
	local much = o.much or 0.4
	Mane.clean(hair, {
		shade = o.shade or function(before)
			return Tone.mix(w, own, before, o.dusk or 0x4A2070, much)
		end,
		deep = o.deep or function(before)
			return Tone.mix(w, own, before, o.dusk or 0x4A2070, math.min(1, much * 1.5))
		end,
		lines = o.lines or 1,
		calm = o.calm,
		light = o.light,
		glint = o.glint,
		glintAt = o.glintAt,
	})
	return Mane.set(hair, defaults)
end

--[[
	The way of a long lock: from the crown over the head and down, in waves if one likes.
		Mane.fall(w, { turn, low, lift = 0.1, root = 84, peak = 0.05 (so much higher at the crown: a round head), from = 1 (how far its root goes around), spread = 1.1, back = 0.16 (studs it
		stands off below), waves = 0, much = 0.1, phase = 0, flick = 0, steps, belly (how far out halfway down),
		          out (how far it lies over the others below the head, too) }) -> path
	low: how far down it ends, from the middle of the head. A lock with it wants hold = 0.4 to 0.5.
]]
function Mane.fall(w: any, o: any): any
	local a = math.rad(o.turn)
	local s, k = math.sin(a), -math.cos(a)
	local head, lift, low, spread = w.M.head, o.lift or 0.1, o.low, o.spread or 1.1
	local side = if o.turn > 180 then -1 else 1
	local middle = 180
	local out = Vector3.new(s, 0, k) * (o.out or 0)
	-- With a belly it leaves the head at once: first in and then out would fold it.
	local neck = 1.02 + math.max((o.belly or 0) - 1.02, 0) * 0.62
	local rough = {
		on(w, middle + (o.turn - middle) * (o.from or 0.7), o.root or 84, lift + (o.peak or 0.05)),
		on(w, o.turn, 58, lift + 0.02),
		on(w, o.turn, 24, lift + 0.05),
		w.Hair.at(o.turn, -12, lift + 0.05),
		head + Vector3.new(s * neck, -0.96, k * 0.96 + (o.back or 0.16) * 0.5) + out,
	}
	if low < -1.3 then
		table.insert(
			rough,
			head
				+ Vector3.new(
					s * (o.belly or (1 + spread) / 2 * 1.02),
					(low - 0.96) / 2,
					k * 0.95 + (o.back or 0.16)
				)
				+ out
		)
	end
	table.insert(
		rough,
		head + Vector3.new(s * spread + side * (o.flick or 0), low, k * 0.95 + (o.back or 0.16) * 1.3) + out
	)
	local waves = o.waves or 0
	if waves == 0 then
		return rough
	end
	local steps = o.steps or math.ceil(waves * 5) + 4
	local curve = w.Lock.along(w.Lock.soft(rough, 8), steps + 1)
	local across = Vector3.new(-k, 0, s) -- along the head, level
	local much, phase = o.much or 0.1, o.phase or 0
	for i, p in curve do
		local t = (i - 1) / steps
		local open = math.clamp((t - 0.12) / 0.4, 0, 1)
		local turn = math.pi * 2 * (waves * t) + phase
		curve[i] = p
			+ across * (math.sin(turn) * much * open)
			+ Vector3.new(s, 0, k) * (math.cos(turn) * much * (o.swell or 0.45) * open)
	end
	return curve
end

--[[
	An end that stands off the head like a petal: from the crown over the skin, then outwards. Seen broad from before and behind.
		Mane.flick(lock, w, { turn, high, reach = 0.5, up = 0.1, size = 1, root = 40, lift = 0.1, name, ... options of the lock }) -> what it hangs on, its tip
]]
function Mane.flick(lock: any, w: any, o: any)
	local s = if o.turn > 180 then -1 else 1
	local a = math.rad(o.turn)
	local x, z = math.sin(a), -math.cos(a)
	local lift, reach, up, size = o.lift or 0.1, o.reach or 0.5, o.up or 0.1, o.size or 1
	local foot = on(w, o.turn, o.high, lift)
	local options = table.clone(o)
	-- Flat on the head, turned on its way out until its broad side looks up and forwards.
	options.twist = -(o.twist or 58) * s
	options.flat = true
	options.rise = false
	options.bones = o.bones or 1
	options.hold = o.hold or 0.5
	options.thick = o.thick or 0.3
	-- An end is short and light: it flutters where a long lock only sways.
	options.stiff = (o.stiff or 0.7) * 0.76
	options.wind = (o.wind or 1) * 1.25
	options.rings = o.rings or 9
	local wide = { 0.34, 0.58, 0.68, 0.68, 0.54, 0.3, 0 }
	for i, v in wide do
		wide[i] = v * size
	end
	local tip = foot + Vector3.new(x * reach * 1.15, -0.1 + up, z * reach * 1.15)
	local bind = lock(o.name or "flick", wide, {
		{ o.turn - s * (o.swing or 8), math.min(o.high + (o.root or 40), 84), lift * 0.8 },
		{ o.turn, o.high + 15, lift + 0.05 },
		foot + Vector3.new(x, -0.1, z) * 0.12,
		foot + Vector3.new(x * reach * 0.6, -0.12 + up * 0.15, z * reach * 0.6),
		tip,
	}, options)
	return bind, tip
end

function Mane.row(lock: any, name: string, row: any)
	for i, turn in row.turns do
		local o = row.options
		lock(
			name,
			if type(row.wide) == "function" then row.wide(turn, i) else row.wide,
			row.path(turn, i),
			if type(o) == "function" then o(turn, i) else o
		)
	end
end

function Mane.fold(hair: any, colour: any, share: number?)
	local w = hair.w
	local LIGHT = Vector3.new(0.5, 0.75, 0).Unit
	hair._strands = function(_, shape, curve, options, paint)
		local middle = curve[#curve // 2 + 1]
		local way = (curve[math.min(#curve // 2 + 2, #curve)] - curve[#curve // 2]).Unit
		local out = options.out or (middle - w.M.head)
		local across = way:Cross(out - way * out:Dot(way))
		local lit = options.lit or (if across:Dot(LIGHT) >= 0 then 1 else -1)
		local wide, covered = options.wide or 0.3, options.dark or 0
		local much = options.fold or share or 0
		local function half(p: number): number
			return w.Lock.pick(wide, math.clamp(p, 0, 1)) / 2
		end
		shape.rules = {
			{
				-- Broad at the root, a sharp wedge at the tip.
				field = function(_, _, _, _, _, _, p, q, h)
					if h < 0 then
						return 0.05
					end
					return math.max(
						(-q * lit - much - 0.62 * p) * math.max(half(p), 0.03),
						(covered - p) * shape.long
					)
				end,
				inside = function(_, _, _, _, _, _, before, p)
					local tone = if type(colour) == "function" then colour(before) else colour
					return if p < covered then w.Cut.shade(tone, 0.7) else tone
				end,
			},
		}
		-- The inside too: the kit would shade white hair in lavender.
		local h, f, c = shape.h, shape.f, shape.c
		local inner = w.Cut.shade(if type(colour) == "function" then colour(paint(0.5)) else colour, 0.7)
		for i = 1, #f, 3 do
			if h[f[i]] + h[f[i + 1]] + h[f[i + 2]] < -0.2 then
				c[i], c[i + 1], c[i + 2] = inner, inner, inner
			end
		end
	end
end

-- Ends as if dipped into colour, with a jagged edge like flames. A lock says `dip` = from where on (0..1), false = not at all.
function Mane.dip(hair: any, colour: number, from: number?, teeth: number?)
	local kit = hair._strands
	local cut = hair.w.Cut
	hair._strands = function(self, shape, curve, options, paint, line)
		kit(self, shape, curve, options, paint, line)
		local start = if options.dip == nil then from else options.dip
		if not start then
			return
		end
		local long, seed = shape.long, self.count
		local high = options.teeth or teeth or 0.22
		local function edge(q: number): number
			local t = q * 1.6 + 0.5 + seed * 0.37
			local saw = abs((t % 1) * 2 - 1) -- 1 at the points of the teeth
			return high * (saw ^ 1.3 - 0.45) * (if math.floor(t) % 2 == 0 then 1 else 0.6)
		end
		table.insert(shape.rules, {
			field = function(_, _, _, _, _, _, p, q)
				return ((p - start) * long + edge(q)) * 0.8
			end,
			inside = function(_, _, _, _, _, _, before)
				-- What was in the shade stays in it.
				local _, _, light = cut.toHsl(before)
				local _, _, base = cut.toHsl(paint(0))
				return if light < base - 0.04 then hair.w.Colour.mix(colour, 0x6A0E34, 0.3) else colour
			end,
		})
		local h, pp, f, c = shape.h, shape.p, shape.f, shape.c
		local inner = hair.w.Colour.mix(colour, 0x6A0E34, 0.42)
		for i = 1, #f, 3 do
			if
				h[f[i]] + h[f[i + 1]] + h[f[i + 2]] < -0.2
				and pp[f[i]] + pp[f[i + 1]] + pp[f[i + 2]] > start * 3
			then
				c[i], c[i + 1], c[i + 2] = inner, inner, inner
			end
		end
	end
end

function Mane.clean(hair: any, o: any)
	local w = hair.w
	local LIGHT = Vector3.new(0.5, 0.75, 0).Unit
	local cut, pick = w.Cut, w.Lock.pick
	local function tone(what: any, before: any): any
		return if type(what) == "function" then what(before) else what
	end
	local shade = o.shade or function(before)
		return cut.shade(before, 0.85)
	end
	local deep = o.deep or shade
	hair.shadeOf = shade
	local band: any, heart: any
	if o.glint and not w.far then
		band, heart = Flow.ring(w, { at = o.glintAt or 52 })
	end
	hair._strands = function(self, shape, curve, options, paint, line)
		local wide, long = options.wide or 0.3, shape.long
		local middle = curve[#curve // 2 + 1]
		local way = (curve[math.min(#curve // 2 + 2, #curve)] - curve[#curve // 2]).Unit
		local out = options.out or (middle - w.M.head)
		local across = way:Cross(out - way * out:Dot(way))
		local lit = options.lit or (if across:Dot(LIGHT) >= 0 then 1 else -1)
		local seed = self.count
		self.count += 1
		local both = options.flat -- a blade that shows both its sides
		local covered, calm = options.dark or 0, options.calm or o.calm or 0.04
		local function half(p: number): number
			return pick(wide, math.clamp(p, 0, 1)) / 2
		end
		local lean = 0.5 + 0.12 * math.sin(seed * 2.4)
		shape.rules = {
			{
				field = function(_, _, _, _, _, _, p, q, h)
					if h < 0 and not both then
						return 0.05
					end
					-- A wedge: nothing at the root, a third of the lock on its way down, the whole of the tip's dark side.
					local edge = 1 - lean * math.clamp(p * 2.6, 0, 1) ^ 0.8 * (1 - 0.3 * p)
					-- What lies above throws the shade of its points on it.
					local saw = if covered > 0
						then 0.12 * math.abs((q * 1.1 + seed * 0.37) % 1 * 2 - 1) - 0.06
						else 0
					return math.max(
						(-q * lit - edge) * half(p) - calm * (1 - p),
						(covered + saw - p) * long * 0.8
					)
				end,
				inside = function(_, _, _, _, _, _, before, p)
					return tone(if p < covered + 0.05 and covered > 0 then deep else shade, before)
				end,
			},
		}
		local width = pick(wide, 0.45)
		if width >= 0.26 and (options.fine or o.lines or 1) > 0 then
			-- Its strands: lines that run out, slips of a second tone beside them, a thread or two of light (Flow).
			local rows = Flow.set(seed * 2.3, Flow.many(width))
			local function strands(field: any): any
				return function(_, _, _, _, _, _, p, q, h)
					if h < 0 and not both then
						return -0.05
					end
					return field(rows, q, p, half(p), long)
				end
			end
			local mix = w.Colour.mix
			table.insert(shape.rules, {
				field = strands(Flow.slips),
				inside = function(_, _, _, _, _, _, before)
					return mix(before, tone(shade, before), 0.6)
				end,
			})
			table.insert(shape.rules, {
				field = strands(Flow.threads),
				inside = function(_, _, _, _, _, _, before)
					return mix(before, o.glint or cut.lit(before, 0), 0.3)
				end,
			})
			table.insert(shape.rules, {
				field = strands(Flow.lines),
				inside = function(_, _, _, _, _, _, before, p)
					return mix(before, line(p), 0.72)
				end,
			})
		end
		local light = if options.light == nil then o.light else options.light
		if light and width > 0.3 then
			-- A brush stroke of light near the root, on the side of the light.
			local a, b = math.max(0.14, covered + 0.08), 0.56 + 0.08 * math.sin(seed * 1.7)
			if o.glint then
				a, b = math.max(0.32, a), b + 0.18 -- below the ring
			end
			local broad = if o.glint then 0.1 else 0.17
			table.insert(shape.rules, {
				field = function(_, _, _, _, _, _, p, q, h)
					local t = (p - a) / (b - a)
					if t <= 0 or t >= 1 or (h < 0 and not both) then
						return -math.max(a - p, p - b, 0.02) * long
					end
					return (broad * math.sin(math.pi * t ^ 0.7) - math.abs(q - lit * (0.42 - 0.2 * t)))
						* half(p)
				end,
				inside = light,
			})
		end
		if band and covered < 1 and options.glint ~= false then
			-- The ring of light goes over everything that lies on the head, whatever it is made of.
			table.insert(shape.rules, 2, {
				field = band,
				inside = function(_, _, _, _, _, _, before)
					return w.Colour.mix(before, o.glint, 0.5)
				end,
			})
			table.insert(shape.rules, 3, { field = heart, inside = o.glint })
		end
		local h, f, c = shape.h, shape.f, shape.c
		for i = 1, #f, 3 do
			if h[f[i]] + h[f[i + 1]] + h[f[i + 2]] < -0.2 then
				local p = (shape.p[f[i]] + shape.p[f[i + 1]] + shape.p[f[i + 2]]) / 3
				local inner = tone(if both then shade else deep, paint(p))
				c[i], c[i + 1], c[i + 2] = inner, inner, inner
			end
		end
	end
end

function Mane.calm(hair: any, less: number)
	local kit = hair._strands
	hair._strands = function(self, shape, curve, options, paint, line)
		kit(self, shape, curve, options, paint, line)
		local shade = shape.rules[1]
		local field = shade.field
		shade.field = function(x, y, z, nx, ny, nz, p, q, h)
			return field(x, y, z, nx, ny, nz, p, q, h) - (if h < 0 then 0 else less)
		end
	end
end

-- The one light strand beside the lit edge of every lock in a colour of its own: on dark hair a paler one looks grey.
function Mane.strand(hair: any, colour: any)
	local kit = hair._strands
	hair._strands = function(self, shape, curve, options, paint, line)
		kit(self, shape, curve, options, paint, line)
		local many = #shape.rules
		if options.strands ~= false and many > 1 and hair.w.Lock.pick(options.wide or 0.3, 0.45) > 0.3 then
			shape.rules[many].inside = if type(colour) == "function"
				then function(_, _, _, _, _, _, _, p)
					return colour(paint(p))
				end
				else colour
		end
	end
end

function Mane.glints(hair: any, colour: any, strokes: any)
	local w = hair.w
	local HEAD = w.M.head
	local HX, HY, HZ = HEAD.X, HEAD.Y, HEAD.Z
	local sqrt, sin, max, min = math.sqrt, math.sin, math.max, math.min
	-- Every stroke is a row of numbers: its middle, how far it reaches, how broad it is, its places.
	local rows = {}
	for _, one in strokes do
		local path = {}
		for i = 1, #one - 1 do
			local p = one[i + 1]
			local a, e = math.rad(p[1]), math.rad(p[2])
			path[i] = Vector3.new(sin(a) * math.cos(e), sin(e), -math.cos(a) * math.cos(e))
		end
		local curve = if #path > 2 then w.Lock.soft(path, 4) else path
		local middle = curve[#curve // 2 + 1].Unit
		local half = math.rad(one[1]) / 2
		local row, reach = { 0, 0, 0, 0, half }, 0
		for _, p in curve do
			reach = max(reach, (p - middle).Magnitude)
			table.insert(row, p.X)
			table.insert(row, p.Y)
			table.insert(row, p.Z)
		end
		row[1], row[2], row[3], row[4] = middle.X, middle.Y, middle.Z, reach
		table.insert(rows, row)
	end
	hair._ring = function(_, shape)
		if hair.ring == false or w.far then
			return
		end
		w.Cut.split(shape, function(x, y, z, nx, ny, nz)
			x, y, z = x - HX, y - HY, z - HZ
			local r = sqrt(x * x + y * y + z * z)
			x, y, z = x / r, y / r, z / r
			local best = -9
			for _, row in rows do
				local half = row[5]
				local gap = half + row[4] - sqrt((x - row[1]) ^ 2 + (y - row[2]) ^ 2 + (z - row[3]) ^ 2)
				if gap <= max(best, -0.05) then
					best = max(best, gap)
					continue
				end
				local count = (#row - 5) // 3 - 1
				for i = 0, count - 1 do
					local o = 6 + i * 3
					local ax, ay, az = row[o], row[o + 1], row[o + 2]
					local bx, by, bz = row[o + 3] - ax, row[o + 4] - ay, row[o + 5] - az
					local px, py, pz = x - ax, y - ay, z - az
					local t = max(0, min(1, (px * bx + py * by + pz * bz) / (bx * bx + by * by + bz * bz)))
					local d = sqrt((px - bx * t) ^ 2 + (py - by * t) ^ 2 + (pz - bz * t) ^ 2)
					best = max(best, half * sin(math.pi * ((i + t) / count) ^ 0.8) - d)
				end
			end
			-- Only what looks outwards, and is not far out in a tip.
			return min(best * r, (nx * x + ny * y + nz * z - 0.3) * 0.4, 0.8 - abs(r - 1.1))
		end, colour)
	end
end

return Mane
