--!native
-- Short and slept in: nearly black, parted over her left eye, thick clumps that flare out at the ears and burn violet at their ends.

local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)

local OWN = 0x2A1C40 -- the hair it was drawn in

local function start(w: any, hair: any): (any, any)
	local dark, tip = w.colours.hair, w.colours.tip
	local lock = Mane.begin(w, hair, {
		own = OWN,
		line = w.Colour.mix(dark, 0x05030A, 0.72),
		dusk = 0x0E0720,
		glint = w.Colour.mix(w.colours.hair, w.colours.tip, 0.62),
		much = 0.42,
		lines = 1,
		calm = 0.07,
	}, { stiff = 0.8, tipFrom = 0.12, tipMuch = 1, thick = 0.42 })
	-- Violet at the points, black before the middle; the lower a lock ends the more of it burns.
	local function glow(far: number): any
		return function(_, p)
			local t = math.clamp(1 - (p - 0.03) / far, 0, 1)
			return w.Colour.mix(dark, tip, t * t * (3 - 2 * t))
		end
	end
	return lock, glow
end

return {
	id = "catnap",
	slot = "hair",
	name = "Catnap",
	set = "shadowking",
	tier = 2,
	channels = { "hair", "tip" },
	live = require(Live.Smoulder)({
		key = "shadow.tongue",
		tones = function(kit)
			local c, mix = kit.colours, kit.mix
			return {
				rim = mix(c.hair, 0x08040F, 0.6),
				edge = mix(mix(c.hair, c.tip, 0.8), 0x12040F, 0.24), -- darker than its middle on any hair, or it is a leaf
				body = c.tip,
				core = mix(c.tip, 0xFFFFFF, 0.55),
			}
		end,
		sprite = "smoke",
		colour = function(kit)
			return { kit.colours.tip, kit.mix(kit.colours.hair, kit.colours.tip, 0.25) }
		end,
		size = 0.42,
		ends = 1.3,
		rate = 0.8,
		fast = 9,
		awake = 14,
		gravity = -0.8,
		glow = 0.25,
	}),
	line = { front = 0.74, side = 0.2, shade = 0.2 },
	cap = { back = -0.5, lift = 0.12, cell = 0.24, ink = false, ring = 200 },
	back = function(w, hair)
		local lock, glow = start(w, hair)
		-- The nape: short points that lie in the neck.
		local function points(name: string, o: any)
			local cuts, tips, many = {}, {}, o.many
			for i = 0, many do
				local t = o.from + (360 - 2 * o.from) * i / many
				cuts[i + 1] = { t, o.cut }
				if i < many then
					local half = (360 - 2 * o.from) / many / 2
					local s = if t + half > 180 then 1 else -1
					tips[i + 1] = { t + half - 3 * s, o.low - o.step * (i % 2), 5 * s, 1.1 }
				end
			end
			Fan.put(w, hair, {
				name = name,
				part = { 180, 88 },
				crown = o.crown,
				cuts = cuts,
				tips = tips,
				lift = o.lift,
				puff = 0.1,
				step = 0.05,
				fade = 6,
				rows = o.rows or 6,
				colour = glow(o.glow),
				shade = hair.shadeOf,
				dark = 0.36,
				lines = 0,
				throw = false,
			})
		end
		points(
			"nape",
			{ from = 84, many = 8, cut = -0.38, low = -0.82, step = 0.12, lift = 0.13, glow = 0.3 }
		)
		points("crown", {
			from = 86,
			many = 6,
			cut = 0.2,
			low = -0.3,
			step = 0.16,
			lift = 0.3,
			glow = 0.24,
			crown = true,
		})
		-- Clumps that flare: over, at and under each ear, and three behind.
		for _, one in
			{
				{ 92, 20, 0.5, 0.04, 1.3 },
				{ 101, 0, 0.6, -0.08, 1.42, 0xF0C8FF },
				{ 111, -20, 0.42, -0.22, 1.2 },
				{ 266, 24, 0.5, 0.1, 1.28 },
				{ 258, 3, 0.58, -0.04, 1.4 },
				{ 249, -18, 0.38, -0.22, 1.16 },
				{ 138, 6, 0.42, -0.02, 1.34 },
				{ 222, 8, 0.42, 0, 1.34 },
				{ 180, 2, 0.4, -0.04, 1.36 },
				{ 156, -16, 0.32, -0.12, 0.92 },
				{ 204, -15, 0.32, -0.12, 0.92 },
			}
		do
			local bind, tip = Mane.flick(lock, w, {
				turn = one[1],
				high = one[2],
				reach = one[3],
				up = one[4],
				size = one[5],
				tip = if one[6] then w.Colour.mix(w.colours.tip, one[6], 0.5) else nil,
				lift = 0.26,
				root = 40,
				bones = 1,
				hold = 0.42,
				stiff = 0.62,
				rings = 8,
				tipFrom = 0.42,
			})
			w:Spot("tip", bind, tip)
		end
	end,
	front = function(w, hair)
		local lock, glow = start(w, hair)
		Fan.put(w, hair, {
			part = { -22, 84 },
			cuts = {
				{ -92, 0.06 },
				{ -66, 0.4 },
				{ -27, 0.84 },
				{ 21, 0.36 },
				{ 46, 0.24 },
				{ 70, 0.08 },
				{ 94, 0 },
			},
			tips = {
				{ -80, -0.2, -6, 1.1 },
				{ -54, 0.3, -9, 0.9 },
				{ 7, -0.2, 6, 1.05 },
				{ 35, 0.14, 7, 0.95 },
				{ 60, -0.44, 4, 1.05 },
				{ 82, -0.6, 5, 1.1 },
			},
			sweep = 5,
			across = 7,
			lift = 0.24,
			puff = 0.12,
			step = 0.07,
			colour = glow(0.3),
			shade = hair.shadeOf,
			dark = 0.24,
			lines = 0,
			shine = w.Colour.mix(w.colours.hair, w.colours.tip, 0.62),
			shineAt = 0.62,
		})
		-- Over the temples petals that lift off the head.
		Mane.flick(lock, w, {
			turn = -76,
			high = 32,
			reach = 0.42,
			up = 0.1,
			size = 0.92,
			root = 38,
			lift = 0.3,
			bones = 0,
			tipFrom = 0.34,
		})
		Mane.flick(lock, w, {
			turn = 78,
			high = 26,
			reach = 0.34,
			up = -0.04,
			size = 0.96,
			root = 42,
			lift = 0.32,
			bones = 0,
			tipFrom = 0.34,
		})
	end,
}
