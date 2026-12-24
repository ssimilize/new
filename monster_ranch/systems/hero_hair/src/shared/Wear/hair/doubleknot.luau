--!native
--[[
	Double Knot: half of her hair is tied on top of her head into a bow, two fat loops, a knot and two short ends, a golden star clipped
	into it. The other half falls in three broad waves to the shoulder blades and no further: under it sits the great bow of cloth.
	Page: notes/anime_heads.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Shell = require(Build.Shell)
local Slick = require(Build.Slick)
local Small = require(Build.Small)
local Tone = require(Build.Tone)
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
	}, { tipFrom = 0.62, tipMuch = 0.9 })
end

-- The bow, seen from the middle of the head: the knot, her right loop, the end under it.
local KNOT = V(0, 1.36, 0.22)
local LOOP = { V(0.06, 1.36, 0.22), V(0.42, 1.52, 0.24), V(0.9, 1.72, 0.26), V(1.36, 1.8, 0.28) }
local TAIL = { V(0.08, 1.3, 0.34), V(0.24, 1.12, 0.74), V(0.46, 0.74, 1.12), V(0.66, 0.3, 1.32) }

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
			lift = 0.13,
			puff = 0.03,
			step = 0,
			fall = 0.96,
			rows = 5,
			across = 3,
			colour = hair.shadeOf,
			shade = Tone.mix(w, OWN, c.hair, 0xC0502E, 0.56),
			lines = 0,
			swing = { from = -0.1, many = 3, stiff = 0.6, wind = 0.5 },
			throw = false,
		})
		for _, one in
			{ -- turn, low, width, lift, belly, end
				{ 122, -1.08, 0.94, 0.2, 1.42, 1.36 },
				{ 238, -1.08, 0.94, 0.2, 1.42, 1.36 },
				{ 180, -1.06, 1.12, 0.26, 1.16, 1.12 },
			}
		do
			local size = one[3]
			lock(
				"wave",
				{ size * 0.6, size * 0.95, size, size * 0.94, size, size * 0.86, size * 0.6, 0 },
				Mane.fall(w, {
					turn = one[1],
					low = one[2],
					lift = one[4],
					root = 40,
					from = 1,
					peak = 0,
					belly = one[5],
					spread = one[6],
					back = 0.26,
					waves = 1.25,
					much = 0.11,
					swell = 1.1,
					phase = 0.4,
					steps = 14,
					flick = if one[1] == 180 then 0.1 else 0.22,
				}),
				{
					bones = 2,
					hold = 0.4,
					stiff = 0.42,
					damp = 0.4,
					heavy = 0.42,
					wind = 0.7,
					rise = false,
					rings = 16,
					thick = 0.4,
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

		-- ── The bow ──
		local satin = {
			base = c.hair,
			light = glint,
			deep = hair.shadeOf,
			inside = Tone.mix(w, OWN, c.hair, 0xA03A24, 0.7),
		}
		if type(satin.deep) == "function" then
			satin.deep = satin.deep(c.hair)
		end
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
			-- Its end: short, over the back of the head, cream where it is cut.
			local own = {}
			for i, p in TAIL do
				own[i] = head + V(p.X * s, p.Y, p.Z)
			end
			hair:Lock({
				name = "end",
				path = own,
				wide = { 0.16, 0.34, 0.46, 0.5, 0.36, 0 },
				thick = 0.42,
				rings = 10,
				bones = 1,
				stiff = 0.5,
				damp = 0.35,
				heavy = 0.4,
				wind = 0.8,
				tipFrom = 0.5,
				tipMuch = 1,
			}).kind =
				"tail"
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
			local star = Star.make(w, { r = 0.27, deep = 0.12, gold = c.metal })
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
