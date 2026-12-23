--!native
--!optimize 2
--[[
	Rope: hair that winds: ringlets, corkscrew coils, locs, thin box braids. A tube whose surface is formed and painted as a
	spiral or a plait, so that it stays cheap; many of them make a head.

		Rope.put(w, hair, {
			kind = "coil"        one fat spiral (ringlets, springs): turns = windings on its way, bump = 0.24 how deep they are
			       "loc"         round and a little uneven, a long stroke of light
			       "plait"       strands from both sides in turn: turns = how many a side
			path, wide = { radius ... }, rings, sides = 7, turns = 3, hand = 1 | -1, blunt = true
			base, tip, tipFrom, tipMuch, shade, line, lit (a stroke of light on every winding), deep = 0.05, dark = 0
			chain | bones, stiff, damp, heavy, wind, rise, hold (as Mane), name, ink, far, finish, flat, up
		}) -> chain, tube      tube.at(t) -> CFrame, radius: for rings and beads
		Rope.over(w, { { turn, height, lift = 0.1 } ... }, { low = -1.4, wave = 0.05, seed, out = 0 }) -> path
		      over the head through these places, then straight down to a height (from the middle of the head); out: it leans so
		      many studs away from her on the way down
]]

local Mane = require(script.Parent.Mane)
local Tube = require(script.Parent.Tube)

local Rope = {}

local sin, cos, abs, max, min, floor, pi =
	math.sin, math.cos, math.abs, math.max, math.min, math.floor, math.pi
local LX, LY, LZ = 0.46, 0.79, -0.4

function Rope.over(w: any, places: any, o: any): any
	local path = {}
	local HEAD = w.M.head
	for i, p in places do
		path[i] = Mane.on(w, p[1], p[2], p[3] or 0.1)
	end
	local last = path[#path]
	local low = HEAD.Y + (o.low or -1.4)
	local way = Vector3.new(last.X - HEAD.X, 0, last.Z - HEAD.Z)
	way = if way.Magnitude > 0.01 then way.Unit else Vector3.zAxis
	local side = Vector3.new(-way.Z, 0, way.X)
	local wave, seed = o.wave or 0.05, o.seed or 0
	local many = math.max(2, math.ceil((last.Y - low) / 0.4))
	for i = 1, many do
		local t = i / many
		local sway = side * (math.sin(t * 4 + seed) - math.sin(seed)) * wave + way * ((o.out or 0) * t)
		table.insert(path, Vector3.new(last.X, last.Y + (low - last.Y) * t, last.Z) + sway)
	end
	return path
end

function Rope.put(w: any, hair: any, o: any): (any, any)
	local mix = w.Colour.mix
	local kind, turns, hand = o.kind or "coil", o.turns or 3, o.hand or 1
	local path = {}
	for i, p in o.path do
		path[i] = if typeof(p) == "Vector3" then p else w.Hair.at(p[1], p[2], p[3] or 0)
	end
	local base, tip, from, much = o.base or hair.base, o.tip or hair.tip, o.tipFrom or 0.5, o.tipMuch or 1
	local function tone(p: number): any
		local t = math.clamp((p - from) / max(1 - from, 0.01), 0, 1)
		return mix(base, tip, t * t * (3 - 2 * t) * much)
	end
	local shade = o.shade or hair.shadeOf or function(before)
		return w.Cut.shade(before, 0.85)
	end
	local function under(before: any): any
		return if type(shade) == "function" then shade(before) else shade
	end
	local wide = if type(o.wide) == "table" then o.wide else { o.wide, o.wide }
	local bump = o.bump or (if kind == "coil" then 0.26 elseif kind == "plait" then 0.3 else 0.08)
	-- Where in a winding a place is: 0..1, 0 in the groove.
	local function phase(t: number, a: number): number
		if kind == "plait" then
			return (t * turns + (if sin(a) > 0 then 0 else 0.5) + abs(cos(a)) * 0.34) % 1
		elseif kind == "loc" then
			return (t * turns + hand * a / (pi * 2) * 0.5 + 0.13 * sin(t * 17)) % 1
		end
		return (t * turns + hand * a / (pi * 2)) % 1
	end
	local function swell(t: number, a: number): number
		return 1 - bump + bump * 1.25 * sin(pi * phase(t, a)) ^ 0.7
	end
	local shape, tube = Tube.make(w, {
		path = path,
		wide = wide,
		sides = o.sides or 7,
		rings = o.rings or (if kind == "plait" then math.ceil(turns * 2) else math.ceil(turns * 4) + 1),
		blunt = o.blunt ~= false,
		flat = o.flat,
		up = o.up,
		round = if w.far then nil else swell,
		colour = function(t)
			return tone(t)
		end,
	})
	local long, dark, deep = shape.long, o.dark or 0, o.deep or 0.05
	local function radius(p: number): number
		return w.Lock.pick(wide, math.clamp(p, 0, 1))
	end
	local step = long / max(turns, 0.1)
	if not w.far then
		local rules = {}
		local function add(field: any, inside: any)
			table.insert(rules, { field = field, inside = inside })
		end
		local function at(p: number, q: number, h: number): number
			return phase(p, math.atan2(h, q))
		end
		-- The whole rope in its shade, and the lower third of every winding.
		add(function(_, _, _, nx, ny, nz, p, q, h)
			local lit = nx * LX + ny * LY + nz * LZ
			local f = at(p, q, h)
			local own = if kind == "loc" then -1 else (f - 0.66 + 0.2 * (0.4 - lit)) * step * 0.7
			return max((deep - lit) * radius(p) * 0.9, own, (dark - p) * long)
		end, function(_, _, _, _, _, _, before)
			return under(before)
		end)
		if kind == "loc" then
			-- Smooth: one long stroke of light and two lines that follow it.
			if o.lit then
				add(function(_, _, _, _, _, _, p, q, h)
					local t = (p - 0.08) / 0.46
					if t <= 0 or t >= 1 or h < 0 then
						return -0.1
					end
					return 0.034 * sin(pi * t) - abs(q - 0.1) * radius(p)
				end, o.lit)
			end
			for k = -1, 1, 2 do
				local a, b = 0.3 - 0.16 * k, 0.86 - 0.1 * k
				add(function(_, _, _, _, _, _, p, q, h)
					local t = (p - a) / (b - a)
					if t <= 0 or t >= 1 or h < 0 then
						return -0.1
					end
					return (o.lineWide or 0.011) * sin(pi * t) - abs(q - 0.5 * k) * radius(p)
				end, o.line or hair.line)
			end
		else
			if o.lit then
				add(function(_, _, _, nx, ny, nz, p, q, h)
					local lit = nx * LX + ny * LY + nz * LZ
					local f = at(p, q, h)
					return min(
						(lit - 0.8) * radius(p) * 1.2,
						(0.13 - abs(f - 0.36)) * step * 0.7,
						(p - dark) * long
					)
				end, o.lit)
			end
			-- The groove.
			local width = o.lineWide or 0.018
			add(function(_, _, _, nx, ny, nz, p, q, h)
				local f = at(p, q, h)
				local lit = nx * LX + ny * LY + nz * LZ
				return width * (1.15 - 0.4 * lit) - min(f, 1 - f) * step * 0.72
			end, o.line or hair.line)
		end
		shape.rules = rules
	end
	local bind: any = "neck"
	if o.chain then
		bind = o.chain
	elseif (o.bones or 0) > 0 then
		local shares = {}
		local hold = o.hold or 0
		for i = 0, o.bones do
			shares[i + 1] = hold + (1 - hold) * i / o.bones
		end
		bind = w:Chain({
			name = "rope",
			above = "neck",
			points = w.Lock.along(w.Lock.soft(path, 8), shares),
			stiff = o.stiff or 0.6,
			damp = o.damp or 0.5,
			heavy = o.heavy or 0.3,
			wind = o.wind or 1,
			kind = if o.rise == false then "tail" else "hair",
		})
	end
	w:Put(shape, {
		name = o.name or "rope",
		finish = o.finish or hair.finish,
		bind = bind,
		home = "neck",
		tones = false,
		line = o.ink,
		thin = false,
		far = o.far,
	})
	return bind, tube, floor(turns)
end

return Rope
