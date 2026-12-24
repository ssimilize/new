--!native
--[[
	Leftover Dough: flaps of clay all around, rolled flat; out of each somebody has cut a biscuit: a star, a moon, a paw. Below them
	shorts, and legs of blue and white rolls. Page: design/hero/lands/clay.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Clay = require(Build.Clay)
local Skirt = require(Build.Skirt)
local V = Vector3.new
local rad, deg, sin, cos, abs, min, max, sqrt =
	math.rad, math.deg, math.sin, math.cos, math.abs, math.min, math.max, math.sqrt

local INK = 0.034

-- What was cut out: distance fields, above 0 inside, about 0.13 large.
local function star(u: number, v: number): number
	local a = math.atan2(u, v)
	local k = (a / (2 * math.pi) * 5 + 0.5) % 1 - 0.5
	return (0.15 - 0.15 * abs(k)) - sqrt(u * u + v * v)
end
local function moon(u: number, v: number): number
	return min(0.13 - sqrt(u * u + v * v), sqrt((u - 0.07) ^ 2 + (v - 0.035) ^ 2) - 0.1)
end
local function paw(u: number, v: number): number
	local best = 0.078 - sqrt((u * 0.88) ^ 2 + (v + 0.045) ^ 2)
	for _, one in { { -0.1, 0.03 }, { -0.036, 0.09 }, { 0.036, 0.09 }, { 0.1, 0.03 } } do
		best = max(best, 0.034 - sqrt((u - one[1]) ^ 2 + (v - one[2]) ^ 2))
	end
	return best
end
-- The flaps: { middle, half as wide (degrees), how far down, what is missing }
local FLAPS = {
	{ 0, 21, 1.36, star },
	{ 49, 22, 1.42, moon },
	{ 98, 21, 1.37, paw },
	{ 146, 21, 1.4, star },
	{ 196, 24, 1.33, moon },
	{ 247, 21, 1.41, star },
	{ 304, 26, 1.37, paw },
}

return {
	id = "cookiecut",
	slot = "bottom",
	name = "Leftover Dough",
	set = "byhand",
	tier = 3,
	channels = { "main", "second", "accent", "metal" },
	make = function(w)
		local Field, Cut = w.Field, w.Cut
		local c, mix = w.colours, w.Colour.mix
		local far = w.far
		local tones = { tint = Clay.tone }
		local hang = Skirt.hang(w, nil, 0.3)

		-- ── The flaps ──
		local wall = Field.column({
			{ 1.25, 0.8, 0.68, 0.74 },
			{ 1.6, 0.69, 0.575, 0.62 },
			{ 1.9, 0.565, 0.45, 0.475 },
			{ 2.02, 0.51, 0.405, 0.42 },
		}, 0.03)
		local function which(x: number, z: number): (any, number)
			local a = deg(math.atan2(x, -z)) % 360
			for _, one in FLAPS do
				local d = (a - one[1] + 180) % 360 - 180
				if abs(d) < one[2] + 3 then
					return one, d
				end
			end
			return nil, 0
		end
		local clay = Clay.new(w, { lumps = 0.02, seed = 6 })
		local flaps = w.Skin.over(
			clay:Form(function(x: number, y: number, z: number): number
				local far_ = wall(x, y, z)
				local slab = abs(far_ + 0.02) - 0.058
				local one, d = which(x, z)
				if not one then
					return max(slab, 0.03)
				end
				local r = sqrt(x * x + z * z)
				local side = (abs(d) - one[2]) * 0.0175 * r
				local low = one[3] - y
				-- Its lower corners are round.
				local corner = 0.13
				local p, q = max(side + corner, 0), max(low + corner, 0)
				local edge = max(side, low, sqrt(p * p + q * q) - corner, y - 1.99)
				return Field.smax(slab, edge, 0.05)
			end),
			{ -0.95, 1.2, -0.85, 0.95, 2.06, 0.9 },
			if far then 0.24 else 0.131,
			{ colour = c.main, rim = 1.35 }
		)
		clay:Paint(flaps, c.main, {
			streak = c.accent,
			streaks = { { 0.25, 1.78, 0.5, 0.2, 0.03, 20 }, { -0.42, 1.8, -0.4, 0.15, 0.028, -24 } },
		})
		-- What is missing shows what lies behind: dark, its upper edge darker still, a light on the lower one.
		local function hole(x: number, y: number, z: number): number
			local one, d = which(x, z)
			if not one or wall(x, y, z) < -0.03 then
				return -0.1
			end
			return one[4](d * 0.0175 * sqrt(x * x + z * z), y - one[3] - 0.235)
		end
		-- A line pressed in along the lower edge, with the back of a knife.
		Cut.split(flaps, function(x, y, z)
			local one = which(x, z)
			return if one then 0.013 - abs(y - one[3] - 0.06) else -0.1
		end, mix(c.main, w.ink, 0.85))
		if not far then
			Cut.split(flaps, function(x, y, z)
				return hole(x, y - 0.012, z) + 0.026
			end, mix(c.main, 0xFFFFFF, 0.36))
			Cut.split(flaps, function(x, y, z)
				return hole(x, y, z) + 0.014
			end, w.ink)
			Cut.split(flaps, hole, mix(c.second, w.ink, 0.72))
			Cut.split(flaps, function(x, y, z)
				return min(hole(x, y, z), hole(x, y - 0.035, z) - 0.004)
			end, mix(c.second, w.ink, 0.25))
		end
		w:Put(flaps, { name = "flap", bind = hang, line = INK, tones = tones, far = true })
		local belt = {}
		local MANY = if far then 8 else 18
		for i = 1, MANY do
			local a = rad(360 * i / MANY)
			local s, k = sin(a), -cos(a)
			belt[i] = V(s * 0.52, 1.985 + 0.014 * sin(a * 2), k * (if k < 0 then 0.42 else 0.435))
		end
		w:Put(
			Clay.roll(w, belt, 0.064, { closed = true, colour = c.accent, seed = 8, sides = 5 }),
			{ name = "belt", bind = "body", line = 0.028, tones = tones, thin = false, far = true }
		)

		-- ── Shorts ──
		local X = 0.31
		local hips = Field.column({
			{ 1.5, 0.42, 0.35, 0.36 },
			{ 1.78, 0.51, 0.38, 0.41 },
			{ 2.0, 0.46, 0.365, 0.375 },
		}, 0.06)
		local thigh = Field.column({
			{ 1.42, 0.275, 0.285, 0.285, X },
			{ 1.7, 0.27, 0.285, 0.285, X },
			{ 1.86, 0.19, 0.24, 0.24, X },
		}, 0.04)
		local whole = Field.join(0.08, hips, thigh)
		w:Put(
			w.Skin.over(
				Field.both(0.02, whole, Field.plane(-1, 0, 0, 0.002)),
				{ -0.05, 1.36, -0.5, 0.8, 2.08, 0.5 },
				0.16,
				{ colour = mix(c.second, w.ink, 0.22) }
			),
			{ name = "trousers", pair = true, bind = "half", line = INK, tones = tones }
		)
		w:Cover(Field.grow(Field.join(0.08, hips, Field.pair(thigh)), 0.09))

		-- ── The legs ──
		local L, N = 0.3, if far then 4 else 5
		local blue, pale = c.second, mix(c.second, 0xFFFFFF, 0.3)
		local rolls = w.Loft.make(
			Clay.rings(0.36, 1.5, N, {
				wide = 0.222,
				front = 0.228,
				back = 0.24,
				x = L,
				swell = 0.036,
				at = function(t: number): number
					return 0.045 * t + 0.012 * sin(t * 5)
				end,
			}),
			{
				sides = if far then 6 else 10,
				crisp = 180,
				colour = Clay.turns(N, { blue, c.metal, blue, pale, blue }),
				bottom = false,
				top = false,
			}
		)
		-- (The groove between two rolls: a line, so that nobody takes them for skin in any colour.)
		w.Cut.split(rolls, function(_, y)
			local t = (y - 0.36) / 1.14 * N
			local i = math.floor(t + 0.5)
			return if i < 1 then -0.1 else (if far then 0.03 else 0.015) - math.abs(t - i) * 1.14 / N
		end, w.ink)
		w:Put(rolls, {
			name = "leg",
			pair = true,
			on = "leg",
			at = w.Figure.bind("righthip"):Inverse(),
			bind = "limb",
			line = 0.03,
			tones = tones,
			thin = false,
			far = true,
		})
		w:Cover(Field.pair(Field.rod({ L, 0.3, 0.01 }, { L, 1.5, 0 }, 0.26, 0.3)))
	end,
}
