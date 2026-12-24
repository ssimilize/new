--!native
-- Night blue hair blown up and to her right, in big clumps like a tail of fire; one white streak runs over it from the brow.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Tone = require(Build.Tone)

local OWN = 0x0D3A6E -- the hair it was drawn in

local function start(w: any, hair: any): any
	local c = w.colours
	-- The streak lies on dark hair: its shade is a breath of that hair, not grey.
	local function tone(much: number, share: number): (any) -> any
		return function(before)
			return if before == c.tip and c.tip ~= c.hair
				then w.Colour.mix(before, c.hair, share)
				else Tone.mix(w, OWN, before, 0x070C30, much)
		end
	end
	local lock = Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, c.hair, 0x020A20, 0.66),
		shade = tone(0.46, 0.1),
		deep = tone(0.62, 0.12),
		lines = 0,
	}, { stiff = 0.85, tipMuch = 0, thick = 0.6, rise = false })
	-- Dark on dark: every clump gets a drawn edge, or they would run together.
	local kit = hair._strands
	hair._strands = function(self, shape, curve, options, paint, line)
		kit(self, shape, curve, options, paint, line)
		if w.far or options.edge == false then
			return
		end
		table.insert(shape.rules, {
			field = function(_, _, _, _, _, _, p, q, h)
				local half = w.Lock.pick(options.wide, math.clamp(p, 0, 1)) / 2
				return if h < 0 then -0.05 else 0.03 * math.min(1, p * 5) - (1 - math.abs(q)) * half
			end,
			inside = hair.line,
		})
	end
	return lock
end

-- A clump: over the skull, off it, and straight out into a long point. path: its way on the head and its bend, then the point.
local function clump(lock: any, w: any, size: number, path: any, o: any?)
	local head = w.M.head
	local way = {}
	for i, p in path do
		way[i] = if typeof(p) == "Vector3" then head + p else p
	end
	local options = table.clone(o or {})
	options.bones, options.rings = options.bones or 1, options.rings or 11
	options.hold = 0.5
	local wide = {}
	for i, v in options.wide or { 0.42, 0.88, 1, 0.86, 0.62, 0.34, 0 } do
		wide[i] = v * size
	end
	options.wide = nil
	lock(options.name or "clump", wide, way, options)
end

return {
	id = "bluestreak",
	slot = "hair",
	name = "Streak of Light",
	set = "comet",
	tier = 3,
	channels = { "hair", "tip" },
	-- A light shoots along the streak, from the brow over the crown.
	live = require(Live.Glint)({ spot = "streak", every = 4.6, size = 0.7, run = true, colour = "tip" }),
	line = { front = 0.76, side = 0.16, shade = 0.1 },
	cap = { back = -0.5, lift = 0.12, cell = 0.26, ink = false, ring = 200 },
	back = function(w, hair)
		local lock = start(w, hair)
		local dark = hair.shadeOf(w.colours.hair)
		-- Short and dark in the neck.
		local cuts, tips = {}, {}
		for i = 0, 8 do
			local t = 80 + i * 25
			cuts[i + 1] = { t, -0.74 }
			if i < 8 then
				tips[i + 1] = { t + 15, -0.98 - 0.12 * (i % 2), 4, 1.15 }
			end
		end
		Fan.put(w, hair, {
			name = "under",
			part = { 180, 88 },
			top = 30,
			cuts = cuts,
			tips = tips,
			lift = 0.15,
			puff = 0.06,
			step = 0.04,
			fade = 6,
			rows = 5,
			colour = dark,
			shade = hair.shadeOf(dark),
			lines = 0,
			rim = false,
			throw = false,
		})
		-- What the clumps come out of: smooth over the crown.
		Fan.put(w, hair, {
			name = "crown",
			part = { 180, 88 },
			crown = true,
			cuts = { { 80, 0.1 }, { 130, 0 }, { 180, -0.04 }, { 230, 0 }, { 280, 0.1 } },
			tips = { { 108, -0.2 }, { 158, -0.24 }, { 205, -0.24 }, { 255, -0.2 } },
			lift = 0.16,
			puff = 0.04,
			step = 0.02,
			fade = 6,
			shade = hair.shadeOf,
			lines = 0,
			throw = false,
		})
		-- Over the ears, whatever front she wears.
		for s = -1, 1, 2 do
			clump(
				lock,
				w,
				0.72,
				{ { 106 * s, 50, 0.08 }, { 98 * s, 26, 0.2 }, { 92 * s, 4, 0.22 }, { 90 * s, -20, 0.2 } }
			)
		end
		-- Behind, from the whorl down over the skull: broad petals, every one a little over the next.
		local petal = { wide = { 0.36, 0.8, 1.04, 1.08, 0.94, 0.58, 0 } }
		clump(
			lock,
			w,
			0.8,
			{ { 236, 68, 0.12 }, { 240, 38, 0.24 }, { 238, 8, 0.3 }, V(-1.16, -0.46, 1.08) },
			petal
		)
		clump(
			lock,
			w,
			0.92,
			{ { 216, 74, 0.14 }, { 210, 42, 0.28 }, { 206, 10, 0.36 }, V(-0.44, -0.5, 1.42) },
			petal
		)
		clump(
			lock,
			w,
			0.98,
			{ { 148, 74, 0.12 }, { 138, 44, 0.28 }, { 130, 14, 0.38 }, V(1.36, -0.44, 1.3) },
			petal
		)
		clump(
			lock,
			w,
			1.02,
			{ { 190, 78, 0.16 }, { 174, 46, 0.32 }, { 170, 12, 0.42 }, V(0.48, -0.56, 1.56) },
			petal
		)
		-- To her left: small ones, bent up.
		clump(
			lock,
			w,
			0.58,
			{ { 262, 34, 0.1 }, { 266, 12, 0.24 }, V(-1.44, 0.02, 0.3), V(-1.6, -0.42, 0.4) }
		)
		clump(
			lock,
			w,
			0.62,
			{ { 262, 50, 0.08 }, V(-1.22, 0.74, 0.24), V(-1.52, 0.62, 0.32), V(-1.78, 0.3, 0.42) }
		)
		clump(
			lock,
			w,
			0.6,
			{ { 250, 48, 0.08 }, V(-1.18, 0.98, 0.42), V(-1.48, 1.08, 0.54), V(-1.68, 1.34, 0.64) }
		)
		clump(
			lock,
			w,
			0.6,
			{ { 262, 60, 0.06 }, V(-0.94, 1.38, 0.18), V(-1.06, 1.74, 0.2), V(-0.86, 2.14, 0.26) }
		)
		-- To her right: the long ones the wind holds.
		clump(
			lock,
			w,
			0.92,
			{ { 114, 38, 0.1 }, { 112, 14, 0.26 }, V(1.5, -0.04, 0.8), V(1.84, -0.46, 0.98) }
		)
		clump(
			lock,
			w,
			1.06,
			{ { 122, 60, 0.1 }, { 110, 36, 0.28 }, V(1.66, 0.56, 0.84), V(2.16, 0.28, 1.14) }
		)
		clump(lock, w, 1.0, { { 140, 74, 0.1 }, { 116, 52, 0.3 }, V(1.6, 1.1, 0.8), V(2.08, 1.08, 1.18) })
		clump(lock, w, 0.92, { { 110, 74, 0.1 }, { 98, 60, 0.24 }, V(1.14, 1.54, 0.4), V(1.6, 1.94, 0.74) })
		clump(
			lock,
			w,
			1.0,
			{ { 256, 70, 0.08 }, { 190, 80, 0.26 }, V(0.12, 1.8, 0.24), V(0.5, 2.46, 0.62) },
			{ out = V(-0.7, 0.7, -0.2) }
		)
		-- Where the streak ends: a white point out of the whorl.
		local white = w.colours.tip
		clump(
			lock,
			w,
			0.7,
			{ { 190, 58, 0.26 }, { 160, 54, 0.46 }, V(0.96, 1.36, 1.2), V(1.5, 1.66, 1.42) },
			{ name = "streak", base = white, tip = white, thick = 0.5 }
		)
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		local head = w.M.head
		for s = -1, 1, 2 do
			lock("side", { 0.1, 0.42, 0.46, 0.36, 0.2, 0 }, {
				{ 58 * s, 44, 0.04 },
				{ 72 * s, 18, 0.16 },
				{ 75 * s, -10, 0.16 },
				head + V(0.98 * s, -0.6, -0.46),
				head + V(0.78 * s, -1.02, -0.56),
			}, { bones = 1, hold = 0.5 })
		end
		Fan.put(w, hair, {
			name = "fringe",
			cuts = {
				{ -80, 0.1 },
				{ -42, 0.5 },
				{ -20, 0.7 },
				{ 2, 0.5 },
				{ 24, 0.46 },
				{ 80, 0.08 },
			},
			tips = {
				{ -60, -0.12, -4, 1.1 },
				{ -31, 0.4, 6, 1.2 },
				{ -2, 0.1, 6, 1.2 },
				{ 17, 0.26, 7, 1.2 },
				{ 46, 0.06, 8, 1.15 },
			},
			sweep = -10,
			lift = 0.17,
			puff = 0.09,
			step = 0.05,
			across = 6,
			rows = 7,
			shade = hair.shadeOf,
			dark = 0.3,
			lines = 0,
		})
		-- Over her right temple two clumps blow back, over the left one a short one.
		clump(lock, w, 0.62, { { 30, 38, 0.16 }, { 56, 26, 0.26 }, { 72, 10, 0.34 }, V(1.62, -0.52, -0.02) })
		clump(lock, w, 0.72, { { 24, 46, 0.16 }, { 54, 38, 0.27 }, { 74, 28, 0.42 }, V(1.94, 0.1, 0.22) })
		clump(
			lock,
			w,
			0.6,
			{ { -34, 54, 0.14 }, { -58, 38, 0.26 }, { -72, 20, 0.36 }, V(-1.52, -0.06, -0.12) }
		)
		-- The streak: a hook on the brow, broad over the crown, two points on her right.
		local white = w.colours.tip
		local o = { base = white, tip = white, bones = 0, thick = 0.3, rings = 15, lines = { -0.3, 0.25 } }
		lock("streak", { 0, 0.36, 0.62, 0.74, 0.62, 0.42, 0.24, 0 }, {
			{ -31, 27, 0.32 },
			{ -41, 40, 0.33 },
			{ -38, 54, 0.27 },
			{ -8, 63, 0.24 },
			{ 32, 54, 0.31 },
			{ 56, 41, 0.42 },
			{ 74, 27, 0.54 },
		}, o)
		lock("streak", { 0.3, 0.42, 0.34, 0.18, 0 }, {
			{ -28, 60, 0.22 },
			{ 0, 73, 0.26 },
			{ 62, 70, 0.34 },
			{ 86, 54, 0.5 },
		}, o)
		for _, at in
			{ { -38, 34, 0.62 }, { -38, 54, 0.62 }, { -8, 65, 0.6 }, { 32, 56, 0.68 }, { 68, 32, 0.86 } }
		do
			w:Spot("streak", "neck", w.Hair.at(at[1], at[2], at[3]))
		end
	end,
}
