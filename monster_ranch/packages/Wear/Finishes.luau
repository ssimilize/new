--[[
	Finishes: what a piece is made of. Everything with the same finish on the same part of the body becomes one mesh.

		{ material, tones = options for Cut.tones, line = ink in studs or false, light = it glows (Neon), calm, transparency,
		  reflectance, tint = function(colour) -> colour, sheet = clothes of it are painted, crown = the line from afar }

	calm: how much the light of the engine is evened out, so that the painted light is what one sees (0 to 1).
]]

local Cut = require(script.Parent.Cut)
local Figure = require(script.Parent.Figure)

local LINE = 0.026

--[[
	What is painted has its light and shade in the picture, so the light of the world must not lie over it a second time: with
	SmoothPlastic a raised arm went grey, because its light turned with it, and the blue of the sky lay on everything seen at a
	flat angle. Neon at the strength of Fill.tone looks as it was painted, from every side and in every light, like her ink.
	That holds for Neon without a picture. What is painted in a sheet gets a surface that glows as strongly by itself
	(core/client/Hero/Live), or the engine would light it like plastic: measured on 23 December 2026.
]]
local PAINT = "Neon"

-- The line of hair seen from afar: none where locks grow close to the head and lie over each other, full at the tips.
local HEAD = Figure.M.head
local function crown(x: number, y: number, z: number): number
	local a, b, c = x - HEAD.X, y - HEAD.Y, z - HEAD.Z
	local out = math.clamp((math.sqrt(a * a + b * b + c * c) - 1.13) / 0.16, 0, 1)
	return 0.03 * out * math.clamp((c + 0.95) / 0.25, 0, 1) -- none in the fringe: its shade on the face does it
end

local Finishes = {
	LINE = LINE,
	matt = {
		sheet = true,
		material = PAINT,
		painted = true,
		tones = { level = 0.06, depth = 1 },
		calm = 1,
		line = LINE,
	},
	satin = {
		sheet = true,
		material = PAINT,
		painted = true,
		tones = { level = 0.06, depth = 1, shine = 0.8 },
		calm = 1,
		line = LINE,
	},
	skin = {
		sheet = true,
		material = PAINT,
		painted = true,
		tones = { level = 0, tint = Cut.skin },
		calm = 1,
		line = LINE,
	},
	hair = {
		sheet = true,
		material = PAINT,
		painted = true,
		tones = { level = 0.1, depth = 1 },
		calm = 1,
		line = LINE,
		crown = crown,
	},
	gold = { -- its shine is painted as well: lit by the world it was brown at night
		sheet = true,
		material = PAINT,
		painted = true,
		tones = { level = 0.16, depth = 1.25, shine = 1.3 },
		calm = 0.7,
		line = LINE,
		reflectance = if PAINT == "Neon" then 0 else 0.08,
	},
	-- Neon in a dark colour is the same from every side: ink that took light had a grey-green shine at the edges.
	ink = { material = "Neon", tones = false, calm = 0, line = false, ink = true },
	-- Hair and feathers of one who is awake: they shine by themselves, with the shade still drawn on them.
	shine = {
		sheet = true,
		material = "Neon",
		painted = true,
		tones = { level = 0.1, depth = 1 },
		calm = 0,
		line = LINE,
		crown = crown,
	},
	glow = { material = "Neon", tones = false, calm = 0, line = false, light = true },
	flame = { material = "Neon", tones = false, calm = 0, line = false, light = true, transparency = 0.35 },
	night = { material = "Neon", tones = false, calm = 0, line = false }, -- painted, and the same in every light
	clear = { material = "SmoothPlastic", tones = false, calm = 0.5, line = false, transparency = 0.4 },
	-- What stands before her face (the bubble of a helmet, a lens): hardly there.
	glass = { material = "SmoothPlastic", tones = false, calm = 0.6, line = false, transparency = 0.8 },
}

return Finishes
