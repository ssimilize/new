--!native
-- Black and straight as if cut with a ruler: a full fringe, a fall to the shoulders, a ring of blue light.
local Build = script.Parent.Parent.Parent.Build
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Tone = require(Build.Tone)

local OWN = 0x14162E -- the hair it was drawn in

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, c.hair, c.tip, 0.3),
		shade = Tone.mix(w, OWN, c.hair, 0x02020A, 0.5),
		deep = Tone.mix(w, OWN, c.hair, 0x02020A, 0.7),
	}, { tipMuch = 0 })
end

-- The ring: broad in the middle of a lock, ragged below, a darker rim above.
local function ring(w: any, from: number, wide: number): any
	local c = w.colours
	local bright = Tone.glint(w, OWN)
	local soft = w.Colour.mix(c.hair, bright, 0.45)
	return function(q: number, p: number): number
		local v = q % 1
		local tooth = math.abs((q * 3.1 + 0.2) % 1 * 2 - 1)
		local low = from - 0.05 * tooth - 0.03 * math.sin(q * 2.3)
		local high = from + wide * (0.8 + 0.2 * math.sin(math.pi * v))
		if p > low and p < high then
			return bright
		elseif p > low - 0.05 * tooth and p < high + 0.025 then
			return soft
		end
		return c.hair
	end
end

return {
	id = "straightcut",
	slot = "hair",
	name = "Ink Straight Cut",
	tier = 1,
	channels = { "hair", "tip" },
	line = { front = 0.78, side = 0.16, shade = 0.1 },
	cap = { back = -1.08, lift = 0.1, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		start(w, hair)
		local cuts, tips = {}, {}
		for i = 0, 10 do
			cuts[i + 1] = { 66 + i * 22.8, -1.0 }
			if i < 10 then
				tips[i + 1] = { 77.4 + i * 22.8, -1.04, 0, 0.25 }
			end
		end
		Fan.put(w, hair, {
			name = "fall",
			swing = {
				from = 0.2,
				many = 6,
				stiff = 0.42,
				wind = 0.75,
				heavy = 0.36,
				-- Over the ears it hardly opens: power made a lampshade of it.
				give = function(turn)
					return 0.3 + 0.5 * (0.5 - 0.5 * math.cos(math.rad(turn)))
				end,
			},
			part = { 180, 88 },
			cuts = cuts,
			tips = tips,
			lift = 0.24,
			puff = 0.025,
			step = 0,
			hug = 0.8,
			fall = 1.02,
			lining = true,
			crown = true,
			rows = 11,
			across = 3,
			fade = 8,
			colour = ring(w, 0.56, 0.14),
			shade = hair.shadeOf,
			dark = 0.12,
			lines = 1,
			throw = false,
		})
	end,
	front = function(w, hair)
		start(w, hair)
		local c = w.colours
		-- The fringe: one straight edge, a hair's breadth between the locks.
		local cuts, tips = {}, {}
		for i = 0, 8 do
			cuts[i + 1] = { -60 + i * 15, 0.27 + 0.02 * math.abs(i - 4) * 0.4 }
			if i < 8 then
				tips[i + 1] = { -52.5 + i * 15, 0.2 + 0.012 * math.abs(i - 3.5), 0, 0.3 }
			end
		end
		-- Two panels before the ears, as long as the back.
		for s = -1, 1, 2 do
			Fan.put(w, hair, {
				name = "panel",
				swing = { from = 0.2, many = 1, stiff = 0.42, wind = 0.75, heavy = 0.36 },
				part = { 0, 88 },
				cuts = if s > 0
					then { { 58, -0.98 }, { 75, -1.0 }, { 94, -1.0 } }
					else { { -94, -1.0 }, { -75, -1.0 }, { -58, -0.98 } },
				tips = if s > 0
					then { { 66, -1.04, 0, 0.25 }, { 84, -1.05, 0, 0.25 } }
					else { { -84, -1.05, 0, 0.25 }, { -66, -1.04, 0, 0.25 } },
				lift = 0.27,
				puff = 0.03,
				step = 0,
				hug = 0.7,
				fall = 1.02,
				crown = true,
				lining = true,
				rows = 9,
				across = 4,
				fade = 5,
				colour = ring(w, 0.56, 0.13),
				shade = hair.shadeOf,
				dark = 0.14,
				lines = 1,
				throw = false,
			})
		end
		Fan.put(w, hair, {
			name = "fringe",
			crown = true,
			swing = true,
			cuts = cuts,
			tips = tips,
			lift = 0.24,
			puff = 0.02,
			step = 0,
			hug = 0.45,
			across = 3,
			rows = 7,
			fade = 5,
			colour = ring(w, 0.4, 0.2),
			line = Tone.line(w, OWN, c.hair, c.tip, 0.35),
			shade = hair.shadeOf,
			dark = 0.12,
			lines = 0,
		})
	end,
}
