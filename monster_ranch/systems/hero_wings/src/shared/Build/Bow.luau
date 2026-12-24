--!native
--[[
	Bow: a satin bow as cloth, large enough to fly with or small enough for a glove: loops like fat drops with folds that run out
	of the knot, one broad band of light across them, a slim opening in which one sees the dark inside; ends cut like the tail
	of a swallow; a knot like a pillow. All painting is made here, so `tones = false` in w:Put.

		Bow.satin(w, colour) -> { base, light, deep, inside }       sharp steps of one colour, as satin shines
		Bow.loop(w, {
			path = { Vector3 }           from the knot to its round end;   out = Vector3, where its back looks (0, 0, 1)
			wide, deep                   lists: half its height and half its thickness, spread evenly over the way
			satin                        from Bow.satin
			folds = { { v, t, half } }   creases: at that share of the height (-1 .. 1), so far along the way, half as wide at the knot
			band = { t, half } or false  the band of light: where along the way, half its width in studs
			lens = { from, to, v, half, dent } or nil    the opening, on the side away from `out`; dent = how deep it lies
			low = -0.68                  below that share of the height it lies in the shade
			sides, rings
		}) -> shape                      its corners know p = along, q = up and down, h = towards `out`
		Bow.tail(w, { path, wide = { half widths }, across = Vector3, notch = 0.2, satin, band, steps, thick }) -> shape, chain points of the path
		Bow.knot(w, at, half: Vector3, satin, cell) -> shape
]]
local Build = script.Parent
local Leaf = require(Build.Leaf)
local Sweep = require(Build.Sweep)
local Lay = require(game:GetService("ReplicatedStorage").Systems.HeroWear.Build.Lay)

local Bow = {}

local V = Vector3.new
local abs, max, min, sin, cos, pi = math.abs, math.max, math.min, math.sin, math.cos, math.pi

function Bow.satin(w: any, colour: number): any
	local mix = w.Colour.mix
	local base, light = colour, mix(colour, 0xFFFFFF, 0.36)
	if w.Colour.bright(colour) > 0.8 then
		-- White satin: the cloth itself is a little deeper, or nothing would shine on it.
		base, light = mix(colour, Lay.tone(colour), 0.45), mix(colour, 0xFFFFFF, 0.7)
	end
	local deep = Lay.tone(base)
	return { base = base, light = light, deep = deep, inside = Lay.tone(deep) }
end

local function tinted(satin: any): any
	-- The shade keeps apart what is light and what is not.
	local pale = Lay.tone(satin.light)
	return function(_, _, _, _, _, _, colour)
		return if colour == satin.light then pale else satin.deep
	end
end

local function even(list: { number }): any
	local at = {}
	for i = 1, #list do
		at[i] = (i - 1) / (#list - 1)
	end
	return at
end

function Bow.loop(w: any, o: any): any
	local Cut, satin, lens = w.Cut, o.satin, o.lens
	local out: Vector3 = (o.out or Vector3.zAxis).Unit
	local folds = o.folds or {}
	local shape, way = Sweep.make({
		path = o.path,
		wide = o.wide,
		deep = o.deep,
		out = out,
		sides = o.sides or 20,
		rings = o.rings or 12,
		ends = { 0, 1 },
		colour = satin.base,
		place = true,
	})
	shape._hull = nil -- (the net is bent below: its ink follows the bent one)
	local long = 0
	for i = 2, #way do
		long += (way[i] - way[i - 1]).Magnitude
	end
	local wide = w.Field.curve(even(o.wide), o.wide)
	local function crease(t: number, v: number): number
		local best = 0
		for _, one in folds do
			local far = abs(v - one[1]) * wide(t)
			best = max(best, max(0, 1 - far / 0.09) * max(0, 1 - t / one[2]))
		end
		return best
	end
	for n = 1, #shape.x do
		local t, v, h = shape.p[n], shape.q[n], shape.h[n]
		local by = -math.sign(h) * 0.35 * crease(t, v) * (o.sunk or 0.1)
		if lens and h < 0 then
			local a = (t - (lens[1] + lens[2]) / 2) / ((lens[2] - lens[1]) / 2)
			local b = (v - lens[3]) * wide(t) / (lens[4] * 1.25)
			by += lens[5] * w.Bind.soft(1.1, 0.35, math.sqrt(a * a + b * b))
		end
		shape.x[n] += out.X * by
		shape.y[n] += out.Y * by
		shape.z[n] += out.Z * by
	end
	shape:Touch()

	local tint = tinted(satin)
	-- The band bows at every fold, as light does on creased cloth.
	local band = if o.band == nil then { 0.7, 0.1 } else o.band
	if band then
		Cut.split(shape, function(_, _, _, _, _, _, t, v)
			local step = 0
			for i, one in folds do
				-- (A soft wave over the crease, no jump: a jump reads as a flash of lightning.)
				step += (if i % 2 == 1 then 0.022 else -0.022) * w.Bind.soft(-0.16, 0.16, v - one[1])
			end
			return band[2] * (0.72 + 0.28 * cos(v * 2.6)) - abs(t - band[1] - step + 0.07 * v * v) * long
		end, satin.light)
	end
	local low = o.low or -0.68
	Cut.split(shape, function(_, _, _, _, _, _, t, v, h)
		local wave = (low + 0.05 * sin(t * 9) - v) * wide(t)
		-- What the knot throws, and the side of the loop that turns away below.
		return max(wave, 0.09 * long ^ 0.5 - t * long, if h < 0 then wave + 0.03 else -1)
	end, tint)
	local function fold(more: number, reach: number): any
		return function(_, _, _, _, _, _, t, v)
			local best = -0.3
			for _, one in folds do
				local much = 1 - t / (one[2] * reach)
				best = max(
					best,
					if much < 0
						then much * long
						else one[3] * more * much ^ 0.7 - abs((v - one[1] - 0.1 * t * one[1]) * wide(t))
				)
			end
			return best
		end
	end
	Cut.split(shape, fold(1, 1), tint)
	if not w.far then
		Cut.split(shape, fold(0.3, 0.72), w.ink)
	end
	if lens then
		local function opening(t: number, v: number, h: number): number
			if h > 0 then
				return -0.3
			end
			local s = (t - lens[1]) / (lens[2] - lens[1])
			if s <= 0 or s >= 1 then
				return max(-0.3, -min(abs(t - lens[1]), abs(t - lens[2])) * long - 0.01)
			end
			return lens[4] * sin(pi * s ^ 1.25) ^ 0.85 - abs((v - lens[3]) * wide(t))
		end
		local line = if w.far then 0 else 0.015
		if line > 0 then
			Cut.split(shape, function(_, _, _, _, _, _, t, v, h)
				return opening(t, v, h) + line
			end, w.ink)
		end
		Cut.split(shape, function(_, _, _, _, _, _, t, v, h)
			return opening(t, v, h) - line
		end, satin.inside)
		-- The far wall inside catches a little light at the bottom of the opening.
		Cut.split(shape, function(_, _, _, _, _, _, t, v, h)
			return min(opening(t, v, h) - line, (lens[3] - v) * wide(t) - lens[4] * 0.25)
		end, satin.deep)
	end
	return shape
end

function Bow.tail(w: any, o: any): (any, { Vector3 })
	local Cut, satin = w.Cut, o.satin
	local far = w.far
	local mid = Leaf.edge(o.path)
	local across: Vector3 = (o.across or Vector3.xAxis).Unit
	local half = w.Field.curve(even(o.wide), o.wide)
	local notch = o.notch or 0.2
	local long = 0
	local line = {}
	for i = 0, 16 do
		line[i + 1] = mid(i / 16)
		if i > 0 then
			long += (line[i + 1] - line[i]).Magnitude
		end
	end
	local steps = o.steps or 8
	local shape = Leaf.make({
		at = function(u, v)
			local e = v * 2 - 1
			-- Cut like the tail of a swallow; only the last pieces of the way are drawn up for it.
			local cut = notch / long * (1 - abs(e)) * w.Bind.soft(0.55, 1, u)
			local t = u - cut
			local wave = (o.wave or 0) * sin(e * pi) * min(1, u * 2)
			local at = mid(t) + across * (e * half(t))
			local way = (mid(min(t + 0.03, 1)) - mid(max(t - 0.03, 0))).Unit
			return at + across:Cross(way) * wave
		end,
		cells = { if far then 3 else steps, if far then 2 else 4 },
		thick = if far then 0.07 else o.thick or 0.035,
		colour = satin.base,
		crisp = 45,
	})
	-- Where a place lies: along the way 0..1, beside its middle in studs.
	local function spot(x: number, y: number, z: number): (number, number)
		local p = V(x, y, z)
		local best, t = math.huge, 0
		for i = 1, 16 do
			local a, d = line[i], line[i + 1] - line[i]
			local s = math.clamp((p - a):Dot(d) / d:Dot(d), if i == 1 then -1 else 0, 1)
			local miss = (p - a - d * s)
			local far_ = miss:Dot(miss)
			if far_ < best then
				best, t = far_, (i - 1 + s) / 16
			end
		end
		return t, (p - mid(t)):Dot(across)
	end
	local tint = tinted(satin)
	local band = if o.band == nil then { 0.55, 0.09 } else o.band
	if band then
		Cut.split(shape, function(x, y, z)
			local t, e = spot(x, y, z)
			return band[2] - abs((t - band[1]) * long + 0.45 * e * (o.side or 1))
		end, satin.light)
	end
	Cut.split(shape, function(x, y, z)
		local t, e = spot(x, y, z)
		-- One long fold that runs out of the knot, the edge away from the light, and what the bow throws on it.
		local fold = 0.045 * (1 - t / 0.8) - abs(e + 0.02 + 0.05 * t)
		return max(if t > 0.8 then -0.05 else fold, (o.top or 0.12) - t * long, -e - half(t) * 0.72)
	end, tint)
	if not far and o.crease ~= false then
		Cut.split(shape, function(x, y, z)
			local t, e = spot(x, y, z)
			return if t > 0.5 then -0.1 else 0.013 * (1 - t / 0.5) - abs(e + 0.02 + 0.05 * t)
		end, w.ink)
	end
	return shape, line
end

function Bow.knot(w: any, at: Vector3, half: Vector3, satin: any, cell: number): any
	local shape = w.Skin.over(w.Field.block(at.X, at.Y, at.Z, half.X, half.Y, half.Z, 3.4, 2.8), {
		at.X - half.X - 0.1,
		at.Y - half.Y - 0.1,
		at.Z - half.Z - 0.1,
		at.X + half.X + 0.1,
		at.Y + half.Y + 0.1,
		at.Z + half.Z + 0.1,
	}, cell, { colour = satin.base })
	local x0, y0 = half.X, half.Y
	w.Cut.split(shape, function(x, y)
		local a, b = (x - at.X) / x0, (y - at.Y) / y0
		return (0.17 - abs(b - 0.42 + 0.12 * a * a)) * y0
	end, satin.light)
	local tint = tinted(satin)
	w.Cut.split(shape, function(x, y)
		local a, b = (x - at.X) / x0, (y - at.Y) / y0
		-- Its lower edge, and two folds that are drawn in at the sides.
		local one = 0.13 * (abs(a) - 0.15) - abs(b + 0.05 - 0.2 * abs(a))
		return max(-0.58 - b + 0.1 * cos(a * 3), one) * y0
	end, tint)
	return shape
end

return Bow
