--!native
--[[
	Runny Ink: no lock and no point anywhere. Somebody has emptied an inkwell over her head: one heavy smooth mass that hangs down
	to the chin and ends in runs of different length, a drop at the end of each. On the crown stands the splash. All of it
	wobbles after her head like something wet. In another colour it is paint. Page: design/hero/lands/toon.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Tone = require(Build.Tone)
local V = Vector3.new
local rad, sin, cos, abs, min, max, sqrt =
	math.rad, math.sin, math.cos, math.abs, math.min, math.max, math.sqrt

local OWN = 0x1D1A38 -- the hair it was drawn in

-- The runs: { turn, how far down it hangs (studs from the middle of the head), how thick }. In front they end above the eyes.
local FRINGE = {
	{ -57, 0.3, 0.1 },
	{ -41, 0.26, 0.105 },
	{ -22, 0.4, 0.1 },
	{ -3, 0.25, 0.115 },
	{ 17, 0.44, 0.095 },
	{ 36, 0.24, 0.11 },
	{ 55, 0.32, 0.1 },
}
-- (Few, and of very different length: between them one sees her nape and the coat they drip on. A dozen of them closed up to a
-- black block. Two reach down to her hips: these swing on their own.)
local HANG = {
	{ 97, -0.92, 0.12 },
	{ 122, -2.02, 0.15 },
	{ 150, -0.86, 0.12 },
	{ 176, -1.42, 0.135 },
	{ 203, -0.94, 0.12 },
	{ 231, -2.36, 0.155 },
	{ 263, -1.16, 0.125 },
}
local LONG = { 2, 6 }
local FRONT = 0.62 -- the hair line over the brow, before the runs
local SEAM = -0.2 -- in front of this lies the fringe's half

-- The whole mass, places from the middle of the head.
local function mass(w: any): any
	local Field, near = w.Field, w.Head.near
	-- What hangs: a bell around the head, open in front.
	local bell = Field.column({
		{ -0.36, 0.92, 0.72, 0.9, 0, 0.12 },
		{ -0.2, 1.05, 0.82, 1.01, 0, 0.12 },
		{ 0.04, 1.1, 0.9, 1.05, 0, 0.1 },
		{ 0.3, 1.1, 0.94, 1.06, 0, 0.08 },
		{ 0.6, 0.98, 0.9, 0.98, 0, 0.06 },
	}, 0.12)
	local rods = {}
	local function rod(a: Vector3, b: Vector3, r: number, r2: number)
		local d = b - a
		table.insert(rods, { a.X, a.Y, a.Z, d.X, d.Y, d.Z, d:Dot(d), r, r2 - r })
	end
	for _, one in FRINGE do
		-- Down over the brow, close to the skin; its end is heavy.
		local before
		local n = 5
		for i = 0, n do
			local t = i / n
			local y = 0.86 + (one[2] - 0.86) * t
			local low, high = 0.2, 1.4
			local s, k = sin(rad(one[1])), -cos(rad(one[1]))
			for _ = 1, 14 do
				local m = (low + high) / 2
				if near(s * m, y, k * m) < 0.075 then
					low = m
				else
					high = m
				end
			end
			local p = V(s * low, y, k * low)
			local r = one[3] * (if t < 0.75 then 1.15 - 0.55 * t / 0.75 else 0.6 + 0.4 * (t - 0.75) / 0.25)
			if before then
				rod(before[1], p, before[2], r)
			end
			before = { p, r }
		end
	end
	for _, one in HANG do
		local s, k = sin(rad(one[1])), -cos(rad(one[1]))
		local front = k < 0
		local out = if front then 0.9 else 1
		local x, z = s * out, k * (if front then 0.78 else 0.94) + 0.1
		local low = one[2]
		local neck = low + one[3] * 1.5
		rod(V(x * 0.98, -0.24, z), V(x * 0.96, (neck - 0.24) / 2, z * 0.97), one[3] * 1.25, one[3] * 0.72)
		rod(
			V(x * 0.96, (neck - 0.24) / 2, z * 0.97),
			V(x * 0.95, neck, z * 0.96),
			one[3] * 0.72,
			one[3] * 0.56
		)
		rod(V(x * 0.95, neck, z * 0.96), V(x * 0.95, low + one[3], z * 0.96), one[3] * 0.56, one[3])
	end
	return function(x: number, y: number, z: number): number
		-- The dome, down to the hair line: that lies high in front and falls behind the temples.
		local a = math.atan2(abs(x), -z)
		local line = FRONT - 1.7 * math.clamp((a - 1.15) / 0.6, 0, 1)
		local up = max(y, 0)
		local dome = max(near(x, y, z) - 0.15 - 0.07 * up, (line - y) * 0.8)
		-- (Open in front: the bell begins behind the temples.)
		local side = max(bell(x, y, z), (-0.16 - z) * 0.9)
		local best = Field.smin(dome, side, 0.1)
		for _, o in rods do
			local px, py, pz = x - o[1], y - o[2], z - o[3]
			local t = math.clamp((px * o[4] + py * o[5] + pz * o[6]) / o[7], 0, 1)
			px, py, pz = px - o[4] * t, py - o[5] * t, pz - o[6] * t
			local d = sqrt(px * px + py * py + pz * pz) - o[8] - o[9] * t
			if d < best + 0.09 then
				best = Field.smin(best, d, 0.085)
			end
		end
		return best
	end
end

-- One band of light: { turn, height in degrees, half as long (degrees), half as thick (studs), slope }
local DOME = {
	{ 34, 47, 25, 0.062, 0.1 },
	{ -46, 40, 11, 0.034, -0.12 },
	{ 138, 24, 11, 0.04, -0.1 },
	{ -118, 25, 14, 0.04, 0.1 },
}
-- Behind the mass is smooth and round, and it runs: long tongues of the sky in it, each with a round end, and beside them white ones.
-- { turn, height it begins at, height it ends at (studs from the middle of the head), half as wide }
local SKY = {
	{ 216, 0.5, -0.36, 0.19 },
	{ 238, -0.3, -2.2, 0.075 },
	{ 129, -0.1, -1.88, 0.07 },
	{ 182, 0.3, -1.26, 0.066 },
	{ 155, 0.42, -0.7, 0.085 },
	{ 104, 0.3, -0.76, 0.06 },
	{ 268, 0.2, -1.0, 0.055 },
}
local GLOSS = {
	{ 140, 0.4, -0.2, 0.066 },
	{ 171, 0.34, -0.12, 0.05 },
	{ 198, 0.0, -0.76, 0.045 },
	{ 118, -0.4, -0.95, 0.036 },
	{ 118, -1.55, -1.82, 0.034 },
	{ 227, -0.62, -1.3, 0.038 },
	{ 227, -1.9, -2.16, 0.034 },
	{ 172, -0.9, -1.24, 0.034 },
	{ 252, 0.3, -0.3, 0.045 },
}
local function tongues(list: { { number } }, p: number, q: number, s: number): number
	local turn, r = math.deg(math.atan2(p, -s)) % 360, sqrt(p * p + s * s)
	local best = -0.2
	for _, one in list do
		-- It wanders a little on its way down and is thickest at its end, where it hangs.
		local t = math.clamp((one[2] - q) / (one[2] - one[3]), 0, 1)
		local u = math.rad(turn - one[1]) * r - 0.03 * math.sin(q * 5 + one[1])
		local v = q - (one[2] + (one[3] - one[2]) * t)
		best = max(best, one[4] * (0.45 + 0.75 * t * t) - sqrt(u * u + v * v))
	end
	return best
end

local function light(w: any, shape: any)
	if w.far then
		return
	end
	local c, mix = w.colours, w.Colour.mix
	local Cut = w.Cut
	local HEAD = w.M.head
	local white = mix(Tone.glint(w, OWN, 0xF4F7FF), 0xFFFFFF, 0.5)
	local glow = Tone.mix(w, OWN, c.hair, c.tip, 0.72)
	local below = V(-0.5, -0.45, -0.5).Unit
	-- From below and from the left the sky of the page: a blue edge, broad where the mass is round.
	Cut.split(shape, function(x, y, z, a, b, k)
		if z - HEAD.Z > 0.3 then
			return tongues(SKY, x - HEAD.X, y - HEAD.Y, z - HEAD.Z)
		end
		local g = a * below.X + b * below.Y + k * below.Z
		return min(g - 0.72, 0.93 - g) * 0.22
	end, glow)
	-- White where the light falls: strokes over the crown, one on every run.
	Cut.split(shape, function(x, y, z)
		local p, q, s = x - HEAD.X, y - HEAD.Y, z - HEAD.Z
		local turn, high = math.deg(math.atan2(p, -s)), math.deg(math.atan2(q, sqrt(p * p + s * s)))
		local best = -0.2
		for _, one in DOME do
			local u = (turn - one[1] + 180) % 360 - 180
			local t = u / one[3]
			if abs(t) < 1.3 then
				local v = (high - one[2] - one[5] * u) * 0.0195
				best = max(best, one[4] * sqrt(max(0, 1 - t * t)) - abs(v), -0.2)
			end
		end
		return if s > 0.3 then max(best, tongues(GLOSS, p, q, s)) else best
	end, white)
	Cut.split(shape, function(x, y, z, a, b, k)
		local q = y - HEAD.Y
		local front = z - HEAD.Z < SEAM
		-- (On the lock beside her cheek it broke into splinters.)
		if front and abs(x - HEAD.X) > 0.72 then
			return -0.1
		end
		local far = if front
			then a * 0.62 - k * 0.78
			else a * 0.55 * (if k > 0 then 1 else 1.5) + abs(k) * 0.5
		if q > (if front then 0.5 else -0.62) then
			return -0.1
		end
		return min((far - 0.9) * 0.12, (0.42 - abs(b)) * 0.1)
	end, white)
end

-- The two long runs hang from where they leave the mass, late and heavy; in the wind they trail.
local function hang(late: number): (any, any) -> CFrame
	return function(s, own)
		local x = math.clamp(s.air.Z * -0.9 + s.jolt.Z * 0.05, -8, 52)
		local z = math.clamp(s.turn * 0.07 + s.jolt.X * 0.06 - s.air.X * 0.6, -16, 16)
		x = Act.spring(own, "x", x + 2 * sin(s.time * 1.3 + late), 7 - late, 0.13, s.dt)
		z = Act.spring(own, "z", z + 2.4 * sin(s.time * 0.9 + 2 * late), 7 - late, 0.13, s.dt)
		-- (It grows longer when she lands, and creeps back up.)
		local y = Act.spring(own, "y", math.clamp(-abs(s.jolt.Y) * 0.0016, -0.14, 0), 11, 0.16, s.dt)
		return CFrame.new(0, y, 0) * CFrame.Angles(rad(x), 0, rad(z))
	end
end

local function root(i: number): Vector3
	local one = HANG[LONG[i]]
	return V(sin(rad(one[1])), -0.42, -cos(rad(one[1])) * 0.94 + 0.1)
end
local function wet(w: any): any
	local bind, _, act = Act.heap(w, {
		quick = 7.5,
		much = 1.15,
		more = { { "left", root(1), hang(0) }, { "right", root(2), hang(1.2) } },
	})
	if w.far then
		return bind
	end
	local HEAD = w.M.head
	for i, name in { "left", "right" } do
		local at = root(i)
		bind = w.Bind.mix(bind, act[name], function(x, y, z)
			local p, q, s = x - HEAD.X, y - HEAD.Y, z - HEAD.Z
			local aside = sqrt((p - at.X) ^ 2 + (s - at.Z) ^ 2)
			return w.Bind.soft(-0.34, -0.86, q) * w.Bind.soft(0.4, 0.26, aside)
		end)
	end
	return bind
end

local function half(w: any, front: boolean)
	local HEAD, c = w.M.head, w.colours
	local form = mass(w)
	local shape = w.Skin.over(
		function(x: number, y: number, z: number): number
			return form(x - HEAD.X, y - HEAD.Y, z - HEAD.Z)
		end,
		if front
			then {
				HEAD.X - 1.3,
				HEAD.Y - 0.4,
				HEAD.Z - 1.35,
				HEAD.X + 1.3,
				HEAD.Y + 1.35,
				HEAD.Z + SEAM + 0.12,
			}
			else {
				HEAD.X - 1.35,
				HEAD.Y - 2.6,
				HEAD.Z + SEAM - 0.3,
				HEAD.X + 1.35,
				HEAD.Y + 1.35,
				HEAD.Z + 1.4,
			},
		if w.far then 0.24 else 0.112,
		{
			rim = 1.55,
			colour = c.hair,
			keep = function(x: number, y: number, z: number): boolean
				local p, q, s = x - HEAD.X, y - HEAD.Y, z - HEAD.Z
				-- What lies on her skin nobody sees; and each half ends a little behind the other's beginning.
				if w.Head.near(p, q, s) < 0.02 then
					return false
				end
				return if front then s < SEAM + 0.04 and q > -0.36 else s > SEAM - 0.02 or q <= -0.32
			end,
		}
	)
	light(w, shape)
	w:Put(shape, {
		name = if front then "poured" else "mass",
		bind = wet(w),
		finish = "satin",
		tones = false,
		line = 0.026,
		far = true,
	})
end

return {
	id = "runnyink",
	slot = "hair",
	name = "Runny Ink",
	set = "stillwet",
	tier = 4,
	channels = { "hair", "tip" },
	line = { front = 0.74, side = 0.1, shade = 0.08 },
	cap = { back = -0.8, lift = 0.05, cell = 0.3, ink = false, ring = 200, ears = false },
	back = function(w, _hair)
		half(w, false)
		-- The splash: where the last drop fell in, a tongue went up and its own drop left it.
		local c, HEAD = w.colours, w.M.head
		local Field = w.Field
		local at = HEAD + V(-0.12, 0.98, 0.08)
		local PATH =
			{ V(0, -0.05, 0), V(0.0, 0.2, 0.02), V(0.07, 0.4, 0.03), V(0.22, 0.52, 0.02), V(0.36, 0.5, 0) }
		local WIDE = { 0.3, 0.13, 0.08, 0.065, 0.1 }
		local parts = {}
		for i = 1, #PATH - 1 do
			local a, b = at + PATH[i], at + PATH[i + 1]
			parts[i] = Field.rod({ a.X, a.Y, a.Z }, { b.X, b.Y, b.Z }, WIDE[i], WIDE[i + 1])
		end
		-- The little crown around it.
		for i = 0, 4 do
			local a = rad(i * 72 + 30)
			local foot = at + V(sin(a) * 0.24, 0.0, -cos(a) * 0.24)
			local top = at + V(sin(a) * 0.37, 0.14 + 0.05 * (i % 2), -cos(a) * 0.37)
			table.insert(parts, Field.rod({ foot.X, foot.Y, foot.Z }, { top.X, top.Y, top.Z }, 0.09, 0.052))
		end
		local splash = w.Skin.over(
			Field.join(0.07, table.unpack(parts)),
			{ at.X - 0.5, at.Y - 0.12, at.Z - 0.5, at.X + 0.55, at.Y + 0.7, at.Z + 0.5 },
			if w.far then 0.16 else 0.085,
			{ colour = c.hair, rim = 1.4 }
		)
		light(w, splash)
		w:Put(splash, {
			name = "splash",
			bind = wet(w),
			finish = "satin",
			tones = false,
			line = 0.026,
			far = true,
		})
	end,
	front = function(w, _hair)
		half(w, true)
	end,
}
