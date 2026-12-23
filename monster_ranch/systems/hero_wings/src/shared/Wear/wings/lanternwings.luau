--!native
--[[
	Paper Lights: four moth wings built like lantern screens: a frame of dark wood, thin ribs, warm paper lit from inside, a
	round eye on each. Standing she opens and shuts them as slowly as she breathes, now and then twice quickly, as moths do.
	In the flight they clap, the hind pair a moment after the fore pair; in a dive all four lie back like one arrow.
]]
local Panel = require(script.Parent.Parent.Parent.Build.Panel)

local V = Vector3.new
local sqrt, abs = math.sqrt, math.abs

local WINGS = {
	{
		name = "fore",
		root = V(0.26, 2.9, 0.84),
		way = V(2.24, 0.72, 0.94),
		top = { { 0, 0.01 }, { 0.62, 0.44 }, { 1.32, 0.62 }, { 2.06, 0.5 }, { 2.52, 0.24 } },
		bottom = { { 0, -0.01 }, { 0.6, -0.42 }, { 1.32, -0.68 }, { 2.04, -0.56 }, { 2.52, 0.24 } },
		eye = { 1.86, 0.02, 0.28, 0.14 },
		ribs = { 21, 9.5, -1.5, -12, -23 },
		move = { phase = 0, tilt = 56, spread = 12, up = 5, clap = 34, beat = 15, fold = 20, seed = 0 },
	},
	{
		name = "hind",
		root = V(0.26, 2.62, 0.82),
		way = V(1.85, -0.62, 0.86),
		top = { { 0, 0.01 }, { 0.5, 0.33 }, { 1.1, 0.46 }, { 1.72, 0.32 }, { 2.05, 0.02 } },
		bottom = { { 0, -0.01 }, { 0.5, -0.32 }, { 1.12, -0.47 }, { 1.72, -0.34 }, { 2.05, 0.02 } },
		eye = { 1.5, 0, 0.215, 0.1 },
		ribs = { 18, 6, -6, -18 },
		move = { phase = 0.5, tilt = 50, spread = 12, up = -6, clap = 28, beat = 12, fold = -14, seed = 1 },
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
		local rib = mix(c.accent, c.metal, 0.42)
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
				top = one.top,
				bottom = one.bottom,
				bow = 0.1,
				thick = 0.05,
				cells = { 10, 4 },
				-- The candle stands near the root: there the paper is brightest, at the frame it is warm.
				colour = function(a, b)
					local far = sqrt((a - 1.1) ^ 2 + (b * 1.7) ^ 2)
					return mix(
						mix(c.accent, 0xFFFFFF, 0.35),
						mix(c.accent, c.glow, 0.7),
						soft(0.25, 1.25, far)
					)
				end,
				paint = function(shape, flat)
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
					end, c.metal)
					w.Cut.split(shape, function(x, y, z)
						local a, b = flat(x, y, z)
						return eye[4] - sqrt((a - eye[1]) ^ 2 + (b - eye[2]) ^ 2)
					end, mix(c.accent, c.second, 0.5))
				end,
				frame = { wide = 0.062, deep = 0.07, colour = c.metal, finish = "satin" },
				move = Panel.fly(w, one.move),
			})
		end
	end,
}
