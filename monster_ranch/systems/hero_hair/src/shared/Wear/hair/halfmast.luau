--!native
--[[
	Half Mast: all of her hair combed up to one knot, folded over once and tied with a cord, because there was no time for more. The fat loop
	leans to her right, the ends stand out at her left like a paint brush. Two long strands before her ears have stayed down.
	Page: notes/anime_heads.md.
]]
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Slick = require(Build.Slick)
local Tone = require(Build.Tone)
local Tube = require(Build.Tube)
local rad, sin, cos, abs, max, pi, atan2 =
	math.rad, math.sin, math.cos, math.abs, math.max, math.pi, math.atan2

local OWN = 0x1F5A60 -- the hair it was drawn in
-- The knot, and the loop that begins and ends in it: up, over to her right and forwards, and back.
local KNOT = V(0, 1.2, 0.5)
local LOOP = {
	V(-0.04, 1.16, 0.5),
	V(0.02, 1.6, 0.64),
	V(0.26, 2.0, 0.52),
	V(0.68, 2.08, 0.28),
	V(0.86, 1.78, 0.16),
	V(0.6, 1.42, 0.26),
	V(0.14, 1.22, 0.42),
}

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, c.hair, 0x08222E, 0.6),
		shade = Tone.mix(w, OWN, c.hair, 0x0C3346, 0.55),
		deep = Tone.mix(w, OWN, c.hair, 0x0A2636, 0.7),
		glint = Tone.glint(w, OWN),
		lines = 1,
	}, { tipFrom = 0.55, tipMuch = 0.9 })
end

return {
	id = "halfmast",
	slot = "hair",
	name = "Half Mast",
	set = "moonpatrol",
	tier = 3,
	channels = { "hair", "tip", "second" },
	line = { front = 0.72, side = 0.16, shade = 0.1 },
	cap = { back = -0.6, lift = 0.05, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		local lock = start(w, hair)
		local c, far, HEAD, mix = w.colours, w.far, w.M.head, w.Colour.mix
		local lit = Tone.glint(w, OWN)
		local function shaded(colour: number): number
			return if type(hair.shadeOf) == "function" then hair.shadeOf(colour) else hair.shadeOf
		end
		Slick.put(w, hair, {
			lift = 0.13,
			line = Slick.LINE,
			knots = { { 180, 62 } },
			both = true,
			lit = lit,
			ring = 34,
			every = 3,
			from = {
				{ 40, 50 },
				{ 62, 16 },
				{ 90, -2 },
				{ 116, -22 },
				{ 142, -36 },
				{ 166, -40 },
				{ 18, 58 },
			},
		})

		-- ── The loop ──
		local path = {}
		for i, p in LOOP do
			path[i] = HEAD + p
		end
		local chain = hair:Chain({
			name = "loop",
			path = { path[1], path[3], path[5] },
			bones = 2,
			stiff = 0.55,
			damp = 0.24,
			heavy = 0.3,
			wind = 0.4,
		})
		chain.kind, chain.most = "tail", 26
		local base, tip = c.hair, mix(c.hair, c.tip, 0.55)
		local loop = Tube.make(w, {
			path = path,
			wide = { 0.17, 0.27, 0.31, 0.32, 0.31, 0.26, 0.15 },
			sides = 12,
			rings = 22,
			flat = 0.92,
			up = V(0.3, 0, 1).Unit,
			round = function(_, a)
				return 1 - 0.09 * max(0, cos(a * 4)) ^ 3
			end,
			colour = function(t)
				return if t > 0.72 then tip else base
			end,
		})
		if not far then
			loop.rules = {
				{
					field = function(_, _, _, _, _, _, p, q, h)
						-- Its inside and its underside lie in the shade; the border is combed.
						local a = atan2(h, q)
						return -0.12
							- 0.3 * q * (if p > 0.5 then 1 else -1) * 0.6
							- 0.1 * h
							+ 0.05 * sin(a * 9 + p * 5)
					end,
					inside = shaded(base),
				},
				{
					field = function(_, _, _, _, _, _, p, q, h)
						local a, best = atan2(h, q), -1
						for i = 1, 7 do
							local at = i * 0.9 - 3.1 + 0.2 * sin(p * 4 + i)
							local d = abs((a - at + pi) % (2 * pi) - pi)
							local from, to = 0.04 + 0.05 * (i % 3), 0.98 - 0.06 * (i % 2)
							best = max(best, math.min(0.0105 - d * 0.27, p - from, to - p))
						end
						return best
					end,
					inside = hair.line,
				},
				{
					field = function(_, _, _, _, _, _, p, q, h)
						local a, best = atan2(h, q), -1
						for _, one in
							{
								{ 1.4, 0.2, 0.5, 0.05 },
								{ 1.9, 0.3, 0.56, 0.032 },
								{ 0.8, 0.26, 0.44, 0.03 },
								{ -1.7, 0.16, 0.44, 0.04 },
							}
						do
							local t = math.clamp((p - one[2]) / (one[3] - one[2]), 0, 1)
							best = max(
								best,
								one[4] * sin(pi * t) - abs((a - one[1] + pi) % (2 * pi) - pi) * 0.27
							)
						end
						return best
					end,
					inside = lit,
				},
			}
		end
		w:Put(loop, {
			name = "loop",
			bind = chain,
			home = "neck",
			finish = hair.finish,
			line = 0.034,
			tones = false,
			thin = false,
			far = true,
		})

		-- ── The brush: seven bristles out of the knot, the middle ones longest ──
		for i, one in
			{
				{ -0.62, 1.94, 0.62, 0.36 },
				{ -0.98, 1.86, 0.86, 0.4 },
				{ -1.26, 1.62, 0.98, 0.42 },
				{ -1.34, 1.3, 1.08, 0.42 },
				{ -1.18, 0.98, 1.16, 0.4 },
				{ -0.82, 0.8, 1.26, 0.36 },
			}
		do
			local tipAt = V(one[1], one[2], one[3])
			local half = KNOT:Lerp(tipAt, 0.5) + V(0, 0.05, 0.06)
			lock("brush", { 0.16, 0.3, one[4], one[4] * 0.92, one[4] * 0.5, 0 }, {
				HEAD + KNOT + V(0.06, 0, 0.02),
				HEAD + KNOT:Lerp(half, 0.5) + V(0, 0.03 * (3.5 - i), 0.05),
				HEAD + half,
				HEAD + KNOT:Lerp(tipAt, 0.8),
				HEAD + tipAt,
			}, {
				bones = 1,
				stiff = 0.6,
				damp = 0.24,
				heavy = 0.2,
				wind = 0.8,
				thick = 0.5,
				rings = 9,
				rise = false,
				tipFrom = 0.45,
				tipMuch = 1,
			})
		end

		-- ── The cord: three turns and two ends ──
		local cream = mix(c.accent, 0xFFFFFF, 0.6)
		local way = CFrame.lookAt(Vector3.zero, V(-0.2, 1, 0.42)) * CFrame.Angles(rad(-90), 0, 0)
		for i = -1, if far then -1 else 1 do
			local ring = w.Loft.make({
				{ -0.05, 0.2 },
				{ -0.035, 0.25 },
				{ 0.035, 0.25 },
				{ 0.05, 0.2 },
			}, { sides = if far then 7 else 12, colour = cream, bottom = false, top = false, crisp = 80 })
			w:Put(
				w.Shape.new():Add(
					ring,
					CFrame.new(HEAD + KNOT + V(-0.01, 0.0, 0.03))
						* way
						* CFrame.new(0, i * 0.085 + (if far then 0.08 else 0), 0)
						* CFrame.Angles(rad(5 * i), 0, 0)
				),
				{
					name = "cord",
					bind = "neck",
					home = "neck",
					finish = "matt",
					line = 0.022,
					tones = false,
					thin = false,
					far = true,
				}
			)
		end
		if not far then
			local Sweep = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Sweep)
			for i, s in { 1, -1 } do
				local line = {
					HEAD + KNOT + V(0.02 * s, -0.02, 0.26),
					HEAD + KNOT + V(0.13 * s, -0.3, 0.42),
					HEAD + KNOT + V(0.17 * s, -0.68 - 0.1 * i, 0.46),
				}
				local hang = w:Chain({
					name = "cord",
					kind = "cloth",
					above = "neck",
					points = line,
					stiff = 0.2,
					damp = 0.4,
					heavy = 0.7,
					wind = 1.2,
				})
				w:Put(
					Sweep.make({
						path = line,
						wide = { 0.036, 0.036, 0.04, 0.07 },
						sides = 5,
						rings = 6,
						ends = { 1, 1 },
						colour = cream,
					}),
					{
						name = "end",
						bind = w.Bind.chain(hang, 0.05),
						home = "neck",
						finish = "matt",
						line = 0.02,
						tones = false,
						thin = false,
					}
				)
			end
		end
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		local HEAD = w.M.head
		-- A short fringe, parted a little at her right; it is what was too short for the knot.
		Fan.put(w, hair, {
			name = "fringe",
			part = { 14, 84 },
			cuts = { { -70, 0.16 }, { -40, 0.46 }, { -14, 0.6 }, { 12, 0.72 }, { 34, 0.52 }, { 66, 0.16 } },
			tips = {
				{ -56, 0.0, -9, 1 },
				{ -28, 0.26, -8, 1.05 },
				{ -4, 0.32, -7, 1.05 },
				{ 24, 0.34, 7, 1.05 },
				{ 52, 0.02, 9, 1 },
			},
			lift = 0.2,
			puff = 0.05,
			step = 0.03,
			hug = 0.4,
			rows = 6,
			lines = 1,
			shade = hair.shadeOf,
			dark = 0.26,
			shine = Tone.glint(w, OWN),
			shineAt = 0.5,
		})
		-- The two that stayed down, to her chest; they swing.
		for s = -1, 1, 2 do
			lock("strand", { 0.2, 0.36, 0.34, 0.3, 0.26, 0.2, 0 }, {
				{ 60 * s, 48, 0.08 },
				{ 73 * s, 14, 0.2 },
				{ 76 * s, -16, 0.21 },
				HEAD + V(1.02 * s, -0.8, -0.36),
				HEAD + V(0.9 * s, -1.24, -0.46),
				HEAD + V(0.96 * s, -1.66, -0.5),
				HEAD + V(0.84 * s, -2.0, -0.5),
			}, {
				bones = 2,
				hold = 0.4,
				stiff = 0.3,
				damp = 0.4,
				heavy = 0.6,
				wind = 0.9,
				rings = 13,
				thick = 0.4,
				rise = false,
			})
		end
	end,
}
