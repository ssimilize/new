--!native
--[[
	Plume: a wing of broad rounded feathers, each a body of its own, one lying over the next.

		Plume.put(w, {
			name      of the chain               root = Vector3, on her right side
			chains    those of another Plume.put: this one hangs on them (a second layer of feathers); sunk = studs away from `face`
			feathers  { { from, tip = Vector3, wide = half width, bend = studs it bows up }, ... }     the leading one first
			face      Vector3: where the wing looks to (default: away from her back, a little to the side)
			inner, outer = colours: of the root and of the ends;   edge = 0.55 of the way they meet, in a round lobe
			deep = 0.075 half the thickness;     line, sides, rings
			move      fn(i, s) -> CFrame for its two bones: 1 = the wing at its root, 2 = its outer half
			after     fn(shape, near, index): more to paint on a feather
		}) -> chains by side
		Plume.fly(o) -> move                  the usual way of a feather wing: it tips over until it looks back at whoever flies
			behind her and opens; o = { phase = 0 how much later it beats, beat = 26, tilt = 58, spread = 30 degrees its sweep
			opens, up = 0 degrees up in the flight, fold = 26 in a dive, idle = 1, seed }
]]
local Build = script.Parent
local Near = require(Build.Near)
local Puff = require(Build.Puff)
local Sweep = require(Build.Sweep)

type Any = any

local Plume = {}

local V = Vector3.new

function Plume.fly(w: Any, o: Any): any
	local Move = w.Move
	local late, power, tilt = o.phase or 0, o.beat or 26, o.tilt or 58
	local spread, up, fold, idle, seed = o.spread or 30, o.up or 0, o.fold or 26, o.idle or 1, o.seed or 0
	return function(i: number, s: any): CFrame
		local own, dt, flat, k, t = s.own, s.dt, s.flat, s.side, s.time
		local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * flat
		local strong = s.beat / 24 * flat * (1 - dive)
		local calm = (1 - flat) * idle
		local breath = math.sin(t * 1.5 - seed * 1.1)
		if i == 1 then
			local stroke = Move.beat(s.phase - late) * strong
			local tip = Move.spring(own, "tilt", flat * (tilt + (84 - tilt) * dive), 9, 0.55, dt)
			local wide = Move.spring(own, "wide", flat * spread * (1 - 1.6 * dive) + s.open * 12, 9, 0.5, dt)
			local lift = Move.spring(
				own,
				"lift",
				flat * (up - fold * dive * 0.4) + s.open * 5 + math.clamp(s.jolt.Y * 0.05, -10, 14),
				11,
				0.42,
				dt
			)
			local lean = Move.spring(own, "lean", math.clamp(s.turn * 0.06 * k, -10, 10), 8, 0.5, dt)
			-- A flutter now and then, as if she thought of flying.
			local flutter = (t + seed * 2.3) % 14
			local shaken = if flutter < 0.9 then math.sin(flutter * 27) * (0.9 - flutter) * 11 * calm else 0
			return Move.turn(tip, 0, 0)
				* Move.turn(0, k * wide, k * (lift + lean + power * stroke + 2.4 * breath * calm + shaken))
		end
		-- The outer half follows late, and bends under the air.
		local after = Move.beat(s.phase - late - 0.75) * strong
		return Move.turn(
			0,
			-k * 5 * after,
			k * (power * 0.6 * after + 2 * math.sin(t * 1.5 - seed * 1.1 - 0.7) * calm + 6 * dive)
		)
	end
end

function Plume.put(w: Any, o: Any): Any
	local root = o.root
	local face: Vector3 = (o.face or V(-0.55, 0.1, 1)).Unit
	local inner, outer, edge = o.inner, o.outer, o.edge or 0.55
	local few = w.far
	local lead = o.feathers[1]
	local half = root:Lerp(lead.tip, 0.45)
	local chains = o.chains or {}
	for side = 1, if o.chains then 2 else -1, -2 do
		local flip = V(side, 1, 1)
		chains[side] = w:Chain({
			name = o.name,
			kind = "own",
			side = side,
			above = "waist",
			points = { root * flip, half * flip, lead.tip * flip },
			move = o.move,
		})
	end
	local reach = o.reach or (lead.tip - root).Magnitude
	if o.bare then
		return chains
	end
	local shade = w.Cut.shade
	for n, one in o.feathers do
		local from: Vector3, tip: Vector3 = one.from, one.tip
		local way = tip - from
		local aside = face:Cross(way).Unit -- up along the wing
		if aside.Y < 0 then
			aside = -aside
		end
		local turned = if aside:Dot(way:Cross(face)) > 0 then 1 else -1
		local normal = way:Cross(aside).Unit
		normal = if normal:Dot(face) < 0 then -normal else normal
		local lift = face * ((n - 1) * -(if few then 0.075 else o.step or 0.045) - (o.sunk or 0))
		local bow = one.bend or 0.08
		local path = if one.path
			then { one.path[1] + lift, one.path[2] + lift, one.path[3] + lift, one.path[4] + lift }
			else {
				from + lift,
				from + way * 0.36 + aside * bow + lift,
				from + way * 0.72 + aside * bow * 0.9 + lift,
				tip + lift,
			}
		local wide = one.wide
		local shape = Sweep.make({
			path = path,
			wide = { wide * 0.55, wide * 0.9, wide * 1.06, wide * 0.98, wide * (one.blunt or 0.52) },
			deep = (o.deep or 0.075) * (if few then 1.7 else 1),
			out = face,
			sides = if few then 4 else o.sides or 8,
			rings = if few then 4 else o.rings or 7,
			ends = { 0, 1 },
			colour = outer,
		})
		local near = Near.line(path, 7, face)
		local long = way.Magnitude
		if inner ~= outer then
			w.Cut.split(shape, function(x, y, z)
				local d, t = near(math.abs(x), y, z)
				-- The light part ends in a round lobe on each feather.
				return ((one.edge or edge) - t) * long + 0.1 - 0.42 * d * d / wide
			end, inner)
		end
		if o.after then
			o.after(shape, near, n)
		end
		w:Put(shape, {
			name = "feather",
			pair = true,
			finish = o.finish or "matt",
			far = true,
			-- Thin things and the bold ink of the far figure: it would show through.
			line = if few then 0.017 else o.line or 0.03,
			tones = {
				level = 0,
				shine = 0,
				depth = 0.6,
				tint = function(colour: number): number
					return shade(colour, 0.6)
				end,
				drawn = function(x, y, z)
					local _, t, across = near(math.abs(x), y, z)
					-- What the feather above it throws on it, on the side one sees it from, and the root.
					local behind = (V(math.abs(x), y, z) - path[1]):Dot(normal) > 0
					local under = if n > 1 and behind then across * turned - wide * (0.42 + 0.3 * t) else -1
					return math.max(under, (0.13 - t) * long)
				end,
			},
			bind = function(x, y, z, to)
				local bones = chains[if x > 0 then 1 else -1].bones
				local p = V(math.abs(x), y, z)
				local own = w.Bind.soft(0.22, 0.68, (p - root).Magnitude / reach)
				to[1], to[2], to[3], to[4] = bones[1], 1 - own, bones[2], own
				return 2
			end,
		})
	end
	return chains
end

-- A whole wing as one draws it: long feathers side by side, their ends in steps along the lower edge, and short ones over
-- their roots, on both sides. It is laid out as seen from the front and then swept back in a bow, so that hair lies over it.
--		o = { name, from, to = { x, y } root and tip as seen from the front, long, short = colours, first = colour of the inner
--		half of the leading feather, ends, shorts = other lists of ends, feather = 0.081 half a feather, wide = 1, sweep = 0.4, z = 0.62, move }
local ENDS = { { 1, 0 }, { 0.92, -0.1 }, { 0.8, -0.185 }, { 0.655, -0.245 }, { 0.49, -0.27 } }
local SHORT = { { 0.73, -0.035 }, { 0.63, -0.125 }, { 0.48, -0.195 } }
function Plume.wing(w: Any, o: Any): Any
	local x0, y0 = o.from[1], o.from[2]
	local dx, dy = o.to[1] - x0, o.to[2] - y0
	local long = math.sqrt(dx * dx + dy * dy)
	local z0, sweep = o.z or 0.62, o.sweep or 0.4
	-- a = share of the way to the tip, b = share of its length towards the leading edge
	local function put(a: number, b: number): Vector3
		local x, y = x0 + dx * a - dy * b, y0 + dy * a + dx * b
		return V(x, y, z0 + sweep * math.max(0, x - 0.35) ^ 1.5)
	end
	local function row(ends: any, bow: number, wide: number, foot: number): any
		local list = {}
		for n, one in ends do
			local a, b = one[1], one[2]
			local a0, b0 = foot, -0.03 * (n - 1)
			local up = bow * (1 - 0.13 * (n - 1))
			local path = {
				put(a0, b0),
				put(a0 + (a - a0) * 0.36, b0 + (b - b0) * 0.3 + up),
				put(a0 + (a - a0) * 0.72, b0 + (b - b0) * 0.68 + up * 0.85),
				put(a, b),
			}
			list[n] = {
				from = path[1],
				tip = path[4],
				path = path,
				wide = wide * (1 - 0.05 * (n - 1)) * long,
				blunt = if n == 1 then 0.3 else 0.5,
			}
		end
		return list
	end
	local wide = o.wide or 1
	local ends, shorts = o.ends or ENDS, o.shorts or SHORT
	local main = row(ends, 0.085, (o.feather or 0.081) * wide, 0.06)
	for n, one in main do
		one.edge = if n == 1 and o.first then 0.66 else 0.3
	end
	local face = (o.face or V(-0.6, 0.1, 1)).Unit
	local chains = Plume.put(w, {
		name = o.name,
		root = put(0, 0),
		face = face,
		feathers = main,
		inner = o.first or o.long,
		outer = o.long,
		step = 0.03,
		deep = 0.06,
		sides = 6,
		rings = 6,
		move = o.move,
		bare = w.far,
	})
	if w.far then
		-- From afar single feathers are needles: there a wing is one sheet with a wavy edge, and a pale one on it.
		local origin, along, up = put(0, 0), put(1, 0), put(0.6, 0.4)
		local X = (along - origin).Unit
		local Z = X:Cross(up - origin).Unit
		local Y = Z:Cross(X)
		local real = (along - origin).Magnitude
		local frame = CFrame.fromMatrix(origin, X, Y, Z)
		local function sheet(line: any, deep: number, middle: any, colour: number, name: string, ink: any)
			-- Drawn along the top and back below: turned round, as the kit wants it.
			local round = {}
			for n, p in line do
				round[#line + 1 - n] = { p[1] * real, p[2] * real }
			end
			w:Put(
				Puff.at(
					Puff.make({
						line = round,
						deep = deep,
						rim = 1,
						steps = {},
						middle = { middle[1] * real, middle[2] * real },
						colour = colour,
					}),
					frame
				),
				{
					name = name,
					pair = true,
					finish = "matt",
					far = true,
					thin = false,
					line = ink,
					bind = function(x, y, z, to)
						local bones = chains[if x > 0 then 1 else -1].bones
						local own = w.Bind.soft(0.22, 0.68, (V(math.abs(x), y, z) - origin).Magnitude / real)
						to[1], to[2], to[3], to[4] = bones[1], 1 - own, bones[2], own
						return 2
					end,
				}
			)
		end
		local edge = { { 0, 0.05 }, { 0.36, 0.13 }, { 0.72, 0.125 }, { 0.95, 0.06 } }
		for n, one in ends do
			-- Each end is round; between two of them the edge goes in a little.
			table.insert(edge, { one[1] + 0.02, one[2] + 0.015 })
			table.insert(edge, { one[1] - 0.03, one[2] - 0.055 })
			table.insert(edge, { one[1] - (if n == #ends then 0.13 else 0.11), one[2] - 0.055 })
		end
		table.insert(edge, { 0.05, -0.1 })
		sheet(edge, 0.09, { 0.45, -0.06 }, o.long, "wing", 0.02)
		local pale = { { 0.02, 0.03 }, { 0.36, 0.1 }, { 0.62, 0.085 }, { 0.76, 0.02 } }
		if o.first then
			pale[3], pale[4] = { 0.7, 0.1 }, { 0.84, 0.05 }
		end
		for _, p in
			{
				{ 0.72, -0.07 },
				{ 0.62, -0.08 },
				{ 0.62, -0.16 },
				{ 0.5, -0.17 },
				{ 0.46, -0.24 },
				{ 0.3, -0.2 },
				{ 0.05, -0.07 },
			}
		do
			table.insert(pale, p)
		end
		sheet(pale, 0.13, { 0.4, -0.03 }, o.short, "pale", false)
	else
		Plume.put(w, {
			name = o.name,
			chains = chains,
			root = put(0, 0),
			reach = long,
			face = face,
			feathers = row(shorts, 0.075, (o.feather or 0.081) * 1.06 * wide, 0.03),
			inner = o.short,
			outer = o.short,
			step = 0.02,
			sunk = 0.04,
			deep = 0.125,
			sides = 6,
			rings = 5,
		})
	end
	return chains
end

return Plume
