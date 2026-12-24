--!native
-- Long, smooth and straight, the fringe cut in one line, two locks before the ears: every end dipped into vermilion.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Tone = require(Build.Tone)

local OWN = 0xF8F2F4 -- the hair it was drawn in
local wide = Mane.wide

local function start(w: any, hair: any): any
	hair.ring = false
	hair.line = Tone.line(w, OWN, w.colours.hair, 0x8C84B4, 0.4)
	Mane.clean(hair, {
		shade = Tone.mix(w, OWN, w.colours.hair, 0xA9A0CC, 0.42),
		deep = Tone.mix(w, OWN, w.colours.hair, 0x9A90C0, 0.6),
		calm = 0.03,
		glint = Tone.glint(w, OWN, 0xFFFFFF),
	})
	Mane.dip(hair, w.colours.tip, 0.78, 0.3)
	return Mane.set(hair, { stiff = 0.5, tipMuch = 0, thick = 0.3, lines = {}, bones = 0 })
end

return {
	id = "festival",
	slot = "hair",
	name = "Festival Silk",
	set = "foxlantern",
	tier = 2,
	channels = { "hair", "tip" },
	line = { front = 0.62, side = 0.1, shade = 0.3 },
	cap = { back = -1.08, lift = 0.1, cell = 0.22, ring = 200 },
	back = function(w, hair)
		local lock = start(w, hair)
		local head = w.M.head
		-- A curtain from the crown to the hips. The inner row first, darker, then the smooth one.
		local function fall(turn: number, low: number, size: number, options: any)
			local a = math.rad(turn)
			local s, k = math.sin(a), -math.cos(a)
			lock(options.name, { size * 0.5, size * 0.9, size, size, size * 0.96, size * 0.7, 0 }, {
				{ 180 + (turn - 180) * 0.7, 84, options.lift - 0.04 },
				{ turn, 58, options.lift + 0.02 },
				{ turn, 22, options.lift + 0.04 },
				{ turn, -14, options.lift + 0.04 },
				head + V(s * 0.98, -0.98, k * 0.94 + 0.08),
				head + V(s * 1.06, low * 0.7, k * 0.92 + 0.14),
				head + V(s * 1.14, low, k * 0.9 + 0.2),
			}, {
				bones = 3,
				hold = 0.46,
				stiff = 0.3,
				damp = 0.5,
				heavy = 0.55,
				wind = 0.9,
				rise = false, -- power spreads it like water
				rings = 14,
				dark = options.dark,
				strands = options.strands,
				dip = options.dip,
				thick = 0.24,
				ink = if w.far then false else nil, -- between so many thin ones the line is all one sees from there
				fine = if options.name == "fall" then 1 else 0,
			})
		end
		for _, t in { 118, 150, 180, 210, 242 } do
			fall(t, -1.9, 0.86, { name = "under", lift = 0.02, dark = 0.62, strands = false })
		end
		for i, t in { 98, 262, 124, 236, 152, 208, 180 } do
			-- Those in the middle end higher: in the flight they would come through between the tails of her set.
			local low = if math.abs(t - 180) < 40 then -2.14 - 0.05 * (i % 2) else -2.36 - 0.06 * (i % 3)
			fall(t, low, 0.82, { name = "fall", lift = 0.12 })
		end
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		local head = w.M.head
		-- The two before the ears, first: the fringe lies on them.
		for s = -1, 1, 2 do
			lock("side", { 0.36, 0.56, 0.56, 0.5, 0.45, 0.42, 0.36, 0.08 }, {
				{ 8 * s, 86, 0.07 },
				{ 46 * s, 60, 0.16 },
				{ 63 * s, 34, 0.18 },
				{ 69 * s, 4, 0.17 },
				{ 70 * s, -26, 0.14 },
				head + V(0.88 * s, -1.02, -0.42),
				head + V(0.84 * s, -1.42, -0.5),
				head + V(0.78 * s, -1.78, -0.48),
			}, { bones = 3, hold = 0.5, stiff = 0.45, heavy = 0.5, rings = 13, dip = 0.6, rise = false })
			lock("side", wide("leaf", 0.66), {
				{ 60 * s, 74, 0.12 },
				{ 80 * s, 50, 0.16 },
				{ 87 * s, 24, 0.17 },
				{ 89 * s, -4, 0.16 },
				{ 88 * s, -34, 0.12 },
				head + V(1 * s, -1.12, -0.08),
				head + V(1.02 * s, -1.62, -0.02),
			}, { bones = 3, hold = 0.5, stiff = 0.45, heavy = 0.5, rings = 11, dip = 0.74, rise = false })
		end
		-- The fringe: cut in one line over the lashes, three slits.
		Fan.put(w, hair, {
			cuts = { { -74, 0.16 }, { -42, 0.28 }, { -15, 0.36 }, { 19, 0.34 }, { 35, 0.3 }, { 74, 0.16 } },
			tips = {
				{ -56, 0.12, 0, 0.16 },
				{ -28, 0.2, 0, 0.14 },
				{ 3, 0.16, 0, 0.12 },
				{ 27, 0.215, 0, 0.16 },
				{ 54, 0.13, 0, 0.16 },
			},
			lift = 0.16,
			puff = 0.025,
			step = 0.02,
			colour = w.colours.hair,
			shade = hair.shadeOf,
			dark = 0.12,
			lines = 1,
			throw = 0.06,
		})
	end,
}
