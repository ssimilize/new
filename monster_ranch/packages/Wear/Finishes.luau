--[[
	Finishes: what a piece is made of. Everything with the same finish on the same part of the body becomes one mesh.

		{ material, tones = options for Cut.tones, line = ink in studs or false, light = it glows (Neon), calm, transparency,
		  reflectance, tint = function(colour) -> colour }

	calm: how much the light of the engine is evened out, so that the painted light is what one sees (0 to 1).
]]

local LINE = 0.026

local Finishes = {
	LINE = LINE,
	matt = { material = "SmoothPlastic", tones = { level = 0.06, depth = 1 }, calm = 0.55, line = LINE },
	satin = {
		material = "SmoothPlastic",
		tones = { level = 0.06, depth = 1, shine = 0.8 },
		calm = 0.55,
		line = LINE,
	},
	skin = { material = "SmoothPlastic", tones = { level = 0, depth = 0.9 }, calm = 0.6, line = LINE },
	hair = { material = "SmoothPlastic", tones = { level = 0.1, depth = 1 }, calm = 0.6, line = LINE },
	gold = {
		material = "SmoothPlastic",
		tones = { level = 0.16, depth = 1.25, shine = 1.3 },
		calm = 0.35,
		line = LINE,
		reflectance = 0.08,
	},
	core = { material = "SmoothPlastic", tones = false, calm = 0, line = false, core = true }, -- throws the shadow
	-- Neon in a dark colour is the same from every side: ink that took light had a grey-green shine at the edges.
	ink = { material = "Neon", tones = false, calm = 0, line = false, ink = true },
	glow = { material = "Neon", tones = false, calm = 0, line = false, light = true },
	flame = { material = "Neon", tones = false, calm = 0, line = false, light = true, transparency = 0.35 },
	clear = { material = "SmoothPlastic", tones = false, calm = 0.5, line = false, transparency = 0.4 },
}

return Finishes
