--!native
-- As soft as whipped cream: big tufts that curl up at their ends, and two cat ears in them.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Ear = require(Build.Ear)
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Tone = require(Build.Tone)

local OWN = 0xFBF4E8 -- the hair it was drawn in

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, c.hair, 0x4A4060, 0.62),
		shade = Tone.mix(w, OWN, c.hair, 0xA79CC0, 0.46),
		deep = Tone.mix(w, OWN, c.hair, 0x8D82AC, 0.56),
		glint = Tone.glint(w, OWN, 0xFFFFFF),
	}, { tipMuch = 0, thick = 0.5, fine = 0 }) -- cream has no strands
end

return {
	id = "fluffcat",
	slot = "hair",
	name = "Whipped Cream Cat",
	tier = 3,
	channels = { "hair", "tip" },
	line = { front = 0.76, side = 0.16, shade = 0.1 },
	cap = { back = -0.5, lift = 0.12, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		local lock = start(w, hair)
		local c, head = w.colours, w.M.head
		-- Full below, so that no neck shows between the tufts.
		local cuts, tips = {}, {}
		for i = 0, 8 do
			cuts[i + 1] = { 74 + i * 26.5, -0.72 }
			if i < 8 then
				tips[i + 1] = {
					87 + i * 26.5,
					-1.02 - 0.1 * math.sin(math.pi * (i + 0.5) / 8),
					if i % 2 == 0 then 4 else -4,
					1,
				}
			end
		end
		Fan.put(w, hair, {
			name = "under",
			part = { 180, 80 },
			cuts = cuts,
			tips = tips,
			lift = 0.26,
			puff = 0.08,
			rows = 6,
			across = 4,
			crown = true,
			round = false,
			lining = true,
			shade = hair.shadeOf,
			dark = 0.4,
			lines = 0,
			throw = false,
		})
		for i, one in
			{
				{ 106, -30, 0.5, -0.06, 1.25 },
				{ 146, -30, 0.26, -0.34, 1.35 },
				{ 182, -34, 0.18, -0.42, 1.4 },
				{ 216, -30, 0.28, -0.32, 1.35 },
				{ 256, -30, 0.5, -0.06, 1.25 },
				{ 94, -2, 0.76, 0.22, 1.25 },
				{ 128, 0, 0.56, -0.02, 1.35 },
				{ 164, 2, 0.28, -0.3, 1.4 },
				{ 200, 2, 0.28, -0.3, 1.4 },
				{ 234, 0, 0.56, 0.0, 1.35 },
				{ 266, -2, 0.76, 0.24, 1.25 },
				{ 116, 26, 0.7, 0.32, 1.3 },
				{ 182, 32, 0.3, -0.22, 1.45 },
				{ 148, 28, 0.44, 0.02, 1.35 },
				{ 216, 30, 0.44, 0.04, 1.35 },
				{ 246, 26, 0.7, 0.34, 1.3 },
			}
		do
			Mane.flick(lock, w, {
				name = "tuft",
				turn = one[1],
				high = one[2],
				reach = one[3],
				up = one[4],
				size = one[5] * 0.98,
				lift = 0.26,
				root = 42,
				bones = if i <= 11 then 1 else 0, -- the wind ruffles all but the top ones
				hold = 0.42,
				stiff = 0.7,
				wind = 0.8,
				rings = 7,
				thick = 0.5,
				twist = 58 * math.abs(math.sin(math.rad(one[1]))),
			})
		end
		-- A little nest on the crown.
		for _, one in
			{ { V(0.5, 1.56, 0.02), 0.5 }, { V(-0.06, 1.7, 0.12), 0.5 }, { V(-0.52, 1.5, 0.04), 0.46 } }
		do
			lock("nest", { 0.2, one[2], one[2] * 0.9, 0.2, 0 }, {
				head + V(0, 1.02, 0.16),
				head + V(one[1].X * 0.4, 1.4, 0.12),
				head + one[1],
				head + one[1] + V(one[1].X * 0.5, -0.06, -0.06),
			}, { bones = 0, rings = 8, flat = true, out = V(0, 0.4, -1), thick = 0.6 })
		end
		Ear.put(w, {
			at = { 0.64, 1.02, 0.06 },
			high = 1.02,
			wide = 0.88,
			outline = Ear.CAT,
			lean = 16,
			back = 4,
			look = 14,
			colour = c.hair,
			inner = w.Colour.mix(Tone.dark(w, OWN, 0xB4A8BC, 0.72), 0xFF9CB4, 0.35),
			inset = 0.62,
			tuft = 2,
			deep = 0.1,
			rings = 3,
			stiff = 1,
		})
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		local head = w.M.head
		for s = -1, 1, 2 do
			-- A round puff at the cheek that rolls in.
			lock("puff", { 0.04, 0.44, 0.62, 0.66, 0.5, 0 }, {
				{ 58 * s, 50, 0.05 },
				{ 70 * s, 20, 0.22 },
				{ 74 * s, -10, 0.28 },
				head + V(1.16 * s, -0.5, -0.44),
				head + V(1.0 * s, -0.86, -0.58),
				head + V(0.7 * s, -0.78, -0.76),
			}, { bones = 1, hold = 0.6, rings = 13, thick = 0.6, rise = false })
			for _, one in { { 82, 0, 0.6, 0.18, 1.1 } } do
				Mane.flick(lock, w, {
					turn = one[1] * s,
					high = one[2],
					reach = one[3],
					up = one[4],
					size = one[5] * 0.9,
					lift = 0.24,
					bones = 1,
					rings = 7,
					thick = 0.46,
				})
			end
		end
		Fan.put(w, hair, {
			name = "fringe",
			cuts = {
				{ -76, 0.1 },
				{ -44, 0.42 },
				{ -20, 0.58 },
				{ 2, 0.62 },
				{ 24, 0.56 },
				{ 46, 0.42 },
				{ 76, 0.1 },
			},
			tips = {
				{ -62, -0.12, -6, 1 },
				{ -32, 0.2, -8, 1.05 },
				{ -8, 0.12, -7, 1.05 },
				{ 13, 0.24, 6, 1.05 },
				{ 35, 0.16, 8, 1.05 },
				{ 62, -0.12, 6, 1 },
			},
			lift = 0.21,
			puff = 0.1,
			step = 0.04,
			hug = 0.4,
			across = 7,
			rows = 7,
			lines = 0,
			shade = hair.shadeOf,
			dark = 0.26,
		})
	end,
}
