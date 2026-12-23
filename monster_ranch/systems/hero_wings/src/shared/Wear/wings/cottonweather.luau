--!native
--[[
	Cotton Weather: three clouds a side, white above and violet below, a small sun behind the highest one and a flash of
	lightning under the lowest. They are pressed flat by every stroke and puff up again.
]]
local Build = script.Parent.Parent.Parent.Build
local Flock = require(Build.Flock)
local Puff = require(Build.Puff)

local V = Vector3.new

-- Middle, width, height, bumps, seed, degrees
local CLOUDS = {
	{ V(1.5, 2.92, 0.98), 2.0, 1.12, 7, 3, 14 },
	{ V(2.55, 3.72, 1.42), 1.6, 0.92, 6, 8, 20 },
	{ V(2.0, 2.0, 1.16), 1.2, 0.7, 5, 5, 4 },
	{ V(3.12, 4.42, 1.72), 0.9, 0.9, 0, 0, 0 },
	{ V(2.16, 1.36, 1.2), 0.5, 0.8, 0, 0, 0 },
}

return {
	id = "cottonweather",
	slot = "wings",
	name = "Cotton Weather",
	tier = 3,
	channels = { "second", "accent", "glow" },
	make = function(w)
		local c, mix = w.colours, w.Shape.Colour.mix
		local white = mix(c.second, 0xFFFFFF, 0.85)
		local under = mix(mix(c.accent, 0x9FB4F0, 0.55), 0xFFFFFF, 0.38)
		local items = {}
		for n, one in CLOUDS do
			items[n] = { at = one[1] }
		end
		local _, on = Flock.chain(
			w,
			{ name = "cloud", items = items, bob = 0.08, slow = 1.2, sway = 3.5, row = 0.4, quick = 8 }
		)
		for n = 1, 3 do
			local one = CLOUDS[n]
			local line = w.Shape.Outline.cloud(one[2], one[3], one[4], one[5])
			if w.far then
				-- Every third point is enough from there.
				local few = {}
				for i = 1, #line, 3 do
					table.insert(few, line[i])
				end
				line = few
			end
			local shape = Puff.make({
				line = line,
				deep = if w.far then 0.4 else 0.52,
				rim = 0.2,
				steps = if w.far then {} else { 0.8, 0.45 },
				colour = white,
			})
			-- Its lower half lies in the shade, in bumps of its own, with a pink edge between.
			local wide, high = one[2], one[3]
			for i, colour in { mix(under, 0xFFFFFF, 0.5), under } do
				w.Cut.split(shape, function(x, y)
					return -0.02 * i * 4 - 0.1 * high - y + 0.13 * high * math.abs(math.sin(x / wide * 8 + n))
				end, colour)
			end
			w:Put(
				Puff.at(
					shape,
					CFrame.new(one[1])
						* CFrame.Angles(0, math.rad(16), 0)
						* CFrame.Angles(0, 0, math.rad(one[6]))
				),
				{
					name = "cloud",
					pair = true,
					finish = "shine",
					far = true,
					thin = if w.far then false else nil,
					line = if w.far then 0.022 else 0.034,
					tones = { level = 0, depth = 0 },
					bind = on(n),
				}
			)
		end
		local sun = CLOUDS[4]
		w:Put(
			Puff.at(
				Puff.make({
					line = w.Shape.Outline.star(9, 0.52, 0.37, 0.2),
					deep = 0.26,
					steps = if w.far then {} else { 0.55 },
					colour = function(_, _, share)
						return mix(mix(c.glow, 0xFFFFFF, 0.6), c.glow, share)
					end,
				}),
				CFrame.new(sun[1])
			),
			{
				name = "sun",
				pair = true,
				finish = "night",
				sheet = false,
				far = true,
				line = 0.03,
				bind = on(4),
			}
		)
		local bolt = {}
		for i, p in
			{
				{ 0.05, 0.5 },
				{ -0.2, 0.02 },
				{ -0.02, 0.05 },
				{ -0.12, -0.46 },
				{ 0.22, 0.14 },
				{ 0.05, 0.12 },
				{ 0.24, 0.5 },
			}
		do
			bolt[i] = { p[1] * 0.86, p[2] * 0.86 }
		end
		w:Put(
			Puff.at(
				Puff.make({
					line = bolt,
					deep = 0.16,
					rim = 0.8,
					steps = {},
					middle = { 0.03, 0.08 },
					colour = c.glow,
				}),
				CFrame.new(CLOUDS[5][1])
			),
			{ name = "bolt", pair = true, finish = "night", sheet = false, line = 0.03, bind = on(5) }
		)
	end,
}
