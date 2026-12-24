--!native
--[[
	Double Knot: half of her hair is tied on top of her head into a bow, two fat loops and a knot, a golden star clipped into it.
	The other half falls in three broad waves to the shoulder blades and no further: under it sits the great bow of cloth.
	Page: notes/anime_heads.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Band = require(Build.Band)
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Shell = require(Build.Shell)
local Slick = require(Build.Slick)
local Small = require(Build.Small)
local Tone = require(Build.Tone)
local Tube = require(Build.Tube)
local Bow = require(Systems.HeroWings.Build.Bow)
local Star = require(Systems.HeroWings.Build.Star)

local OWN = 0xF9B48C -- the hair it was drawn in
local abs, sin, pi = math.abs, math.sin, math.pi

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, c.hair, 0x9A3A2A, 0.6),
		shade = Tone.mix(w, OWN, c.hair, 0xD8653C, 0.42),
		deep = Tone.mix(w, OWN, c.hair, 0xC0502E, 0.56),
		glint = Tone.glint(w, OWN),
	}, { tipFrom = 0.52, tipMuch = 0.9 })
end

-- The colour of the shade on that one.
local function shaded(hair: any, colour: any): any
	return if type(hair.shadeOf) == "function" then hair.shadeOf(colour) else hair.shadeOf
end

-- The bow, seen from the middle of the head: the knot, her right loop.
local KNOT = V(0, 1.36, 0.22)
local LOOP = { V(0.06, 1.36, 0.22), V(0.42, 1.52, 0.24), V(0.9, 1.72, 0.26), V(1.36, 1.8, 0.28) }

return {
	id = "doubleknot",
	slot = "hair",
	name = "Double Knot",
	set = "ribbonvow",
	tier = 3,
	channels = { "hair", "tip", "metal" },
	line = { front = 0.78, side = 0.16, shade = 0.1 },
	cap = { back = -0.8, lift = 0.05, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		local lock = start(w, hair)
		local c, head, far = w.colours, w.M.head, w.far
		local glint = Tone.glint(w, OWN)

		-- ── The half that falls ──
		-- What lies below: one calm surface, so that no neck shows between the waves.
		Fan.put(w, hair, {
			name = "under",
			part = { 180, 60 },
			top = 30,
			cuts = { { 76, -0.58 }, { 128, -0.76 }, { 180, -0.78 }, { 232, -0.76 }, { 284, -0.58 } },
			tips = {
				{ 102, -0.78, 0, 0.8 },
				{ 154, -0.84, 0, 0.8 },
				{ 206, -0.84, 0, 0.8 },
				{ 258, -0.78, 0, 0.8 },
			},
			lift = 0.08,
			puff = 0.03,
			step = 0,
			fall = 1,
			rows = 5,
			across = 3,
			colour = hair.shadeOf,
			shade = Tone.mix(w, OWN, c.hair, 0xC0502E, 0.56),
			lines = 0,
			swing = { from = -0.1, many = 3, stiff = 0.6, wind = 0.5 },
			throw = false,
		})
		-- Three broad waves come out from under the edge of the combed half: out, in, and out again at the tip. Beside the great bow the
		-- outer two go down before its loops, the middle one ends above the kittens.
		for _, one in
			{ -- turn, width, how far down, how far out the tip goes
				{ 109, 1.36, 0.98, 1.74 },
				{ 251, 1.36, 0.98, 1.74 },
				{ 180, 1.5, 1.02, 1.62 },
			}
		do
			local turn, size, low = one[1], one[2], one[3]
			local a = math.rad(turn)
			local x, z = sin(a), -math.cos(a)
			local function out(radius: number, y: number): Vector3
				return head + V(x * radius, y, z * radius)
			end
			lock(
				"wave",
				{ size * 0.72, size * 0.92, size, size * 0.96, size * 0.98, size * 0.86, size * 0.52, 0 },
				{
					Mane.on(w, turn, 32, -0.1),
					Mane.on(w, turn, 12, -0.03),
					out(1.28, -0.18),
					out(1.24, -0.52),
					out(1.37, low * -0.84),
					out(one[4], -low),
				},
				{
					bones = 2,
					hold = 0.42,
					stiff = 0.42,
					damp = 0.4,
					heavy = 0.42,
					wind = 0.7,
					rise = false,
					rings = 16,
					thick = 0.24,
					lines = 2,
				}
			)
		end

		-- ── The half that is tied: combed up to the knot, its edge runs from ear to ear ──
		Slick.put(w, hair, {
			lift = 0.21,
			line = Shell.line({
				{ 0, 0.5 },
				{ 40, 0.46 },
				{ 64, 0.24 },
				{ 90, -0.06 },
				{ 125, 0.04 },
				{ 180, 0.16 },
			}),
			knots = { { 180, 80 } },
			both = true,
			lit = glint,
			ring = 30,
			step = 11,
			back = 13,
			rows = 6,
			edge = 0.08,
			from = { { 84, 12 }, { 108, 14 }, { 134, 16 }, { 160, 18 } },
		})

		-- Where the two halves part, the hair is twisted into a slim roll, from behind one ear to behind the other.
		local roll = {}
		for i = 0, 12 do
			local turn = 98 + 164 * i / 12
			local y = 0.13 - 0.15 * (abs(turn - 180) / 82) ^ 1.5
			local r = Band.head(w, turn, y) + 0.2
			roll[i + 1] = head + V(sin(math.rad(turn)) * r, y, -math.cos(math.rad(turn)) * r)
		end
		local rope = Tube.make(w, { path = roll, wide = 0.13, sides = 5, rings = 16, colour = c.hair })
		if not far then
			local long = rope.long
			local function groove(p: number, q: number, h: number): number
				local t = p * long / 0.24 - math.atan2(h, q) / (2 * pi) * 2
				return t - math.floor(t)
			end
			rope.rules = {
				{
					field = function(_, _, _, _, _, _, p, q, h)
						return (0.3 - groove(p, q, h)) * 0.24
					end,
					inside = shaded(hair, c.hair),
				},
				{
					field = function(_, _, _, _, _, _, p, q, h)
						local t = groove(p, q, h)
						return 0.012 - math.min(t, 1 - t) * 0.24
					end,
					inside = hair.line,
				},
			}
		end
		w:Put(rope, {
			name = "roll",
			finish = hair.finish,
			bind = "neck",
			home = "neck",
			line = 0.026,
			tones = false,
			far = true,
			thin = if far then false else nil,
		})

		-- ── The bow ──
		local satin = {
			base = c.hair,
			light = glint,
			deep = shaded(hair, c.hair),
			inside = Tone.mix(w, OWN, c.hair, 0xA03A24, 0.7),
		}
		for s = -1, 1, 2 do
			local path = {}
			for i, p in LOOP do
				path[i] = head + V(p.X * s, p.Y, p.Z)
			end
			local loop = Bow.loop(w, {
				path = path,
				wide = { 0.13, 0.27, 0.4, 0.47, 0.47, 0.42, 0.3 },
				deep = { 0.12, 0.2, 0.28, 0.3, 0.29, 0.24, 0.15 },
				satin = satin,
				folds = { { 0.5, 0.7, 0.045 }, { -0.02, 0.86, 0.05 }, { -0.5, 0.66, 0.045 } },
				band = { 0.66, 0.07 },
				sides = if far then 8 else 14,
				rings = if far then 5 else 10,
			})
			if not far then
				-- It is hair: strands run out of the knot and round the loop.
				w.Cut.split(loop, function(_, _, _, _, _, _, t, v)
					local best = -0.3
					for i, at in { -0.76, -0.3, 0.24, 0.72 } do
						local from, to = 0.2 + 0.07 * i, 0.98
						local u = (t - from) / (to - from)
						if u > 0 and u < 1 then
							best = math.max(best, 0.011 * sin(pi * u) - abs(v - at) * 0.4)
						end
					end
					return best
				end, hair.line)
			end
			local chain = hair:Chain({
				name = "loop",
				path = path,
				bones = 1,
				stiff = 0.62,
				damp = 0.2,
				heavy = 0.25,
				wind = 0.35,
			})
			chain.kind, chain.most = "tail", 30
			w:Put(loop, {
				name = "loop",
				finish = hair.finish,
				bind = chain,
				home = "neck",
				line = 0.034,
				tones = false,
				thin = if far then false else nil,
				far = true,
			})
		end
		w:Put(Bow.knot(w, head + KNOT, V(0.2, 0.23, 0.25), satin, if far then 0.24 else 0.16), {
			name = "knot",
			finish = hair.finish,
			bind = "neck",
			home = "neck",
			line = 0.034,
			tones = false,
			far = true,
			thin = if far then false else nil,
		})
		-- The clip goes through the knot: a star on both sides of it.
		for s = -1, 1, 2 do
			local star = Star.make(w, { r = 0.33, deep = 0.12, gold = c.metal })
			local put = Small.on(
				w,
				CFrame.new(head + KNOT + V(0, 0.02, 0.27 * s))
					* CFrame.Angles(math.rad(-8 * s), 0, math.rad(10)),
				"neck"
			)
			put.name, put.finish, put.line, put.far = "star", "shine", 0.028, s > 0
			w:Put(star, put)
		end
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		Fan.put(w, hair, {
			name = "fringe",
			crown = true,
			swing = true,
			cuts = { { -78, 0.08 }, { -42, 0.42 }, { -14, 0.56 }, { 14, 0.54 }, { 42, 0.42 }, { 78, 0.08 } },
			tips = {
				{ -62, -0.18, -5, 0.95 },
				{ -28, 0.22, -4, 1.0 },
				{ 1, 0.24, 4, 1.0 },
				{ 28, 0.22, 4, 1.0 },
				{ 62, -0.18, 5, 0.95 },
			},
			lift = 0.23,
			puff = 0.07,
			step = 0.02,
			hug = 0.4,
			across = 5,
			rows = 6,
			lines = 1,
			shade = hair.shadeOf,
			dark = 0.24,
			shine = Tone.glint(w, OWN),
			shineAt = 0.52,
		})
		-- One soft wave before each ear.
		for s = -1, 1, 2 do
			lock("side", { 0.1, 0.4, 0.46, 0.42, 0.36, 0 }, {
				{ 62 * s, 50, 0.1 },
				{ 74 * s, 14, 0.22 },
				{ 76 * s, -14, 0.24 },
				w.M.head + V(1.16 * s, -0.66, -0.38),
				w.M.head + V(1.0 * s, -0.92, -0.42),
				w.M.head + V(1.2 * s, -1.14, -0.36),
			}, { bones = 1, hold = 0.5, rings = 11, thick = 0.5, rise = false })
		end
	end,
}
