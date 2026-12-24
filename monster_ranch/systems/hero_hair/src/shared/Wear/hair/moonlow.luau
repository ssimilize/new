--!native
-- Midnight blue, ragged in front with two silver strands, combed back and tied low in the neck.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Tone = require(Build.Tone)

local OWN = 0x333A8A -- the hair it was drawn in
local wide = Mane.wide

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		glint = Tone.glint(w, OWN, w.Colour.mix(c.hair, 0x8C9CF0, 0.5)),
		line = Tone.line(w, OWN, c.hair, 0x0A0A24, 0.6),
		shade = Tone.mix(w, OWN, c.hair, 0x0E0E34, 0.5),
		deep = Tone.mix(w, OWN, c.hair, 0x0E0E34, 0.72),
	}, { stiff = 0.8, tipMuch = 0, thick = 0.46 })
end

return {
	id = "moonlow",
	slot = "hair",
	name = "Midnight Knot",
	set = "lanternmoth",
	tier = 2,
	channels = { "hair", "tip", "second" },
	line = { front = 0.78, side = 0.16, shade = 0.1 },
	cap = { back = -0.5, lift = 0.12, cell = 0.24, ring = 200 },
	back = function(w, hair)
		local lock = start(w, hair)
		local c, head = w.colours, w.M.head
		local knot = head + V(0, -0.94, 0.98)
		-- Combed down and together to the band, from ear to ear.
		local cuts, tips = {}, {}
		for i = 0, 6 do
			cuts[i + 1] = { 84 + i * 32, -0.44 - 0.16 * math.sin(math.pi * i / 6) }
			if i < 6 then
				tips[i + 1] = { 100 + i * 32, -0.6 - 0.24 * math.sin(math.pi * (i + 0.5) / 6), 0, 1 }
			end
		end
		Fan.put(w, hair, {
			name = "over",
			part = { 180, 88 },
			cuts = cuts,
			tips = tips,
			lift = 0.17,
			puff = 0.05,
			step = 0.02,
			fade = 6,
			rows = 7,
			shade = hair.shadeOf,
			dark = 0.24,
			lines = 1,
			shine = Tone.glint(w, OWN, w.Colour.mix(c.hair, 0x8C9CF0, 0.5)),
			shineAt = 0.62,
			throw = false,
		})
		for _, t in { 122, 152, 180, 208, 238 } do
			lock("comb", { 0.4, 0.5, 0.42, 0.24 }, {
				{ t, 4, 0.1 },
				{ 180 + (t - 180) * 0.86, -22, 0.16 },
				{ 180 + (t - 180) * 0.5, -40, 0.2 },
				knot + V((180 - t) * 0.002, 0.06, -0.06),
			}, { bones = 0, thick = 0.36, rings = 7 })
		end
		-- The tail: a brush, full in the middle.
		local spine = {
			knot,
			knot + V(0, -0.26, 0.14),
			knot + V(0, -0.7, 0.18),
			knot + V(0, -1.2, 0.12),
			knot + V(0, -1.62, 0.18),
		}
		local chain = hair:Chain({
			name = "tail",
			path = spine,
			bones = 3,
			stiff = 0.3,
			damp = 0.5,
			heavy = 0.5,
			wind = 1,
		})
		for _, one in
			{
				{ 0, 0.16, 1, 0.62 },
				{ 0.2, 0.08, 0.92, 0.5 },
				{ -0.2, 0.08, 0.88, 0.5 },
				{ 0.34, -0.06, 0.76, 0.4 },
				{ -0.34, -0.06, 0.8, 0.4 },
			}
		do
			local own = {}
			for i, p in w.Lock.along(w.Lock.soft(spine, 6), 7) do
				local t = (i - 1) / 6
				if t > one[3] + 0.02 then
					break
				end
				local open = math.sin(math.min(1, t * 1.7 + 0.12) * math.pi / 2) * (1 - 0.35 * t)
				own[i] = p + V(one[1] * open * 1.1, 0, one[2] * open)
			end
			lock(
				"tail",
				{ one[4] * 0.36, one[4] * 0.9, one[4], one[4] * 0.7, 0 },
				own,
				{ chain = chain, thick = 0.5, rings = 9, out = V(0, 0.2, 1) }
			)
		end
		local tie = w.Shape.new()
		for i = 0, 1 do
			tie:Add(
				require(Build.Small).ring(w, 0.19, 0.085, c.second, { sides = 14, around = 5 }),
				CFrame.new(knot + V(0, 0.05 - i * 0.12, 0.02 + i * 0.04))
					* CFrame.Angles(math.rad(-20 + i * 8), 0, math.rad(4 - i * 8))
			)
		end
		w:Put(tie, { name = "tie", bind = "neck", home = "neck", finish = "matt", line = 0.02 })
		-- Three over each ear that stand off, and the crown.
		for s = -1, 1, 2 do
			for _, one in
				{
					{ 92, 34, 0.5, 0.2, 0.98 },
					{ 98, 8, 0.56, 0.12, 1.02 },
					{ 122, 34, 0.5, 0.2, 0.96 },
					{ 100, -18, 0.3, 0.02, 0.8 },
				}
			do
				Mane.flick(lock, w, {
					turn = 180 - s * (180 - one[1]),
					high = one[2],
					reach = one[3],
					up = one[4],
					size = one[5],
					lift = 0.16,
				})
			end
		end
		lock("tuft", wide("slim", 0.9), {
			{ 60, 84, 0.06 },
			head + V(0.3, 1.4, 0.02),
			head + V(0.62, 1.4, 0.08),
			head + V(0.92, 1.26, 0.14),
		}, { bones = 1, rings = 8 })
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		local head, silver = w.M.head, w.colours.tip
		for s = -1, 1, 2 do
			-- The silver strand between two dark ones.
			lock("side", wide("leaf", 0.62), {
				{ 70 * s, 50, 0.1 },
				{ 80 * s, 26, 0.24 },
				{ 82 * s, -2, 0.22 },
				{ 80 * s, -26, 0.16 },
				head + V(0.96 * s, -0.94, -0.2),
				head + V(0.9 * s, -1.24, -0.28),
			}, { bones = 1, hold = 0.5 })
			lock("silver", { 0.16, 0.26, 0.32, 0.3, 0.2, 0 }, {
				{ 56 * s, 36, 0.03 },
				{ 61 * s, 18, 0.15 },
				{ 65 * s, -4, 0.2 },
				{ 66 * s, -26, 0.16 },
				head + V(0.8 * s, -0.94, -0.52),
				head + V(0.6 * s, -1.26, -0.62),
			}, { bones = 1, hold = 0.5, base = silver, tip = silver, fine = 1 })
		end
		Fan.put(w, hair, {
			cuts = {
				{ -90, 0.1 },
				{ -68, 0.34 },
				{ -41, 0.5 },
				{ -12, 0.64 },
				{ 9, 0.64 },
				{ 39, 0.5 },
				{ 67, 0.34 },
				{ 90, 0.1 },
			},
			tips = {
				{ -78, -0.4, 0, 1.2 },
				{ -58, 0, -2, 1 },
				{ -33, 0.18, -4, 0.95 },
				{ -2, -0.04, 3, 1.05 },
				{ 31, 0.18, 4, 0.95 },
				{ 56, 0, 2, 1 },
				{ 78, -0.4, 0, 1.2 },
			},
			across = 6,
			lift = 0.18,
			puff = 0.08,
			step = 0.05,
			shade = hair.shadeOf,
			shine = Tone.glint(w, OWN, w.Colour.mix(w.colours.hair, 0x8C9CF0, 0.55)),
			shineAt = 0.58,
		})
		lock("wisp", { 0.2, 0.28, 0.24, 0.15, 0 }, {
			{ 0, 86, 0.04 },
			head + V(-0.08, 1.42, -0.18),
			head + V(-0.32, 1.6, -0.3),
			head + V(-0.64, 1.6, -0.38),
			head + V(-0.94, 1.4, -0.42),
		}, { lines = {}, stiff = 0.7, rings = 9, thick = 0.55 })
	end,
}
