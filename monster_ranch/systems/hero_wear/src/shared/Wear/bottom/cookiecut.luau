--!native
--[[
	Leftover Dough: seven thick tongues of clay all around, one laid beside the other, and on each of them lies what was cut out of the
	rest: a star, a moon, a heart. Below them shorts, and legs of blue and white rolls. Page: design/hero/lands/clay.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Clay = require(Build.Clay)
local Skirt = require(Build.Skirt)
local Small = require(game:GetService("ReplicatedStorage").Systems.HeroHair.Build.Small)
local V = Vector3.new
local rad, sin, cos, abs, max, sqrt = math.rad, math.sin, math.cos, math.abs, math.max, math.sqrt

local INK = 0.034
local MANY, TURN = 7, 360 / 7
-- The flaps, from the one in front to her right and around: { how much lower, which biscuit lies on it, how it is turned (degrees) }
local FLAPS = {
	{ 0.03, "star", 8 },
	{ -0.03, "moon", -14 },
	{ 0.02, "heart", 10 },
	{ -0.01, "star", -20 },
	{ 0.05, "moon", 24 },
	{ -0.02, "star", 14 },
	{ 0.01, "heart", -12 },
}
-- Of the outer wall, from above to below: the hem is as thick as the rest and stands off.
local ROWS = {
	{ 2.02, 0.52, 0.415, 0.43 },
	{ 1.86, 0.6, 0.485, 0.515 },
	{ 1.62, 0.705, 0.59, 0.635 },
	{ 1.44, 0.775, 0.66, 0.715 },
	{ 1.35, 0.765, 0.65, 0.705 },
}

-- One flap goes down, the next one begins: how much higher the hem is there.
local function hem(degrees: number): number
	local a = degrees / TURN + 0.5
	local k = math.floor(a)
	local u = abs(a - k - 0.5) * 2
	return 0.42 * u ^ 4.5 - FLAPS[k % MANY + 1][1] * (1 - u ^ 4)
end

local OUTLINES = {
	star = function(): { { number } }
		local list = {}
		for i = 0, 9 do
			local a, r = rad(i * 36), if i % 2 == 0 then 0.2 else 0.115
			list[i + 1] = { sin(a) * r, cos(a) * r }
		end
		return list
	end,
	moon = function(): { { number } }
		return {
			{ 0.06, 0.19 },
			{ -0.08, 0.17 },
			{ -0.17, 0.06 },
			{ -0.17, -0.07 },
			{ -0.08, -0.17 },
			{ 0.06, -0.19 },
			{ -0.01, -0.09 },
			{ -0.035, 0 },
			{ -0.01, 0.09 },
		}
	end,
	heart = function(): { { number } }
		return {
			{ 0, 0.09 },
			{ 0.075, 0.16 },
			{ 0.17, 0.13 },
			{ 0.185, 0.03 },
			{ 0.1, -0.09 },
			{ 0, -0.18 },
			{ -0.1, -0.09 },
			{ -0.185, 0.03 },
			{ -0.17, 0.13 },
			{ -0.075, 0.16 },
		}
	end,
}
local MIDDLE = { moon = { -0.1, 0 }, star = { 0, 0 }, heart = { 0, 0 } }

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
		local flaps = Skirt.make(w, {
			rows = ROWS,
			sides = if far then 14 else MANY * 6,
			folds = { MANY, 0.05 },
			inner = { 1, 5 },
			lift = function(degrees: number, i: number): number
				return hem(degrees) * ((i - 1) / 4) ^ 1.5
			end,
			inside = mix(c.main, w.ink, 0.5),
			colour = c.main,
			thick = 0.1,
		})
		if not far then
			-- Where two of them lie beside each other: a deep groove.
			Cut.split(flaps, function(x, y, z)
				local a = math.deg(math.atan2(x, -z)) / TURN + 0.5
				local d = abs(a - math.floor(a + 0.5)) * rad(TURN) * sqrt(x * x + z * z)
				return if y > 1.96 then -0.1 else 0.017 + 0.05 * max(0, 1.8 - y) - d
			end, mix(c.main, w.ink, 0.9))
		end
		-- Along each edge the line of a knife's back.
		Cut.split(flaps, function(x, y, z)
			local a = math.deg(math.atan2(x, -z))
			return if y > 1.75 then -0.1 else (if far then 0.045 else 0.016) - abs(y - 1.35 - hem(a) - 0.085)
		end, mix(c.main, w.ink, 0.9))
		w:Put(flaps, { name = "flap", bind = hang, line = INK, tones = tones, thin = false, far = true })

		-- ── The biscuits ──
		if not far then
			local COLOURS = { star = c.accent, moon = c.metal, heart = mix(c.second, 0xFFFFFF, 0.25) }
			for i, one in FLAPS do
				local a = (i - 1) * TURN
				local s, k = sin(rad(a)), -cos(rad(a))
				local y = 1.625 - one[1]
				local r = 1.045 / sqrt((s / 0.72) ^ 2 + (k / (if k < 0 then 0.605 else 0.65)) ^ 2)
				local out = V(s, 0.36, k).Unit
				local right = V(0, 1, 0):Cross(-out).Unit
				local place = CFrame.fromMatrix(V(s * r, y, k * r) + out * 0.02, right, (-out):Cross(right))
				local colour = COLOURS[one[2]]
				local shape = Small.slab(w, OUTLINES[one[2]](), {
					thick = 0.11,
					rim = 0.2,
					side = mix(Clay.tone(colour), w.ink, 0.6),
					border = mix(colour, 0xFFFFFF, 0.35),
					face = colour,
					middle = MIDDLE[one[2]],
				})
				-- (Pricked with a fork, as biscuits are.)
				local mx = MIDDLE[one[2]][1]
				Cut.split(shape, function(x, y, z)
					if z > 0 then
						return -0.1
					end
					local u, v = abs(x - mx * 0.9), abs(y - 0.01)
					return 0.026 - sqrt((u - 0.045) ^ 2 + (v - 0.05) ^ 2)
				end, mix(colour, w.ink, 0.9))
				w:Put(Small.move(w, shape, place * CFrame.Angles(0, 0, rad(one[3]))), {
					name = "flap", -- (one piece with what they lie on)
					bind = hang,
					line = 0.026,
					tones = tones,
					thin = false,
				})
			end
		end
		local belt = {}
		local STEPS = if far then 8 else 18
		for i = 1, STEPS do
			local a = rad(360 * i / STEPS)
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
		w:Cover(Field.grow(Field.join(0.08, hips, Field.pair(thigh)), 0.17))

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
					-- (Narrow at its foot: it goes into a boot.)
					return 0.045 * t + 0.012 * sin(t * 5) - 0.05 * max(0, 1 - t / 0.22)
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
