--!native
--[[
	Curl: round hair: ringlets, coils, the thick curls of a tail, plaits, a bun. A tube along a curve, painted: hard shade on
	what looks away from the light, a few lines that follow it, both ends closed.

		Curl.put(hair, {
			name, path = { places or Vector3 }, wide = { radius ... }, flat = 1 (height of its section), sides = 9, rings = 14
			chain | bind | bones = 2, stiff, damp, heavy, wind, rise = false
			base, tip, tipFrom = 0.5, tipMuch = 1      its colour on the way
			shade = fn(before)|0x, deep = 0.1 (from -1 all lit to 1 all dark), lines = { across -1..1 ... }, strands = false (none), line = 0x, glow = 0x (a
			stroke of light), dark = 0 (the first share of the way lies in the shade of others)
		}) -> chain
			away = 1: from afar it is thinned like everything else (small ones among many)
		Curl.roll(hair, { turn, height, lift = 0, r = 0.27 (of the roll), wide = 0.2, thick = 0.4 (of its width), turns = 1.0, lean =
			degrees it is turned around its way out, drift = 0.1 (its end moves aside), reach = 0 (first so far
			out), small = 0.5 (how much tighter it gets), long = 1 (stretched down the head), rings = 12, ... as put })
			      a broad band of hair that comes out of the head and rolls over and in: from the side a C, from the front a band
		Curl.helix(path, { r = radius | { ... }, turns, from = degrees, hand = 1, steps = 8 a turn }) -> path      a coil around a curve
]]

local Flow = require(script.Parent.Flow)
local Tube = require(script.Parent.Tube)

local Curl = {}

local sin, cos, abs, max, min = math.sin, math.cos, math.abs, math.max, math.min
local LX, LY, LZ = 0.46, 0.79, -0.4

function Curl.helix(w: any, path: any, o: any): any
	local steps = math.ceil((o.steps or 8) * o.turns)
	local curve = w.Lock.along(w.Lock.soft(path, 8), steps + 1)
	local out, side = {}, nil
	for i, p in curve do
		local way = (curve[min(i + 1, #curve)] - curve[max(i - 1, 1)]).Unit
		if not side then
			side = way:Cross(if abs(way.Y) > 0.9 then Vector3.zAxis else Vector3.yAxis).Unit
		else
			side = (side - way * side:Dot(way)).Unit
		end
		local up = way:Cross(side)
		local t = (i - 1) / steps
		local a = math.rad((o.from or 0) + 360 * o.turns * t) * (o.hand or 1)
		local r = w.Lock.pick(if type(o.r) == "table" then o.r else { o.r, o.r }, t)
		out[i] = p + side * (cos(a) * r) + up * (sin(a) * r)
	end
	return out
end

function Curl.put(hair: any, o: any): any
	local w = hair.w
	local mix, cut = w.Colour.mix, w.Cut
	local path = {}
	for i, p in o.path do
		path[i] = if typeof(p) == "Vector3" then p else w.Hair.at(p[1], p[2], p[3] or 0)
	end
	local base, tip, from, much = o.base or hair.base, o.tip or hair.tip, o.tipFrom or 0.5, o.tipMuch or 1
	local function paint(p: number): any
		local t = math.clamp((p - from) / max(1 - from, 0.01), 0, 1)
		return mix(base, tip, t * t * (3 - 2 * t) * much)
	end
	local shade = o.shade or hair.shadeOf or function(before)
		return cut.shade(before, 0.85)
	end
	local function under(before: any): any
		return if type(shade) == "function" then shade(before) else shade
	end
	local shape = Tube.make(w, {
		path = path,
		wide = o.wide,
		sides = o.sides or 9,
		rings = o.rings or 14,
		flat = o.flat,
		up = o.up,
		blunt = o.blunt,
		colour = function(t)
			return if w.far then paint(t) else under(paint(t))
		end,
	})
	local wide, long, dark, deep = o.wide, shape.long, o.dark or 0, o.deep or 0.08
	if type(wide) ~= "table" then
		wide = { wide, wide }
	end
	local function pick(list: any, p: number): number
		return w.Lock.pick(list, math.clamp(p, 0, 1)) -- a pixel at the rim may lie a little outside
	end
	if not w.far then
		local rules = {}
		table.insert(rules, {
			field = function(_, _, _, nx, ny, nz, p)
				local r = pick(wide, p)
				return max((deep - nx * LX - ny * LY - nz * LZ) * r * 0.9, (dark - p) * long)
			end,
			inside = function(_, _, _, _, _, _, before)
				return under(before)
			end,
		})
		-- Its strands follow it all around (Flow); a thin curl has too little room for them.
		local middle = pick(wide, 0.5)
		local many = if o.strands == false then 0 else math.clamp(math.floor(middle * 22), 0, 7)
		if many > 1 then
			hair.curls = (hair.curls or 0) + 1
			local rows = Flow.set(hair.curls * 1.7, many)
			local function strand(field: any): any
				return function(_, _, _, _, _, _, p, q, h)
					return field(rows, math.atan2(h, q) / math.pi, p, math.pi * pick(wide, p), long)
				end
			end
			table.insert(rules, {
				field = strand(Flow.slips),
				inside = function(_, _, _, _, _, _, before)
					return mix(before, under(before), 0.6)
				end,
			})
			table.insert(rules, {
				field = strand(Flow.threads),
				inside = function(_, _, _, _, _, _, before)
					return mix(before, o.glow or cut.lit(before, 0), 0.32)
				end,
			})
			table.insert(rules, {
				field = strand(Flow.lines),
				inside = function(_, _, _, _, _, _, before)
					return mix(before, o.line or hair.line, 0.6)
				end,
			})
		end
		for i, at in o.lines or { -0.2 } do
			local a, b = 0.06 + 0.06 * i, 0.94 - 0.13 * i
			table.insert(rules, {
				field = function(_, _, _, _, _, _, p, q, h)
					local t = (p - a) / (b - a)
					if t <= 0 or t >= 1 then
						return -max(a - p, p - b) * long - 0.001
					end
					return if h < 0 then -0.1 else 0.012 * sin(math.pi * t) - abs(q - at) * pick(wide, p)
				end,
				inside = o.line or hair.line,
			})
		end
		if o.glow then
			table.insert(rules, {
				field = function(_, _, _, nx, ny, nz, p)
					local r = pick(wide, p)
					local t = (p - 0.12) / 0.7
					if t <= 0 or t >= 1 then
						return -0.1
					end
					return (nx * LX + ny * LY + nz * LZ - 0.955) * r * 2.2 * sin(math.pi * t)
				end,
				inside = o.glow,
			})
		end
		shape.rules = rules
	end
	local bind: any = o.bind or "neck"
	if o.chain then
		bind = o.chain
	elseif (o.bones or 0) > 0 then
		bind = w:Chain({
			name = "curl",
			above = o.above or "neck",
			points = w.Lock.along(w.Lock.soft(path, 6), o.bones + 1),
			stiff = o.stiff or 0.7,
			damp = o.damp or 0.5,
			heavy = o.heavy or 0.25,
			wind = o.wind or 1,
			kind = if o.rise == false then "tail" else "hair",
		})
	end
	w:Put(shape, {
		name = o.name or "curl",
		finish = o.finish or hair.finish,
		bind = bind,
		home = "neck",
		tones = false,
		line = o.ink,
		thin = if w.far then o.away or false else o.thin, -- few faces already: thinned again a curl breaks into shards
		base = if w.far then nil else paint,
		far = o.far,
	})
	return bind
end

function Curl.roll(hair: any, o: any): any
	local w = hair.w
	local a, e = math.rad(o.turn), math.rad(o.height)
	local out = Vector3.new(sin(a) * cos(e), sin(e), -cos(a) * cos(e))
	local foot = w.Hair.at(o.turn, o.height, o.lift or 0)
	-- Down the head; on the crown away from its middle.
	local down = Vector3.new(0, -1, 0)
	down = down - out * down:Dot(out)
	down = if down.Magnitude > 0.05 then down.Unit else Vector3.new(sin(a), 0, -cos(a))
	local lean = math.rad(o.lean or 0)
	down = CFrame.fromAxisAngle(out, lean):VectorToWorldSpace(down)
	local side = out:Cross(down)
	local r, turns = o.r or 0.27, o.turns or 1
	local many = 14
	local path = {}
	local from = math.rad(-74)
	local function at(f: number, size: number): Vector3
		return down * (-cos(f) * size * (o.long or 1)) + out * (sin(f) * size)
	end
	local middle = foot - at(from, r)
	for i = 0, many do
		local t = i / many
		path[i + 1] = middle
			+ at(from + math.pi * 2 * turns * t, r * (1 - 0.5 * t * t))
			+ side * ((o.drift or 0.1) * t * t)
	end
	local way = (path[2] - path[1]).Unit
	local own = table.clone(o)
	local wide = o.wide or 0.2
	own.path = path
	if type(o.whole) == "function" and (o.bones or 0) == 0 then
		own.bind = o.whole(middle) -- Act.heap: it goes with the others and keeps its form
	end
	own.wide = if type(wide) == "table" then wide else { wide * 0.7, wide, wide, wide * 0.95, wide * 0.7 }
	own.flat, own.up = o.thick or 0.4, way:Cross(side)
	own.sides, own.rings = o.sides or 6, o.rings or 12
	return Curl.put(hair, own)
end

return Curl
