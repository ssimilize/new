--!native
--[[
	Paper Lights: four moth wings built like lantern screens: a frame of dark wood, thin ribs, warm paper lit from inside, a
	round eye on each. Standing she opens and shuts them as slowly as she breathes, now and then twice quickly, as moths do.
	In the flight they clap, the hind pair a moment after the fore pair; in a dive all four lie back like one arrow.
]]
local Panel = require(script.Parent.Parent.Parent.Build.Panel)
local Tint = require(script.Parent.Parent.Parent.Build.Tint)

local V = Vector3.new
local sqrt, abs = math.sqrt, math.abs

-- Read off the sheet: from behind their outline, from the side how far they lean back (studs of the finished hero, GROW with it).
local WINGS = {
	{
		name = "fore",
		root = V(0.28, 3, 0.62),
		way = V(0.84, 0.277, 0.466),
		up = V(0, 1, 0.53),
		top = {
			{ 0, 0.015 },
			{ 0.32, 0.12 },
			{ 0.68, 0.262 },
			{ 1.08, 0.413 },
			{ 1.49, 0.515 },
			{ 1.9, 0.53 },
			{ 2.24, 0.475 },
			{ 2.5, 0.365 },
			{ 2.66, 0.225 },
			{ 2.708, 0.06 },
		},
		bottom = {
			{ 0, -0.015 },
			{ 0.32, -0.22 },
			{ 0.68, -0.43 },
			{ 1.08, -0.6 },
			{ 1.49, -0.64 },
			{ 1.9, -0.55 },
			{ 2.22, -0.4 },
			{ 2.46, -0.22 },
			{ 2.62, -0.06 },
			{ 2.708, 0.06 },
		},
		eye = { 1.95, 0, 0.285, 0.13 },
		ribs = { 14, 6, -2, -10, -18, -26 },
		move = { phase = 0, tilt = 56, spread = 12, up = 5, clap = 34, beat = 15, fold = 20, seed = 0 },
	},
	{
		name = "hind",
		root = V(0.28, 2.68, 0.6),
		way = V(0.842, -0.325, 0.431),
		up = V(0, 1, 0.1),
		top = {
			{ 0, 0.015 },
			{ 0.26, 0.125 },
			{ 0.54, 0.208 },
			{ 0.87, 0.285 },
			{ 1.19, 0.332 },
			{ 1.52, 0.33 },
			{ 1.78, 0.28 },
			{ 1.98, 0.195 },
			{ 2.12, 0.08 },
			{ 2.165, -0.04 },
		},
		bottom = {
			{ 0, -0.015 },
			{ 0.26, -0.09 },
			{ 0.54, -0.18 },
			{ 0.87, -0.3 },
			{ 1.19, -0.387 },
			{ 1.52, -0.4 },
			{ 1.78, -0.35 },
			{ 1.98, -0.262 },
			{ 2.12, -0.15 },
			{ 2.165, -0.04 },
		},
		eye = { 1.63, 0, 0.215, 0.095 },
		ribs = { 11, 3, -5, -13 },
		move = { phase = 0.5, tilt = 50, spread = 12, up = 8, clap = 28, beat = 12, fold = -14, seed = 1 },
	},
}

return {
	id = "lanternwings",
	slot = "wings",
	name = "Paper Lights",
	set = "lanternmoth",
	tier = 4,
	channels = { "accent", "metal", "glow", "second" },
	make = function(w)
		local c, mix, soft = w.colours, w.Shape.Colour.mix, w.Bind.soft
		local rib = mix(mix(c.accent, c.metal, 0.1), 0xE08A3C, 0.42)
		for _, one in WINGS do
			local eye = one.eye
			local slopes = {}
			for n, degrees in one.ribs do
				slopes[n] = { math.cos(math.rad(degrees)), math.sin(math.rad(degrees)) }
			end
			Panel.put(w, {
				name = one.name,
				root = one.root,
				way = one.way,
				up = one.up,
				top = one.top,
				bottom = one.bottom,
				bow = 0.1,
				thick = 0.05,
				cells = { 12, 4 },
				-- The candle stands near the root: there the paper is brightest, at the frame it is warm.
				colour = function(a, b)
					local far = sqrt((a - 0.8) ^ 2 + (b * 1.4) ^ 2)
					return mix(mix(c.accent, 0xFFFFFF, 0.35), mix(c.accent, c.glow, 0.3), soft(0.3, 1.7, far))
				end,
				paint = function(shape, flat, rim)
					w.Cut.split(shape, function(x, y, z)
						local a, b = flat(x, y, z)
						local best = 9
						for _, s in slopes do
							best = math.min(best, abs(a * s[2] - b * s[1]))
						end
						return 0.017 - best
					end, rib)
					w.Cut.split(shape, function(x, y, z)
						local a, b = flat(x, y, z)
						return eye[3] - sqrt((a - eye[1]) ^ 2 + (b - eye[2]) ^ 2)
					end, Tint.seen(c.metal, c.accent, 0.3))
					w.Cut.split(shape, function(x, y, z)
						local a, b = flat(x, y, z)
						return eye[4] - sqrt((a - eye[1]) ^ 2 + (b - eye[2]) ^ 2)
					end, mix(c.accent, c.second, 0.5))
					-- The line where the frame lies on the paper: painted, so that it holds from every side.
					if not w.far then
						w.Cut.split(shape, function(x, y, z)
							local a, b = flat(x, y, z)
							return 0.1 - rim(a, b)
						end, w.ink)
					end
				end,
				-- Lit from inside: no shade lies on the paper, from behind it is as bright as in front.
				tones = false,
				frame = {
					wide = 0.07,
					deep = 0.06,
					sides = 6,
					rings = 58,
					colour = mix(c.metal, 0x8A4A36, 0.25),
					finish = "matt",
					line = 0.034,
				},
				move = Panel.fly(w, one.move),
			})
		end
	end,
}
