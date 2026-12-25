--!native
--[[
	Tail: one great mass of hair that hangs from a knot: a ponytail, twin tails. A body with grooves that swells, bends and ends
	in a hook; bands of shade and light run along it with the hair; a few locks part from it, so that it is no sausage.

		Tail.put(w, hair, {
			path = { Vector3 }      from the middle of the head        wide = { radius ... }      along the way
			mirror = false          to her other side
			bones = 4, stiff, damp, heavy, wind;  chain = one that is there already, or a binding;  move = fn(i, s): it moves by itself
			base, tip, tipFrom = 0.5, tipMuch = 1, lit = 0x        its colours
			up = Vector3            across the plane in which it swings; flat = 0.8: how thick it is that way
			sides = 12, rings = 30, strands = 10      so many lines run around it (Flow)
			bands = { { angle, wide, from, to, "shade" | "lit" } ... }      degrees around, degrees wide, along the way 0..1; bands of
			                        shade lie in grooves (there is a good set of them)
			dip = { colour, at, edge?, shade? }      from there on (0..1) it lies in paint: hard edge, bristle by bristle
			locks = { { from, to, side, out, size, up? } ... }      a lock that leaves it: where on the way it begins and ends (0..1),
			                        to which side (-1..1), so many studs away, how wide
		}) -> chain, tube
]]

local Flow = require(script.Parent.Flow)
local Tube = require(script.Parent.Tube)

local Tail = {}

local sin, max, min, rad = math.sin, math.max, math.min, math.rad
local TURN = math.pi * 2

Tail.BANDS = {
	{ 28, 46, 0.02, 0.96, "shade" },
	{ 118, 58, 0.05, 0.86, "shade" },
	{ 205, 40, 0.02, 0.92, "shade" },
	{ 292, 62, 0.08, 0.9, "shade" },
	{ 72, 17, 0.1, 0.66, "lit" },
	{ 164, 15, 0.18, 0.74, "lit" },
	{ 246, 20, 0.08, 0.6, "lit" },
	{ 340, 16, 0.2, 0.7, "lit" },
}

local function away(a: number, b: number): number
	local d = (a - b) % TURN
	return min(d, TURN - d)
end

-- Its half width in radians there: soft at its root, long and pointed at its end.
local function breadth(one: any, t: number): number
	local u = (t - one[3]) / (one[4] - one[3])
	if u <= 0 or u >= 1 then
		return 0
	end
	return rad(one[2]) / 2 * min(1, sin(math.pi * u ^ 0.75) * 1.25)
end

function Tail.put(w: any, hair: any, o: any): any
	local head = w.M.head
	local flip = if o.mirror then -1 else 1
	local path = {}
	for i, p in o.path do
		path[i] = head + Vector3.new(p.X * flip, p.Y, p.Z)
	end
	local chain = o.chain
		or w:Chain({
			name = "tail",
			above = "neck",
			points = w.Lock.along(w.Lock.soft(path, 6), (o.bones or 4) + 1),
			stiff = o.stiff or 0.3,
			damp = o.damp or 0.42,
			heavy = o.heavy or 0.45,
			wind = o.wind or 1,
			kind = if o.move then "own" else "tail",
			move = o.move,
		})
	local base, tip, from, much = o.base or hair.base, o.tip or hair.tip, o.tipFrom or 0.5, o.tipMuch or 1
	local dip = o.dip
	local function paint(p: number): any
		if dip and p > dip[2] then
			return dip[1]
		end
		local t = math.clamp((p - from) / max(1 - from, 0.01), 0, 1)
		return w.Colour.mix(base, tip, t * t * (3 - 2 * t) * much)
	end
	local bands = o.bands or Tail.BANDS
	local shape, tube = Tube.make(w, {
		path = path,
		wide = o.wide,
		sides = o.sides or 12,
		rings = o.rings or 30,
		flat = o.flat or 0.8,
		up = o.up,
		colour = paint,
		round = function(t, a)
			local r = 1
			for _, one in bands do
				if one[5] == "shade" then
					local b = breadth(one, t)
					if b > 0.02 then
						r -= 0.13 * max(1 - (away(a, rad(one[1]) * flip) / (b * 1.5)) ^ 2, 0)
					end
				end
			end
			return r
		end,
	})
	local shade, lit = hair.shadeOf, o.lit or w.Colour.mix(base, 0xFFFFFF, 0.45)
	if not w.far then
		local rules = {}
		local function band(kind: string, wider: number, inside: any)
			local own = {}
			for _, one in bands do
				if one[5] == kind then
					table.insert(own, one)
				end
			end
			table.insert(rules, {
				field = function(_, _, _, _, _, _, p, q, h)
					local a, best = math.atan2(h, q), -1
					local r = w.Lock.pick(o.wide, math.clamp(p, 0, 1))
					for _, one in own do
						local b = breadth(one, p)
						if b > 0 then
							best = max(best, (b - away(a, rad(one[1]) * flip)) * r + wider)
						end
					end
					return best
				end,
				inside = inside,
			})
		end
		local function dark(_, _, _, _, _, _, before)
			return if type(shade) == "function" then shade(before) else shade
		end
		band("shade", 0.012, hair.line)
		band("shade", 0, function(_, _, _, _, _, _, _, p)
			return dark(0, 0, 0, 0, 0, 0, paint(math.clamp(p, 0, 1)))
		end)
		band("lit", 0, function(_, _, _, _, _, _, before, p)
			return if type(lit) == "function" then lit(before, p) else lit
		end)
		-- Its strands go all the way around (Flow): q runs once around the tail.
		local long = 0
		for i = 2, #path do
			long += (path[i] - path[i - 1]).Magnitude
		end
		local lines = Flow.set((o.seed or 4) + #o.path, o.strands or 10)
		local function strand(field: any): any
			return function(_, _, _, _, _, _, p, q, h)
				local t = math.clamp(p, 0, 1)
				return field(lines, math.atan2(h, q) / math.pi, p, math.pi * w.Lock.pick(o.wide, t), long)
			end
		end
		table.insert(rules, {
			field = strand(Flow.slips),
			inside = function(_, _, _, _, _, _, before)
				return w.Colour.mix(before, dark(0, 0, 0, 0, 0, 0, before), 0.55)
			end,
		})
		table.insert(rules, {
			field = strand(Flow.threads),
			inside = function(_, _, _, _, _, _, before, p)
				return w.Colour.mix(before, if type(lit) == "function" then lit(before, p) else lit, 0.4)
			end,
		})
		table.insert(rules, {
			field = strand(Flow.lines),
			inside = function(_, _, _, _, _, _, before)
				return w.Colour.mix(before, hair.line, 0.6)
			end,
		})
		if dip then
			-- How far the paint has crept up: another bit in every bristle.
			local many, edge = 17, dip[3] or 0.34
			local function wet(p: number, q: number, h: number): (number, number)
				local cell = math.atan2(h, q) / TURN * many + 0.35 * sin(p * 21)
				local n = math.floor(cell)
				local u = cell - n - 0.5
				local far = (n * 0.618034) % 1
				return (p - dip[2]) * long + edge * (far - 0.5) - 1.1 * u * u, u
			end
			table.insert(rules, {
				field = function(_, _, _, _, _, _, p, q, h)
					return wet(p, q, h) + 0.035
				end,
				inside = dip[4] or hair.line,
			})
			table.insert(rules, {
				field = function(_, _, _, _, _, _, p, q, h)
					return (wet(p, q, h))
				end,
				inside = dip[1],
			})
			-- It is thick and wet: a dark groove here and there, and long thin lights beside them (broad ones were holes).
			table.insert(rules, {
				field = function(_, _, _, _, _, _, p, q, h)
					local d, u = wet(p, q, h)
					local n = math.floor(math.atan2(h, q) / TURN * many)
					return if n % 3 == 0 then min(d - 0.1, (0.1 - math.abs(u + 0.3)) * 0.3) else -0.1
				end,
				inside = dip[4] or hair.line,
			})
			table.insert(rules, {
				field = function(_, _, _, _, _, _, p, q, h)
					local a = math.atan2(h, q)
					local light = math.cos(a - 1.1 - 0.5 * (p - 0.66)) - 0.9955 - 0.42 * (p - 0.68) ^ 2
					local small = math.cos(a - 2.3) - 0.9975 - 0.6 * (p - 0.76) ^ 2
					return min((wet(p, q, h)) - 0.08, max(light, small) * 0.6)
				end,
				inside = w.Colour.mix(dip[1], 0xFFFFFF, 0.8),
			})
		end
		shape.rules = rules
	end
	w:Put(shape, {
		name = "tail",
		finish = hair.finish,
		bind = chain,
		home = "neck",
		tones = false,
		base = if w.far then nil else paint,
		thin = if w.far then false else nil,
		far = true,
	})
	local spine = w.Lock.along(w.Lock.soft(path, 8), 41)
	local up = o.up or Vector3.zAxis
	for _, one in o.locks or {} do
		local first, last, side, out, size = one[1], one[2], one[3], one[4], one[5]
		local own = {}
		for k = 0, 6 do
			local t = first + (last - first) * k / 6
			local i = math.clamp(math.floor(t * 40 + 1.5), 2, 40)
			local along = (spine[i + 1] - spine[i - 1]).Unit
			local across = along:Cross(up)
			across = if across.Magnitude > 0.05 then across.Unit else Vector3.xAxis
			local r = w.Lock.pick(o.wide, math.clamp(t, 0, 1))
			own[k + 1] = spine[i]
				+ across * side * flip * (r * 0.62 + out * (k / 6) ^ 2)
				+ up * (one[6] or 0) * r
		end
		hair:Lock({
			name = "part",
			path = own,
			wide = { size * 0.3, size * 0.9, size, size * 0.6, 0 },
			thick = 0.6,
			rings = 11,
			chain = chain,
			tipFrom = 0,
			tipMuch = 1,
			base = paint(first),
			tip = paint(min(last + 0.1, 1)),
			lines = { 0.2 },
		})
	end
	return chain, tube
end

return Tail
