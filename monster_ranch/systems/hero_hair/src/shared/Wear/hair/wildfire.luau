--!native
-- A long wild mane: ragged fringe, points that burst out at the sides, a crest, and a heavy fall down to the hips.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Tone = require(Build.Tone)

local OWN = 0xA91538 -- the hair it was drawn in
local wide = Mane.wide

local function start(w: any, hair: any): any
	local c = w.colours
	hair.line = Tone.line(w, OWN, c.hair, 0x24041A, 0.62)
	hair.ring = false
	Mane.clean(hair, {
		shade = Tone.mix(w, OWN, c.hair, 0x3E0424, 0.46),
		deep = Tone.mix(w, OWN, c.hair, 0x34041F, 0.68),
		lines = 1,
		glint = Tone.glint(w, OWN),
	})
	return Mane.set(hair, { stiff = 0.72, tipFrom = 0.5, thick = 0.46 })
end

return {
	id = "wildfire",
	slot = "hair",
	name = "Wildfire Mane",
	set = "dragonlord",
	tier = 3,
	channels = { "hair", "tip" },
	live = require(Live.Smoulder)({
		key = "ember.tongue",
		tones = function(kit)
			local c, mix = kit.colours, kit.mix
			return {
				rim = mix(c.hair, 0x1A0410, 0.7),
				edge = c.hair,
				body = mix(c.hair, 0xFF7A2A, 0.75),
				core = 0xFFD98A,
			}
		end,
		sprite = "glow",
		colour = function(kit)
			return { 0xFFC46A, kit.mix(kit.colours.hair, 0xFF4A20, 0.6) }
		end,
		size = 0.2,
		rate = 1,
		fast = 10,
		awake = 20,
		gravity = -2,
		glow = 1,
	}),
	line = { front = 0.72, side = 0.24, shade = 0.34 },
	cap = { back = -0.5, lift = 0.12, cell = 0.24, ring = 200 },
	back = function(w, hair)
		local lock = start(w, hair)
		local head = w.M.head
		-- What lies on top is brighter, so that the mane does not become one dark lump.
		local hue = w.colours.hair
		local bright = Tone.glint(w, OWN, w.Colour.mix(hue, 0xF0384E, 0.36))
		local lit = Tone.glint(w, OWN, w.Colour.mix(hue, 0xFF7A80, 0.34))
		if bright == lit then -- another hair than its own: the top only a little lighter than the rest
			bright, lit = w.Colour.mix(hue, lit, 0.3), w.Colour.mix(hue, lit, 0.55)
		end
		-- The fall: from the crown to the hips in three tiers, every lock ends in a point that turns out.
		local function fall(a: number, low: number, out: number, size: number, o: any)
			lock(o.name, { size * 0.5, size * 0.95, size, size * 0.9, size * 0.56, 0 }, {
				{ 180 - a * 32, o.from, 0.12 },
				{ 180 - a * 42, 14, o.lift },
				head + V(a * 0.78, math.min(low * 0.42, -0.2), 1.1 + o.lift * 0.6),
				head + V(a * 0.88 + out * 0.1, low * 0.72, 1.12 + o.lift * 0.6),
				head + V(a * 0.94 + out * 0.42, low * 0.92, 1.18 + o.lift * 0.6),
				head + V(a * 0.96 + out, low, 1.36 + o.lift * 0.6),
			}, {
				bones = if low >= -1.4 then 1 elseif o.name == "under" then 2 else 3,
				hold = if low < -1.4 then 0.4 else 0.56,
				stiff = if low < -1.4 then 0.36 else 0.6,
				damp = 0.5,
				heavy = if low < -1.4 then 0.5 else 0.3,
				wind = 0.9,
				rings = 9,
				dark = o.dark,
				fine = o.fine,
				base = o.base,
				light = o.light,
				thick = 0.4,
			})
		end
		for _, one in
			{
				{ -1.2, -1.9, -0.44 },
				{ 1.2, -2, 0.46 },
				{ -0.68, -2.5, -0.3 },
				{ 0.7, -2.6, 0.32 },
				{ 0.02, -2.85, 0.14 },
			}
		do
			fall(
				one[1],
				one[2],
				one[3],
				0.92,
				{ name = "under", from = 20, lift = 0.08, dark = 0.66, fine = 0 }
			)
		end
		for _, one in
			{ { -1.02, -1.2, -0.5 }, { 1.04, -1.3, 0.5 }, { -0.42, -1.75, -0.26 }, { 0.36, -1.95, 0.24 } }
		do
			fall(one[1], one[2], one[3], 0.98, { name = "fall", from = 40, lift = 0.24, dark = 0.5 })
		end
		for _, one in
			{ { -0.8, -0.5, -0.5 }, { 0.86, -0.6, 0.5 }, { -0.28, -0.86, -0.3 }, { 0.32, -1.02, 0.26 } }
		do
			fall(
				one[1],
				one[2],
				one[3],
				1.02,
				{ name = "fall", from = 60, lift = 0.38, base = bright, light = lit }
			)
		end
		-- Points that burst out behind the ears: long, straight out, their ends turned up.
		local function burst(t: number, high: number, reach: number, up: number, size: number, o: any)
			local s = if t > 180 then -1 else 1
			local a = math.rad(t)
			local x, z = math.sin(a), -math.cos(a)
			local foot = w.Hair.at(t, high, 0.06)
			local bind = lock("burst", wide("leaf", size), {
				{ t - s * 6, high + 26, 0.1 },
				foot + V(x * 0.1, 0.02, z * 0.1),
				foot + V(x * reach * 0.42, -0.1, z * reach * 0.42 + 0.04),
				foot + V(x * reach * 0.8, -0.1 + up * 0.4, z * reach * 0.8 + 0.1),
				foot + V(x * reach * 1.1, up, z * reach * 1.1 + 0.14),
			}, {
				rise = false,
				bones = 1,
				hold = 0.32,
				stiff = 0.8,
				out = V(-z * s, 0.55, x * s),
				dark = o and o.dark,
				base = o and o.base,
				light = o and o.light,
				rings = 9,
				thick = 0.6,
			})
			w:Spot("tip", bind, foot + V(x * reach * 1.1, up, z * reach * 1.1 + 0.14))
		end
		for s = -1, 1, 2 do
			burst(180 - s * 88, 20, 1.02, 0.12, 1.2, { base = bright })
			burst(180 - s * 74, -8, 0.86, 0.02, 1.08, { dark = 0.3 })
			burst(180 - s * 54, 42, 1.04, 0.26, 1.24, { base = bright, light = lit })
			burst(180 - s * 44, 10, 1.12, 0.1, 1.2, { dark = 0.24 })
			burst(180 - s * 24, 30, 0.96, 0.16, 1.1, { base = bright, light = lit })
		end
		-- Over the ears, whatever front she wears.
		for s = -1, 1, 2 do
			lock("side", wide("leaf", 0.9), {
				{ 92 * s, 52, 0.08 },
				{ 95 * s, 28, 0.18 },
				{ 95 * s, 4, 0.18 },
				{ 97 * s, -20, 0.16 },
				{ 104 * s, -38, 0.24 },
				{ 112 * s, -46, 0.42 },
			}, { bones = 1, hold = 0.5, dark = 0.2, rings = 8 })
		end
		-- The crest: feathers of hair that fall apart from the whorl.
		for _, one in
			{
				{ 60, 0.62, 0.36, 0.74 },
				{ 300, 0.7, 0.34, 0.8 },
				{ 128, 0.72, 0.5, 0.8 },
				{ 226, 0.74, 0.52, 0.84 },
				{ 178, 0.7, 0.62, 0.9 },
			}
		do
			local a = math.rad(one[1])
			local s, k = math.sin(a), -math.cos(a)
			local bind = lock("crest", wide("leaf", one[4]), {
				{ one[1], 82, 0.04 },
				head + V(s * one[2] * 0.4, 1.36 + one[3] * 0.3, k * one[2] * 0.4 + 0.1),
				head + V(s * one[2] * 0.9, 1.48 + one[3] * 0.4, k * one[2] * 0.9 + 0.12),
				head + V(s * one[2] * 1.36, 1.36 + one[3] * 0.2, k * one[2] * 1.36 + 0.14),
				head + V(s * one[2] * 1.66, 1.12 + one[3] * 0.1, k * one[2] * 1.66 + 0.14),
			}, { lines = { 0.2 }, thick = 0.42, rings = 8, stiff = 0.8 })
			w:Spot("tip", bind, head + V(s * one[2] * 1.66, 1.12 + one[3] * 0.1, k * one[2] * 1.66 + 0.14))
		end
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		local head = w.M.head
		-- Beside the face: long points down to the chin, one flicks out.
		for s = -1, 1, 2 do
			lock("side", wide("leaf", 0.8), {
				{ 74 * s, 54, 0.1 },
				{ 86 * s, 30, 0.26 },
				{ 90 * s, 4, 0.3 },
				{ 90 * s, -16, 0.4 },
				{ 92 * s, -24, 0.66 },
				{ 94 * s, -25, 0.96 },
			}, { lines = { -0.2 * s }, rise = false })
			lock("side", wide("leaf", 0.78), {
				{ 54 * s, 54, 0.1 },
				{ 68 * s, 32, 0.24 },
				{ 74 * s, 6, 0.2 },
				{ 74 * s, -22, 0.14 },
				head + V(0.88 * s, -0.86, -0.36),
				head + V(0.76 * s, -1.24, -0.42),
			}, { lines = { 0.2 * s }, bones = 2, hold = 0.46 })
		end
		-- The fringe: ragged points, one long between the eyes.
		Fan.put(w, hair, {
			cuts = {
				{ -80, 0 },
				{ -53, 0.28 },
				{ -34, 0.36 },
				{ -13, 0.5 },
				{ 15, 0.46 },
				{ 34, 0.36 },
				{ 53, 0.28 },
				{ 80, 0 },
			},
			tips = {
				{ -63, -0.46, 2, 1.1 },
				{ -42, 0.04, 5 },
				{ -22, 0.14, 7 },
				{ 3, -0.06, 5, 1.1 },
				{ 22, 0.12, -6 },
				{ 43, -0.02, -6 },
				{ 65, -0.5, -2, 1.1 },
			},
			lift = 0.17,
			puff = 0.08,
			step = 0.06,
			shade = hair.shadeOf,
			shine = Tone.glint(w, OWN, w.Colour.mix(w.colours.hair, 0xFF5A78, 0.5)),
			shineAt = 0.62,
		})
		-- Two that stand off the brow and the big one on top.
		lock("tuft", wide("slim", 1.05), {
			{ -14, 78, 0.12 },
			{ -30, 66, 0.42 },
			{ -42, 54, 0.58 },
			{ -50, 40, 0.6 },
			{ -54, 28, 0.56 },
		}, { lines = {}, stiff = 0.85, rings = 8 })
		lock("tuft", { 0.24, 0.4, 0.42, 0.34, 0.2, 0 }, {
			{ 8, 86, 0.02 },
			head + V(-0.02, 1.52, 0.02),
			head + V(0, 1.86, -0.02),
			head + V(0.12, 2.14, 0.02),
			head + V(0.36, 2.28, 0.1),
		}, { lines = { 0.2 }, stiff = 0.8, thick = 0.4, rings = 9, out = V(0, 0.2, -1) })
	end,
}
