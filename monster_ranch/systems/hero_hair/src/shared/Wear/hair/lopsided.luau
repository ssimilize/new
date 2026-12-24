--!native
--[[
	Lopsided: straight and heavy, cut with one stroke that began at her left ear and ended at her right collar bone. Seen from behind the
	edge is one clean slant. On the long side hangs one strand in another colour. It swings like a curtain.
	Page: notes/anime_heads.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Tone = require(Build.Tone)

local OWN = 0x989DB2 -- the hair it was drawn in
local rad, sin, cos = math.rad, math.sin, math.cos

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, c.hair, 0x2A2C48, 0.66),
		shade = Tone.mix(w, OWN, c.hair, 0x4A4C78, 0.46),
		deep = Tone.mix(w, OWN, c.hair, 0x3A3A62, 0.62),
	}, { tipMuch = 0 })
end

local function light(w: any): any
	return w.Colour.mix(w.colours.hair, 0xFFFFFF, 0.55)
end

-- The one stroke of the scissors: a plane, so that it is straight from every side. Height at that turn, from the middle of the head.
local function edge(turn: number): number
	return -0.79 - 0.68 * sin(rad(turn)) + 0.03 * cos(rad(turn))
end

-- Locks from turn a to b, every one cut blunt along that plane.
local function row(a: number, b: number, many: number, more: number?): (any, any)
	local cuts, tips = {}, {}
	for i = 0, many do
		local turn = a + (b - a) * i / many
		cuts[i + 1] = { turn, edge(turn) + 0.02 + (more or 0) }
		if i < many then
			local middle = turn + (b - a) / many / 2
			tips[i + 1] = { middle, edge(middle) - 0.015 + (more or 0), 0, 0.3 }
		end
	end
	return cuts, tips
end

return {
	id = "lopsided",
	slot = "hair",
	name = "Lopsided",
	set = "nightschool",
	tier = 3,
	channels = { "hair", "tip" },
	line = { front = 0.78, side = 0.16, shade = 0.1 },
	cap = { back = -0.72, lift = 0.04, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		start(w, hair)
		local c = w.colours
		-- What the slant bares is cropped short and lies in the shade.
		Fan.put(w, hair, {
			name = "nape",
			part = { 180, 60 },
			top = 14,
			cuts = { { 168, -0.72 }, { 196, -0.7 }, { 222, -0.6 }, { 248, -0.42 }, { 272, -0.2 } },
			tips = {
				{ 182, -0.735, 0, 0.3 },
				{ 209, -0.68, 0, 0.3 },
				{ 235, -0.54, 0, 0.3 },
				{ 260, -0.34, 0, 0.3 },
			},
			lift = 0.08,
			puff = 0.02,
			step = 0,
			rows = 3,
			across = 3,
			colour = Tone.dark(w, OWN, 0x4C4E6E),
			shade = Tone.dark(w, OWN, 0x3A3A58, 0.34),
			lines = 0,
			swing = false,
			throw = false,
			ink = false,
		})
		-- (It begins well under the panel before her ear: less, and a slit opened there; its lower edge stays above that one.)
		local cuts, tips = row(70, 298, 10)
		local plum = c.tip
		Fan.put(w, hair, {
			name = "curtain",
			swing = {
				from = 0.12,
				many = 6,
				stiff = 0.36,
				damp = 0.3,
				wind = 0.62,
				heavy = 0.5,
				give = function(turn)
					return 0.35 + 0.5 * (0.5 - 0.5 * cos(rad(turn)))
				end,
			},
			part = { 180, 88 },
			cuts = cuts,
			tips = tips,
			lift = 0.26,
			puff = 0.025,
			step = 0,
			hug = 0.85,
			fall = 1.1,
			lining = true,
			crown = true,
			rows = 12,
			across = 3,
			fade = 8,
			-- The one strand: on the long side, broad below, gone under the crown.
			colour = function(q, p)
				local half = 0.3 * math.clamp((0.8 - p) / 0.5, 0, 1) ^ 0.6
				return if math.abs(q - 2.4 + 0.12 * p) < half then plum else c.hair
			end,
			shade = hair.shadeOf,
			dark = 0.14,
			lines = 1,
			shine = light(w),
			shineAt = 0.6,
			throw = false,
		})
	end,
	front = function(w, hair)
		start(w, hair)
		-- Before her right ear it falls to the collar bone, before the left one it ends at the ear.
		for s = -1, 1, 2 do
			local a, b = 55, 92
			if s < 0 then
				a, b = -92, -55
			end
			-- (The long one a hair's breadth longer than the curtain behind it, or that looks out below.)
			local cuts, tips = row(a, b, 2, if s > 0 then -0.035 else 0)
			Fan.put(w, hair, {
				name = "panel",
				swing = { from = 0.12, many = 1, stiff = 0.36, damp = 0.3, wind = 0.6, heavy = 0.5 },
				part = { 0, 88 },
				cuts = cuts,
				tips = tips,
				lift = 0.28,
				puff = 0.03,
				step = 0,
				hug = 0.7,
				fall = 1.1,
				crown = true,
				lining = s > 0,
				rows = 9,
				across = 3,
				fade = 5,
				shade = hair.shadeOf,
				dark = 0.16,
				lines = 1,
				shine = light(w),
				shineAt = 0.6,
				throw = false,
			})
		end
		-- The fringe is cut on the same slant, high over her left eye, down to the brow over the right one.
		local cuts, tips = {}, {}
		for i = 0, 5 do
			local turn = -58 + i * 23.2
			cuts[i + 1] = { turn, 0.32 - 0.0022 * turn }
			if i < 5 then
				tips[i + 1] = { turn + 11.6, 0.27 - 0.0022 * (turn + 11.6), 3, 0.4 }
			end
		end
		Fan.put(w, hair, {
			name = "fringe",
			part = { -24, 84 },
			crown = true,
			swing = true,
			sweep = 5,
			cuts = cuts,
			tips = tips,
			lift = 0.25,
			puff = 0.03,
			step = 0.01,
			hug = 0.45,
			across = 3,
			rows = 7,
			fade = 5,
			shade = hair.shadeOf,
			dark = 0.16,
			lines = 1,
			shine = light(w),
			shineAt = 0.5,
		})
	end,
}
