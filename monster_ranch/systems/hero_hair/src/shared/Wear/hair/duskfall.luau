--!native
-- Hair down to the knees that runs from night blue over violet into pink, parted in the middle, two waves around the face.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Tone = require(Build.Tone)

local OWN = 0x2A2E98 -- the hair it was drawn in

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, c.hair, 0x0A0830, 0.55),
		shade = function(before)
			return Tone.mix(w, OWN, before, 0x1A1060, 0.36)
		end,
		deep = function(before)
			return Tone.mix(w, OWN, before, 0x140C50, 0.54)
		end,
		glint = Tone.glint(w, OWN, 0x5A78E8),
	}, { tipFrom = 0.22, tipMuch = 1, thick = 0.4 })
end

return {
	id = "duskfall",
	slot = "hair",
	name = "Falling Dusk",
	tier = 3,
	channels = { "hair", "tip" },
	line = { front = 0.8, side = 0.16, shade = 0.1 },
	cap = { back = -0.8, lift = 0.1, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		local lock = start(w, hair)
		local function fall(name: string, turn: number, low: number, size: number, o: any)
			lock(
				name,
				{ size * 0.4, size * 0.84, size, size * 1.05, size * 1.12, size * 1.1, size * 0.7, 0 },
				Mane.fall(w, {
					turn = turn,
					low = low,
					lift = o.lift,
					spread = o.spread or 1.9,
					back = o.back or 0.62,
					waves = o.waves or 1.25,
					much = o.much or 0.27,
					swell = 0.6,
					phase = 2.2 + (turn - 180) * 0.008,
					flick = o.flick or 0.26,
					steps = 16,
				}),
				{
					bones = 3,
					hold = 0.38,
					stiff = 0.3,
					damp = 0.5,
					heavy = 0.5,
					wind = 0.9,
					rings = o.rings or 21,
					dark = o.dark,
					fine = o.fine,
					rise = false,
				}
			)
		end
		for _, t in { 116, 158, 202, 244 } do
			fall(
				"under",
				t,
				-2.86,
				1.0,
				{ lift = 0, back = 0.12, much = 0.08, spread = 1.4, dark = 1, fine = 0, rings = 11 }
			)
		end
		for i, t in { 92, 268, 114, 246, 136, 224, 158, 202, 180 } do
			fall("fall", t, -3.3 + 0.2 * (i % 3) - 0.1 * math.sin(math.rad(t - 90)), 1.02, { lift = 0.14 })
		end
		-- Smooth over the crown, a short light.
		local cuts, tips = {}, {}
		for i = 0, 6 do
			cuts[i + 1] = { 84 + i * 32, 0.0 }
			if i < 6 then
				tips[i + 1] = { 100 + i * 32, -0.5, 0, 1 }
			end
		end
		Fan.put(w, hair, {
			name = "crown",
			part = { 180, 88 },
			cuts = cuts,
			tips = tips,
			lift = 0.34,
			puff = 0.05,
			step = 0.01,
			rows = 6,
			across = 4,
			crown = true,
			fade = 8,
			shade = hair.shadeOf,
			dark = 0.22,
			lines = 1,
			shine = Tone.glint(w, OWN, 0x5A78E8),
			shineAt = 0.62,
			throw = false,
		})
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		local head = w.M.head
		Fan.put(w, hair, {
			name = "fringe",
			part = { 0, 88 },
			crown = true,
			cuts = { { -84, 0.0 }, { -50, 0.26 }, { 0, 0.76 }, { 50, 0.26 }, { 84, 0.0 } },
			tips = {
				{ -70, -0.42, -4, 0.9 },
				{ -34, 0.2, -8, 1 },
				{ 34, 0.2, 8, 1 },
				{ 70, -0.42, 4, 0.9 },
			},
			lift = 0.17,
			puff = 0.08,
			step = 0.02,
			hug = 0.4,
			close = 0.12,
			across = 8,
			rows = 8,
			lines = 1,
			shine = Tone.glint(w, OWN, 0x5A78E8),
			shineAt = 0.62,
			shade = hair.shadeOf,
			dark = 0.24,
		})
		for s = -1, 1, 2 do
			-- The wave: out from the parting, in at the cheek, out again on the chest.
			lock("wave", { 0.05, 0.42, 0.6, 0.72, 0.74, 0.62, 0.5, 0.4, 0 }, {
				{ 3 * s, 80, 0.16 },
				{ 24 * s, 64, 0.23 },
				{ 47 * s, 42, 0.25 },
				{ 63 * s, 14, 0.28 },
				head + V(1.2 * s, -0.3, -0.56),
				head + V(1.08 * s, -0.86, -0.72),
				head + V(1.02 * s, -1.4, -0.8),
				head + V(1.26 * s, -1.96, -0.76),
				head + V(1.02 * s, -2.5, -0.74),
			}, {
				bones = 3,
				hold = 0.45,
				rings = 20,
				thick = 0.42,
				rise = false,
				stiff = 0.4,
				tipFrom = 0.2,
				tipMuch = 1.1,
				light = Tone.glint(w, OWN, 0x5A78E8),
			})
			lock("strand", { 0.04, 0.3, 0.42, 0.4, 0.3, 0.2, 0 }, {
				{ 62 * s, 50, 0.05 },
				{ 78 * s, 16, 0.18 },
				{ 82 * s, -16, 0.2 },
				head + V(1.2 * s, -0.9, -0.24),
				head + V(1.3 * s, -1.5, -0.28),
				head + V(1.22 * s, -2.0, -0.32),
				head + V(1.38 * s, -2.5, -0.3),
			}, { bones = 3, hold = 0.45, rings = 13, rise = false, stiff = 0.4 })
		end
	end,
}
