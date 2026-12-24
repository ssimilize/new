--!native
-- Brown, short and never combed: a mop that falls apart from the whorl, with one tuft that will not lie down.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Tone = require(Build.Tone)

local OWN = 0x8A4F3D -- the hair it was drawn in
local wide = Mane.wide

local function start(w: any, hair: any): any
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, w.colours.hair, 0x24100C, 0.62),
		dusk = 0x3E1A1E,
		much = 0.42,
		glint = Tone.glint(w, OWN, w.Colour.mix(w.colours.hair, 0xF0B090, 0.4)),
	}, { stiff = 0.8, tipMuch = 0, thick = 0.46 })
end

return {
	id = "bedhead",
	slot = "hair",
	name = "Never Combed",
	set = "tinyterror",
	tier = 1,
	channels = { "hair", "tip" },
	-- Still half asleep, as long as nobody is flying.
	live = require(Live.Dust)({
		spot = "dream",
		sprite = "z",
		colour = { 0xFFFFFF, 0xC4CCFF },
		rate = 0.28,
		calm = true, -- never over a face that laughs or dances
		fast = 0,
		awake = 0,
		size = 0.34,
		gravity = -0.5,
		turn = 20,
		life = { 1.6, 2.4 },
	}),
	line = { front = 0.78, side = 0.16, shade = 0.1 },
	cap = { back = -0.5, lift = 0.12, cell = 0.24, ring = 200 },
	back = function(w, hair)
		w:Spot("dream", "neck", w.M.head + V(0.7, 1.5, 0.4))
		w:Spot("dream", "neck", w.M.head + V(0.86, 1.3, 0.5))
		local lock = start(w, hair)
		local head = w.M.head
		local cuts, tips = {}, {}
		for i = 0, 8 do
			local t = 82 + 24.5 * i
			cuts[i + 1] = { t, if i < 3 or i > 5 then -0.66 else -0.5 } -- deep beside the ears: skin showed there
			if i < 8 then
				tips[i + 1] = { t + 12, -0.92 - 0.12 * ((i * 2) % 3) / 2, if i < 4 then -5 else 5, 1.1 }
			end
		end
		Fan.put(w, hair, {
			name = "nape",
			part = { 180, 88 },
			cuts = cuts,
			tips = tips,
			lift = 0.16,
			puff = 0.08,
			step = 0.04,
			fade = 6,
			rows = 6,
			shade = hair.shadeOf,
			dark = 0.4,
			throw = false,
		})
		-- Over it leaves of hair in two rows, each its own way.
		for _, one in
			{
				{ 118, 2, 0.3, 0.02, 1 },
				{ 152, -6, 0.32, 0.02, 1.04 },
				{ 206, -4, 0.3, 0.02, 1.04 },
				{ 240, 0, 0.32, 0.04, 1 },
				{ 98, 24, 0.36, 0.1, 1.06 },
				{ 262, 26, 0.38, 0.12, 1.06 },
				{ 134, 32, 0.36, 0.1, 1.1 },
				{ 180, 26, 0.34, 0.08, 1.14 },
				{ 226, 34, 0.38, 0.12, 1.1 },
			}
		do
			Mane.flick(lock, w, {
				turn = one[1],
				high = one[2],
				reach = one[3],
				up = one[4],
				size = one[5],
				lift = 0.24,
				root = 46,
				bones = 1,
				hold = 0.42,
				stiff = 0.8,
				rings = 7,
			})
		end
		-- One over each ear: a piece of it between two locks looks like a hole.
		for s = -1, 1, 2 do
			lock("cover", wide("leaf", 0.7), {
				{ 104 * s, 44, 0.08 },
				{ 99 * s, 18, 0.22 },
				{ 95 * s, -6, 0.3 },
				{ 93 * s, -26, 0.28 },
				head + V(1.12 * s, -0.8, 0.02),
			}, { bones = 1, hold = 0.5, rings = 9 })
		end
		lock("tuft", { 0.24, 0.36, 0.3, 0.16, 0 }, {
			{ 170, 80, 0.06 },
			head + V(0.02, 1.44, 0.26),
			head + V(0.16, 1.64, 0.34),
			head + V(0.42, 1.68, 0.38),
			head + V(0.64, 1.56, 0.38),
		}, { bones = 1, rings = 8 })
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		local head = w.M.head
		for s = -1, 1, 2 do
			lock("side", wide("leaf", 0.78), {
				{ 64 * s, 46, 0.06 },
				{ 74 * s, 22, 0.2 },
				{ 77 * s, -2, 0.2 },
				{ 76 * s, -22, 0.16 },
				head + V(0.9 * s, -0.72, -0.38),
				head + V(0.78 * s, -0.96, -0.46),
			}, { bones = 1, hold = 0.5 })
			Mane.flick(
				lock,
				w,
				{ turn = 80 * s, high = -6, reach = 0.26, up = 0.02, size = 0.74, lift = 0.2, bones = 1 }
			)
		end
		Fan.put(w, hair, {
			cuts = {
				{ -90, 0.1 },
				{ -64, 0.3 },
				{ -40, 0.44 },
				{ -20, 0.52 },
				{ -2, 0.58 },
				{ 18, 0.54 },
				{ 40, 0.42 },
				{ 64, 0.3 },
				{ 90, 0.1 },
			},
			tips = {
				{ -76, -0.3, 0, 1.2 },
				{ -53, 0.02, -5, 1.1 },
				{ -31, 0.2, -4, 1.1 },
				{ -13, 0.14, 5, 1.1 },
				{ 7, 0.02, -4, 1.1 },
				{ 28, 0.2, 5, 1.1 },
				{ 53, 0.04, 5, 1.1 },
				{ 76, -0.3, 0, 1.2 },
			},
			lift = 0.2,
			puff = 0.09,
			step = 0.05,
			shade = hair.shadeOf,
			shine = Tone.glint(w, OWN, w.Colour.mix(w.colours.hair, 0xF0B090, 0.4)),
			shineAt = 0.6,
		})
	end,
}
