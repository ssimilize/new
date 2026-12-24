--!native
--[[
	Time-Out: a broad sweat band, and everything above it goes up and falls over like a fountain that somebody has turned on for a joke.
	Below the band the hair is cropped short and neat. Every step makes the fountain nod.
	Page: notes/anime_heads.md.
]]
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Band = require(Build.Band)
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Tone = require(Build.Tone)
local rad, sin, cos, abs = math.rad, math.sin, math.cos, math.abs

local OWN = 0x8A4B2C -- the hair it was drawn in

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, c.hair, 0x35130F, 0.62),
		shade = Tone.mix(w, OWN, c.hair, 0x55231C, 0.55),
		deep = Tone.mix(w, OWN, c.hair, 0x401A18, 0.7),
		glint = Tone.glint(w, OWN),
		lines = 1,
	}, { tipFrom = 0.45, tipMuch = 1 })
end

return {
	id = "timeout",
	slot = "hair",
	name = "Time-Out",
	set = "setpoint",
	tier = 3,
	channels = { "hair", "tip", "main", "second" },
	line = { front = 0.76, side = 0.16, shade = 0.1 },
	cap = { back = -0.62, lift = 0.05, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		local lock = start(w, hair)
		local HEAD, c, far, mix = w.M.head, w.colours, w.far, w.Colour.mix
		-- ── Below the band: short, neat, small even points ──
		local cuts, tips = {}, {}
		local low = function(t: number): number
			return -0.36 - 0.42 * sin(rad((t - 70) / 220 * 180)) ^ 0.8
		end
		for i = 0, 9 do
			local t = 70 + 220 * i / 9
			cuts[i + 1] = { t, low(math.clamp(t, 70.1, 289.9)) + 0.05 }
			if i < 9 then
				tips[i + 1] = { t + 12, low(t + 12) - 0.07, 0, 0.9 }
			end
		end
		Fan.put(w, hair, {
			name = "crop",
			part = { 180, 88 },
			cuts = cuts,
			tips = tips,
			lift = 0.11,
			puff = 0.03,
			step = 0.015,
			rows = 6,
			across = 3,
			fade = 5,
			shade = hair.shadeOf,
			dark = 0.24,
			lines = 0,
			throw = false,
		})

		-- ── The fountain: out of the ring of the band straight up, over, and down on all sides ──
		-- { which way it falls in degrees, how far out, how high it goes, how low its point }, the inner ones first.
		for i, one in
			{
				{ 200, 0.6, 2.24, 1.92, 0.5 },
				{ 60, 0.74, 2.2, 1.7, 0.52 },
				{ -70, 0.8, 2.14, 1.62, 0.52 },
				{ 150, 1.18, 2.06, 1.24, 0.6 },
				{ 205, 1.26, 2.0, 1.02, 0.62 },
				{ 256, 1.3, 1.98, 1.02, 0.6 },
				{ 100, 1.32, 1.98, 0.98, 0.6 },
				{ 310, 1.24, 1.96, 1.2, 0.56 },
				{ 40, 1.2, 1.98, 1.28, 0.56 },
				{ -6, 1.34, 1.94, 1.22, 0.58 },
			}
		do
			local a = rad(one[1])
			local x, z = sin(a), -cos(a)
			local out, high, last, size = one[2], one[3], one[4], one[5]
			local foot = V(x * 0.22, 1.04, z * 0.22 + 0.04)
			lock("fountain", { size * 0.42, size * 0.62, size * 0.94, size, size * 0.8, size * 0.42, 0 }, {
				HEAD + foot,
				HEAD + V(x * 0.3, 1.46, z * 0.3 + 0.04),
				HEAD + V(x * out * 0.5, high - 0.1, z * out * 0.5 + 0.03),
				HEAD + V(x * out * 0.86, high - 0.12 - 0.05 * (i % 2), z * out * 0.86),
				HEAD + V(x * out * 1.1, (high + last) / 2, z * out * 1.1),
				HEAD + V(x * out * 1.16, last, z * out * 1.16),
			}, {
				bones = 1,
				stiff = 0.5,
				damp = 0.2,
				heavy = 0.4,
				wind = 0.7,
				rings = 12,
				thick = 0.4,
				rise = false,
			})
		end

		-- ── The band ──
		local blue, cream = c.main, c.second
		local function middle(turn: number): number
			return 0.56 + 0.16 * cos(rad(turn))
		end
		local band = Band.make(w, {
			top = function(t)
				return middle(t) + 0.2
			end,
			low = function(t)
				return middle(t) - 0.2
			end,
			lift = 0.21,
			round = 0.3,
			step = if far then 30 else 13,
			rows = if far then 2 else 5,
			colour = blue,
		})
		w.Cut.split(band, function(x, y, z)
			local a, b = x - HEAD.X, y - HEAD.Y
			return 0.05 - abs(b - middle(math.deg(math.atan2(a, -(z - HEAD.Z)))))
		end, cream)
		if not far then
			-- Towelling: short strokes in rows, and a small star where the badge would be.
			w.Cut.split(band, function(x, y, z)
				local a, k = math.deg(math.atan2(x - HEAD.X, -(z - HEAD.Z))), y - HEAD.Y
				local v = k - middle(a)
				if abs(v) < 0.075 or abs(v) > 0.17 then
					return -1
				end
				local s = a / 9 + (if v > 0 then 0.5 else 0)
				return math.min(0.045 - abs(abs(v) - 0.12), 0.0085 - abs(s - math.floor(s) - 0.5) * 9 * 0.02)
			end, mix(blue, w.ink, 0.4))
		end
		w:Put(band, {
			name = "band",
			bind = "neck",
			home = "neck",
			finish = "matt",
			line = 0.034,
			tones = false,
			thin = false,
			far = true,
		})
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		-- Two short ones before the ears, and three small ones that have come out under the band.
		for s = -1, 1, 2 do
			lock("side", { 0.24, 0.4, 0.38, 0.22, 0 }, {
				{ 64 * s, 26, 0.1 },
				{ 74 * s, 6, 0.17 },
				{ 76 * s, -10, 0.17 },
				w.M.head + V(1.0 * s, -0.5, -0.36),
				w.M.head + V(0.9 * s, -0.72, -0.44),
			}, { bones = 1, hold = 0.6, rings = 8, thick = 0.4, rise = false })
		end
		for _, one in { { -22, 0.28, 0.24 }, { 4, 0.24, 0.26 }, { 30, 0.3, 0.22 } } do
			lock("stray", { 0.16, one[3], 0.2, 0 }, {
				{ one[1], 34, 0.08 },
				{ one[1] - 3, 25, 0.13 },
				{ one[1] - 8, 14 + one[2] * 8, 0.12 },
			}, { bones = 1, hold = 0.7, rings = 6, thick = 0.4, rise = false })
		end
	end,
}
