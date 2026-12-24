--!native
-- The night sky, let down: indigo that runs into violet in long waves, golden stars caught in it, two that dangle at the ends.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Small = require(Build.Small)
local Tone = require(Build.Tone)

local OWN = 0x2C2480 -- the hair it was drawn in

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, c.hair, 0x0A0428, 0.6),
		shade = function(before)
			return Tone.mix(w, OWN, before, 0x140840, 0.36)
		end,
		deep = function(before)
			return Tone.mix(w, OWN, before, 0x100634, 0.54)
		end,
		light = Tone.glint(w, OWN, 0x5A4AC8),
		glint = Tone.glint(w, OWN, w.Colour.mix(c.hair, 0xA8A0FF, 0.5)),
	}, { tipFrom = 0.3, tipMuch = 1, thick = 0.42 })
end

-- A star of four long points or five short ones, flat on the hair or hanging.
local function star(w: any, r: number, points: number): any
	return Small.plate(
		w,
		w.Cut.star(r, if points == 4 then 0.3 else 0.5, points),
		{ rings = 2, thick = 0.08, colour = w.colours.metal }
	)
end

local function pin(w: any, shape: any, at: Vector3, out: Vector3, lean: number, bind: any)
	local place = CFrame.lookAt(at, at + out) * CFrame.Angles(0, 0, math.rad(lean))
	local put = Small.on(w, place, bind)
	put.name, put.finish, put.line, put.tones = "star", "matt", 0.018, false
	w:Put(shape, put)
end

return {
	id = "starfallhair",
	slot = "hair",
	name = "Night Sky",
	tier = 4,
	channels = { "hair", "tip", "metal" },
	live = require(Live.Stars),
	line = { front = 0.78, side = 0.16, shade = 0.1 },
	cap = { back = -0.5, lift = 0.1, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		local lock = start(w, hair)
		local c, head = w.colours, w.M.head
		local function fall(name: string, turn: number, low: number, size: number, o: any): (any, any)
			local path = Mane.fall(w, {
				turn = turn,
				low = low,
				lift = o.lift,
				spread = o.spread or 1.9,
				back = o.back or 0.46,
				waves = 1.6,
				much = o.much or 0.27,
				swell = 0.7,
				phase = 1.4 + (turn - 180) * 0.012,
				flick = 0.42,
				steps = 16,
			})
			local chain = lock(
				name,
				{ size * 0.4, size * 0.86, size, size * 1.0, size * 1.05, size * 0.96, size * 0.6, 0 },
				path,
				{
					bones = 3,
					hold = 0.4,
					stiff = 0.3,
					damp = 0.5,
					heavy = 0.45,
					wind = 0.95,
					rings = o.rings or 14,
					dark = o.dark,
					fine = o.fine,
					rise = false,
				}
			)
			return chain, path
		end
		for _, t in { 98, 130, 164, 196, 230, 262 } do
			fall(
				"under",
				t,
				-2.1,
				0.98,
				{ lift = 0, back = 0.06, much = 0.1, spread = 1.7, dark = 1, fine = 0, rings = 9 }
			)
		end
		local stars = {}
		for i, t in { 94, 266, 118, 242, 144, 216, 180 } do
			local chain, path = fall("fall", t, -2.62 + 0.2 * (i % 3), 0.98, { lift = 0.26 })
			stars[i] = { chain, path, t }
		end
		-- Stars that lie on the waves, stars that hang from two of them.
		for _, one in
			{

				{ 3, 11, 0.24, -8 },

				{ 4, 8, 0.2, 14 },
				{ 7, 12, 0.26, 6 },
				{ 5, 9, 0.18, 0 },
				{ 6, 13, 0.2, 18 },
			}
		do
			local row = stars[one[1]]
			if not w.far or one[1] < 3 then
				local a = math.rad(row[3])
				local out = V(math.sin(a), 0.06, -math.cos(a))
				local at = row[2][one[2]]
				w:Spot("star", row[1], at + out * 0.34, if one[2] > 10 then 2 else 1)
				pin(
					w,
					star(w, one[3], 4),
					at + out * 0.2,
					out,
					one[4],
					w.Hair.pin(row[1], if one[2] > 10 then 2 else 1)
				)
			end
		end
		for i = 1, 2 do
			local row = stars[i]
			local last = row[2][#row[2]]
			w:Spot("star", row[1], last + V(0, -0.16, 0))
			w:Spot("sky", row[1], last)
			w:Spot("sky", row[1], row[2][math.floor(#row[2] / 2)], 1)
			local a = math.rad(row[3])
			pin(
				w,
				star(w, 0.17, 5),
				last + V(0, -0.16, 0),
				V(math.sin(a) * 0.4, 0, -1),
				12,
				w.Hair.pin(row[1], 3)
			)
		end
		-- The crown, smooth, with a light on it.
		local cuts, tips = {}, {}
		for i = 0, 6 do
			cuts[i + 1] = { 84 + i * 32, 0.02 }
			if i < 6 then
				tips[i + 1] = { 100 + i * 32, -0.46, 0, 1 }
			end
		end
		Fan.put(w, hair, {
			name = "crown",
			part = { 180, 88 },
			crown = true,
			cuts = cuts,
			tips = tips,
			lift = 0.34,
			puff = 0.05,
			step = 0.01,
			rows = 6,
			across = 4,
			fade = 8,
			shade = hair.shadeOf,
			dark = 0.22,
			lines = 1,
			shine = Tone.glint(w, OWN, w.Colour.mix(c.hair, 0xA8A0FF, 0.5)),
			shineAt = 0.66,
			throw = false,
		})
		for s = -1, 1, 2 do
			-- Tufts that leave the smooth hair: out and back.
			lock("tuft", { 0.05, 0.5, 0.66, 0.6, 0.36, 0 }, {
				{ 90 * s, 56, 0.1 },
				{ 98 * s, 26, 0.34 },
				head + V(1.32 * s, 0.06, 0.4),
				head + V(1.62 * s, -0.14, 0.72),
				head + V(1.86 * s, -0.06, 0.94),
				head + V(2.02 * s, 0.2, 1.06),
			}, { bones = 1, hold = 0.5, rings = 11, rise = false, tipMuch = 0.4, out = V(0.7 * s, 1, -0.5) })
			lock("tuft", { 0.05, 0.44, 0.56, 0.5, 0.3, 0 }, {
				{ 112 * s, 30, 0.2 },
				{ 116 * s, 4, 0.36 },
				head + V(1.28 * s, -0.42, 0.74),
				head + V(1.5 * s, -0.66, 1.02),
				head + V(1.7 * s, -0.62, 1.22),
				head + V(1.84 * s, -0.4, 1.32),
			}, { bones = 1, hold = 0.5, rings = 10, rise = false, tipMuch = 0.6, out = V(0.7 * s, 1, -0.3) })
		end
		lock("feeler", { 0.08, 0.2, 0.2, 0.14, 0 }, {
			{ 180, 82, 0.02 },
			head + V(0.12, 1.42, 0.02),
			head + V(0.0, 1.7, -0.08),
			head + V(-0.3, 1.74, -0.16),
			head + V(-0.52, 1.54, -0.2),
		}, { bones = 1, rings = 11, stiff = 0.4, damp = 0.25, tipMuch = 0, flat = true, out = V(0, 0.3, -1) })
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		local c, head = w.colours, w.M.head
		-- Dust of stars on the locks that hang in front.
		local kit = hair._strands
		hair._strands = function(self, shape, curve, options, paint, line)
			kit(self, shape, curve, options, paint, line)
			if options.name ~= "side" or w.far then
				return
			end
			local long, seed = shape.long, self.count
			for i = 1, 3 do
				local p0, q0 =
					0.3 + 0.2 * i + 0.05 * math.sin(seed * 3 + i), 0.5 * math.sin(seed * 2 + i * 2.4)
				table.insert(shape.rules, {
					field = function(_, _, _, _, _, _, p, q)
						local a, b = (p - p0) * long, (q - q0) * w.Lock.pick(options.wide, p0) / 2
						return 0.034 - math.sqrt(a * a + b * b)
					end,
					inside = c.metal,
				})
			end
		end
		Fan.put(w, hair, {
			name = "fringe",
			crown = true,
			cuts = {
				{ -80, 0.06 },
				{ -46, 0.4 },
				{ -22, 0.58 },
				{ -2, 0.64 },
				{ 18, 0.6 },
				{ 44, 0.42 },
				{ 80, 0.06 },
			},
			tips = {
				{ -64, -0.2, -6, 1 },
				{ -34, 0.2, -6, 1.05 },
				{ -11, 0.16, -5, 1.05 },
				{ 8, 0.28, 5, 1.05 },
				{ 31, 0.16, 6, 1.05 },
				{ 64, -0.2, 6, 1 },
			},
			lift = 0.18,
			puff = 0.08,
			step = 0.03,
			hug = 0.4,
			across = 6,
			rows = 7,
			colour = function(_, p)
				return w.Colour.mix(c.hair, c.tip, 0.7 * (1 - math.clamp(p / 0.5, 0, 1)) ^ 1.4)
			end,
			lines = 1,
			shine = Tone.glint(w, OWN, w.Colour.mix(c.hair, 0xA8A0FF, 0.5)),
			shineAt = 0.62,
			shade = hair.shadeOf,
			dark = 0.26,
		})
		for s = -1, 1, 2 do
			local chain = lock("side", { 0.34, 0.54, 0.58, 0.56, 0.5, 0.42, 0.26, 0 }, {
				{ 46 * s, 68, 0.1 }, -- high up: between it and the fringe the dark of the cap was seen
				{ 60 * s, 46, 0.18 },
				{ 72 * s, 20, 0.24 },
				{ 77 * s, -10, 0.3 },
				head + V(1.26 * s, -0.6, -0.4),
				head + V(1.12 * s, -1.08, -0.54),
				head + V(1.4 * s, -1.56, -0.56),
				head + V(1.26 * s, -1.98, -0.6),
				head + V(1.56 * s, -2.32, -0.56),
			}, { bones = 3, hold = 0.42, rings = 16, rise = false, stiff = 0.4 })
			pin(
				w,
				star(w, if s > 0 then 0.24 else 0.2, 4),
				head + V(1.24 * s, if s > 0 then -0.94 else -1.3, -0.8),
				V(0.3 * s, 0, -1),
				10 * s,
				w.Hair.pin(chain, 1)
			)
			w:Spot("star", chain, head + V(1.24 * s, if s > 0 then -0.94 else -1.3, -0.94), 1)
		end
		local a = math.rad(46)
		local out = V(math.sin(a), 0.5, -math.cos(a)).Unit
		pin(w, star(w, 0.25, 4), w.Hair.at(48, 34, 0.36), out, 8, "neck")
		w:Spot("star", "neck", w.Hair.at(48, 34, 0.36) + out * 0.14)
	end,
}
